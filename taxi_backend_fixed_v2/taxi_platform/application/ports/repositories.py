from abc import ABC, abstractmethod
from typing import Optional

from taxi_platform.domain.entities.user import User
from taxi_platform.domain.entities.driver import Driver, Location
from taxi_platform.domain.entities.vehicle import Vehicle
from taxi_platform.domain.entities.ride import Ride
from taxi_platform.domain.entities.payment_rating import Payment, Rating, Fare
from taxi_platform.domain.entities.support import SupportTicket, TicketStatus


class IUserRepository(ABC):
    @abstractmethod
    def save(self, user: User) -> User: ...

    @abstractmethod
    def find_by_id(self, user_id: str) -> Optional[User]: ...

    @abstractmethod
    def find_by_email(self, email: str) -> Optional[User]: ...

    @abstractmethod
    def exists_by_email(self, email: str) -> bool: ...

    @abstractmethod
    def update(self, user: User) -> User: ...

    @abstractmethod
    def delete(self, user_id: str) -> bool: ...


class IDriverRepository(ABC):
    @abstractmethod
    def save(self, driver: Driver) -> Driver: ...

    @abstractmethod
    def find_by_id(self, driver_id: str) -> Optional[Driver]: ...

    @abstractmethod
    def find_by_email(self, email: str) -> Optional[Driver]: ...

    @abstractmethod
    def find_available_drivers(self) -> list[Driver]: ...

    @abstractmethod
    def find_available_with_locations(self) -> list[tuple[str, Location]]: ...

    @abstractmethod
    def update(self, driver: Driver) -> Driver: ...

    @abstractmethod
    def exists_by_email(self, email: str) -> bool: ...


class IVehicleRepository(ABC):
    @abstractmethod
    def save(self, vehicle: Vehicle) -> Vehicle: ...

    @abstractmethod
    def find_by_id(self, vehicle_id: str) -> Optional[Vehicle]: ...

    @abstractmethod
    def find_by_driver_id(self, driver_id: str) -> Optional[Vehicle]: ...

    @abstractmethod
    def update(self, vehicle: Vehicle) -> Vehicle: ...


class IRideRepository(ABC):
    @abstractmethod
    def save(self, ride: Ride) -> Ride: ...

    @abstractmethod
    def find_by_id(self, ride_id: str) -> Optional[Ride]: ...

    @abstractmethod
    def find_active_ride_by_user(self, user_id: str) -> Optional[Ride]: ...

    @abstractmethod
    def find_active_ride_by_driver(self, driver_id: str) -> Optional[Ride]: ...

    @abstractmethod
    def find_by_user(self, user_id: str, limit: int = 20, offset: int = 0) -> list[Ride]: ...

    @abstractmethod
    def find_by_driver(self, driver_id: str, limit: int = 20, offset: int = 0) -> list[Ride]: ...

    @abstractmethod
    def update(self, ride: Ride) -> Ride: ...


class IPaymentRepository(ABC):
    @abstractmethod
    def save(self, payment: Payment) -> Payment: ...

    @abstractmethod
    def find_by_id(self, payment_id: str) -> Optional[Payment]: ...

    @abstractmethod
    def find_by_ride_id(self, ride_id: str) -> Optional[Payment]: ...

    @abstractmethod
    def update(self, payment: Payment) -> Payment: ...


class IRatingRepository(ABC):
    @abstractmethod
    def save(self, rating: Rating) -> Rating: ...

    @abstractmethod
    def find_by_ride_id(self, ride_id: str) -> Optional[Rating]: ...

    @abstractmethod
    def find_by_driver(self, driver_id: str) -> list[Rating]: ...

    @abstractmethod
    def count_by_driver(self, driver_id: str) -> int: ...

    @abstractmethod
    def count_by_user(self, user_id: str) -> int: ...


class IFareRepository(ABC):
    @abstractmethod
    def find_active_fare(self) -> Optional[Fare]: ...

    @abstractmethod
    def save(self, fare: Fare) -> Fare: ...

    @abstractmethod
    def deactivate_all(self) -> None: ...


class ISupportRepository(ABC):
    @abstractmethod
    def save(self, ticket: SupportTicket) -> SupportTicket: ...

    @abstractmethod
    def find_by_id(self, ticket_id: str) -> Optional[SupportTicket]: ...

    @abstractmethod
    def find_by_user(self, user_id: str) -> list[SupportTicket]: ...

    @abstractmethod
    def find_all(self, estado_filter: Optional[TicketStatus] = None) -> list[SupportTicket]: ...

    @abstractmethod
    def update(self, ticket: SupportTicket) -> SupportTicket: ...
