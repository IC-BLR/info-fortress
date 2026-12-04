# Template: Python HTTP API

```dockerfile
# FROM python:3.12-slim@sha256:<pin-digest>
FROM python:3.12-slim
WORKDIR /app

COPY pyproject.toml README.md ./
RUN pip install --no-cache-dir -e .

COPY src ./src
RUN useradd --uid 1000 --create-home --shell /usr/sbin/nologin app \
    && chown -R app:app /app
USER app
EXPOSE 8000
# OCI labels: set via build-image.sh / CI --label org.opencontainers.image.*
```

Pair with `.dockerignore` excluding `.venv`, `__pycache__`, `.env`, tests artifacts.