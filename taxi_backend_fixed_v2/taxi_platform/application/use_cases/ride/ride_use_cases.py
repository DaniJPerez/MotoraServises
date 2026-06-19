import logging
from typing import Optional

from taxi_platform.domain.entities.ride import Ride, RideStatus, PaymentMethod as RidePaymentMethod
from taxi_platform.domain.entities.driver import Location
from taxi_platform.domain.exceptions import (
    UserNotFoundException,
    NoAvailableDriverException,
    RideAlreadyExistsException,
    FareNotFoundException,
)
from taxi_platform.domain.services.geo_service import GeoService, FareCalculationService
from ...ports.repositories import IUserRepository, IDriverRepository, IRideRepository, IFareRepository
from ...ports.notifications import INotificationPort, NotificationPayload
from ...dtos.dto import RequestRideDTO, RideResponseDTO

logger = logging.getLogger(__name__)


class RequestRideUseCase:
    """
    Use Case: User requests a ride.

    Steps:
    1. Validate user exists and is active
    2. Check user has no active ride
    3. Find nearest available driver
    4. Create ride entity and persist
    5. Notify driver
    6. Return ride response
    """

    def __init__(
        self,
        user_repository: IUserRepository,
        driver_repository: IDriverRepository,
        ride_repository: IRideRepository,
        fare_repository: IFareRepository,
        notification_port: INotificationPort,
        geo_service: GeoService,
    ):
        self._user_repo = user_repository
        self._driver_repo = driver_repository
        self._ride_repo = ride_repository
        self._fare_repo = fare_repository
        self._notification = notification_port
        self._geo = geo_service

    def execute(self, dto: RequestRideDTO) -> RideResponseDTO:
        logger.info(f"RequestRideUseCase: user_id={dto.user_id}")

        # 1. Validate user
        user = self._user_repo.find_by_id(dto.user_id)
        if not user:
            raise UserNotFoundException(f"User {dto.user_id} not found")
        if not user.is_active():
            raise ValueError("User account is suspended")

        # 2. No active ride
        active_ride = self._ride_repo.find_active_ride_by_user(dto.user_id)
        if active_ride:
            raise RideAlreadyExistsException("User already has an active ride")

        # 3. Find nearest driver
        origin = Location(latitude=dto.origin_lat, longitude=dto.origin_lng)
        destination = Location(latitude=dto.destination_lat, longitude=dto.destination_lng)
        available_drivers = self._driver_repo.find_available_with_locations()

        nearest_driver_id = self._geo.find_nearest_driver(origin, available_drivers)

        # 4. Calculate estimated fare
        fare_config = self._fare_repo.find_active_fare()
        if not fare_config:
            raise FareNotFoundException("No active fare configuration found")

        estimated_distance = self._geo.haversine_distance(origin, destination)
        estimated_duration = self._geo.estimate_duration_minutes(estimated_distance)
        estimated_fare = FareCalculationService.calculate_fare(
            fare_config, estimated_distance, estimated_duration
        )

        # 5. Create ride entity
        ride = Ride(
            id=None,
            user_id=dto.user_id,
            origin=origin,
            destination=destination,
            origin_address=dto.origin_address,
            destination_address=dto.destination_address,
            payment_method=RidePaymentMethod(dto.payment_method),
            base_fare=fare_config.base_fare,
            total_fare=estimated_fare,
        )

        # If driver found, auto-assign
        if nearest_driver_id:
            ride.accept(nearest_driver_id)
            logger.info(f"Driver {nearest_driver_id} auto-assigned to ride")

        saved_ride = self._ride_repo.save(ride)

        # 6. Notify driver
        if nearest_driver_id:
            self._notify_driver(nearest_driver_id, saved_ride)
        else:
            logger.warning("No available drivers found — ride left as REQUESTED")

        return self._to_response_dto(saved_ride)

    def _notify_driver(self, driver_id: str, ride: Ride):
        try:
            self._notification.send_to_driver(
                driver_id=driver_id,
                payload=NotificationPayload(
                    title="¡Nuevo viaje!",
                    body=f"Recoge en: {ride.origin_address}",
                    data={"ride_id": ride.id, "action": "NEW_RIDE"},
                ),
            )
        except Exception as e:
            logger.error(f"Failed to notify driver {driver_id}: {e}")

    @staticmethod
    def _to_response_dto(ride: Ride) -> RideResponseDTO:
        pm = ride.payment_method
        return RideResponseDTO(
            ride_id=ride.id,
            user_id=ride.user_id,
            driver_id=ride.driver_id,
            status=ride.status.value,
            origin_address=ride.origin_address,
            destination_address=ride.destination_address,
            origin_lat=ride.origin.latitude if ride.origin else 0.0,
            origin_lng=ride.origin.longitude if ride.origin else 0.0,
            destination_lat=ride.destination.latitude if ride.destination else 0.0,
            destination_lng=ride.destination.longitude if ride.destination else 0.0,
            base_fare=ride.base_fare,
            total_fare=ride.total_fare,
            payment_method=pm.value if hasattr(pm, "value") else str(pm),
            distance_km=ride.distance_km,
            duration_minutes=ride.duration_minutes,
            request_date=ride.request_date,
            start_date=ride.start_date,
            end_date=ride.end_date,
        )


