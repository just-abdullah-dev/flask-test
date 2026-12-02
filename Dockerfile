# Flask — serverless / Coolify-friendly image
# Listens on PORT (default 8002). App starts even if Postgres env is missing.

FROM python:3.12-slim-bookworm AS builder

WORKDIR /build

ENV PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

COPY requirements.txt .
RUN python -m venv /opt/venv \
    && /opt/venv/bin/pip install --upgrade pip \
    && /opt/venv/bin/pip install -r requirements.txt


FROM python:3.12-slim-bookworm AS runtime

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH" \
    PORT=8002

# CA certs for TLS to hosted Postgres (Neon, Supabase, RDS, etc.)
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 10001 --shell /usr/sbin/nologin appuser

COPY --from=builder /opt/venv /opt/venv
COPY --chown=appuser:appuser app.py database.py ./

USER appuser

EXPOSE 8002

# HostCry / Coolify inject PORT; keep 8002 as the Python default.
CMD ["sh", "-c", "gunicorn app:app --bind 0.0.0.0:${PORT:-8002} --workers 2 --timeout 30"]
