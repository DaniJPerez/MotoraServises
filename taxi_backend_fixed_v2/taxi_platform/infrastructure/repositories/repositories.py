from typing import Optional

from taxi_platform.domain.entities.user import User, AccountStatus, PaymentMethod as UserPaymentMethod
from taxi_platform.domain.entities.driver import Driver, DriverStatus, Location
from taxi_platform.domain.entities.vehicle import Vehicle, VehicleType, VehicleStatus
from taxi_platform.domain.entities.ride import Ride, RideStatus, PaymentMethod as RidePaymentMethod
from taxi_platform.domain.entities.payment_rating import Payment, PaymentStatus, Rating, Fare
from taxi_platform.application.ports.repositories import (
    IUserRepository, IDriverRepository, IVehicleRepository,
    IRideRepository, IPaymentRepository, IRatingRepository, IFareRepository,
)
from ..orm.models import (
    UserORM, DriverORM, VehicleORM, RideORM, PaymentORM, RatingORM, FareORM
)


# ─── MAPPERS ─────────────────────────────────────────────────────────────────

class UserMapper:
    @staticmethod
    def to_domain(orm: UserORM) -> User:
        return User(
            id=orm.id,
            first_name=orm.first_name,
            last_name=orm.last_name,
            email=orm.email,
            phone=orm.phone,
            password_hash=orm.password_hash,
            registration_date=orm.registration_date,
            account_status=AccountStatus(orm.account_status),
            profile_photo=orm.profile_photo,
            preferred_payment_method=UserPaymentMethod(orm.preferred_payment_method),
            average_rating=orm.average_rating,
        )

    @staticmethod
    def to_orm_dict(domain: User) -> dict:
        return dict(
            first_name=domain.first_name,
            last_name=domain.last_name,
            email=domain.email,
            phone=domain.phone,
            password_hash=domain.password_hash,
            account_status=domain.account_status.value,
            profile_photo=domain.profile_photo,
            preferred_payment_method=domain.preferred_payment_method.value,
            average_rating=domain.average_rating,
        )


class DriverMapper:
    @staticmethod
    def to_domain(orm: DriverORM) -> Driver:
        loc = None
        if orm.current_location_lat is not None and orm.current_location_lng is not None:
            loc = Location(orm.current_location_lat, orm.current_location_lng)
        return Driver(
            id=orm.id,
            first_name=orm.first_name,
            last_name=orm.last_name,
            email=orm.email,
            phone=orm.phone,
            password_hash=orm.password_hash,
            license_number=orm.license_number,
            license_expiry_date=orm.license_expiry_date,
            status=DriverStatus(orm.status),
            is_available=orm.is_available,
            current_location=loc,
            registration_date=orm.registration_date,
            average_rating=orm.average_rating,
            total_earnings=float(orm.total_earnings),
        )

    @staticmethod
    def to_orm_dict(domain: Driver) -> dict:
        d = dict(
            first_name=domain.first_name,
            last_name=domain.last_name,
            email=domain.email,
            phone=domain.phone,
            password_hash=domain.password_hash,
            license_number=domain.license_number,
            license_expiry_date=domain.license_expiry_date,
            status=domain.status.value,
            is_available=domain.is_available,
            average_rating=domain.average_rating,
            total_earnings=domain.total_earnings,
        )
        if domain.current_location:
            d["current_location_lat"] = domain.current_location.latitude
            d["current_location_lng"] = domain.current_location.longitude
        return d


class VehicleMapper:
    @staticmethod
    def to_domain(orm: VehicleORM) -> Vehicle:
        return Vehicle(
            id=orm.id,
            driver_id=orm.driver_id,
            brand=orm.brand,
            model=orm.model,
            year=orm.year,
            plate=orm.plate,
            color=orm.color,
            vehicle_type=VehicleType(orm.vehicle_type),
            status=VehicleStatus(orm.status),
        )


class RideMapper:
    @staticmethod
    def to_domain(orm: RideORM) -> Ride:
        return Ride(
            id=orm.id,
            user_id=orm.user_id,
            driver_id=orm.driver_id,
            origin=Location(orm.origin_lat, orm.origin_lng),
            destination=Location(orm.destination_lat, orm.destination_lng),
            origin_address=orm.origin_address,
            destination_address=orm.destination_address,
            payment_method=RidePaymentMethod(orm.payment_method),
            request_date=orm.request_date,
            status=RideStatus(orm.status),
            start_date=orm.start_date,
            end_date=orm.end_date,
            distance_km=orm.distance_km,
            duration_minutes=orm.duration_minutes,
            base_fare=float(orm.base_fare),
            total_fare=float(orm.total_fare),
        )

    @staticmethod
    def to_orm_dict(domain: Ride) -> dict:
        return dict(
            user_id=domain.user_id,
            driver_id=domain.driver_id,
            origin_lat=domain.origin.latitude,
            origin_lng=domain.origin.longitude,
            destination_lat=domain.destination.latitude,
            destination_lng=domain.destination.longitude,
            origin_address=domain.origin_address,
            destination_address=domain.destination_address,
            payment_method=domain.payment_method.value,
            status=domain.status.value,
            start_date=domain.start_date,
            end_date=domain.end_date,
            distance_km=domain.distance_km,
            duration_minutes=domain.duration_minutes,
            base_fare=domain.base_fare,
            total_fare=domain.total_fare,
        )


