#!/usr/bin/env python3
"""
seed.py — Inicializa la base de datos Firestore con datos esenciales.

Crea:
  • Un super-administrador (admins/{id})
  • Una tarifa base activa (fares/{id})

Uso:
  # Con credenciales de archivo JSON:
  FIREBASE_CREDENTIALS_PATH=/ruta/firebase-credentials.json python seed.py

  # Con Application Default Credentials:
  GOOGLE_APPLICATION_CREDENTIALS=/ruta/firebase-credentials.json python seed.py

  # En Docker (las credenciales ya están montadas en /app/secrets/):
  docker compose exec api python seed.py
"""
import base64
import hashlib
import hmac
import os
import sys
import uuid


# ─────────────────────────────────────────────────────────────────────────────
# Hashing (misma implementación que FirestorePasswordHasher)
# ─────────────────────────────────────────────────────────────────────────────

def _hash_password(password: str) -> str:
    iterations = 260_000
    salt = os.urandom(32)
    key = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, iterations)
    payload = base64.b64encode(salt + key).decode("ascii")
    return f"pbkdf2:{iterations}:{payload}"


# ─────────────────────────────────────────────────────────────────────────────
# Firebase init
# ─────────────────────────────────────────────────────────────────────────────

def _init_firebase():
    try:
        import firebase_admin
        from firebase_admin import credentials, firestore
    except ImportError:
        print("❌  firebase-admin no está instalado. Ejecuta: pip install firebase-admin")
        sys.exit(1)

    if firebase_admin._apps:
        return firestore.client()

    creds_path = os.environ.get("FIREBASE_CREDENTIALS_PATH", "")
    if creds_path and os.path.exists(creds_path):
        cred = credentials.Certificate(creds_path)
        print(f"🔑  Usando credenciales: {creds_path}")
    else:
        cred = credentials.ApplicationDefault()
        print("🔑  Usando Application Default Credentials")

    firebase_admin.initialize_app(cred)
    return firestore.client()


# ─────────────────────────────────────────────────────────────────────────────
# Seed helpers
# ─────────────────────────────────────────────────────────────────────────────

def _seed_admin(db, email: str, password: str, name: str = "Super Administrador"):
    from google.cloud.firestore import SERVER_TIMESTAMP

    existing = list(db.collection("admins").where("email", "==", email).limit(1).stream())
    if existing:
        print(f"   ℹ️  Admin ya existe → {email}")
        return

    admin_id = str(uuid.uuid4())
    first, *rest = name.split(" ", 1)
    db.collection("admins").document(admin_id).set({
        "first_name": first,
        "last_name": rest[0] if rest else "",
        "email": email,
        "password_hash": _hash_password(password),
        "role": "super_admin",
        "is_active": True,
        "created_at": SERVER_TIMESTAMP,
    })
    print(f"   ✅  Admin creado → {email}  /  {password}")


def _seed_fare(
    db,
    base_fare: float = 3500.0,
    cost_per_km: float = 1200.0,
    cost_per_minute: float = 200.0,
    night_surcharge: float = 2000.0,
    traffic_surcharge: float = 1000.0,
):
    from google.cloud.firestore import SERVER_TIMESTAMP

    existing = list(db.collection("fares").where("is_active", "==", True).limit(1).stream())
    if existing:
        print("   ℹ️  Tarifa activa ya existe")
        return

    fare_id = str(uuid.uuid4())
    db.collection("fares").document(fare_id).set({
        "base_fare": base_fare,
        "cost_per_km": cost_per_km,
        "cost_per_minute": cost_per_minute,
        "night_surcharge": night_surcharge,
        "traffic_surcharge": traffic_surcharge,
        "is_active": True,
        "effective_date": SERVER_TIMESTAMP,
    })
    print(f"   ✅  Tarifa creada → base=${base_fare} COP | km=${cost_per_km} | min=${cost_per_minute}")


def _seed_demo_user(db, email: str = "pasajero@demo.com", password: str = "Demo1234!"):
    from google.cloud.firestore import SERVER_TIMESTAMP

    existing = list(db.collection("users").where("email", "==", email).limit(1).stream())
    if existing:
        print(f"   ℹ️  Usuario demo ya existe → {email}")
        return

    user_id = str(uuid.uuid4())
    db.collection("users").document(user_id).set({
        "first_name": "Carlos",
        "last_name": "Demo",
        "email": email,
        "phone": "3001234567",
        "password_hash": _hash_password(password),
        "account_status": "activo",
        "profile_photo": None,
        "preferred_payment_method": "efectivo",
        "average_rating": 5.0,
        "registration_date": SERVER_TIMESTAMP,
    })
    print(f"   ✅  Pasajero demo → {email}  /  {password}")


# ─────────────────────────────────────────────────────────────────────────────
# Main
# ─────────────────────────────────────────────────────────────────────────────

def main():
    print("\n🌱  Iniciando seed de Firestore...\n")
    db = _init_firebase()

    print("👤  Administradores:")
    _seed_admin(
        db,
        email=os.environ.get("ADMIN_EMAIL", "admin@taxi.com"),
        password=os.environ.get("ADMIN_PASSWORD", "Admin1234!"),
    )

    print("\n💰  Tarifas:")
    _seed_fare(db)

    print("\n🚶  Usuario demo:")
    _seed_demo_user(db)

    print("\n🎉  Seed completado con éxito!\n")


if __name__ == "__main__":
    main()
