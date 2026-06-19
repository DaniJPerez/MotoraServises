from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from taxi_platform.config.container import (
    get_create_rating_use_case, get_ride_repo, get_rating_repo, get_payment_repo,
)
from taxi_platform.application.dtos.dto import CreateRatingDTO
from taxi_platform.domain.exceptions import RideNotFoundException, InvalidRatingException
from taxi_platform.interfaces.serializers.serializers import CreateRatingSerializer
from taxi_platform.interfaces.api.adapters import rating_to_es, payment_to_es


class RatingsListView(APIView):
    """GET /api/v1/ratings/?conductor=<id>"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        conductor_id = request.query_params.get("conductor")
        if not conductor_id:
            return Response({"error": "Parámetro 'conductor' requerido"}, status=status.HTTP_400_BAD_REQUEST)
        ratings = get_rating_repo().find_by_driver(conductor_id)
        return Response({"results": [rating_to_es(r) for r in ratings]})


class RateView(APIView):
    """POST /api/v1/ratings/rate/"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = CreateRatingSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        d = serializer.validated_data

        ride_id = d["viaje_id"]
        ride = get_ride_repo().find_by_id(ride_id)
        if not ride or not ride.driver_id:
            return Response({"error": "Viaje no encontrado"}, status=status.HTTP_404_NOT_FOUND)

        user_id = str(request.user.pk).replace("user:", "")

        dto = CreateRatingDTO(
            ride_id=ride_id,
            user_id=user_id,
            driver_id=ride.driver_id,
            score=d["puntuacion"],
            comment=d.get("comentario"),
        )
        try:
            rating = get_create_rating_use_case().execute(dto)
        except (RideNotFoundException, InvalidRatingException) as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

        return Response({"data": rating_to_es(rating)}, status=status.HTTP_201_CREATED)


class PaymentListView(APIView):
    """GET /api/v1/payments/?viaje=<ride_id>"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        viaje_id = request.query_params.get("viaje")
        if not viaje_id:
            return Response({"error": "Parámetro 'viaje' requerido"}, status=status.HTTP_400_BAD_REQUEST)

        payment = get_payment_repo().find_by_ride_id(viaje_id)
        results = [payment_to_es(payment)] if payment else []
        return Response({"results": results})