class FareMapper:
    @staticmethod
    def to_domain(orm: FareORM) -> Fare:
        return Fare(
            id=orm.id,
            base_fare=float(orm.base_fare),
            cost_per_km=float(orm.cost_per_km),
            cost_per_minute=float(orm.cost_per_minute),
            night_surcharge=float(orm.night_surcharge),
            traffic_surcharge=float(orm.traffic_surcharge),
            effective_date=orm.effective_date,
            is_active=orm.is_active,
        )


# ─── REPOSITORY IMPLEMENTATIONS ──────────────────────────────────────────────

class DjangoUserRepository(IUserRepository):
    def save(self, user: User) -> User:
        orm = UserORM(**UserMapper.to_orm_dict(user))
        orm.save()
        return UserMapper.to_domain(orm)

    def find_by_id(self, user_id: str) -> Optional[User]:
        try:
            return UserMapper.to_domain(UserORM.objects.get(pk=user_id))
        except UserORM.DoesNotExist:
            return None

    def find_by_email(self, email: str) -> Optional[User]:
        try:
            return UserMapper.to_domain(UserORM.objects.get(email=email))
        except UserORM.DoesNotExist:
            return None

    def exists_by_email(self, email: str) -> bool:
        return UserORM.objects.filter(email=email).exists()

    def update(self, user: User) -> User:
        UserORM.objects.filter(pk=user.id).update(**UserMapper.to_orm_dict(user))
        return self.find_by_id(user.id)

    def delete(self, user_id: str) -> bool:
        count, _ = UserORM.objects.filter(pk=user_id).delete()
        return count > 0


class DjangoDriverRepository(IDriverRepository):
    def save(self, driver: Driver) -> Driver:
        orm = DriverORM(**DriverMapper.to_orm_dict(driver))
        orm.save()
        return DriverMapper.to_domain(orm)

    def find_by_id(self, driver_id: str) -> Optional[Driver]:
        try:
            return DriverMapper.to_domain(DriverORM.objects.get(pk=driver_id))
        except DriverORM.DoesNotExist:
            return None

    def find_by_email(self, email: str) -> Optional[Driver]:
        try:
            return DriverMapper.to_domain(DriverORM.objects.get(email=email))
        except DriverORM.DoesNotExist:
            return None

    def exists_by_email(self, email: str) -> bool:
        return DriverORM.objects.filter(email=email).exists()

    def find_available_drivers(self) -> list[Driver]:
        qs = DriverORM.objects.filter(status="activo", is_available=True)
        return [DriverMapper.to_domain(d) for d in qs]

    def find_available_with_locations(self) -> list[tuple[str, Location]]:
        qs = DriverORM.objects.filter(
            status="activo",
            is_available=True,
            current_location_lat__isnull=False,
            current_location_lng__isnull=False,
        ).values("id", "current_location_lat", "current_location_lng")
        return [
            (row["id"], Location(row["current_location_lat"], row["current_location_lng"]))
            for row in qs
        ]

    def update(self, driver: Driver) -> Driver:
        DriverORM.objects.filter(pk=driver.id).update(**DriverMapper.to_orm_dict(driver))
        return self.find_by_id(driver.id)


class DjangoVehicleRepository(IVehicleRepository):
    def save(self, vehicle: Vehicle) -> Vehicle:
        orm = VehicleORM(
            driver_id=vehicle.driver_id,
            brand=vehicle.brand,
            model=vehicle.model,
            year=vehicle.year,
            plate=vehicle.plate,
            color=vehicle.color,
            vehicle_type=vehicle.vehicle_type.value,
            status=vehicle.status.value,
        )
        orm.save()
        return VehicleMapper.to_domain(orm)

    def find_by_id(self, vehicle_id: str) -> Optional[Vehicle]:
        try:
            return VehicleMapper.to_domain(VehicleORM.objects.get(pk=vehicle_id))
        except VehicleORM.DoesNotExist:
            return None

    def find_by_driver_id(self, driver_id: str) -> Optional[Vehicle]:
        try:
            return VehicleMapper.to_domain(VehicleORM.objects.get(driver_id=driver_id))
        except VehicleORM.DoesNotExist:
            return None

    def update(self, vehicle: Vehicle) -> Vehicle:
        VehicleORM.objects.filter(pk=vehicle.id).update(
            brand=vehicle.brand, model=vehicle.model, year=vehicle.year,
            plate=vehicle.plate, color=vehicle.color,
            vehicle_type=vehicle.vehicle_type.value, status=vehicle.status.value,
        )
        return self.find_by_id(vehicle.id)


