from dataclasses import dataclass, field
from datetime import datetime
from enum import Enum
from typing import Optional


class AccountStatus(str, Enum):
    ACTIVE = "activo"
    SUSPENDED = "suspendido"


class PaymentMethod(str, Enum):
    CASH = "efectivo"
    CARD = "tarjeta"
    DIGITAL_WALLET = "billetera_digital"


@dataclass
class User:
    """Domain entity: Usuario (Passenger)"""
    id: Optional[str]
    first_name: str
    last_name: str
    email: str
    phone: str
    password_hash: str
    registration_date: datetime = field(default_factory=datetime.utcnow)
    account_status: AccountStatus = AccountStatus.ACTIVE
    profile_photo: Optional[str] = None
    preferred_payment_method: PaymentMethod = PaymentMethod.CASH
    average_rating: float = 5.0

    @property
    def full_name(self) -> str:
        return f"{self.first_name} {self.last_name}"

    def is_active(self) -> bool:
        return self.account_status == AccountStatus.ACTIVE

    def suspend(self):
        self.account_status = AccountStatus.SUSPENDED

    def activate(self):
        self.account_status = AccountStatus.ACTIVE

    def update_rating(self, new_rating: float, total_ratings: int):
        """Recalculate average rating."""
        if not (1.0 <= new_rating <= 5.0):
            raise ValueError("Rating must be between 1 and 5")
        self.average_rating = round(
            (self.average_rating * total_ratings + new_rating) / (total_ratings + 1), 2
        )
