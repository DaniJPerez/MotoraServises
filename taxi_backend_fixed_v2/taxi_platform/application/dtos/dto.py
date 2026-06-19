from dataclasses import dataclass
from datetime import datetime
from typing import Optional


# ─── AUTH ───────────────────────────────────────

@dataclass
class RegisterUserDTO:
    first_name: str
    last_name: str
    email: str
    phone: str
    password: str


@dataclass
class RegisterDriverDTO:
    first_name: str
    last_name: str
    email: str
    phone: str
    password: str
    license_number: str
    license_expiry_date: str  # ISO date string
    # vehicle info
    vehicle_brand: str
    vehicle_model: str
    vehicle_year: int
    vehicle_plate: str
    vehicle_color: str
    vehicle_type: str


@dataclass
class LoginDTO:
    email: str
    password: str
    role: str  # "user" | "driver" | "admin"


@dataclass
class TokenResponseDTO:
    access_token: str
    refresh_token: str
    user_id: str
    role: str


# ─── RIDE ────────────────────────────────────────

@dataclass
class RequestRideDTO:
    user_id: str
    origin_lat: float
    origin_lng: float
    destination_lat: float
    destination_lng: float
    origin_address: str
    destination_address: str
    payment_method: str


@dataclass
class RideResponseDTO:
    ride_id: str
    user_id: str
    driver_id: Optional[str]
    status: str
    origin_address: str
    destination_address: str
    origin_lat: float
    origin_lng: float
    destination_lat: float
    destination_lng: float
    base_fare: float
    total_fare: float
    payment_method: str
    distance_km: float
    duration_minutes: float
    request_date: datetime
    start_date: Optional[datetime]
    end_date: Optional[datetime]


@dataclass
class UpdateDriverLocationDTO:
    driver_id: str
    latitude: float
    longitude: float


# ─── PAYMENT ─────────────────────────────────────

@dataclass
class ProcessPaymentDTO:
    ride_id: str
    payment_method: str
    amount: float


# ─── RATING ──────────────────────────────────────

@dataclass
class CreateRatingDTO:
    ride_id: str
    user_id: str
    driver_id: str
    score: float
    comment: Optional[str] = None


# ─── DRIVER ──────────────────────────────────────

@dataclass
class ApproveDriverDTO:
    driver_id: str
    admin_id: str


@dataclass
class DriverEarningsDTO:
    driver_id: str
    total_earnings: float
    total_rides: int
    period_start: Optional[datetime] = None
    period_end: Optional[datetime] = None
