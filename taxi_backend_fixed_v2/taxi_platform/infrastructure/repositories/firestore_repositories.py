"""Firestore implementations of all domain repository interfaces."""
import logging
import uuid
from datetime import datetime, date
from typing import Optional

from google.cloud.firestore import SERVER_TIMESTAMP

from taxi_platform.domain.entities.user import User, AccountStatus, PaymentMethod as UserPaymentMethod
from taxi_platform.domain.entities.driver import Driver, DriverStatus, Location
from taxi_platform.domain.entities.vehicle import Vehicle, VehicleType, VehicleStatus
from taxi_platform.domain.entities.ride import Ride, RideStatus, PaymentMethod as RidePaymentMethod
from taxi_platform.domain.entities.payment_rating import Payment, PaymentStatus, Rating, Fare
from taxi_platform.domain.entities.support import SupportTicket, TicketStatus, TicketNote
from taxi_platform.application.ports.repositories import (
    IUserRepository, IDriverRepository, IVehicleRepository,
    IRideRepository, IPaymentRepository, IRatingRepository, IFareRepository,
    ISupportRepository,
)
from taxi_platform.infrastructure.firestore.client import get_db

logger = logging.getLogger(__name__)


def _new_id() -> str:
    return str(uuid.uuid4())


def _dt(value) -> datetime:
    """Coerce Firestore Timestamp or None to a datetime."""
    if value is None:
        return datetime.utcnow()
    if isinstance(value, datetime):
        return value
    # google.api_core.datetime_helpers.DatetimeWithNanoseconds is a datetime subclass
    return datetime.utcnow()


# ─────────────────────────────────────────────────────────────────────────────
# USER
# ─────────────────────────────────────────────────────────────────────────────

class FirestoreUserRepository(IUserRepository):
    COLLECTION = "users"

    def _to_domain(self, doc_id: str, data: dict) -> User:
        return User(
            id=doc_id,
            first_name=data["first_name"],
            last_name=data["last_name"],
            email=data["email"],
            phone=data["phone"],
            password_hash=data["password_hash"],
            registration_date=_dt(data.get("registration_date")),
            account_status=AccountStatus(data.get("account_status", "activo")),
            profile_photo=data.get("profile_photo"),
            preferred_payment_method=UserPaymentMethod(
                data.get("preferred_payment_method", "efectivo")
            ),
            average_rating=float(data.get("average_rating", 5.0)),
        )

    def _to_dict(self, user: User) -> dict:
        return {
            "first_name": user.first_name,
            "last_name": user.last_name,
            "email": user.email,
            "phone": user.phone,
            "password_hash": user.password_hash,
            "account_status": user.account_status.value,
            "profile_photo": user.profile_photo,
            "preferred_payment_method": user.preferred_payment_method.value,
            "average_rating": user.average_rating,
        }

    def save(self, user: User) -> User:
        db = get_db()
        doc_id = user.id or _new_id()
        data = {**self._to_dict(user), "registration_date": SERVER_TIMESTAMP}
        db.collection(self.COLLECTION).document(doc_id).set(data)
        user.id = doc_id
        return user

    def find_by_id(self, user_id: str) -> Optional[User]:
        snap = get_db().collection(self.COLLECTION).document(user_id).get()
        return self._to_domain(snap.id, snap.to_dict()) if snap.exists else None

    def find_by_email(self, email: str) -> Optional[User]:
        snaps = list(
            get_db().collection(self.COLLECTION).where("email", "==", email).limit(1).stream()
        )
        return self._to_domain(snaps[0].id, snaps[0].to_dict()) if snaps else None

    def exists_by_email(self, email: str) -> bool:
        snaps = list(
            get_db().collection(self.COLLECTION).where("email", "==", email).limit(1).stream()
        )
        return bool(snaps)

    def update(self, user: User) -> User:
        get_db().collection(self.COLLECTION).document(user.id).update(self._to_dict(user))
        return self.find_by_id(user.id)

    def delete(self, user_id: str) -> bool:
        get_db().collection(self.COLLECTION).document(user_id).delete()
        return True


# ─────────────────────────────────────────────────────────────────────────────
# DRIVER
# ─────────────────────────────────────────────────────────────────────────────

