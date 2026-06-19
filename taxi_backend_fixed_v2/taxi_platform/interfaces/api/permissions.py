"""Custom DRF permissions for Firestore-backed auth."""
from rest_framework.permissions import BasePermission


class IsFirestoreAdmin(BasePermission):
    """Grants access only to users whose JWT role is 'admin' or 'super_admin'."""

    def has_permission(self, request, view) -> bool:
        return bool(
            request.user
            and request.user.is_authenticated
            and getattr(request.user, "role", "") in ("admin", "super_admin")
        )
