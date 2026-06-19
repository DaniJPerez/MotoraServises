from taxi_platform.infrastructure.repositories.firestore_repositories import (
    FirestoreUserRepository, FirestoreDriverRepository, FirestoreVehicleRepository,
    FirestoreRideRepository, FirestorePaymentRepository, FirestoreRatingRepository,
    FirestoreFareRepository, FirestoreAdminRepository,
)
from taxi_platform.infrastructure.external.notifications.firebase_adapter import ConsoleNotificationAdapter
from taxi_platform.infrastructure.authentication.password_hasher import FirestorePasswordHasher
from taxi_platform.domain.services.geo_service import GeoService
from taxi_platform.application.use_cases.auth.auth_use_cases import (
    RegisterUserUseCase, RegisterDriverUseCase, ApproveDriverUseCase,
)
from taxi_platform.application.use_cases.ride.ride_use_cases import (
    RequestRideUseCase, AcceptRideUseCase, StartRideUseCase,
    CompleteRideUseCase, CancelRideUseCase,
)
from taxi_platform.application.use_cases.rating.rating_use_cases import CreateRatingUseCase

_user_repo = FirestoreUserRepository()
_driver_repo = FirestoreDriverRepository()
_vehicle_repo = FirestoreVehicleRepository()
_ride_repo = FirestoreRideRepository()
_payment_repo = FirestorePaymentRepository()
_rating_repo = FirestoreRatingRepository()
_fare_repo = FirestoreFareRepository()
_admin_repo = FirestoreAdminRepository()
_notification = ConsoleNotificationAdapter()
_hasher = FirestorePasswordHasher()
_geo = GeoService()


def get_register_user_use_case():
    return RegisterUserUseCase(_user_repo, _hasher)

def get_register_driver_use_case():
    return RegisterDriverUseCase(_driver_repo, _vehicle_repo, _hasher)

def get_approve_driver_use_case():
    return ApproveDriverUseCase(_driver_repo)

def get_request_ride_use_case():
    return RequestRideUseCase(_user_repo, _driver_repo, _ride_repo, _fare_repo, _notification, _geo)

def get_accept_ride_use_case():
    return AcceptRideUseCase(_ride_repo, _driver_repo, _notification)

def get_start_ride_use_case():
    return StartRideUseCase(_ride_repo)

def get_complete_ride_use_case():
    return CompleteRideUseCase(_ride_repo, _driver_repo, _fare_repo, _notification, _geo)

def get_cancel_ride_use_case():
    return CancelRideUseCase(_ride_repo, _notification)

def get_create_rating_use_case():
    return CreateRatingUseCase(_rating_repo, _ride_repo, _user_repo, _driver_repo)

def get_ride_repo():    return _ride_repo
def get_driver_repo():  return _driver_repo
def get_user_repo():    return _user_repo
def get_fare_repo():    return _fare_repo
def get_vehicle_repo(): return _vehicle_repo
def get_payment_repo(): return _payment_repo
def get_rating_repo():  return _rating_repo
def get_admin_repo():   return _admin_repo
def get_hasher():       return _hasher
