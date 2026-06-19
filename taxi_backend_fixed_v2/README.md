# 🚕 Taxi Platform — Backend Django (Hexagonal Architecture)

## Arquitectura

```
┌────────────────────────────────────────────────────────────────────┐
│                         INTERFACE LAYER                             │
│   DRF Views  │  Serializers  │  URL Router  │  OpenAPI (Swagger)   │
└────────────────────────────┬───────────────────────────────────────┘
                             │ DTOs / Input
┌────────────────────────────▼───────────────────────────────────────┐
│                       APPLICATION LAYER                             │
│   RequestRideUseCase  │  RegisterUserUseCase  │  CreateRatingUseCase│
│   (orchestrates domain, calls ports)                                │
└────────┬──────────────────────────────────────┬────────────────────┘
         │ Domain entities                       │ Output ports
┌────────▼───────────────────┐  ┌───────────────▼────────────────────┐
│      DOMAIN LAYER          │  │       INFRASTRUCTURE LAYER          │
│  User, Driver, Ride, Fare  │  │  DjangoUserRepository               │
│  GeoService                │  │  DjangoRideRepository               │
│  FareCalculationService    │  │  FirebaseNotificationAdapter        │
│  (pure Python, no Django)  │  │  DjangoPasswordHasher               │
└────────────────────────────┘  └────────────────────────────────────┘
```

## Estructura de carpetas

```
taxi_platform/
├── domain/                        ← Capa de Dominio (puro Python)
│   ├── entities/
│   │   ├── user.py                ← Entidad Usuario
│   │   ├── driver.py              ← Entidad Conductor + Location
│   │   ├── vehicle.py             ← Entidad Vehículo
│   │   ├── ride.py                ← Entidad Viaje (lifecycle)
│   │   └── payment_rating.py     ← Payment, Rating, Fare, Admin
│   ├── services/
│   │   └── geo_service.py        ← GeoService, FareCalculationService
│   └── exceptions/
│       └── __init__.py           ← Excepciones de dominio
│
├── application/                   ← Capa de Aplicación
│   ├── use_cases/
│   │   ├── ride/
│   │   │   └── ride_use_cases.py ← RequestRide, Accept, Start, Complete, Cancel
│   │   ├── auth/
│   │   │   └── auth_use_cases.py ← RegisterUser, RegisterDriver, ApproveDriver
│   │   └── rating/
│   │       └── rating_use_cases.py
│   ├── ports/
│   │   ├── repositories.py       ← Interfaces (puertos de entrada)
│   │   └── notifications.py      ← Puerto de notificaciones
│   └── dtos/
│       └── dto.py                ← Data Transfer Objects
│
├── infrastructure/                ← Capa de Infraestructura
│   ├── orm/
│   │   └── models.py             ← Modelos Django ORM
│   ├── repositories/
│   │   └── repositories.py       ← Implementaciones + Mappers
│   ├── authentication/
│   │   └── password_hasher.py    ← PBKDF2 via Django
│   └── external/
│       └── notifications/
│           └── firebase_adapter.py ← Console (dev) + Firebase (prod)
│
├── interfaces/                    ← Capa de Interfaz (API)
│   ├── api/
│   │   ├── auth/views.py
│   │   ├── ride/views.py
│   │   ├── driver/views.py
│   │   └── rating/views.py
│   └── serializers/
│       └── serializers.py
│
└── config/
    ├── settings.py               ← Configuración Django
    ├── urls.py                   ← Ruteo principal
    ├── container.py              ← Inyección de dependencias
    ├── exception_handler.py      ← Handler global de errores
    └── wsgi.py
```

## Endpoints API

### Auth
| Método | Endpoint | Descripción |
|--------|----------|-------------|
| POST | `/api/v1/auth/register/user/` | Registrar pasajero |
| POST | `/api/v1/auth/register/driver/` | Registrar conductor |
| POST | `/api/v1/auth/login/` | Login (user/driver/admin) |
| POST | `/api/v1/auth/token/refresh/` | Refresh JWT |

### Rides
| Método | Endpoint | Descripción |
|--------|----------|-------------|
| POST | `/api/v1/rides/` | Solicitar viaje |
| GET | `/api/v1/rides/history/` | Historial de viajes |
| GET | `/api/v1/rides/{id}/` | Detalle de viaje |
| POST | `/api/v1/rides/{id}/accept/` | Conductor acepta |
| POST | `/api/v1/rides/{id}/start/` | Conductor inicia |
| POST | `/api/v1/rides/{id}/complete/` | Conductor completa |
| POST | `/api/v1/rides/{id}/cancel/` | Cancelar viaje |
| GET | `/api/v1/rides/{id}/payment/` | Info de pago |

### Conductores
| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/api/v1/drivers/{id}/` | Perfil conductor |
| PATCH | `/api/v1/drivers/me/availability/` | Toggle disponibilidad |
| PATCH | `/api/v1/drivers/me/location/` | Actualizar GPS |
| GET | `/api/v1/drivers/{id}/ratings/` | Calificaciones |

### Ratings
| Método | Endpoint | Descripción |
|--------|----------|-------------|
| POST | `/api/v1/rides/{id}/rate/` | Calificar viaje |

### Admin
| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/api/v1/admin/drivers/pending/` | Conductores pendientes |
| POST | `/api/v1/admin/drivers/{id}/approve/` | Aprobar conductor |
| POST | `/api/v1/admin/drivers/{id}/reject/` | Rechazar conductor |

### Documentación
- Swagger UI: `/api/docs/`
- ReDoc: `/api/redoc/`
- Schema: `/api/schema/`

## Inicio rápido

```bash
# 1. Clonar y configurar
cp .env.example .env
# Editar .env con tus valores

# 2. Con Docker (recomendado)
docker compose up --build

# 3. Sin Docker
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

## Tests

```bash
# Todos los tests
pytest tests/ -v

# Con cobertura
pytest tests/ --cov=taxi_platform --cov-report=term-missing

# Solo tests de dominio (sin DB)
pytest tests/test_domain.py -v
```

---

## ✅ Production Readiness Checklist

### Seguridad
- [x] JWT con `djangorestframework-simplejwt`
- [x] Tokens de refresh y rotación automática
- [x] Contraseñas hasheadas con PBKDF2
- [x] CORS configurado
- [x] Variables de entorno con `django-environ`
- [ ] HTTPS + certificados SSL (Nginx/Let's Encrypt)
- [ ] Rate limiting en producción (Redis-backed)
- [ ] `DEBUG=False` en producción
- [ ] `ALLOWED_HOSTS` restringido

### Escalabilidad
- [x] Arquitectura Hexagonal → fácil migración a microservicios
- [x] Repositorios desacoplados del ORM
- [x] Pool de conexiones DB (`CONN_MAX_AGE`)
- [ ] Redis para cache de sesiones / throttling
- [ ] Celery para tareas asíncronas (notificaciones, reportes)
- [ ] Read replicas para queries pesadas

### Observabilidad
- [x] Sentry para error tracking
- [x] Logging estructurado
- [x] OpenAPI/Swagger autogenerado
- [ ] Métricas con Prometheus + Grafana
- [ ] Health check endpoint

### Testing
- [x] Tests unitarios del dominio (sin DB)
- [x] Tests de use cases con mocks
- [x] Factories con factory-boy
- [ ] Tests de integración con DB de prueba
- [ ] Tests E2E de endpoints

### CI/CD
- [x] GitHub Actions pipeline
- [x] Lint (Ruff) + Type check (mypy)
- [x] Tests automáticos con cobertura
- [x] Build de imagen Docker
- [x] Deploy automático a staging/production

### Deployment
- [x] Dockerfile multi-stage ready
- [x] docker-compose con PostgreSQL + Nginx
- [x] Gunicorn con workers configurados
- [x] WhiteNoise para static files
- [ ] Migrations ejecutadas en deploy
- [ ] Secrets via variables de entorno (no en código)
- [ ] Backups automáticos de DB

### Futuro / Microservicios
- Los use cases son completamente independientes del framework
- Cada módulo (ride, driver, payment) puede extraerse fácilmente
- Los puertos (interfaces) permiten swapear cualquier implementación
- Firebase, AWS S3, Stripe: solo crear un nuevo Adapter