class FirestoreDriverRepository(IDriverRepository):
    COLLECTION = "drivers"

    def _to_domain(self, doc_id: str, data: dict) -> Driver:
        lat = data.get("current_location_lat")
        lng = data.get("current_location_lng")
        loc = Location(lat, lng) if lat is not None and lng is not None else None

        expiry_raw = data.get("license_expiry_date", "")
        if isinstance(expiry_raw, str) and expiry_raw:
            try:
                # Handle both datetime string and date string formats
                if 'T' in expiry_raw:
                    # datetime format: '2027-05-28T17:32:15.197554'
                    expiry = datetime.fromisoformat(expiry_raw).date()
                else:
                    # date format: '2027-05-28'
                    expiry = date.fromisoformat(expiry_raw)
            except (ValueError, AttributeError):
                expiry = date.today()
        elif isinstance(expiry_raw, date):
            expiry = expiry_raw
        else:
            expiry = date.today()

        return Driver(
            id=doc_id,
            first_name=data["first_name"],
            last_name=data["last_name"],
            email=data["email"],
            phone=data["phone"],
            password_hash=data["password_hash"],
            license_number=data["license_number"],
            license_expiry_date=expiry,
            status=DriverStatus(data.get("status", "pendiente_aprobacion")),
            is_available=bool(data.get("is_available", False)),
            current_location=loc,
            registration_date=_dt(data.get("registration_date")),
            average_rating=float(data.get("average_rating", 5.0)),
            total_earnings=float(data.get("total_earnings", 0.0)),
        )

    def _to_dict(self, driver: Driver) -> dict:
        d: dict = {
            "first_name": driver.first_name,
            "last_name": driver.last_name,
            "email": driver.email,
            "phone": driver.phone,
            "password_hash": driver.password_hash,
            "license_number": driver.license_number,
            "license_expiry_date": driver.license_expiry_date.isoformat(),
            "status": driver.status.value,
            "is_available": driver.is_available,
            "average_rating": driver.average_rating,
            "total_earnings": driver.total_earnings,
            "current_location_lat": None,
            "current_location_lng": None,
        }
        if driver.current_location:
            d["current_location_lat"] = driver.current_location.latitude
            d["current_location_lng"] = driver.current_location.longitude
        return d

    def save(self, driver: Driver) -> Driver:
        db = get_db()
        doc_id = driver.id or _new_id()
        data = {**self._to_dict(driver), "registration_date": SERVER_TIMESTAMP}
        db.collection(self.COLLECTION).document(doc_id).set(data)
        driver.id = doc_id
        return driver

    def find_by_id(self, driver_id: str) -> Optional[Driver]:
        snap = get_db().collection(self.COLLECTION).document(driver_id).get()
        return self._to_domain(snap.id, snap.to_dict()) if snap.exists else None

    def find_by_email(self, email: str) -> Optional[Driver]:
        snaps = list(
            get_db().collection(self.COLLECTION).where("email", "==", email).limit(1).stream()
        )
        return self._to_domain(snaps[0].id, snaps[0].to_dict()) if snaps else None

    def exists_by_email(self, email: str) -> bool:
        snaps = list(
            get_db().collection(self.COLLECTION).where("email", "==", email).limit(1).stream()
        )
        return bool(snaps)

    def find_available_drivers(self) -> list[Driver]:
        snaps = (
            get_db()
            .collection(self.COLLECTION)
            .where("status", "==", "activo")
            .where("is_available", "==", True)
            .stream()
        )
        return [self._to_domain(s.id, s.to_dict()) for s in snaps]

    def find_available_with_locations(self) -> list[tuple[str, Location]]:
        snaps = (
            get_db()
            .collection(self.COLLECTION)
            .where("status", "==", "activo")
            .where("is_available", "==", True)
            .stream()
        )
        result = []
        for s in snaps:
            data = s.to_dict()
            lat = data.get("current_location_lat")
            lng = data.get("current_location_lng")
            if lat is not None and lng is not None:
                result.append((s.id, Location(lat, lng)))
        return result

    def find_pending_drivers(self) -> list[Driver]:
        """Admin helper: returns all drivers pending approval."""
        snaps = (
            get_db()
            .collection(self.COLLECTION)
            .where("status", "==", "pendiente_aprobacion")
            .stream()
        )
        return [self._to_domain(s.id, s.to_dict()) for s in snaps]

    def update(self, driver: Driver) -> Driver:
        get_db().collection(self.COLLECTION).document(driver.id).update(self._to_dict(driver))
        return self.find_by_id(driver.id)


