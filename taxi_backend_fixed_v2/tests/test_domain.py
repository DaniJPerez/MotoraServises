"""
Unit tests for:
- Domain entities (business rules)
- Domain services (GeoService, FareCalculationService)
- Use Cases (RequestRideUseCase, CreateRatingUseCase)

No Django DB required for pure domain tests.
"""
import pytest
from unittest.mock import MagicMock, patch
from datetime import date

from taxi_platform.domain.entities.ride import Ride, RideStatus
from taxi_platform.domain.entities.driver import Driver, DriverStatus, Location
from taxi_platform.domain.entities.user import User, AccountStatus
from taxi_platform.domain.entities.payment_rating import Fare, Rating
from taxi_platform.domain.services.geo_service import GeoService, FareCalculationService
from taxi_platform.domain.exceptions import (
    UserNotFoundException, RideAlreadyExistsException, FareNotFoundException,
    InvalidRatingException,
)
from taxi_platform.application.use_cases.ride.ride_use_cases import RequestRideUseCase
from taxi_platform.application.use_cases.rating.rating_use_cases import CreateRatingUseCase
from taxi_platform.application.dtos.dto import RequestRideDTO, CreateRatingDTO

from .factories import (
    UserFactory, DriverFactory, RideFactory, FareFactory, RatingFactory
)


# ─── Domain Entity Tests ──────────────────────────────────────────────────────

class TestRideEntity:
    def test_ride_accept_changes_status(self):
        ride = RideFactory()
        ride.accept("driver-001")
        assert ride.status == RideStatus.ACCEPTED
        assert ride.driver_id == "driver-001"

    def test_ride_cannot_accept_non_requested_ride(self):
        ride = RideFactory(status=RideStatus.ACCEPTED)
        with pytest.raises(ValueError, match="Cannot accept"):
            ride.accept("driver-002")

    def test_ride_lifecycle(self):
        ride = RideFactory()
        ride.accept("driver-001")
        ride.start()
        assert ride.status == RideStatus.STARTED
        assert ride.start_date is not None

        ride.complete(distance_km=5.2, duration_minutes=18.0, total_fare=17400.0)
        assert ride.status == RideStatus.COMPLETED
        assert ride.total_fare == 17400.0

    def test_ride_cancel_from_requested(self):
        ride = RideFactory()
        ride.cancel()
        assert ride.status == RideStatus.CANCELLED

    def test_ride_cannot_cancel_completed(self):
        ride = RideFactory(status=RideStatus.COMPLETED)
        with pytest.raises(ValueError):
            ride.cancel()


class TestDriverEntity:
    def test_driver_toggle_availability(self):
        driver = DriverFactory(status=DriverStatus.ACTIVE, is_available=False)
        driver.toggle_availability()
        assert driver.is_available is True

    def test_pending_driver_cannot_toggle_availability(self):
        driver = DriverFactory(status=DriverStatus.PENDING_APPROVAL)
        with pytest.raises(ValueError, match="approved"):
            driver.toggle_availability()

    def test_driver_update_rating(self):
        driver = DriverFactory(average_rating=5.0)
        driver.update_rating(4.0, total_ratings=10)
        assert driver.average_rating == pytest.approx(4.91, abs=0.01)

    def test_driver_invalid_rating_raises(self):
        driver = DriverFactory()
        with pytest.raises(ValueError, match="between 1 and 5"):
            driver.update_rating(6.0, 5)

    def test_location_validation(self):
        with pytest.raises(ValueError):
            Location(latitude=200, longitude=0)


class TestFareEntity:
    def test_base_fare_calculation(self):
        fare = FareFactory()
        # base=5000 + 10km*1500 + 20min*200 = 5000+15000+4000 = 24000
        total = fare.calculate(distance_km=10.0, duration_minutes=20.0)
        assert total == 24000.0

    def test_night_surcharge_applied(self):
        fare = FareFactory()
        normal = fare.calculate(10.0, 20.0)
        night = fare.calculate(10.0, 20.0, is_night=True)
        assert night == normal + fare.night_surcharge


# ─── Domain Service Tests ─────────────────────────────────────────────────────

class TestGeoService:
    def test_haversine_same_point(self):
        loc = Location(4.7110, -74.0721)
        distance = GeoService.haversine_distance(loc, loc)
        assert distance == 0.0

    def test_haversine_bogota_to_medellin(self):
        bogota = Location(4.7110, -74.0721)
        medellin = Location(6.2442, -75.5812)
        distance = GeoService.haversine_distance(bogota, medellin)
        # Approx 215-245 km
        assert 200 <= distance <= 260

    def test_find_nearest_driver(self):
        origin = Location(4.7110, -74.0721)
        drivers = [
            ("far-driver", Location(6.2442, -75.5812)),   # ~230km
            ("near-driver", Location(4.7200, -74.0800)),   # ~1km
        ]
        result = GeoService.find_nearest_driver(origin, drivers)
        assert result == "near-driver"

    def test_no_driver_within_radius(self):
        origin = Location(4.7110, -74.0721)
        drivers = [("far", Location(6.2442, -75.5812))]
        result = GeoService.find_nearest_driver(origin, drivers, max_radius_km=5.0)
        assert result is None


