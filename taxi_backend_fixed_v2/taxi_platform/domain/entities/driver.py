from dataclasses import dataclass, field
from datetime import date, datetime
from enum import Enum
from typing import Optional


class DriverStatus(str, Enum):
    ACTIVE = "activo"
    SUSPENDED = "suspendido"
    PENDING_APPROVAL = "pendiente_aprobacion"
    REJECTED = "rechazado"


@dataclass
class Location:
    latitude: float
    longitude: float

    def __post_init__(self):
        if not (-90 <= self.latitude <= 90):
            raise ValueError("Latitude must be between -90 and 90")
        if not (-180 <= self.longitude <= 180):
            raise ValueError("Longitude must be between -180 and 180")


@dataclass
class Driver:
    """Domain entity: Conductor"""
    id: Optional[str]
    first_name: str
    last_name: str
    email: str
    phone: str
    password_hash: str
    license_number: str
    license_expiry_date: date
    status: DriverStatus = DriverStatus.PENDING_APPROVAL
    is_available: bool = False
    current_location: Optional[Location] = None
    registration_date: datetime = field(default_factory=datetime.utcnow)
    average_rating: float = 5.0
    total_earnings: float = 0.0

    @property
    def full_name(self) -> str:
        return f"{self.first_name} {self.last_name}"

    def is_approved(self) -> bool:
        return self.status == DriverStatus.ACTIVE

    def approve(self):
        self.status = DriverStatus.ACTIVE

    def reject(self):
        self.status = DriverStatus.REJECTED

    def suspend(self):
        self.status = DriverStatus.SUSPENDED
        self.is_available = False

    def toggle_availability(self):
        if not self.is_approved():
            raise ValueError("Driver must be approved to toggle availability")
        self.is_available = not self.is_available

    def update_location(self, lat: float, lng: float):
        self.current_location = Location(latitude=lat, longitude=lng)

    def add_earnings(self, amount: float):
        if amount < 0:
            raise ValueError("Earnings cannot be negative")
        self.total_earnings += amount

    def update_rating(self, new_rating: float, total_ratings: int):
        if not (1.0 <= new_rating <= 5.0):
            raise ValueError("Rating must be between 1 and 5")
        self.average_rating = round(
            (self.average_rating * total_ratings + new_rating) / (total_ratings + 1), 2
        )