# ─────────────────────────────────────────────────────────────────────────────
# VEHICLE
# ─────────────────────────────────────────────────────────────────────────────

class FirestoreVehicleRepository(IVehicleRepository):
    COLLECTION = "vehicles"

    def _to_domain(self, doc_id: str, data: dict) -> Vehicle:
        return Vehicle(
            id=doc_id,
            driver_id=data["driver_id"],
            brand=data["brand"],
            model=data["model"],
            year=int(data["year"]),
            plate=data["plate"],
            color=data["color"],
            vehicle_type=VehicleType(data["vehicle_type"]),
            status=VehicleStatus(data.get("status", "activo")),
        )

    def _to_dict(self, vehicle: Vehicle) -> dict:
        return {
            "driver_id": vehicle.driver_id,
            "brand": vehicle.brand,
            "model": vehicle.model,
            "year": vehicle.year,
            "plate": vehicle.plate,
            "color": vehicle.color,
            "vehicle_type": vehicle.vehicle_type.value,
            "status": vehicle.status.value,
        }

    def save(self, vehicle: Vehicle) -> Vehicle:
        db = get_db()
        doc_id = vehicle.id or _new_id()
        db.collection(self.COLLECTION).document(doc_id).set(self._to_dict(vehicle))
        vehicle.id = doc_id
        return vehicle

    def find_by_id(self, vehicle_id: str) -> Optional[Vehicle]:
        snap = get_db().collection(self.COLLECTION).document(vehicle_id).get()
        return self._to_domain(snap.id, snap.to_dict()) if snap.exists else None

    def find_by_driver_id(self, driver_id: str) -> Optional[Vehicle]:
        snaps = list(
            get_db()
            .collection(self.COLLECTION)
            .where("driver_id", "==", driver_id)
            .limit(1)
            .stream()
        )
        return self._to_domain(snaps[0].id, snaps[0].to_dict()) if snaps else None

    def update(self, vehicle: Vehicle) -> Vehicle:
        get_db().collection(self.COLLECTION).document(vehicle.id).update(self._to_dict(vehicle))
        return self.find_by_id(vehicle.id)


# ─────────────────────────────────────────────────────────────────────────────
# RIDE
# ─────────────────────────────────────────────────────────────────────────────

