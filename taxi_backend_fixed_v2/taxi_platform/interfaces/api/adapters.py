"""
Field-name adapter helpers: translate between English (domain) and Spanish (Flutter frontend).
"""
from datetime import datetime


def _fmt(dt) -> str | None:
    if dt is None:
        return None
    return dt.isoformat() if isinstance(dt, datetime) else str(dt)


# ── Vehicle ────────────────────────────────────────────────────────────────

def vehicle_to_es(v) -> dict | None:
    if v is None:
        return None
    return {
        "id": v.id,
        "marca": v.brand,
        "modelo": v.model,
        "anio": v.year,
        "placa": v.plate,
        "color": v.color,
        "tipo_vehiculo": v.vehicle_type.value,
        "estado": v.status.value,
    }


# ── User (passenger) ───────────────────────────────────────────────────────

def user_to_es(u, role: str = "passenger") -> dict:
    return {
        "id": u.id,
        "nombre": u.first_name,
        "apellido": u.last_name,
        "correo": u.email,
        "telefono": u.phone,
        "role": role,
        "estado_cuenta": u.account_status.value,
        "calificacion_promedio": u.average_rating,
        "driver_profile": None,
    }


# ── Driver ─────────────────────────────────────────────────────────────────

def driver_profile_es(d) -> dict:
    """Mini driver-profile embedded in the user auth response."""
    return {
        "id": d.id,
        "estado": d.status.value,
        "disponible": d.is_available,
        "numero_licencia": d.license_number,
        "calificacion_promedio": d.average_rating,
    }


def driver_to_es(d, vehicle=None, role: str = "driver") -> dict:
    return {
        "id": d.id,
        "user_id": d.id,
        "nombre": d.first_name,
        "apellido": d.last_name,
        "correo": d.email,
        "telefono": d.phone,
        "role": role,
        "estado_cuenta": "activo",
        "numero_licencia": d.license_number,
        "fecha_vencimiento_licencia": d.license_expiry_date.isoformat() if d.license_expiry_date else None,
        "estado": d.status.value,
        "disponible": d.is_available,
        "ubicacion_actual_lat": d.current_location.latitude if d.current_location else None,
        "ubicacion_actual_lng": d.current_location.longitude if d.current_location else None,
        "calificacion_promedio": d.average_rating,
        "ganancias_totales": d.total_earnings,
        "driver_profile": driver_profile_es(d),
        "vehiculo": vehicle_to_es(vehicle),
    }


# ── Ride ───────────────────────────────────────────────────────────────────

def ride_to_es(r, driver=None) -> dict:
    """Works with both Ride domain object and RideResponseDTO.
    Pass an optional driver domain object to include conductor_nombre/apellido."""
    ride_id   = getattr(r, "ride_id", None) or getattr(r, "id", None)
    user_id   = getattr(r, "user_id", None)
    driver_id = getattr(r, "driver_id", None)

    # Status
    raw_status = getattr(r, "status", "solicitado")
    status = raw_status.value if hasattr(raw_status, "value") else raw_status

    # Location (only on domain Ride, not on RideResponseDTO)
    origin    = getattr(r, "origin", None)
    dest      = getattr(r, "destination", None)
    o_lat = origin.latitude  if origin else getattr(r, "origin_lat",      0)
    o_lng = origin.longitude if origin else getattr(r, "origin_lng",      0)
    d_lat = dest.latitude    if dest   else getattr(r, "destination_lat", 0)
    d_lng = dest.longitude   if dest   else getattr(r, "destination_lng", 0)

    # Addresses
    o_addr = getattr(r, "origin_address",      None) or getattr(r, "direccion_origen", "")
    d_addr = getattr(r, "destination_address", None) or getattr(r, "direccion_destino", "")

    # Payment method
    pm = getattr(r, "payment_method", None)
    pm_val = pm.value if hasattr(pm, "value") else (pm or "efectivo")

    conductor_nombre  = driver.first_name if driver else None
    conductor_apellido = driver.last_name  if driver else None
    conductor_tel     = driver.phone       if driver else None
    conductor_cal     = driver.average_rating if driver else None

    return {
        "id": ride_id,
        "usuario_id": user_id,
        "conductor_id": driver_id,
        "conductor_nombre": conductor_nombre,
        "conductor_apellido": conductor_apellido,
        "conductor_telefono": conductor_tel,
        "conductor_calificacion": conductor_cal,
        "estado_viaje": status,
        "origen_lat": o_lat,
        "origen_lng": o_lng,
        "destino_lat": d_lat,
        "destino_lng": d_lng,
        "direccion_origen": o_addr,
        "direccion_destino": d_addr,
        "distancia_km": getattr(r, "distance_km", 0) or 0,
        "duracion_minutos": getattr(r, "duration_minutes", 0) or 0,
        "tarifa_base": getattr(r, "base_fare", 0) or 0,
        "tarifa_total": getattr(r, "total_fare", 0) or 0,
        "metodo_pago": pm_val,
        "fecha_solicitud": _fmt(getattr(r, "request_date", None)),
        "fecha_inicio": _fmt(getattr(r, "start_date", None)),
        "fecha_fin": _fmt(getattr(r, "end_date", None)),
    }


# ── Payment ────────────────────────────────────────────────────────────────

def payment_to_es(p) -> dict:
    return {
        "id": p.id,
        "viaje_id": p.ride_id,
        "monto": p.amount,
        "metodo_pago": p.payment_method,
        "estado": p.status.value,
        "referencia_transaccion": p.transaction_reference,
        "fecha_pago": _fmt(p.payment_date),
    }


# ── Rating ─────────────────────────────────────────────────────────────────

def rating_to_es(r) -> dict:
    return {
        "id": r.id,
        "viaje_id": r.ride_id,
        "usuario_id": r.user_id,
        "conductor_id": r.driver_id,
        "puntuacion": r.score,
        "comentario": r.comment,
        "fecha": _fmt(r.rating_date),
    }
