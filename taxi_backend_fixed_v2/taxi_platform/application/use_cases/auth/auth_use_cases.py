import logging
from datetime import date

from taxi_platform.domain.entities.user import User, AccountStatus
from taxi_platform.domain.entities.driver import Driver, DriverStatus
from taxi_platform.domain.entities.vehicle import Vehicle, VehicleType
from taxi_platform.domain.exceptions import UserNotFoundException, DriverNotFoundException
from ...ports.repositories import IUserRepository, IDriverRepository, IVehicleRepository
from ...dtos.dto import RegisterUserDTO, RegisterDriverDTO

logger = logging.getLogger(__name__)


class RegisterUserUseCase:
    """Register a new passenger."""

    def __init__(
        self,
        user_repository: IUserRepository,
        password_hasher,  # injected infrastructure service
    ):
        self._user_repo = user_repository
        self._hasher = password_hasher

    def execute(self, dto: RegisterUserDTO) -> User:
        if self._user_repo.exists_by_email(dto.email):
            raise ValueError(f"Email {dto.email} already registered")

        hashed = self._hasher.hash(dto.password)
        user = User(
            id=None,
            first_name=dto.first_name,
            last_name=dto.last_name,
            email=dto.email,
            phone=dto.phone,
            password_hash=hashed,
        )
        saved = self._user_repo.save(user)
        logger.info(f"New user registered: {saved.email}")
        return saved


class RegisterDriverUseCase:
    """Register a new driver (pending approval)."""

    def __init__(
        self,
        driver_repository: IDriverRepository,
        vehicle_repository: IVehicleRepository,
        password_hasher,
    ):
        self._driver_repo = driver_repository
        self._vehicle_repo = vehicle_repository
        self._hasher = password_hasher

    def execute(self, dto: RegisterDriverDTO) -> Driver:
        if self._driver_repo.exists_by_email(dto.email):
            raise ValueError(f"Email {dto.email} already registered")

        hashed = self._hasher.hash(dto.password)
        driver = Driver(
            id=None,
            first_name=dto.first_name,
            last_name=dto.last_name,
            email=dto.email,
            phone=dto.phone,
            password_hash=hashed,
            license_number=dto.license_number,
            license_expiry_date=date.fromisoformat(dto.license_expiry_date),
            status=DriverStatus.PENDING_APPROVAL,
        )
        saved_driver = self._driver_repo.save(driver)

        # Register vehicle
        vehicle = Vehicle(
            id=None,
            driver_id=saved_driver.id,
            brand=dto.vehicle_brand,
            model=dto.vehicle_model,
            year=dto.vehicle_year,
            plate=dto.vehicle_plate,
            color=dto.vehicle_color,
            vehicle_type=VehicleType(dto.vehicle_type),
        )
        self._vehicle_repo.save(vehicle)

        logger.info(f"New driver registered (pending approval): {saved_driver.email}")
        return saved_driver


class ApproveDriverUseCase:
    """Admin approves or rejects a driver."""

    def __init__(self, driver_repository: IDriverRepository):
        self._driver_repo = driver_repository

    def approve(self, driver_id: str) -> Driver:
        driver = self._driver_repo.find_by_id(driver_id)
        if not driver:
            raise DriverNotFoundException(f"Driver {driver_id} not found")
        driver.approve()
        return self._driver_repo.update(driver)

    def reject(self, driver_id: str) -> Driver:
        driver = self._driver_repo.find_by_id(driver_id)
        if not driver:
            raise DriverNotFoundException(f"Driver {driver_id} not found")
        driver.reject()
        return self._driver_repo.update(driver)
