class DomainException(Exception):
    """Base domain exception"""


class UserNotFoundException(DomainException):
    pass


class DriverNotFoundException(DomainException):
    pass


class RideNotFoundException(DomainException):
    pass


class NoAvailableDriverException(DomainException):
    pass


class InvalidRideStatusTransitionException(DomainException):
    pass


class DriverNotApprovedException(DomainException):
    pass


class RideAlreadyExistsException(DomainException):
    """User already has an active ride"""


class UnauthorizedActionException(DomainException):
    pass


class PaymentNotFoundException(DomainException):
    pass


class InvalidRatingException(DomainException):
    pass


class FareNotFoundException(DomainException):
    pass