# ─── Use Case Tests ───────────────────────────────────────────────────────────

class TestRequestRideUseCase:
    def _make_use_case(self, user=None, driver_locations=None, active_ride=None, fare=None):
        user_repo = MagicMock()
        driver_repo = MagicMock()
        ride_repo = MagicMock()
        fare_repo = MagicMock()
        notification = MagicMock()
        geo = GeoService()

        user_repo.find_by_id.return_value = user or UserFactory()
        driver_repo.find_available_with_locations.return_value = driver_locations or [
            ("driver-001", Location(4.7200, -74.0800))
        ]
        ride_repo.find_active_ride_by_user.return_value = active_ride
        ride_repo.save.side_effect = lambda r: (setattr(r, "id", "ride-test"), r)[1]
        fare_repo.find_active_fare.return_value = fare or FareFactory()

        use_case = RequestRideUseCase(
            user_repo, driver_repo, ride_repo, fare_repo, notification, geo
        )
        return use_case

    def _make_dto(self, user_id="user-001"):
        return RequestRideDTO(
            user_id=user_id,
            origin_lat=4.7110,
            origin_lng=-74.0721,
            destination_lat=4.6500,
            destination_lng=-74.0600,
            origin_address="Calle 72",
            destination_address="Parque 93",
            payment_method="efectivo",
        )

    def test_successful_ride_request(self):
        use_case = self._make_use_case()
        result = use_case.execute(self._make_dto())
        assert result.status == "aceptado"
        assert result.driver_id == "driver-001"

    def test_ride_request_no_driver_available(self):
        use_case = self._make_use_case(driver_locations=[])
        result = use_case.execute(self._make_dto())
        assert result.status == "solicitado"
        assert result.driver_id is None

    def test_user_not_found_raises(self):
        use_case = self._make_use_case()
        use_case._user_repo.find_by_id.return_value = None
        with pytest.raises(UserNotFoundException):
            use_case.execute(self._make_dto())

    def test_user_already_has_active_ride_raises(self):
        existing_ride = RideFactory(status=RideStatus.ACCEPTED)
        use_case = self._make_use_case(active_ride=existing_ride)
        with pytest.raises(RideAlreadyExistsException):
            use_case.execute(self._make_dto())

    def test_no_active_fare_raises(self):
        use_case = self._make_use_case(fare=None)
        use_case._fare_repo.find_active_fare.return_value = None
        with pytest.raises(FareNotFoundException):
            use_case.execute(self._make_dto())

    def test_suspended_user_raises(self):
        user = UserFactory(account_status=AccountStatus.SUSPENDED)
        use_case = self._make_use_case(user=user)
        with pytest.raises(ValueError, match="suspended"):
            use_case.execute(self._make_dto())


class TestCreateRatingUseCase:
    def test_successful_rating(self):
        rating_repo = MagicMock()
        ride_repo = MagicMock()
        user_repo = MagicMock()
        driver_repo = MagicMock()

        completed_ride = RideFactory(status=RideStatus.COMPLETED, driver_id="driver-001")
        ride_repo.find_by_id.return_value = completed_ride
        rating_repo.find_by_ride_id.return_value = None
        rating_repo.count_by_driver.return_value = 10
        rating_repo.save.side_effect = lambda r: (setattr(r, "id", "rating-001"), r)[1]
        driver_repo.find_by_id.return_value = DriverFactory()

        use_case = CreateRatingUseCase(rating_repo, ride_repo, user_repo, driver_repo)
        dto = CreateRatingDTO(
            ride_id="ride-001",
            user_id=completed_ride.user_id,
            driver_id="driver-001",
            score=5.0,
            comment="Excelente!",
        )
        result = use_case.execute(dto)
        assert result.score == 5.0

    def test_cannot_rate_active_ride(self):
        rating_repo = MagicMock()
        ride_repo = MagicMock()
        ride_repo.find_by_id.return_value = RideFactory(status=RideStatus.STARTED)
        rating_repo.find_by_ride_id.return_value = None

        use_case = CreateRatingUseCase(rating_repo, ride_repo, MagicMock(), MagicMock())
        dto = CreateRatingDTO("ride-001", "user-001", "driver-001", 4.0)
        with pytest.raises(InvalidRatingException, match="completed"):
            use_case.execute(dto)

    def test_cannot_rate_twice(self):
        rating_repo = MagicMock()
        ride_repo = MagicMock()
        ride_repo.find_by_id.return_value = RideFactory(status=RideStatus.COMPLETED)
        rating_repo.find_by_ride_id.return_value = RatingFactory()  # Already rated!

        use_case = CreateRatingUseCase(rating_repo, ride_repo, MagicMock(), MagicMock())
        dto = CreateRatingDTO("ride-001", "user-001", "driver-001", 4.0)
        with pytest.raises(InvalidRatingException, match="already rated"):
            use_case.execute(dto)
