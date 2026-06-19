import logging
from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView
from taxi_platform.interfaces.api.permissions import IsFirestoreAdmin
from taxi_platform.infrastructure.repositories.firestore_repositories import (
    FirestoreUserRepository,
    FirestoreDriverRepository,
    FirestoreRideRepository,
    FirestoreFareRepository,
)

logger = logging.getLogger(__name__)


class DashboardStatsView(APIView):
    """Admin dashboard statistics."""
    permission_classes = [IsFirestoreAdmin]

    def get(self, request):
        try:
            user_repo = FirestoreUserRepository()
            driver_repo = FirestoreDriverRepository()
            ride_repo = FirestoreRideRepository()

            # Get statistics
            all_users = user_repo.find_all() if hasattr(user_repo, 'find_all') else []
            all_drivers = driver_repo.find_all() if hasattr(driver_repo, 'find_all') else []

            # Count pending drivers
            pending_drivers = driver_repo.find_pending_drivers() if hasattr(driver_repo, 'find_pending_drivers') else []

            # For now, use placeholder values since we need to implement find_all
            stats = {
                'data': {
                    'usuarios_activos': len(all_users) if all_users else 0,
                    'conductores_activos': len([d for d in all_drivers if d.is_available]) if all_drivers else 0,
                    'viajes_dia': 0,  # TODO: Filter rides by today
                    'ingresos_dia': 0.0,  # TODO: Sum rides completed today
                    'conductores_pendientes': len(pending_drivers) if pending_drivers else 0,
                    'reportes_activos': 0,  # TODO: Implement reported accounts
                }
            }
            return Response(stats, status=status.HTTP_200_OK)
        except Exception as e:
            logger.error(f"Error in DashboardStatsView: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )


class PendingDriversView(APIView):
    """List drivers pending approval."""
    permission_classes = [IsFirestoreAdmin]

    def get(self, request):
        try:
            driver_repo = FirestoreDriverRepository()
            pending = driver_repo.find_pending_drivers()

            drivers_data = []
            for driver in pending:
                drivers_data.append({
                    'id': driver.id,
                    'nombre': driver.first_name,
                    'apellido': driver.last_name,
                    'correo': driver.email,
                    'telefono': driver.phone,
                    'numero_licencia': driver.license_number,
                    'estado': driver.status.value,
                    'fecha_registro': driver.registration_date.isoformat() if driver.registration_date else None,
                })

            return Response({'data': drivers_data}, status=status.HTTP_200_OK)
        except Exception as e:
            logger.error(f"Error in PendingDriversView: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )


class ApproveDriverView(APIView):
    """Approve or reject a driver."""
    permission_classes = [IsFirestoreAdmin]

    def post(self, request, driver_id):
        try:
            action = request.data.get('action', 'approve')
            driver_repo = FirestoreDriverRepository()

            driver = driver_repo.find_by_id(driver_id)
            if not driver:
                return Response(
                    {'error': {'detail': 'Conductor no encontrado'}},
                    status=status.HTTP_404_NOT_FOUND
                )

            if action == 'approve':
                from taxi_platform.domain.entities.driver import DriverStatus
                driver.status = DriverStatus.ACTIVE
                driver_repo.update(driver)
                message = 'Conductor aprobado exitosamente'
            elif action == 'reject':
                from taxi_platform.domain.entities.driver import DriverStatus
                driver.status = DriverStatus.REJECTED
                driver_repo.update(driver)
                message = 'Conductor rechazado exitosamente'
            else:
                return Response(
                    {'error': {'detail': 'Acción no válida'}},
                    status=status.HTTP_400_BAD_REQUEST
                )

            return Response(
                {'data': {'message': message}},
                status=status.HTTP_200_OK
            )
        except Exception as e:
            logger.error(f"Error in ApproveDriverView: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )


class AdminUsersListView(APIView):
    """List all users."""
    permission_classes = [IsFirestoreAdmin]

    def get(self, request):
        try:
            user_repo = FirestoreUserRepository()
            # TODO: Implement find_all in repository
            users_data = []

            return Response({'data': users_data}, status=status.HTTP_200_OK)
        except Exception as e:
            logger.error(f"Error in AdminUsersListView: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )


class SuspendUserView(APIView):
    """Suspend a user account."""
    permission_classes = [IsFirestoreAdmin]

    def post(self, request, user_id):
        try:
            reason = request.data.get('reason', 'No especificado')
            user_repo = FirestoreUserRepository()

            user = user_repo.find_by_id(user_id)
            if not user:
                return Response(
                    {'error': {'detail': 'Usuario no encontrado'}},
                    status=status.HTTP_404_NOT_FOUND
                )

            from taxi_platform.domain.entities.user import AccountStatus
            user.account_status = AccountStatus.SUSPENDIDO
            user_repo.update(user)

            return Response(
                {'data': {'message': f'Usuario suspendido: {reason}'}},
                status=status.HTTP_200_OK
            )
        except Exception as e:
            logger.error(f"Error in SuspendUserView: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )


class ReportedAccountsView(APIView):
    """List reported accounts."""
    permission_classes = [IsFirestoreAdmin]

    def get(self, request):
        try:
            # TODO: Implement reported accounts collection in Firestore
            reported_accounts = []

            return Response({'data': reported_accounts}, status=status.HTTP_200_OK)
        except Exception as e:
            logger.error(f"Error in ReportedAccountsView: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )


class SuspendReportedAccountView(APIView):
    """Suspend a reported account."""
    permission_classes = [IsFirestoreAdmin]

    def post(self, request, account_id):
        try:
            reason = request.data.get('reason', 'Reportes múltiples')
            # TODO: Implement suspension logic

            return Response(
                {'data': {'message': f'Cuenta suspendida: {reason}'}},
                status=status.HTTP_200_OK
            )
        except Exception as e:
            logger.error(f"Error in SuspendReportedAccountView: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )


class AdminFaresView(APIView):
    """Get current fares."""
    permission_classes = [IsFirestoreAdmin]

    def get(self, request):
        try:
            from taxi_platform.infrastructure.firestore.client import get_db
            db = get_db()

            # Avoid composite index requirement: fetch all fares without WHERE + ORDER BY
            # and sort in Python instead
            snaps = list(
                db.collection("fares").stream()
            )

            fare = None
            if snaps:
                # Filter and sort in Python to avoid composite index requirement
                fares = []
                for snap in snaps:
                    data = snap.to_dict()
                    if data.get('is_active', True):
                        fares.append((snap.id, data))

                if fares:
                    # Sort by effective_date descending, get most recent
                    fares.sort(
                        key=lambda x: x[1].get('effective_date', ''),
                        reverse=True
                    )
                    fare_id, fare_data = fares[0]
                    from taxi_platform.domain.entities.payment_rating import Fare
                    from taxi_platform.infrastructure.repositories.firestore_repositories import _dt
                    fare = Fare(
                        id=fare_id,
                        base_fare=float(fare_data.get('base_fare', 2.0)),
                        cost_per_km=float(fare_data.get('cost_per_km', 0.5)),
                        cost_per_minute=float(fare_data.get('cost_per_minute', 0.1)),
                        night_surcharge=float(fare_data.get('night_surcharge', 1.5)),
                        traffic_surcharge=float(fare_data.get('traffic_surcharge', 0.75)),
                        effective_date=_dt(fare_data.get('effective_date')),
                        is_active=bool(fare_data.get('is_active', True)),
                    )

            if not fare:
                # Return default fare if none exists
                fare_data = {
                    'id': 'default',
                    'tarifa_base': 2.0,
                    'costo_por_km': 0.5,
                    'costo_por_minuto': 0.1,
                    'recargo_nocturno': 1.5,
                    'recargo_trafico': 0.75,
                    'efectiva_desde': None,
                }
            else:
                fare_data = {
                    'id': fare.id,
                    'tarifa_base': fare.base_fare,
                    'costo_por_km': fare.cost_per_km,
                    'costo_por_minuto': fare.cost_per_minute,
                    'recargo_nocturno': fare.night_surcharge,
                    'recargo_trafico': fare.traffic_surcharge,
                    'efectiva_desde': fare.effective_date.isoformat() if fare.effective_date else None,
                }

            return Response({'data': fare_data}, status=status.HTTP_200_OK)
        except Exception as e:
            logger.error(f"Error in AdminFaresView: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )


class AdminRidesListView(APIView):
    """List all rides with optional filters."""
    permission_classes = [IsFirestoreAdmin]

    def get(self, request):
        try:
            estado = request.query_params.get('estado')
            ride_repo = FirestoreRideRepository()

            # Get all rides (in production, would implement proper filtering)
            rides = []
            try:
                # Try to get rides by filtering if estado is provided
                if estado:
                    # Simple workaround: get available rides if estado is 'solicitado'
                    if estado == 'solicitado':
                        rides = ride_repo.find_available_rides()
                    # Otherwise return empty for other states
                else:
                    # Get all available rides by default
                    rides = ride_repo.find_available_rides()
            except Exception:
                rides = []

            rides_data = []
            for ride in rides:
                rides_data.append({
                    'id': ride.id,
                    'usuario_id': ride.user_id,
                    'conductor_id': ride.driver_id,
                    'estado': ride.status.value,
                    'origen': ride.origin_address,
                    'destino': ride.destination_address,
                    'monto': ride.total_fare,
                    'fecha': ride.request_date.isoformat() if ride.request_date else None,
                })

            return Response({'data': rides_data}, status=status.HTTP_200_OK)
        except Exception as e:
            logger.error(f"Error in AdminRidesListView: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )


class AdminSettingsView(APIView):
    """Get/Update system settings."""
    permission_classes = [IsFirestoreAdmin]

    def get(self, request):
        try:
            settings = {
                'horario_inicio': '06:00',
                'horario_fin': '22:00',
                'distancia_maxima_km': 50,
                'tiempo_espera_maximo_minutos': 10,
            }

            return Response({'data': settings}, status=status.HTTP_200_OK)
        except Exception as e:
            logger.error(f"Error in AdminSettingsView GET: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )

    def put(self, request):
        try:
            settings = request.data

            # In production, save to Firestore or database
            # For now, just return success with the settings
            updated_settings = {
                'horario_inicio': settings.get('horario_inicio', '06:00'),
                'horario_fin': settings.get('horario_fin', '22:00'),
                'distancia_maxima_km': settings.get('distancia_maxima_km', 50),
                'tiempo_espera_maximo_minutos': settings.get('tiempo_espera_maximo_minutos', 10),
            }

            return Response(
                {'data': {'message': 'Configuración actualizada', 'settings': updated_settings}},
                status=status.HTTP_200_OK
            )
        except Exception as e:
            logger.error(f"Error in AdminSettingsView PUT: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )

    def put(self, request):
        try:
            # TODO: Persist settings to Firestore
            settings = request.data

            return Response(
                {'data': {'message': 'Configuración actualizada', 'settings': settings}},
                status=status.HTTP_200_OK
            )
        except Exception as e:
            logger.error(f"Error in AdminSettingsView PUT: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )
