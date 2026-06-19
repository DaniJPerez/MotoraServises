"""
Support API views.

User-facing:
  POST /api/v1/support/ticket/        — submit a new ticket
  GET  /api/v1/support/my-tickets/    — list own tickets

Admin-facing (see also urls.py):
  GET  /api/v1/admin/support/tickets/           — list all tickets (filterable)
  GET  /api/v1/admin/support/tickets/<id>/      — ticket detail
  PATCH /api/v1/admin/support/tickets/<id>/     — update ticket status
"""
from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from taxi_platform.application.services.support_service import (
    SupportService, TicketNotFoundError,
)
from taxi_platform.domain.entities.support import TicketStatus, TicketTransitionError
from taxi_platform.infrastructure.repositories.firestore_repositories import (
    FirestoreSupportRepository,
)
from taxi_platform.interfaces.serializers.serializers import (
    SubmitTicketSerializer, AdminUpdateTicketSerializer,
)


# ── Dependency factory ──────────────────────────────────────────────────────

def get_support_service() -> SupportService:
    """
    Returns a configured SupportService.

    To switch storage backend (e.g., move to PostgreSQL) or add notification
    channels (email, push, Slack), update this factory — views remain unchanged.
    """
    return SupportService(repo=FirestoreSupportRepository())


# ── User-facing views ───────────────────────────────────────────────────────

class SubmitTicketView(APIView):
    """POST /api/v1/support/ticket/"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = SubmitTicketSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        d = serializer.validated_data

        user_id = str(request.user.pk).replace("user:", "").replace("driver:", "")
        role = getattr(request.user, "role", "user")

        service = get_support_service()
        ticket = service.create_ticket(
            user_id=user_id,
            role=role,
            asunto=d["asunto"],
            descripcion=d["descripcion"],
        )

        return Response(
            {
                "data": {
                    "id": ticket.id,
                    "asunto": ticket.asunto,
                    "estado": ticket.estado.value,
                    "fecha": ticket.fecha.isoformat(),
                    "mensaje": "Tu solicitud fue recibida. El equipo de soporte la revisará pronto.",
                }
            },
            status=status.HTTP_201_CREATED,
        )


class MyTicketsView(APIView):
    """GET /api/v1/support/my-tickets/"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        user_id = str(request.user.pk).replace("user:", "").replace("driver:", "")
        service = get_support_service()
        tickets = service.get_tickets_by_user(user_id)
        return Response({"results": [_ticket_to_dict(t) for t in tickets]})


# ── Admin views ─────────────────────────────────────────────────────────────

class AdminTicketsView(APIView):
    """GET /api/v1/admin/support/tickets/?estado=<estado>"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        if not getattr(request.user, "is_admin", False):
            return Response({"error": "Acceso restringido."}, status=status.HTTP_403_FORBIDDEN)

        estado_param = request.query_params.get("estado")
        estado_filter = None
        if estado_param:
            try:
                estado_filter = TicketStatus(estado_param)
            except ValueError:
                return Response(
                    {"error": f"Estado inválido. Opciones: {[s.value for s in TicketStatus]}"},
                    status=status.HTTP_400_BAD_REQUEST,
                )

        service = get_support_service()
        tickets = service.get_all_tickets(estado_filter=estado_filter)
        return Response({
            "count": len(tickets),
            "results": [_ticket_to_dict(t) for t in tickets],
        })


class AdminTicketDetailView(APIView):
    """
    GET   /api/v1/admin/support/tickets/<ticket_id>/  — detail
    PATCH /api/v1/admin/support/tickets/<ticket_id>/  — update status
    """
    permission_classes = [IsAuthenticated]

    def _check_admin(self, request):
        if not getattr(request.user, "is_admin", False):
            return Response({"error": "Acceso restringido."}, status=status.HTTP_403_FORBIDDEN)
        return None

    def get(self, request, ticket_id: str):
        guard = self._check_admin(request)
        if guard:
            return guard

        service = get_support_service()
        try:
            ticket = service._repo.find_by_id(ticket_id)
        except Exception:
            ticket = None
        if ticket is None:
            return Response({"error": "Ticket no encontrado."}, status=status.HTTP_404_NOT_FOUND)
        return Response({"data": _ticket_to_dict(ticket, include_notes=True)})

    def patch(self, request, ticket_id: str):
        guard = self._check_admin(request)
        if guard:
            return guard

        serializer = AdminUpdateTicketSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        d = serializer.validated_data

        agente_id = str(request.user.pk).replace("admin:", "")
        try:
            new_status = TicketStatus(d["estado"])
        except ValueError:
            return Response(
                {"error": f"Estado inválido. Opciones: {[s.value for s in TicketStatus]}"},
                status=status.HTTP_400_BAD_REQUEST,
            )

        service = get_support_service()
        try:
            ticket = service.update_status(
                ticket_id=ticket_id,
                new_status=new_status,
                agente_id=agente_id,
                nota=d.get("nota", ""),
            )
        except TicketNotFoundError:
            return Response({"error": "Ticket no encontrado."}, status=status.HTTP_404_NOT_FOUND)
        except TicketTransitionError as exc:
            return Response({"error": str(exc)}, status=status.HTTP_422_UNPROCESSABLE_ENTITY)

        return Response({"data": _ticket_to_dict(ticket, include_notes=True)})


# ── Serialization helper ────────────────────────────────────────────────────

def _ticket_to_dict(ticket, include_notes: bool = False) -> dict:
    d = {
        "id":                  ticket.id,
        "user_id":             ticket.user_id,
        "role":                ticket.role,
        "asunto":              ticket.asunto,
        "descripcion":         ticket.descripcion,
        "estado":              ticket.estado.value,
        "fecha":               ticket.fecha.isoformat(),
        "fecha_actualizacion": ticket.fecha_actualizacion.isoformat()
                               if ticket.fecha_actualizacion else None,
        "agente_id":           ticket.agente_id,
    }
    if include_notes:
        d["notas"] = [
            {"agente_id": n.agente_id, "texto": n.texto, "fecha": n.fecha.isoformat()}
            for n in ticket.notas
        ]
    return d