class AcceptRideUseCase:
    """Driver manually accepts a ride."""

    def __init__(
        self,
        ride_repository: IRideRepository,
        driver_repository: IDriverRepository,
        notification_port: INotificationPort,
    ):
        self._ride_repo = ride_repository
        self._driver_repo = driver_repository
        self._notification = notification_port

    def execute(self, ride_id: str, driver_id: str) -> RideResponseDTO:
        from taxi_platform.domain.exceptions import RideNotFoundException, DriverNotFoundException

        ride = self._ride_repo.find_by_id(ride_id)
        if not ride:
            raise RideNotFoundException(f"Ride {ride_id} not found")

        driver = self._driver_repo.find_by_id(driver_id)
        if not driver or not driver.is_approved() or not driver.is_available:
            raise DriverNotFoundException("Driver not available")

        active = self._ride_repo.find_active_ride_by_driver(driver_id)
        if active:
            raise ValueError("Driver already has an active ride")

        ride.accept(driver_id)
        saved = self._ride_repo.update(ride)

        # Notify user
        try:
            self._notification.send_to_user(
                user_id=ride.user_id,
                payload=NotificationPayload(
                    title="Conductor asignado",
                    body="Tu conductor está en camino",
                    data={"ride_id": ride_id, "driver_id": driver_id},
                ),
            )
        except Exception as e:
            logger.error(f"Failed to notify user: {e}")

        return RequestRideUseCase._to_response_dto(saved)


class StartRideUseCase:
    def __init__(self, ride_repository: IRideRepository):
        self._ride_repo = ride_repository

    def execute(self, ride_id: str, driver_id: str) -> RideResponseDTO:
        from taxi_platform.domain.exceptions import RideNotFoundException, UnauthorizedActionException

        ride = self._ride_repo.find_by_id(ride_id)
        if not ride:
            raise RideNotFoundException(f"Ride {ride_id} not found")
        if ride.driver_id != driver_id:
            raise UnauthorizedActionException("Not your ride")

        ride.start()
        saved = self._ride_repo.update(ride)
        return RequestRideUseCase._to_response_dto(saved)


class CompleteRideUseCase:
    def __init__(
        self,
        ride_repository: IRideRepository,
        driver_repository: IDriverRepository,
        fare_repository: IFareRepository,
        notification_port: INotificationPort,
        geo_service: GeoService,
    ):
        self._ride_repo = ride_repository
        self._driver_repo = driver_repository
        self._fare_repo = fare_repository
        self._notification = notification_port
        self._geo = geo_service

    def execute(self, ride_id: str, driver_id: str) -> RideResponseDTO:
        from taxi_platform.domain.exceptions import RideNotFoundException, UnauthorizedActionException, FareNotFoundException

        ride = self._ride_repo.find_by_id(ride_id)
        if not ride:
            raise RideNotFoundException(f"Ride {ride_id} not found")
        if ride.driver_id != driver_id:
            raise UnauthorizedActionException("Not your ride")

        fare_config = self._fare_repo.find_active_fare()
        if not fare_config:
            raise FareNotFoundException("No active fare configuration")

        distance = self._geo.haversine_distance(ride.origin, ride.destination)
        duration = self._geo.estimate_duration_minutes(distance)
        total_fare = FareCalculationService.calculate_fare(fare_config, distance, duration)

        ride.complete(distance_km=distance, duration_minutes=duration, total_fare=total_fare)
        saved = self._ride_repo.update(ride)

        # Update driver earnings
        driver = self._driver_repo.find_by_id(driver_id)
        if driver:
            driver.add_earnings(total_fare)
            self._driver_repo.update(driver)

        try:
            self._notification.send_to_user(
                user_id=ride.user_id,
                payload=NotificationPayload(
                    title="Viaje completado",
                    body=f"Total: ${total_fare:.2f}",
                    data={"ride_id": ride_id, "total_fare": total_fare},
                ),
            )
        except Exception as e:
            logger.error(f"Failed to notify user: {e}")

        return RequestRideUseCase._to_response_dto(saved)


class CancelRideUseCase:
    def __init__(
        self,
        ride_repository: IRideRepository,
        notification_port: INotificationPort,
    ):
        self._ride_repo = ride_repository
        self._notification = notification_port

    def execute(self, ride_id: str, requester_id: str) -> RideResponseDTO:
        from taxi_platform.domain.exceptions import RideNotFoundException, UnauthorizedActionException

        ride = self._ride_repo.find_by_id(ride_id)
        if not ride:
            raise RideNotFoundException(f"Ride {ride_id} not found")

        if ride.user_id != requester_id and ride.driver_id != requester_id:
            raise UnauthorizedActionException("Cannot cancel this ride")

        ride.cancel()
        saved = self._ride_repo.update(ride)

        # Notify the other party
        notify_id = ride.driver_id if requester_id == ride.user_id else ride.user_id
        if notify_id:
            try:
                self._notification.send_to_user(
                    notify_id,
                    NotificationPayload(title="Viaje cancelado", body="El viaje fue cancelado"),
                )
            except Exception:
                pass

        return RequestRideUseCase._to_response_dto(saved)
