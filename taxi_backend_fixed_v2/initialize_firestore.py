#!/usr/bin/env python3
"""
Script para inicializar colecciones en Firestore.
Ejecutar: python initialize_firestore.py
"""
import os
import sys
from datetime import datetime, timedelta

# Add project to path
sys.path.insert(0, os.path.dirname(__file__))

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'taxi_platform.config.settings')

import django
django.setup()

from taxi_platform.infrastructure.firestore.client import get_db
from google.cloud.firestore import SERVER_TIMESTAMP

def initialize_firestore():
    """Crear todas las colecciones necesarias en Firestore."""
    db = get_db()

    print("🔄 Inicializando Firestore...")

    # 1. REPORTED_ACCOUNTS - Cuentas reportadas
    print("\n📋 Creando colección 'reported_accounts'...")
    reported_accounts_ref = db.collection('reported_accounts')

    # Ejemplo de cuenta reportada
    reported_accounts_ref.document('user_123_reports').set({
        'user_id': 'user_123',
        'driver_id': None,
        'type': 'user',
        'report_count': 0,
        'reasons': [],
        'last_report_date': None,
        'status': 'activa',
        'created_at': SERVER_TIMESTAMP,
        'updated_at': SERVER_TIMESTAMP,
    })
    print("✅ Colección 'reported_accounts' creada")

    # 2. REPORTS - Reportes individuales
    print("\n📋 Creando colección 'reports'...")
    reports_ref = db.collection('reports')

    reports_ref.document().set({
        'reporter_id': 'user_1',
        'reported_id': 'user_123',
        'type': 'user',  # 'user' o 'driver'
        'reason': 'comportamiento_inapropiado',
        'description': 'Ejemplo de reporte',
        'report_date': SERVER_TIMESTAMP,
        'status': 'abierto',  # 'abierto', 'en_investigacion', 'resuelto'
        'admin_notes': '',
    })
    print("✅ Colección 'reports' creada")

    # 3. SYSTEM_SETTINGS - Configuración del sistema
    print("\n📋 Creando colección 'system_settings'...")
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
    })
    print("✅ Colección 'system_settings' creada")

    # 4. Verificar que las colecciones base existen (USERS, DRIVERS, RIDES, FARES)
    print("\n📋 Verificando colecciones base...")

    collections_to_check = {
        'users': {
            'first_name': 'Prueba',
            'last_name': 'Usuario',
            'email': 'prueba@example.com',
            'phone': '+1234567890',
            'password_hash': 'hashed_password',
            'account_status': 'activo',
            'registration_date': SERVER_TIMESTAMP,
        },
        'drivers': {
            'first_name': 'Prueba',
            'last_name': 'Conductor',
            'email': 'conductor@example.com',
            'phone': '+1234567890',
            'password_hash': 'hashed_password',
            'license_number': 'LIC123456',
            'license_expiry_date': (datetime.now() + timedelta(days=365)).isoformat(),
            'status': 'pendiente_aprobacion',
            'is_available': False,
            'registration_date': SERVER_TIMESTAMP,
        },
        'rides': {
            'user_id': 'user_1',
            'driver_id': None,
            'status': 'solicitado',
            'origin_address': 'Calle Principal 123',
            'destination_address': 'Avenida Central 456',
            'origin_lat': 0.0,
            'origin_lng': 0.0,
            'destination_lat': 0.0,
            'destination_lng': 0.0,
            'request_date': SERVER_TIMESTAMP,
            'payment_method': 'efectivo',
            'total_fare': 0.0,
        },
        'fares': {
            'base_fare': 2.0,
            'cost_per_km': 0.5,
            'cost_per_minute': 0.1,
            'night_surcharge': 1.5,
            'traffic_surcharge': 0.75,
            'is_active': True,
            'effective_date': SERVER_TIMESTAMP,
        },
    }

    for collection_name, sample_data in collections_to_check.items():
        docs = list(db.collection(collection_name).limit(1).stream())
        if not docs:
            print(f"  ⚠️  '{collection_name}' está vacía, creando documento de ejemplo...")
            db.collection(collection_name).document('example_doc').set(sample_data)
            print(f"  ✅ Documento ejemplo creado en '{collection_name}'")
        else:
            print(f"  ✅ '{collection_name}' ya tiene datos")

    print("\n" + "="*50)
    print("✅ ¡FIRESTORE INICIALIZADO CORRECTAMENTE!")
    print("="*50)
    print("\n📊 Resumen de colecciones creadas:")
    print("   1. reported_accounts - Cuentas reportadas")
    print("   2. reports - Reportes individuales")
    print("   3. system_settings - Configuración del sistema")
    print("   4. users, drivers, rides, fares - Verificadas")
    print("\n💡 Próximos pasos:")
    print("   - Inicia la app Flutter")
    print("   - Accede con usuario admin")
    print("   - Prueba el módulo de Reportes")
    print("\n")

if __name__ == '__main__':
    try:
        initialize_firestore()
    except Exception as e:
        print(f"❌ Error: {e}")
        sys.exit(1)