class FirestoreRideRepository(IRideRepository):
    COLLECTION = "rides"
    _ACTIVE_STATUSES = ["solicitado", "aceptado", "en_curso"]

    def _to_domain(self, doc_id: str, data: dict) -> Ride:
        return Ride(
            id=doc_id,
            user_id=data["user_id"],
            driver_id=data.get("driver_id"),
            origin=Location(data["origin_lat"], data["origin_lng"]),
            destination=Location(data["destination_lat"], data["destination_lng"]),
            origin_address=data["origin_address"],
            destination_address=data["destination_address"],
            payment_method=RidePaymentMethod(data["payment_method"]),
            request_date=_dt(data.get("request_date")),
            status=RideStatus(data.get("status", "solicitado")),
            start_date=_dt(data["start_date"]) if data.get("start_date") else None,
            end_date=_dt(data["end_date"]) if data.get("end_date") else None,
            distance_km=float(data.get("distance_km", 0.0)),
            duration_minutes=float(data.get("duration_minutes", 0.0)),
            base_fare=float(data.get("base_fare", 0.0)),
            total_fare=float(data.get("total_fare", 0.0)),
        )

    def _to_dict(self, ride: Ride) -> dict:
        # Handle payment_method as either enum or string
        payment_method = ride.payment_method
        if hasattr(payment_method, 'value'):
            payment_method = payment_method.value

        # Handle status as either enum or string
        status = ride.status
        if hasattr(status, 'value'):
            status = status.value

        return {
            "user_id": ride.user_id,
            "driver_id": ride.driver_id,
            "origin_lat": ride.origin.latitude,
            "origin_lng": ride.origin.longitude,
            "destination_lat": ride.destination.latitude,
            "destination_lng": ride.destination.longitude,
            "origin_address": ride.origin_address,
            "destination_address": ride.destination_address,
            "payment_method": payment_method,
            "status": status,
            "start_date": ride.start_date,
            "end_date": ride.end_date,
            "distance_km": ride.distance_km,
            "duration_minutes": ride.duration_minutes,
            "base_fare": ride.base_fare,
            "total_fare": ride.total_fare,
        }

    def save(self, ride: Ride) -> Ride:
        db = get_db()
        doc_id = ride.id or _new_id()
        data = {**self._to_dict(ride), "request_date": SERVER_TIMESTAMP}
        db.collection(self.COLLECTION).document(doc_id).set(data)
        ride.id = doc_id
        return ride

    def find_by_id(self, ride_id: str) -> Optional[Ride]:
        snap = get_db().collection(self.COLLECTION).document(ride_id).get()
        return self._to_domain(snap.id, snap.to_dict()) if snap.exists else None

    def find_active_ride_by_user(self, user_id: str) -> Optional[Ride]:
        snaps = list(
            get_db()
            .collection(self.COLLECTION)
            .where("user_id", "==", user_id)
            .where("status", "in", self._ACTIVE_STATUSES)
            .limit(1)
            .stream()
        )
        return self._to_domain(snaps[0].id, snaps[0].to_dict()) if snaps else None

    def find_active_ride_by_driver(self, driver_id: str) -> Optional[Ride]:
        snaps = list(
            get_db()
            .collection(self.COLLECTION)
            .where("driver_id", "==", driver_id)
            .where("status", "in", ["aceptado", "en_curso"])
            .limit(1)
            .stream()
        )
        return self._to_domain(snaps[0].id, snaps[0].to_dict()) if snaps else None

    def find_by_user(self, user_id: str, limit: int = 20, offset: int = 0) -> list[Ride]:
        # Avoid composite index requirement: fetch all user rides, sort in Python
        snaps = list(
            get_db()
            .collection(self.COLLECTION)
            .where("user_id", "==", user_id)
            .stream()
        )
        # Sort by request_date descending in Python
        rides = []
        for s in snaps:
            try:
                rides.append((s.id, s.to_dict()))
            except Exception:
                continue
        rides.sort(key=lambda x: x[1].get('request_date', ''), reverse=True)
        # Apply offset and limit in Python
        rides_slice = rides[offset:offset+limit]
        return [self._to_domain(ride_id, data) for ride_id, data in rides_slice]

    def find_by_driver(self, driver_id: str, limit: int = 20, offset: int = 0) -> list[Ride]:
        # Avoid composite index requirement: fetch all driver rides, sort in Python
        snaps = list(
            get_db()
            .collection(self.COLLECTION)
            .where("driver_id", "==", driver_id)
            .stream()
        )
        # Sort by request_date descending in Python
        rides = []
        for s in snaps:
            try:
                rides.append((s.id, s.to_dict()))
            except Exception:
                continue
        rides.sort(key=lambda x: x[1].get('request_date', ''), reverse=True)
        # Apply offset and limit in Python
        rides_slice = rides[offset:offset+limit]
        return [self._to_domain(ride_id, data) for ride_id, data in rides_slice]

    def find_available_rides(self) -> list[Ride]:
        """Returns rides with status 'solicitado' for drivers to pick up."""
        snaps = (
            get_db()
            .collection(self.COLLECTION)
            .where("status", "==", "solicitado")
            .stream()
        )
        return [self._to_domain(s.id, s.to_dict()) for s in snaps]

    def update(self, ride: Ride) -> Ride:
        get_db().collection(self.COLLECTION).document(ride.id).update(self._to_dict(ride))
        return self.find_by_id(ride.id)


# ─────────────────────────────────────────────────────────────────────────────
# PAYMENT
# ─────────────────────────────────────────────────────────────────────────────

class FirestorePaymentRepository(IPaymentRepository):
    COLLECTION = "payments"

    def _to_domain(self, doc_id: str, data: dict) -> Payment:
        return Payment(
            id=doc_id,
            ride_id=data["ride_id"],
            amount=float(data["amount"]),
            payment_method=data["payment_method"],
            status=PaymentStatus(data.get("status", "pendiente")),
            payment_date=_dt(data.get("payment_date")),
            transaction_reference=data.get("transaction_reference"),
        )

    def save(self, payment: Payment) -> Payment:
        db = get_db()
        doc_id = payment.id or _new_id()
        db.collection(self.COLLECTION).document(doc_id).set({
            "ride_id": payment.ride_id,
            "amount": payment.amount,
            "payment_method": payment.payment_method,
            "status": payment.status.value,
            "transaction_reference": payment.transaction_reference,
            "payment_date": SERVER_TIMESTAMP,
        })
        payment.id = doc_id
        return payment

    def find_by_id(self, payment_id: str) -> Optional[Payment]:
        snap = get_db().collection(self.COLLECTION).document(payment_id).get()
        return self._to_domain(snap.id, snap.to_dict()) if snap.exists else None

    def find_by_ride_id(self, ride_id: str) -> Optional[Payment]:
        snaps = list(
            get_db()
            .collection(self.COLLECTION)
            .where("ride_id", "==", ride_id)
            .limit(1)
            .stream()
        )
        return self._to_domain(snaps[0].id, snaps[0].to_dict()) if snaps else None

    def update(self, payment: Payment) -> Payment:
        get_db().collection(self.COLLECTION).document(payment.id).update({
            "status": payment.status.value,
            "transaction_reference": payment.transaction_reference,
        })
        return self.find_by_id(payment.id)


