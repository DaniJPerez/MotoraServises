from rest_framework import status
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken

from taxi_platform.config.container import (
    get_register_user_use_case, get_register_driver_use_case,
    get_user_repo, get_driver_repo, get_admin_repo, get_hasher, get_vehicle_repo,
)
from taxi_platform.application.dtos.dto import RegisterUserDTO, RegisterDriverDTO
from taxi_platform.interfaces.serializers.serializers import (
    PassengerRegistrationSerializer, DriverRegistrationSerializer,
    LoginSerializer, UpdateUserProfileSerializer,
)
from taxi_platform.interfaces.api.adapters import user_to_es, driver_to_es


def _get_tokens(user_id: str, extra_claims: dict | None = None) -> dict:
    class _FakeUser:
        id = user_id
        is_active = True

    refresh = RefreshToken.for_user(_FakeUser())
    if extra_claims:
        for k, v in extra_claims.items():
            refresh[k] = v
    return {"refresh": str(refresh), "access": str(refresh.access_token)}


class PassengerRegisterView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        serializer = PassengerRegistrationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        d = serializer.validated_data

        dto = RegisterUserDTO(
            first_name=d["nombre"],
            last_name=d["apellido"],
            email=d["correo"],
            phone=d["telefono"],
            password=d["password"],
        )
        try:
            user = get_register_user_use_case().execute(dto)
        except ValueError as e:
            return Response({"error": str(e)}, status=status.HTTP_409_CONFLICT)

        return Response(
            {"data": {"user": user_to_es(user, role="user")}},
            status=status.HTTP_201_CREATED,
        )


class DriverRegisterView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        serializer = DriverRegistrationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        d = serializer.validated_data

        dto = RegisterDriverDTO(
            first_name=d["nombre"],
            last_name=d["apellido"],
            email=d["correo"],
            phone=d["telefono"],
            password=d["password"],
            license_number=d["numero_licencia"],
            license_expiry_date=str(d["fecha_vencimiento_licencia"]),
            vehicle_brand=d["marca"],
            vehicle_model=d["modelo"],
            vehicle_year=d["anio"],
            vehicle_plate=d["placa"],
            vehicle_color=d["color"],
            vehicle_type=d["tipo_vehiculo"],
        )
        try:
            driver = get_register_driver_use_case().execute(dto)
        except ValueError as e:
            return Response({"error": str(e)}, status=status.HTTP_409_CONFLICT)

        tokens = _get_tokens(f"driver:{driver.id}", extra_claims={"role": "driver"})
        return Response(
            {"data": {"user": driver_to_es(driver, role="driver"), "tokens": tokens}},
            status=status.HTTP_201_CREATED,
        )


class UserLoginView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        serializer = LoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        correo: str = serializer.validated_data["correo"]
        password: str = serializer.validated_data["password"]
        hasher = get_hasher()

        # Auto-detect role: check users → drivers → admins
        user = get_user_repo().find_by_email(correo)
        if user and hasher.verify(password, user.password_hash):
            if not user.is_active():
                return Response({"error": "Cuenta suspendida"}, status=status.HTTP_403_FORBIDDEN)
            tokens = _get_tokens(f"user:{user.id}", extra_claims={"role": "user"})
            return Response({"user": user_to_es(user, role="user"), "tokens": tokens})

        driver = get_driver_repo().find_by_email(correo)
        if driver and hasher.verify(password, driver.password_hash):
            vehicle = get_vehicle_repo().find_by_driver_id(driver.id)
            tokens = _get_tokens(f"driver:{driver.id}", extra_claims={"role": "driver"})
            return Response({"user": driver_to_es(driver, vehicle=vehicle, role="driver"), "tokens": tokens})

        admin = get_admin_repo().find_by_email(correo)
        if admin and hasher.verify(password, admin.get("password_hash", "")):
            if not admin.get("is_active", True):
                return Response({"error": "Cuenta de admin desactivada"}, status=status.HTTP_403_FORBIDDEN)
            admin_role = admin.get("role", "operador")
            tokens = _get_tokens(f"admin:{admin['id']}", extra_claims={"role": admin_role})
            return Response({
                "user": {
                    "id": admin["id"],
                    "nombre": admin.get("first_name") or admin.get("name", "Admin"),
                    "apellido": admin.get("last_name", ""),
                    "correo": admin["email"],
                    "telefono": admin.get("phone"),
                    "role": admin_role,
                    "estado_cuenta": "activo",
                    "calificacion_promedio": 0.0,
                    "driver_profile": None,
                },
                "tokens": tokens,
            })

        return Response({"error": "Credenciales inválidas"}, status=status.HTTP_401_UNAUTHORIZED)


class GetMeView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        pk = str(request.user.pk)
        role = getattr(request.user, "role", "user")

        if role == "driver":
            driver_id = pk.replace("driver:", "")
            d = get_driver_repo().find_by_id(driver_id)
            if not d:
                return Response({"error": "Conductor no encontrado"}, status=status.HTTP_404_NOT_FOUND)
            vehicle = get_vehicle_repo().find_by_driver_id(driver_id)
            return Response({"data": driver_to_es(d, vehicle=vehicle, role="driver")})

        if role in ("admin", "super_admin", "operador"):
            return Response({"data": {
                "id": pk.replace("admin:", ""),
                "role": role,
                "estado_cuenta": "activo",
                "calificacion_promedio": 0.0,
                "driver_profile": None,
            }})

        user_id = pk.replace("user:", "")
        u = get_user_repo().find_by_id(user_id)
        if not u:
            return Response({"error": "Usuario no encontrado"}, status=status.HTTP_404_NOT_FOUND)
        return Response({"data": user_to_es(u, role="user")})


class UpdateMeView(APIView):
    """PATCH /api/v1/auth/me/ — actualiza los datos del perfil del pasajero."""
    permission_classes = [IsAuthenticated]

    def patch(self, request):
        role = getattr(request.user, "role", "user")
        if role != "user":
            return Response(
                {"error": "Solo los pasajeros pueden actualizar su perfil aquí."},
                status=status.HTTP_403_FORBIDDEN,
            )

        serializer = UpdateUserProfileSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data

        user_id = str(request.user.pk).replace("user:", "")
        user = get_user_repo().find_by_id(user_id)
        if not user:
            return Response({"error": "Usuario no encontrado"}, status=status.HTTP_404_NOT_FOUND)

        if "nombre" in data:
            user.first_name = data["nombre"]
        if "apellido" in data:
            user.last_name = data["apellido"]
        if "telefono" in data:
            user.phone = data["telefono"]

        updated = get_user_repo().update(user)
        return Response({"data": user_to_es(updated, role="user")})


class LogoutView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        return Response({"message": "Sesión cerrada"})
