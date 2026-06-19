"""Pure-Python PBKDF2 password hasher — no Django ORM dependency."""
import base64
import hashlib
import hmac
import os


class FirestorePasswordHasher:
    """PBKDF2-SHA256 with 260 000 iterations. Django-auth-free."""

    _ITERATIONS = 260_000
    _ALGO = "sha256"
    _SALT_BYTES = 32

    def hash(self, password: str) -> str:
        salt = os.urandom(self._SALT_BYTES)
        key = hashlib.pbkdf2_hmac(self._ALGO, password.encode(), salt, self._ITERATIONS)
        payload = base64.b64encode(salt + key).decode("ascii")
        return f"pbkdf2:{self._ITERATIONS}:{payload}"

    def verify(self, password: str, hashed: str) -> bool:
        try:
            prefix, iterations_str, payload = hashed.split(":", 2)
            if prefix != "pbkdf2":
                return False
            iterations = int(iterations_str)
            raw = base64.b64decode(payload.encode("ascii"))
            salt = raw[: self._SALT_BYTES]
            stored_key = raw[self._SALT_BYTES :]
            check_key = hashlib.pbkdf2_hmac(self._ALGO, password.encode(), salt, iterations)
            return hmac.compare_digest(stored_key, check_key)
        except Exception:
            return False
