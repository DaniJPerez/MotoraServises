from abc import ABC, abstractmethod
from dataclasses import dataclass
from typing import Optional


@dataclass
class NotificationPayload:
    title: str
    body: str
    data: Optional[dict] = None


class INotificationPort(ABC):
    """Port for push notification abstraction (Firebase-ready)."""

    @abstractmethod
    def send_to_user(self, user_id: str, payload: NotificationPayload) -> bool: ...

    @abstractmethod
    def send_to_driver(self, driver_id: str, payload: NotificationPayload) -> bool: ...

    @abstractmethod
    def send_to_token(self, fcm_token: str, payload: NotificationPayload) -> bool: ...