# ─────────────────────────────────────────────────────────────────────────────
# RATING
# ─────────────────────────────────────────────────────────────────────────────

class FirestoreRatingRepository(IRatingRepository):
    COLLECTION = "ratings"

    def _to_domain(self, doc_id: str, data: dict) -> Rating:
        return Rating(
            id=doc_id,
            ride_id=data["ride_id"],
            user_id=data["user_id"],
            driver_id=data["driver_id"],
            score=float(data["score"]),
            comment=data.get("comment"),
            rating_date=_dt(data.get("rating_date")),
        )

    def save(self, rating: Rating) -> Rating:
        db = get_db()
        doc_id = rating.id or _new_id()
        db.collection(self.COLLECTION).document(doc_id).set({
            "ride_id": rating.ride_id,
            "user_id": rating.user_id,
            "driver_id": rating.driver_id,
            "score": rating.score,
            "comment": rating.comment,
            "rating_date": SERVER_TIMESTAMP,
        })
        rating.id = doc_id
        return rating

    def find_by_ride_id(self, ride_id: str) -> Optional[Rating]:
        snaps = list(
            get_db()
            .collection(self.COLLECTION)
            .where("ride_id", "==", ride_id)
            .limit(1)
            .stream()
        )
        return self._to_domain(snaps[0].id, snaps[0].to_dict()) if snaps else None

    def find_by_driver(self, driver_id: str) -> list[Rating]:
        # Avoid composite index requirement (driver_id + rating_date):
        # sort in Python like the ride repository does.
        snaps = list(
            get_db()
            .collection(self.COLLECTION)
            .where("driver_id", "==", driver_id)
            .stream()
        )
        snaps.sort(
            key=lambda s: _dt((s.to_dict() or {}).get("rating_date")).timestamp(),
            reverse=True,
        )
        return [self._to_domain(s.id, s.to_dict()) for s in snaps]

    def count_by_driver(self, driver_id: str) -> int:
        snaps = list(
            get_db().collection(self.COLLECTION).where("driver_id", "==", driver_id).stream()
        )
        return len(snaps)

    def count_by_user(self, user_id: str) -> int:
        snaps = list(
            get_db().collection(self.COLLECTION).where("user_id", "==", user_id).stream()
        )
        return len(snaps)


# ─────────────────────────────────────────────────────────────────────────────
# FARE
# ─────────────────────────────────────────────────────────────────────────────

class FirestoreFareRepository(IFareRepository):
    COLLECTION = "fares"

    def _to_domain(self, doc_id: str, data: dict) -> Fare:
        return Fare(
            id=doc_id,
            base_fare=float(data["base_fare"]),
            cost_per_km=float(data["cost_per_km"]),
            cost_per_minute=float(data["cost_per_minute"]),
            night_surcharge=float(data.get("night_surcharge", 0.0)),
            traffic_surcharge=float(data.get("traffic_surcharge", 0.0)),
            effective_date=_dt(data.get("effective_date")),
            is_active=bool(data.get("is_active", True)),
        )

    def find_active_fare(self) -> Optional[Fare]:
        # Avoid composite index requirement (is_active + effective_date):
        # fetch active fares (normally one) and pick the latest in Python.
        snaps = list(
            get_db()
            .collection(self.COLLECTION)
            .where("is_active", "==", True)
            .stream()
        )
        if not snaps:
            return None
        latest = max(snaps, key=lambda s: _dt((s.to_dict() or {}).get("effective_date")).timestamp())
        return self._to_domain(latest.id, latest.to_dict())

    def save(self, fare: Fare) -> Fare:
        db = get_db()
        doc_id = fare.id or _new_id()
        db.collection(self.COLLECTION).document(doc_id).set({
            "base_fare": fare.base_fare,
            "cost_per_km": fare.cost_per_km,
            "cost_per_minute": fare.cost_per_minute,
            "night_surcharge": fare.night_surcharge,
            "traffic_surcharge": fare.traffic_surcharge,
            "is_active": fare.is_active,
            "effective_date": SERVER_TIMESTAMP,
        })
        fare.id = doc_id
        return fare

    def deactivate_all(self) -> None:
        db = get_db()
        snaps = list(db.collection(self.COLLECTION).where("is_active", "==", True).stream())
        batch = db.batch()
        for snap in snaps:
            batch.update(snap.reference, {"is_active": False})
        batch.commit()


