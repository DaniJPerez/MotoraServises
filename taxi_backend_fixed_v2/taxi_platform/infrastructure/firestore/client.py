"""Singleton Firestore client — initialize Firebase Admin SDK once."""
import os
import logging

logger = logging.getLogger(__name__)

_db = None


def get_db():
    """Return the Firestore client, initializing Firebase on first call."""
    global _db
    if _db is None:
        _db = _init_firebase()
    return _db


def _init_firebase():
    import firebase_admin
    from firebase_admin import credentials, firestore

    if firebase_admin._apps:
        return firestore.client()

    creds_path = os.environ.get("FIREBASE_CREDENTIALS_PATH", "")
    if creds_path and os.path.exists(creds_path):
        cred = credentials.Certificate(creds_path)
        logger.info("Firebase: using service account credentials from %s", creds_path)
    else:
        cred = credentials.ApplicationDefault()
        logger.info("Firebase: using Application Default Credentials (GOOGLE_APPLICATION_CREDENTIALS)")

    firebase_admin.initialize_app(cred)
    return firestore.client()
