"""Custom JWT authentication — validates token without any database lookup."""
from rest_framework.authentication import BaseAuthentication
from rest_framework.exceptions import AuthenticationFailed
from rest_framework_simplejwt.tokens import UntypedToken
from rest_framework_simplejwt.exceptions import InvalidToken, TokenError


class SimpleUser:
    """Lightweight request.user object populated from JWT claims."""

    def __init__(self, pk: str, role: str = "user"):
        self.pk = pk
        self.role = role
        self.is_authenticated = True
        self.is_active = True
        self.is_staff = role in ("admin", "super_admin")
        self.is_superuser = role == "super_admin"

    def __str__(self) -> str:
        return str(self.pk)

    def __repr__(self) -> str:
        return f"SimpleUser(pk={self.pk!r}, role={self.role!r})"


class FirestoreJWTAuthentication(BaseAuthentication):
    """Validates JWT and returns a SimpleUser without querying any database."""

    def authenticate(self, request):
        auth_header = request.headers.get("Authorization", "")
        if not auth_header.startswith("Bearer "):
            return None

        raw_token = auth_header.split(" ", 1)[1].strip()
        if not raw_token:
            return None

        try:
            validated_token = UntypedToken(raw_token)
        except (InvalidToken, TokenError) as exc:
            raise AuthenticationFailed(str(exc))

        user_id: str = str(validated_token.get("user_id", ""))
        role: str = str(validated_token.get("role", "user"))

        return (SimpleUser(user_id, role), None)

    def authenticate_header(self, request) -> str:
        return "Bearer"
