from rest_framework.views import exception_handler
from rest_framework.response import Response
from rest_framework import status

from ..domain.exceptions import (
    DomainException, UserNotFoundException, DriverNotFoundException,
    RideNotFoundException, NoAvailableDriverException,
    RideAlreadyExistsException, UnauthorizedActionException,
    InvalidRatingException, FareNotFoundException, PaymentNotFoundException,
)


DOMAIN_EXCEPTION_MAP = {
    UserNotFoundException: status.HTTP_404_NOT_FOUND,
    DriverNotFoundException: status.HTTP_404_NOT_FOUND,
    RideNotFoundException: status.HTTP_404_NOT_FOUND,
    PaymentNotFoundException: status.HTTP_404_NOT_FOUND,
    NoAvailableDriverException: status.HTTP_503_SERVICE_UNAVAILABLE,
    RideAlreadyExistsException: status.HTTP_409_CONFLICT,
    UnauthorizedActionException: status.HTTP_403_FORBIDDEN,
    InvalidRatingException: status.HTTP_400_BAD_REQUEST,
    FareNotFoundException: status.HTTP_503_SERVICE_UNAVAILABLE,
}


def custom_exception_handler(exc, context):
    """
    Global exception handler that maps domain exceptions to HTTP responses.
    Falls back to DRF's default handler for framework exceptions.
    """
    # Check for domain exceptions first
    for exc_class, http_status in DOMAIN_EXCEPTION_MAP.items():
        if isinstance(exc, exc_class):
            return Response(
                {"error": str(exc), "type": exc.__class__.__name__},
                status=http_status,
            )

    if isinstance(exc, DomainException):
        return Response(
            {"error": str(exc), "type": exc.__class__.__name__},
            status=status.HTTP_400_BAD_REQUEST,
        )

    # Fall back to DRF's default exception handler
    response = exception_handler(exc, context)

    if response is not None:
        response.data = {
            "error": response.data if isinstance(response.data, str) else response.data,
            "status_code": response.status_code,
        }

    return response
