FROM python:3.12-slim

# firebase-admin usa cryptography/grpcio — las wheels pre-compiladas no
# requieren gcc, pero libffi-dev es necesario como fallback en arm64.
RUN apt-get update && apt-get install -y --no-install-recommends \
    libffi-dev \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# CA del antivirus/proxy local (AVG Web Shield) que intercepta el TLS saliente:
# sin ella, gRPC/HTTPS hacia Firestore falla con CERTIFICATE_VERIFY_FAILED.
COPY certs/*.crt /usr/local/share/ca-certificates/
RUN update-ca-certificates

# Python (requests/certifi) y gRPC no leen el trust store del sistema por
# defecto; se les apunta explícitamente al bundle ya actualizado.
ENV SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt \
    REQUESTS_CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt \
    GRPC_DEFAULT_SSL_ROOTS_FILE_PATH=/etc/ssl/certs/ca-certificates.crt

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

COPY . .

RUN mkdir -p staticfiles secrets

RUN addgroup --system app && adduser --system --ingroup app app
RUN chown -R app:app /app
USER app

EXPOSE 8000

CMD ["gunicorn", "taxi_platform.config.wsgi:application", \
     "--bind", "0.0.0.0:8000", \
     "--workers", "4", \
     "--threads", "2", \
     "--worker-class", "gthread", \
     "--worker-tmp-dir", "/dev/shm", \
     "--timeout", "60", \
     "--access-logfile", "-", \
     "--error-logfile", "-"]
