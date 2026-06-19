"""Domain entity: SupportTicket."""
from dataclasses import dataclass, field
from datetime import datetime
from enum import Enum
from typing import Optional
import uuid


class TicketStatus(str, Enum):
    ABIERTO      = "abierto"       # submitted, awaiting triage
    EN_REVISION  = "en_revision"   # agent is reviewing it
    RESUELTO     = "resuelto"      # agent marked it resolved
    CERRADO      = "cerrado"       # closed (auto or user confirmed)


# Allowed transitions: from_status → {set of valid to_status}
_VALID_TRANSITIONS: dict[TicketStatus, set[TicketStatus]] = {
    TicketStatus.ABIERTO:     {TicketStatus.EN_REVISION, TicketStatus.CERRADO},
    TicketStatus.EN_REVISION: {TicketStatus.RESUELTO, TicketStatus.CERRADO},
    TicketStatus.RESUELTO:    {TicketStatus.CERRADO},
    TicketStatus.CERRADO:     set(),
}


class TicketTransitionError(Exception):
    pass


@dataclass
class TicketNote:
    """A log entry added by a support agent when changing status."""
    agente_id: str
    texto: str
    fecha: datetime = field(default_factory=datetime.utcnow)


@dataclass
class SupportTicket:
    """Domain entity: ticket de soporte al cliente."""
    id: str
    user_id: str
    role: str                         # 'user' | 'driver'
    asunto: str
    descripcion: str
    estado: TicketStatus
    fecha: datetime
    fecha_actualizacion: Optional[datetime] = None
    agente_id: Optional[str] = None   # last agent who touched it
    notas: list[TicketNote] = field(default_factory=list)

    # ── Factory ────────────────────────────────────────────────────────────────

    @classmethod
    def create(cls, user_id: str, role: str, asunto: str, descripcion: str) -> "SupportTicket":
        return cls(
            id=str(uuid.uuid4()),
            user_id=user_id,
            role=role,
            asunto=asunto,
            descripcion=descripcion,
            estado=TicketStatus.ABIERTO,
            fecha=datetime.utcnow(),
        )

    # ── Lifecycle ──────────────────────────────────────────────────────────────

    def transition_to(
        self,
        new_status: TicketStatus,
        agente_id: str,
        nota: str = "",
    ) -> None:
        allowed = _VALID_TRANSITIONS.get(self.estado, set())
        if new_status not in allowed:
            raise TicketTransitionError(
                f"Cannot transition ticket from '{self.estado}' to '{new_status}'. "
                f"Allowed: {[s.value for s in allowed]}"
            )
        if nota:
            self.notas.append(TicketNote(agente_id=agente_id, texto=nota))
        self.estado = new_status
        self.agente_id = agente_id
        self.fecha_actualizacion = datetime.utcnow()

    # ── Queries ────────────────────────────────────────────────────────────────

    @property
    def is_open(self) -> bool:
        return self.estado in (TicketStatus.ABIERTO, TicketStatus.EN_REVISION)

    @property
    def is_closed(self) -> bool:
        return self.estado == TicketStatus.CERRADO
