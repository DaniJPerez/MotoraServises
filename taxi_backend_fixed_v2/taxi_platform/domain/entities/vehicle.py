from dataclasses import dataclass
from enum import Enum
from typing import Optional


class VehicleType(str, Enum):
    SEDAN = "sedan"
    SUV = "suv"
    VAN = "van"
    MOTORCYCLE = "moto"


class VehicleStatus(str, Enum):
    ACTIVE = "activo"
    INACTIVE = "inactivo"


@dataclass
class Vehicle:
    """Domain entity: Vehículo"""
    id: Optional[str]
    driver_id: str
    brand: str
    model: str
    year: int
    plate: str
    color: str
    vehicle_type: VehicleType
    status: VehicleStatus = VehicleStatus.ACTIVE

    def __post_init__(self):
        current_year = 2024
        if not (1990 <= self.year <= current_year + 1):
            raise ValueError(f"Vehicle year must be between 1990 and {current_year + 1}")
        if not self.plate:
            raise ValueError("Vehicle plate cannot be empty")

    def is_active(self) -> bool:
        return self.status == VehicleStatus.ACTIVE

    def deactivate(self):
        self.status = VehicleStatus.INACTIVE

    def activate(self):
        self.status = VehicleStatus.ACTIVE
