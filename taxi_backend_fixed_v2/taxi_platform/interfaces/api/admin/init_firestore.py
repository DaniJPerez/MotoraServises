"""
Admin endpoints para inicializar Firestore.
"""
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework import status
from taxi_platform.interfaces.api.permissions import IsFirestoreAdmin
from taxi_platform.infrastructure.firestore.client import get_db
from google.cloud.firestore import SERVER_TIMESTAMP
from datetime import datetime, timedelta
import logging

logger = logging.getLogger(__name__)


class InitializeFirestoreView(APIView):
    """Inicializar todas las colecciones en Firestore."""
    permission_classes = [IsFirestoreAdmin]

    def post(self, request):
        """Crear todas las colecciones necesarias."""
        try:
            db = get_db()
            results = {}

            # 1. REPORTED_ACCOUNTS
            try:
                reported_accounts_ref = db.collection('reported_accounts')
                reported_accounts_ref.document('_template').set({
                    'user_id': None,
                    'driver_id': None,
                    'type': 'user',
                    'report_count': 0,
                    'reasons': [],
                    'last_report_date': None,
                    'status': 'activa',
                    'created_at': SERVER_TIMESTAMP,
                    'updated_at': SERVER_TIMESTAMP,
                })
                results['reported_accounts'] = 'Creada ✅'
            except Exception as e:
                results['reported_accounts'] = f'Error: {str(e)}'
                logger.error(f"Error creating reported_accounts: {e}")

            # 2. REPORTS
            try:
                reports_ref = db.collection('reports')
                reports_ref.document('_template').set({
                    'reporter_id': None,
                    'reported_id': None,
                    'type': 'user',
                    'reason': '',
                    'description': '',
                    'report_date': SERVER_TIMESTAMP,
                    'status': 'abierto',
                    'admin_notes': '',
                })
                results['reports'] = 'Creada ✅'
            except Exception as e:
                results['reports'] = f'Error: {str(e)}'
                logger.error(f"Error creating reports: {e}")

            # 3. SYSTEM_SETTINGS
            try:
                settings_ref = db.collection('system_settings')
                settings_ref.document('general').set({
                    'horario_inicio': '06:00',
                    'horario_fin': '22:00',
                    'distancia_maxima_km': 50,
                    'tiempo_espera_maximo_minutos': 10,
                    'recargo_madrugada_hora_inicio': '22:00',
                    'recargo_madrugada_hora_fin': '06:00',
                    'cancelacion_minutos_antes': 5,
                    'calificacion_minima_driver': 4.0,
                    'calificacion_minima_usuario': 4.0,
                    'updated_at': SERVER_TIMESTAMP,
                    'updated_by': 'system',
                }, merge=True)
                results['system_settings'] = 'Creada ✅'
            except Exception as e:
                results['system_settings'] = f'Error: {str(e)}'
                logger.error(f"Error creating system_settings: {e}")

            # 4. Verificar colecciones base
            for collection_name in ['users', 'drivers', 'rides', 'fares']:
                try:
                    docs = list(db.collection(collection_name).limit(1).stream())
                    if docs:
                        results[collection_name] = f'Existe ({len(docs)} doc)'
                    else:
                        results[collection_name] = 'Vacía (crear datos)'
                except Exception as e:
                    results[collection_name] = f'Error: {str(e)}'

            return Response(
                {
                    'message': 'Firestore inicializado',
                    'results': results
                },
                status=status.HTTP_200_OK
            )

        except Exception as e:
            logger.error(f"Error in InitializeFirestoreView: {e}")
            return Response(
                {'error': {'detail': str(e)}},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )
