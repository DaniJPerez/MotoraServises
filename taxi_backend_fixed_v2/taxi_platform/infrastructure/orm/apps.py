from django.apps import AppConfig


class OrmConfig(AppConfig):
    default_auto_field = "django.db.models.BigAutoField"
    name = "taxi_platform.infrastructure.orm"
    label = "taxi_orm"
    verbose_name = "Taxi Platform — ORM Models"
