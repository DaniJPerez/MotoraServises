from dataclasses import dataclass, field
from datetime import datetime
from enum import Enum
from typing import Optional

from .driver import Location


class RideStatus(str, Enum):
    REQUESTED = "solicitado"
    ACCEPTED = "aceptado"
    STARTED = "en_curso"
    COMPLETED = "finalizado"
    CANCELLED = "cancelado"


class PaymentMethod(str, Enum):
    CASH = "efectivo"
    CARD = "tarjeta"
    DIGITAL_WALLET = "billetera_digital"


@dataclass
class Ride:
    """Domain entity: Viaje"""
    id: Optional[str]
    user_id: str
    origin: Location
    destination: Location
    origin_address: str
    destination_address: str
    payment_method: PaymentMethod
    request_date: datetime = field(default_factory=datetime.utcnow)
    status: RideStatus = RideStatus.REQUESTED
    driver_id: Optional[str] = None
    start_date: Optional[datetime] = None
    end_date: Optional[datetime] = None
    distance_km: float = 0.0
    duration_minutes: float = 0.0
    base_fare: float = 0.0
    total_fare: float = 0.0

    # ---- Lifecycle transitions ----

    def accept(self, driver_id: str):
        if self.status != RideStatus.REQUESTED:
            raise ValueError(f"Cannot accept ride in status: {self.status}")
        self.driver_id = driver_id
        self.status = RideStatus.ACCEPTED

    def start(self):
        if self.status != RideStatus.ACCEPTED:
            raise ValueError(f"Cannot start ride in status: {self.status}")
        self.start_date = datetime.utcnow()
        self.status = RideStatus.STARTED

    def complete(self, distance_km: float, duration_minutes: float, total_fare: float):
        if self.status != RideStatus.STARTED:
            raise ValueError(f"Cannot complete ride in status: {self.status}")
        self.end_date = datetime.utcnow()
        self.distance_km = distance_km
        self.duration_minutes = duration_minutes
        self.total_fare = total_fare
        self.status = RideStatus.COMPLETED

    def cancel(self):
        if self.status in (RideStatus.COMPLETED, RideStatus.CANCELLED):
            raise ValueError(f"Cannot cancel ride in status: {self.status}")
        self.status = RideStatus.CANCELLED

    def is_active(self) -> bool:
        return self.status in (RideStatus.REQUESTED, RideStatus.ACCEPTED, RideStatus.STARTED)
