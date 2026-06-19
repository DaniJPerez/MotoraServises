"""DRF serializers — all plain Serializer (no ORM ModelSerializer)."""
from rest_framework import serializers


# ── Auth input serializers ────────────────────────────────────────────────────

class PassengerRegistrationSerializer(serializers.Serializer):
    nombre = serializers.CharField(max_length=100)
    apellido = serializers.CharField(max_length=100)
    correo = serializers.EmailField()
    telefono = serializers.CharField(max_length=20)
    password = serializers.CharField(min_length=8, write_only=True)
    password_confirm = serializers.CharField(write_only=True)

    def validate(self, data):
        if data["password"] != data["password_confirm"]:
            raise serializers.ValidationError("Las contraseñas no coinciden")
        return data


class DriverRegistrationSerializer(serializers.Serializer):
    nombre = serializers.CharField(max_length=100)
    apellido = serializers.CharField(max_length=100)
    correo = serializers.EmailField()
    telefono = serializers.CharField(max_length=20)
    password = serializers.CharField(min_length=8, write_only=True)
    password_confirm = serializers.CharField(write_only=True)
    numero_licencia = serializers.CharField(max_length=50)
    fecha_vencimiento_licencia = serializers.DateField()
    marca = serializers.CharField(max_length=50)
    modelo = serializers.CharField(max_length=50)
    anio = serializers.IntegerField(min_value=1990, max_value=2030)
    placa = serializers.CharField(max_length=20)
    color = serializers.CharField(max_length=30)
    tipo_vehiculo = serializers.ChoiceField(choices=["sedan", "suv", "van", "moto"])

    def validate(self, data):
        if data["password"] != data["password_confirm"]:
            raise serializers.ValidationError("Las contraseñas no coinciden")
        return data


class LoginSerializer(serializers.Serializer):
    correo = serializers.EmailField()
    password = serializers.CharField(write_only=True)


# ── Driver input serializers ──────────────────────────────────────────────────

class DriverAvailabilitySerializer(serializers.Serializer):
    disponible = serializers.BooleanField()


class UpdateDriverLocationSerializer(serializers.Serializer):
    lat = serializers.FloatField(min_value=-90, max_value=90)
    lng = serializers.FloatField(min_value=-180, max_value=180)


# ── Ride input serializers ────────────────────────────────────────────────────

class RequestRideSerializer(serializers.Serializer):
    origen_lat = serializers.FloatField()
    origen_lng = serializers.FloatField()
    destino_lat = serializers.FloatField()
    destino_lng = serializers.FloatField()
    direccion_origen = serializers.CharField(max_length=500, required=False, allow_blank=True)
    direccion_destino = serializers.CharField(max_length=500, required=False, allow_blank=True)
    metodo_pago = serializers.ChoiceField(choices=["efectivo", "tarjeta", "billetera_digital"])


# ── Rating input serializers ──────────────────────────────────────────────────

class CreateRatingSerializer(serializers.Serializer):
    viaje_id = serializers.CharField()
    puntuacion = serializers.FloatField(min_value=1.0, max_value=5.0)
    comentario = serializers.CharField(required=False, allow_blank=True)


# ── User profile update ───────────────────────────────────────────────────────

class UpdateUserProfileSerializer(serializers.Serializer):
    nombre   = serializers.CharField(max_length=100, required=False)
    apellido = serializers.CharField(max_length=100, required=False)
    telefono = serializers.CharField(max_length=20, required=False)

    def validate(self, data):
        if not data:
            raise serializers.ValidationError("Envía al menos un campo para actualizar.")
        return data


# ── Support ticket ────────────────────────────────────────────────────────────

class SubmitTicketSerializer(serializers.Serializer):
    asunto      = serializers.CharField(max_length=200)
    descripcion = serializers.CharField(max_length=2000)


class AdminUpdateTicketSerializer(serializers.Serializer):
    VALID_STATES = ["en_revision", "resuelto", "cerrado"]
    estado = serializers.ChoiceField(choices=VALID_STATES)
    nota   = serializers.CharField(max_length=1000, required=False, allow_blank=True)
