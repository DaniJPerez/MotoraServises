"""
SupportService — orchestrates ticket lifecycle.

Integration points are explicitly marked with # INTEGRATION HOOK comments.
When connecting to an external service (email, Slack, helpdesk API, push
notifications), implement the corresponding hook method instead of adding
logic to the views.

Connecting a new integration checklist:
  1. Implement the hook method (e.g. _on_ticket_created).
  2. Inject any needed client via __init__ (or use the settings-based factory).
  3. No view changes required.
"""
import logging
from typing import Optional

from taxi_platform.application.ports.repositories import ISupportRepository
from taxi_platform.domain.entities.support import (
    SupportTicket, TicketStatus, TicketTransitionError,
)

logger = logging.getLogger(__name__)


class TicketNotFoundError(Exception):
    pass


class SupportService:
    def __init__(self, repo: ISupportRepository):
        self._repo = repo

    # ── User-facing operations ──────────────────────────────────────────────

    def create_ticket(
        self,
        user_id: str,
        role: str,
        asunto: str,
        descripcion: str,
    ) -> SupportTicket:
        ticket = SupportTicket.create(
            user_id=user_id,
            role=role,
            asunto=asunto,
            descripcion=descripcion,
        )
        saved = self._repo.save(ticket)
        self._on_ticket_created(saved)
        return saved

    def get_tickets_by_user(self, user_id: str) -> list[SupportTicket]:
        return self._repo.find_by_user(user_id)

    # ── Agent / Admin operations ────────────────────────────────────────────

    def get_all_tickets(
        self, estado_filter: Optional[TicketStatus] = None
    ) -> list[SupportTicket]:
        return self._repo.find_all(estado_filter=estado_filter)

    def update_status(
        self,
        ticket_id: str,
        new_status: TicketStatus,
        agente_id: str,
        nota: str = "",
    ) -> SupportTicket:
        ticket = self._repo.find_by_id(ticket_id)
        if ticket is None:
            raise TicketNotFoundError(f"Ticket '{ticket_id}' not found")
        ticket.transition_to(new_status, agente_id=agente_id, nota=nota)
        saved = self._repo.update(ticket)
        self._on_ticket_updated(saved)
        return saved

    # ── Integration hooks ───────────────────────────────────────────────────
    # These methods are intentionally empty.  When you need to send an email,
    # push notification, or call an external helpdesk API, override them here
    # without touching any view or URL code.

    def _on_ticket_created(self, ticket: SupportTicket) -> None:
        # INTEGRATION HOOK — connect email / push / Slack here
        logger.debug("Ticket created: %s | user=%s", ticket.id, ticket.user_id)

    def _on_ticket_updated(self, ticket: SupportTicket) -> None:
        # INTEGRATION HOOK — notify user that their ticket status changed
        logger.debug(
            "Ticket updated: %s | nuevo_estado=%s", ticket.id, ticket.estado.value
        )
