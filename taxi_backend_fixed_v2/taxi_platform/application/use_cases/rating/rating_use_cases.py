import logging

from taxi_platform.domain.entities.payment_rating import Rating
from taxi_platform.domain.exceptions import RideNotFoundException, InvalidRatingException
from ...ports.repositories import IRatingRepository, IRideRepository, IUserRepository, IDriverRepository
from ...dtos.dto import CreateRatingDTO

logger = logging.getLogger(__name__)


class CreateRatingUseCase:
    """Passenger rates a driver after a completed ride."""

    def __init__(
        self,
        rating_repository: IRatingRepository,
        ride_repository: IRideRepository,
        user_repository: IUserRepository,
        driver_repository: IDriverRepository,
    ):
        self._rating_repo = rating_repository
        self._ride_repo = ride_repository
        self._user_repo = user_repository
        self._driver_repo = driver_repository

    def execute(self, dto: CreateRatingDTO) -> Rating:
        from taxi_platform.domain.entities.ride import RideStatus

        ride = self._ride_repo.find_by_id(dto.ride_id)
        if not ride:
            raise RideNotFoundException(f"Ride {dto.ride_id} not found")

        if ride.status != RideStatus.COMPLETED:
            raise InvalidRatingException("Can only rate completed rides")

        if ride.user_id != dto.user_id:
            raise InvalidRatingException("User did not take this ride")

        existing = self._rating_repo.find_by_ride_id(dto.ride_id)
        if existing:
            raise InvalidRatingException("Ride already rated")

        rating = Rating(
            id=None,
            ride_id=dto.ride_id,
            user_id=dto.user_id,
            driver_id=dto.driver_id,
            score=dto.score,
            comment=dto.comment,
        )
        saved = self._rating_repo.save(rating)

        # Update driver's average rating
        driver = self._driver_repo.find_by_id(dto.driver_id)
        if driver:
            total = self._rating_repo.count_by_driver(dto.driver_id)
            driver.update_rating(dto.score, total)
            self._driver_repo.update(driver)
            logger.info(f"Driver {dto.driver_id} rating updated to {driver.average_rating}")

        return saved
