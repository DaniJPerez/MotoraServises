from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from taxi_platform.config.container import (
    get_approve_driver_use_case, get_driver_repo, get_vehicle_repo, get_ride_repo,
)
from taxi_platform.domain.exceptions import DriverNotFoundException
from taxi_platform.interfaces.api.permissions import IsFirestoreAdmin
from taxi_platform.interfaces.serializers.serializers import (
    DriverAvailabilitySerializer, UpdateDriverLocationSerializer,
)
from taxi_platform.interfaces.api.adapters import driver_to_es


class DriversListView(APIView):
    """Admin: list all drivers."""
    permission_classes = [IsFirestoreAdmin]

    def get(self, request):
        estado = request.query_params.get("estado")
        disponible = request.query_params.get("disponible")
        driver_repo = get_driver_repo()
        vehicle_repo = get_vehicle_repo()

        if disponible is not None and estado:
            drivers = driver_repo.find_available_drivers()
        elif disponible is not None:
            drivers = driver_repo.find_available_drivers()
        else:
            drivers = driver_repo.find_pending_drivers() if estado == "pendiente_aprobacion" else driver_repo.find_available_drivers()

        result = []
        for d in drivers:
            vehicle = vehicle_repo.find_by_driver_id(d.id)
            result.append(driver_to_es(d, vehicle=vehicle))
        return Response({"results": result})


class DriverMeView(APIView):
    """Authenticated driver: get own profile."""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        driver_id = str(request.user.pk).replace("driver:", "")
        driver = get_driver_repo().find_by_id(driver_id)
        if not driver:
            return Response({"error": "Conductor no encontrado"}, status=status.HTTP_404_NOT_FOUND)
        vehicle = get_vehicle_repo().find_by_driver_id(driver_id)
        return Response({"data": driver_to_es(driver, vehicle=vehicle, role="driver")})


class DriverProfileView(APIView):
    """Get any driver profile by ID."""
    permission_classes = [IsAuthenticated]

    def get(self, request, driver_id: str):
        driver = get_driver_repo().find_by_id(driver_id)
        if not driver:
            return Response({"error": "Conductor no encontrado"}, status=status.HTTP_404_NOT_FOUND)
        vehicle = get_vehicle_repo().find_by_driver_id(driver_id)
        return Response({"data": driver_to_es(driver, vehicle=vehicle)})


class DriverAvailabilityView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = DriverAvailabilitySerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        driver_id = str(request.user.pk).replace("driver:", "")
        driver_repo = get_driver_repo()
        driver = driver_repo.find_by_id(driver_id)

        if not driver:
            return Response({"error": "Conductor no encontrado"}, status=status.HTTP_404_NOT_FOUND)
        if not driver.is_approved():
            return Response({"error": "Conductor no aprobado"}, status=status.HTTP_403_FORBIDDEN)

        driver.is_available = serializer.validated_data["disponible"]
        driver_repo.update(driver)
        vehicle = get_vehicle_repo().find_by_driver_id(driver_id)
        return Response({"data": driver_to_es(driver, vehicle=vehicle, role="driver")})


class DriverLocationView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = UpdateDriverLocationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        driver_id = str(request.user.pk).replace("driver:", "")
        driver_repo = get_driver_repo()
        driver = driver_repo.find_by_id(driver_id)

        if not driver:
            return Response({"error": "Conductor no encontrado"}, status=status.HTTP_404_NOT_FOUND)

        driver.update_location(
            lat=serializer.validated_data["lat"],
            lng=serializer.validated_data["lng"],
        )
        driver_repo.update(driver)
        return Response({"data": {"message": "Ubicación actualizada"}})


class DriverEarningsView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        driver_id = str(request.user.pk).replace("driver:", "")
        driver = get_driver_repo().find_by_id(driver_id)
        if not driver:
            return Response({"error": "Conductor no encontrado"}, status=status.HTTP_404_NOT_FOUND)

        rides = get_ride_repo().find_by_driver(driver_id, limit=1000)
        completed = [r for r in rides if (r.status.value if hasattr(r.status, "value") else r.status) == "finalizado"]

        return Response({"data": {
            "total_ganancias": driver.total_earnings,
            "total_viajes": len(completed),
        }})


class DriverApproveView(APIView):
    """Admin: approve or reject a driver."""
    permission_classes = [IsFirestoreAdmin]

    def post(self, request, driver_id: str):
        action = request.data.get("action", "approve")
        use_case = get_approve_driver_use_case()
        try:
            if action == "approve":
                driver = use_case.approve(driver_id)
            elif action == "reject":
                driver = use_case.reject(driver_id)
            else:
                return Response({"error": "Acción inválida"}, status=status.HTTP_400_BAD_REQUEST)
        except DriverNotFoundException as e:
            return Response({"error": str(e)}, status=status.HTTP_404_NOT_FOUND)

        vehicle = get_vehicle_repo().find_by_driver_id(driver_id)
        return Response({"data": driver_to_es(driver, vehicle=vehicle)})


class PendingDriversView(APIView):
    permission_classes = [IsFirestoreAdmin]

    def get(self, request):
        driver_repo = get_driver_repo()
        vehicle_repo = get_vehicle_repo()
        drivers = driver_repo.find_pending_drivers()
        result = [driver_to_es(d, vehicle=vehicle_repo.find_by_driver_id(d.id)) for d in drivers]
        return Response({"results": result})