# ─────────────────────────────────────────────────────────────────────────────
# ADMIN (no interface — used directly by auth views)
# ─────────────────────────────────────────────────────────────────────────────

class FirestoreAdminRepository:
    COLLECTION = "admins"

    def find_by_email(self, email: str) -> Optional[dict]:
        snaps = list(
            get_db()
            .collection(self.COLLECTION)
            .where("email", "==", email)
            .limit(1)
            .stream()
        )
        if not snaps:
            return None
        data = snaps[0].to_dict()
        data["id"] = snaps[0].id
        return data


# ─────────────────────────────────────────────────────────────────────────────
# SUPPORT TICKETS
# ─────────────────────────────────────────────────────────────────────────────

class FirestoreSupportRepository(ISupportRepository):
    COLLECTION = "support_tickets"

    def _to_domain(self, doc_id: str, data: dict) -> SupportTicket:
        notes = [
            TicketNote(
                agente_id=n["agente_id"],
                texto=n["texto"],
                fecha=_dt(n.get("fecha")),
            )
            for n in data.get("notas", [])
        ]
        return SupportTicket(
            id=doc_id,
            user_id=data["user_id"],
            role=data.get("role", "user"),
            asunto=data["asunto"],
            descripcion=data["descripcion"],
            estado=TicketStatus(data.get("estado", "abierto")),
            fecha=_dt(data.get("fecha")),
            fecha_actualizacion=_dt(data["fecha_actualizacion"])
                if data.get("fecha_actualizacion") else None,
            agente_id=data.get("agente_id"),
            notas=notes,
        )

    def _to_dict(self, ticket: SupportTicket) -> dict:
        return {
            "user_id": ticket.user_id,
            "role": ticket.role,
            "asunto": ticket.asunto,
            "descripcion": ticket.descripcion,
            "estado": ticket.estado.value,
            "fecha": ticket.fecha.isoformat(),
            "fecha_actualizacion": ticket.fecha_actualizacion.isoformat()
                if ticket.fecha_actualizacion else None,
            "agente_id": ticket.agente_id,
            "notas": [
                {"agente_id": n.agente_id, "texto": n.texto, "fecha": n.fecha.isoformat()}
                for n in ticket.notas
            ],
        }

    def save(self, ticket: SupportTicket) -> SupportTicket:
        get_db().collection(self.COLLECTION).document(ticket.id).set(
            self._to_dict(ticket)
        )
        return ticket

    def find_by_id(self, ticket_id: str) -> Optional[SupportTicket]:
        snap = get_db().collection(self.COLLECTION).document(ticket_id).get()
        return self._to_domain(snap.id, snap.to_dict()) if snap.exists else None

    def find_by_user(self, user_id: str) -> list[SupportTicket]:
        snaps = list(
            get_db()
            .collection(self.COLLECTION)
            .where("user_id", "==", user_id)
            .stream()
        )
        tickets = [self._to_domain(s.id, s.to_dict()) for s in snaps]
        tickets.sort(key=lambda t: t.fecha, reverse=True)
        return tickets

    def find_all(self, estado_filter: Optional[TicketStatus] = None) -> list[SupportTicket]:
        q = get_db().collection(self.COLLECTION)
        if estado_filter is not None:
            q = q.where("estado", "==", estado_filter.value)
        snaps = list(q.stream())
        tickets = [self._to_domain(s.id, s.to_dict()) for s in snaps]
        tickets.sort(key=lambda t: t.fecha, reverse=True)
        return tickets

    def update(self, ticket: SupportTicket) -> SupportTicket:
        get_db().collection(self.COLLECTION).document(ticket.id).set(
            self._to_dict(ticket)
        )
        return ticket
