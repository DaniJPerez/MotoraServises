"""
Test factories for all domain entities.
Usage: UserFactory(), DriverFactory(is_available=True), etc.
"""
import factory
from datetime import date, timedelta
from factory import Faker, LazyAttribute

from taxi_platform.domain.entities.user import User, AccountStatus, PaymentMethod as UserPaymentMethod
from taxi_platform.domain.entities.driver import Driver, DriverStatus, Location
from taxi_platform.domain.entities.vehicle import Vehicle, VehicleType, VehicleStatus
from taxi_platform.domain.entities.ride import Ride, RideStatus, PaymentMethod as RidePaymentMethod
from taxi_platform.domain.entities.payment_rating import Rating, Fare


class UserFactory(factory.Factory):
    class Meta:
        model = User

    id = factory.Sequence(lambda n: f"user-{n:04d}")
    first_name = Faker("first_name")
    last_name = Faker("last_name")
    email = Faker("email")
    phone = Faker("phone_number")
    password_hash = "hashed_password"
    account_status = AccountStatus.ACTIVE
    average_rating = 4.8


class DriverFactory(factory.Factory):
    class Meta:
        model = Driver

    id = factory.Sequence(lambda n: f"driver-{n:04d}")
    first_name = Faker("first_name")
    last_name = Faker("last_name")
    email = Faker("email")
    phone = Faker("phone_number")
    password_hash = "hashed_password"
    license_number = factory.Sequence(lambda n: f"LIC{n:06d}")
    license_expiry_date = factory.LazyFunction(lambda: date.today() + timedelta(days=365))
    status = DriverStatus.ACTIVE
    is_available = True
    current_location = factory.LazyFunction(lambda: Location(4.7110, -74.0721))  # Bogotá
    average_rating = 4.9


class VehicleFactory(factory.Factory):
    class Meta:
        model = Vehicle

    id = factory.Sequence(lambda n: f"vehicle-{n:04d}")
    driver_id = factory.Sequence(lambda n: f"driver-{n:04d}")
    brand = "Toyota"
    model = "Corolla"
    year = 2022
    plate = factory.Sequence(lambda n: f"ABC{n:03d}")
    color = "Blanco"
    vehicle_type = VehicleType.SEDAN
    status = VehicleStatus.ACTIVE


class LocationFactory(factory.Factory):
    class Meta:
        model = Location

    latitude = 4.7110
    longitude = -74.0721


class RideFactory(factory.Factory):
    class Meta:
        model = Ride

    id = factory.Sequence(lambda n: f"ride-{n:04d}")
    user_id = factory.Sequence(lambda n: f"user-{n:04d}")
    driver_id = None
    origin = factory.LazyFunction(lambda: Location(4.7110, -74.0721))
    destination = factory.LazyFunction(lambda: Location(4.6500, -74.0600))
    origin_address = "Calle 72 #10-34, Bogotá"
    destination_address = "Carrera 15 #85-16, Bogotá"
    payment_method = RidePaymentMethod.CASH
    status = RideStatus.REQUESTED
    total_fare = 15000.0


class FareFactory(factory.Factory):
    class Meta:
        model = Fare

    id = "fare-001"
    base_fare = 5000.0
    cost_per_km = 1500.0
    cost_per_minute = 200.0
    night_surcharge = 2000.0
    traffic_surcharge = 1000.0
    is_active = True


class RatingFactory(factory.Factory):
    class Meta:
        model = Rating

    id = factory.Sequence(lambda n: f"rating-{n:04d}")
    ride_id = factory.Sequence(lambda n: f"ride-{n:04d}")
    user_id = factory.Sequence(lambda n: f"user-{n:04d}")
    driver_id = factory.Sequence(lambda n: f"driver-{n:04d}")
    score = 5.0
    comment = "Excelente conductor"