class DjangoRideRepository(IRideRepository):
    def save(self, ride: Ride) -> Ride:
        orm = RideORM(**RideMapper.to_orm_dict(ride))
        orm.save()
        return RideMapper.to_domain(orm)

    def find_by_id(self, ride_id: str) -> Optional[Ride]:
        try:
            return RideMapper.to_domain(RideORM.objects.get(pk=ride_id))
        except RideORM.DoesNotExist:
            return None

    def find_active_ride_by_user(self, user_id: str) -> Optional[Ride]:
        ACTIVE = ["solicitado", "aceptado", "en_curso"]
        try:
            orm = RideORM.objects.get(user_id=user_id, status__in=ACTIVE)
            return RideMapper.to_domain(orm)
        except RideORM.DoesNotExist:
            return None

    def find_active_ride_by_driver(self, driver_id: str) -> Optional[Ride]:
        ACTIVE = ["aceptado", "en_curso"]
        try:
            orm = RideORM.objects.get(driver_id=driver_id, status__in=ACTIVE)
            return RideMapper.to_domain(orm)
        except RideORM.DoesNotExist:
            return None

    def find_by_user(self, user_id: str, limit: int = 20, offset: int = 0) -> list[Ride]:
        qs = RideORM.objects.filter(user_id=user_id).order_by("-request_date")[offset:offset+limit]
        return [RideMapper.to_domain(r) for r in qs]

    def find_by_driver(self, driver_id: str, limit: int = 20, offset: int = 0) -> list[Ride]:
        qs = RideORM.objects.filter(driver_id=driver_id).order_by("-request_date")[offset:offset+limit]
        return [RideMapper.to_domain(r) for r in qs]

    def update(self, ride: Ride) -> Ride:
        RideORM.objects.filter(pk=ride.id).update(**RideMapper.to_orm_dict(ride))
        return self.find_by_id(ride.id)


class DjangoPaymentRepository(IPaymentRepository):
    def save(self, payment: Payment) -> Payment:
        orm = PaymentORM(
            ride_id=payment.ride_id,
            amount=payment.amount,
            payment_method=payment.payment_method,
            status=payment.status.value,
            transaction_reference=payment.transaction_reference,
        )
        orm.save()
        return self._to_domain(orm)

    def find_by_id(self, payment_id: str) -> Optional[Payment]:
        try:
            return self._to_domain(PaymentORM.objects.get(pk=payment_id))
        except PaymentORM.DoesNotExist:
            return None

    def find_by_ride_id(self, ride_id: str) -> Optional[Payment]:
        try:
            return self._to_domain(PaymentORM.objects.get(ride_id=ride_id))
        except PaymentORM.DoesNotExist:
            return None

    def update(self, payment: Payment) -> Payment:
        PaymentORM.objects.filter(pk=payment.id).update(
            status=payment.status.value,
            transaction_reference=payment.transaction_reference,
        )
        return self.find_by_id(payment.id)

    @staticmethod
    def _to_domain(orm: PaymentORM) -> Payment:
        return Payment(
            id=orm.id,
            ride_id=orm.ride_id,
            amount=float(orm.amount),
            payment_method=orm.payment_method,
            status=PaymentStatus(orm.status),
            payment_date=orm.payment_date,
            transaction_reference=orm.transaction_reference,
        )


class DjangoRatingRepository(IRatingRepository):
    def save(self, rating: Rating) -> Rating:
        orm = RatingORM(
            ride_id=rating.ride_id,
            user_id=rating.user_id,
            driver_id=rating.driver_id,
            score=rating.score,
            comment=rating.comment,
        )
        orm.save()
        return self._to_domain(orm)

    def find_by_ride_id(self, ride_id: str) -> Optional[Rating]:
        try:
            return self._to_domain(RatingORM.objects.get(ride_id=ride_id))
        except RatingORM.DoesNotExist:
            return None

    def find_by_driver(self, driver_id: str) -> list[Rating]:
        qs = RatingORM.objects.filter(driver_id=driver_id).order_by("-rating_date")
        return [self._to_domain(r) for r in qs]

    def count_by_driver(self, driver_id: str) -> int:
        return RatingORM.objects.filter(driver_id=driver_id).count()

    def count_by_user(self, user_id: str) -> int:
        return RatingORM.objects.filter(user_id=user_id).count()

    @staticmethod
    def _to_domain(orm: RatingORM) -> Rating:
        return Rating(
            id=orm.id,
            ride_id=orm.ride_id,
            user_id=orm.user_id,
            driver_id=orm.driver_id,
            score=orm.score,
            comment=orm.comment,
            rating_date=orm.rating_date,
        )


class DjangoFareRepository(IFareRepository):
    def find_active_fare(self) -> Optional[Fare]:
        try:
            return FareMapper.to_domain(FareORM.objects.filter(is_active=True).latest("effective_date"))
        except FareORM.DoesNotExist:
            return None

    def save(self, fare: Fare) -> Fare:
        orm = FareORM(
            base_fare=fare.base_fare,
            cost_per_km=fare.cost_per_km,
            cost_per_minute=fare.cost_per_minute,
            night_surcharge=fare.night_surcharge,
            traffic_surcharge=fare.traffic_surcharge,
            is_active=fare.is_active,
        )
        orm.save()
        return FareMapper.to_domain(orm)

    def deactivate_all(self) -> None:
        FareORM.objects.filter(is_active=True).update(is_active=False)
