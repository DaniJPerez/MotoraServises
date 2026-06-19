from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from taxi_platform.config.container import (
    get_request_ride_use_case, get_accept_ride_use_case,
    get_start_ride_use_case, get_complete_ride_use_case,
    get_cancel_ride_use_case, get_ride_repo, get_driver_repo,
)
from taxi_platform.application.dtos.dto import RequestRideDTO
from taxi_platform.domain.exceptions import (
    UserNotFoundException, RideAlreadyExistsException, FareNotFoundException,
)
from taxi_platform.interfaces.serializers.serializers import RequestRideSerializer
from taxi_platform.interfaces.api.adapters import ride_to_es


class RequestRideView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = RequestRideSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        d = serializer.validated_data

        user_id = str(request.user.pk).replace("user:", "")

        dto = RequestRideDTO(
            user_id=user_id,
            origin_lat=d["origen_lat"],
            origin_lng=d["origen_lng"],
            destination_lat=d["destino_lat"],
            destination_lng=d["destino_lng"],
            origin_address=d["direccion_origen"],
            destination_address=d["direccion_destino"],
            payment_method=d["metodo_pago"],
        )
        try:
            result = get_request_ride_use_case().execute(dto)
        except UserNotFoundException as e:
            return Response({"error": str(e)}, status=status.HTTP_404_NOT_FOUND)
        except RideAlreadyExistsException as e:
            return Response({"error": str(e)}, status=status.HTTP_409_CONFLICT)
        except FareNotFoundException as e:
            return Response({"error": str(e)}, status=status.HTTP_503_SERVICE_UNAVAILABLE)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

        return Response({"data": ride_to_es(result)}, status=status.HTTP_201_CREATED)


class RideDetailView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request, ride_id: str):
        ride = get_ride_repo().find_by_id(ride_id)
        if not ride:
            return Response({"error": "Viaje no encontrado"}, status=status.HTTP_404_NOT_FOUND)
        return Response({"data": ride_to_es(ride)})


class AcceptRideView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, ride_id: str):
        driver_id = str(request.user.pk).replace("driver:", "")
        try:
            result = get_accept_ride_use_case().execute(ride_id, driver_id)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)
        return Response({"data": ride_to_es(result)})


class StartRideView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, ride_id: str):
        driver_id = str(request.user.pk).replace("driver:", "")
        try:
            result = get_start_ride_use_case().execute(ride_id, driver_id)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)
        return Response({"data": ride_to_es(result)})


class CompleteRideView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, ride_id: str):
        driver_id = str(request.user.pk).replace("driver:", "")
        try:
            result = get_complete_ride_use_case().execute(ride_id, driver_id)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)
        return Response({"data": ride_to_es(result)})


class CancelRideView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, ride_id: str):
        requester_id = str(request.user.pk).replace("user:", "").replace("driver:", "")
        try:
            result = get_cancel_ride_use_case().execute(ride_id, requester_id)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)
        return Response({"data": ride_to_es(result)})


class MyRidesView(APIView):
    """Rides for authenticated user (passenger) or driver."""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        pk = str(request.user.pk)
        role = getattr(request.user, "role", "user")
        limit = int(request.query_params.get("limit", 20))
        offset = int(request.query_params.get("offset", 0))
        estado = request.query_params.get("estado")

        ride_repo = get_ride_repo()
        if role == "driver":
            driver_id = pk.replace("driver:", "")
            rides = ride_repo.find_by_driver(driver_id, limit=limit, offset=offset)
        else:
            user_id = pk.replace("user:", "")
            rides = ride_repo.find_by_user(user_id, limit=limit, offset=offset)

        if estado:
            rides = [r for r in rides if (r.status.value if hasattr(r.status, "value") else r.status) == estado]

        # Enrich with driver info (one lookup per unique driver_id).
        driver_cache: dict = {}
        driver_repo = get_driver_repo()

        def _get_driver(driver_id):
            if not driver_id:
                return None
            if driver_id not in driver_cache:
                driver_cache[driver_id] = driver_repo.find_by_id(driver_id)
            return driver_cache[driver_id]

        return Response({"results": [ride_to_es(r, _get_driver(r.driver_id)) for r in rides]})


class AvailableRidesView(APIView):
    """Rides with status 'solicitado' for drivers to accept."""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        rides = get_ride_repo().find_available_rides()
        return Response({"results": [ride_to_es(r) for r in rides]})
