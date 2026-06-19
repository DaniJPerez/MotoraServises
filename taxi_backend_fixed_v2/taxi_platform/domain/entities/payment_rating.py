from dataclasses import dataclass, field
from datetime import datetime
from enum import Enum
from typing import Optional


# ─────────────────────────────────────────────
# PAYMENT
# ─────────────────────────────────────────────

class PaymentStatus(str, Enum):
    PENDING = "pendiente"
    COMPLETED = "completado"
    FAILED = "fallido"
    REFUNDED = "reembolsado"


@dataclass
class Payment:
    """Domain entity: Pago"""
    id: Optional[str]
    ride_id: str
    amount: float
    payment_method: str
    status: PaymentStatus = PaymentStatus.PENDING
    payment_date: datetime = field(default_factory=datetime.utcnow)
    transaction_reference: Optional[str] = None

    def complete(self, transaction_ref: str):
        self.status = PaymentStatus.COMPLETED
        self.transaction_reference = transaction_ref
        self.payment_date = datetime.utcnow()

    def fail(self):
        self.status = PaymentStatus.FAILED

    def refund(self):
        if self.status != PaymentStatus.COMPLETED:
            raise ValueError("Can only refund completed payments")
        self.status = PaymentStatus.REFUNDED


# ─────────────────────────────────────────────
# RATING
# ─────────────────────────────────────────────

@dataclass
class Rating:
    """Domain entity: Calificación"""
    id: Optional[str]
    ride_id: str
    user_id: str
    driver_id: str
    score: float
    comment: Optional[str] = None
    rating_date: datetime = field(default_factory=datetime.utcnow)

    def __post_init__(self):
        if not (1.0 <= self.score <= 5.0):
            raise ValueError("Score must be between 1.0 and 5.0")


# ─────────────────────────────────────────────
# FARE
# ─────────────────────────────────────────────

@dataclass
class Fare:
    """Domain entity: Tarifa"""
    id: Optional[str]
    base_fare: float
    cost_per_km: float
    cost_per_minute: float
    night_surcharge: float = 0.0
    traffic_surcharge: float = 0.0
    effective_date: datetime = field(default_factory=datetime.utcnow)
    is_active: bool = True

    def calculate(self, distance_km: float, duration_minutes: float,
                  is_night: bool = False, heavy_traffic: bool = False) -> float:
        total = self.base_fare
        total += distance_km * self.cost_per_km
        total += duration_minutes * self.cost_per_minute
        if is_night:
            total += self.night_surcharge
        if heavy_traffic:
            total += self.traffic_surcharge
        return round(total, 2)


# ─────────────────────────────────────────────
# ADMIN
# ─────────────────────────────────────────────

class AdminRole(str, Enum):
    SUPER_ADMIN = "super_admin"
    OPERATOR = "operador"


@dataclass
class Admin:
    """Domain entity: Administrador"""
    id: Optional[str]
    name: str
    email: str
    password_hash: str
    role: AdminRole = AdminRole.OPERATOR
    created_at: datetime = field(default_factory=datetime.utcnow)
    is_active: bool = True

    def is_super_admin(self) -> bool:
        return self.role == AdminRole.SUPER_ADMIN
