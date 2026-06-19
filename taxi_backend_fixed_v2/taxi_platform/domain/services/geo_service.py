import math
from datetime import datetime
from typing import Optional

from ..entities.driver import Location
from ..entities.payment_rating import Fare


class GeoService:
    """Pure domain service for geographic calculations."""

    EARTH_RADIUS_KM = 6371.0

    @staticmethod
    def haversine_distance(origin: Location, destination: Location) -> float:
        """
        Calculate the great-circle distance between two points
        on earth using the Haversine formula.
        Returns distance in kilometers.
        """
        lat1, lon1 = math.radians(origin.latitude), math.radians(origin.longitude)
        lat2, lon2 = math.radians(destination.latitude), math.radians(destination.longitude)

        dlat = lat2 - lat1
        dlon = lon2 - lon1

        a = math.sin(dlat / 2) ** 2 + math.cos(lat1) * math.cos(lat2) * math.sin(dlon / 2) ** 2
        c = 2 * math.asin(math.sqrt(a))

        return round(GeoService.EARTH_RADIUS_KM * c, 3)

    @staticmethod
    def estimate_duration_minutes(distance_km: float, avg_speed_kmh: float = 30.0) -> float:
        """Estimate trip duration based on distance and average city speed."""
        return round((distance_km / avg_speed_kmh) * 60, 1)

    @staticmethod
    def find_nearest_driver(
        origin: Location,
        driver_locations: list[tuple[str, Location]],
        max_radius_km: float = 10.0,
    ) -> Optional[str]:
        """
        Find the nearest available driver within max_radius_km.
        Returns driver_id or None.
        """
        nearest_driver_id = None
        min_distance = float("inf")

        for driver_id, location in driver_locations:
            distance = GeoService.haversine_distance(origin, location)
            if distance < min_distance and distance <= max_radius_km:
                min_distance = distance
                nearest_driver_id = driver_id

        return nearest_driver_id


class FareCalculationService:
    """Pure domain service for fare calculation."""

    NIGHT_HOURS_START = 22  # 10 PM
    NIGHT_HOURS_END = 6     # 6 AM

    @staticmethod
    def is_night_time(dt: Optional[datetime] = None) -> bool:
        hour = (dt or datetime.utcnow()).hour
        return hour >= FareCalculationService.NIGHT_HOURS_START or hour < FareCalculationService.NIGHT_HOURS_END

    @staticmethod
    def calculate_fare(
        fare_config: Fare,
        distance_km: float,
        duration_minutes: float,
        is_night: Optional[bool] = None,
        heavy_traffic: bool = False,
    ) -> float:
        if is_night is None:
            is_night = FareCalculationService.is_night_time()
        return fare_config.calculate(distance_km, duration_minutes, is_night, heavy_traffic)
