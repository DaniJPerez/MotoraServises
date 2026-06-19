import logging
from typing import Optional

from taxi_platform.application.ports.notifications import INotificationPort, NotificationPayload

logger = logging.getLogger(__name__)


class ConsoleNotificationAdapter(INotificationPort):
    """
    Development adapter: logs notifications to console.
    Swap for FirebaseNotificationAdapter in production.
    """

    def send_to_user(self, user_id: str, payload: NotificationPayload) -> bool:
        logger.info(f"[NOTIFY→USER {user_id}] {payload.title}: {payload.body} | data={payload.data}")
        return True

    def send_to_driver(self, driver_id: str, payload: NotificationPayload) -> bool:
        logger.info(f"[NOTIFY→DRIVER {driver_id}] {payload.title}: {payload.body} | data={payload.data}")
        return True

    def send_to_token(self, fcm_token: str, payload: NotificationPayload) -> bool:
        logger.info(f"[NOTIFY→TOKEN {fcm_token}] {payload.title}: {payload.body}")
        return True


class FirebaseNotificationAdapter(INotificationPort):
    """
    Production adapter for Firebase Cloud Messaging.
    Requires: pip install firebase-admin
    Set FIREBASE_CREDENTIALS_PATH in environment.
    """

    def __init__(self, credentials_path: str):
        try:
            import firebase_admin
            from firebase_admin import credentials, messaging
            cred = credentials.Certificate(credentials_path)
            if not firebase_admin._apps:
                firebase_admin.initialize_app(cred)
            self._messaging = messaging
            logger.info("Firebase initialized successfully")
        except ImportError:
            raise ImportError("firebase-admin is required: pip install firebase-admin")

    def send_to_token(self, fcm_token: str, payload: NotificationPayload) -> bool:
        message = self._messaging.Message(
            notification=self._messaging.Notification(
                title=payload.title,
                body=payload.body,
            ),
            data={k: str(v) for k, v in (payload.data or {}).items()},
            token=fcm_token,
        )
        try:
            self._messaging.send(message)
            return True
        except Exception as e:
            logger.error(f"Firebase send failed: {e}")
            return False

    def send_to_user(self, user_id: str, payload: NotificationPayload) -> bool:
        # In real implementation, look up the user's FCM token from DB
        logger.warning(f"send_to_user not fully implemented — need FCM token lookup for user {user_id}")
        return False

    def send_to_driver(self, driver_id: str, payload: NotificationPayload) -> bool:
        logger.warning(f"send_to_driver not fully implemented — need FCM token lookup for driver {driver_id}")
        return False
