# syntax=docker/dockerfile:1
FROM python:3.12-slim

WORKDIR /app

# Install dependencies first for layer caching
COPY requirements.txt ./
RUN --mount=type=secret,id=zscaler_ca,required=false \
    if [ -s /run/secrets/zscaler_ca ]; then \
      CERT_BUNDLE="$(python3 -c 'import pip._vendor.certifi as c; print(c.where())')"; \
      cp "$CERT_BUNDLE" /tmp/ca-bundle.crt; \
      cat /run/secrets/zscaler_ca >> /tmp/ca-bundle.crt; \
      export PIP_CERT=/tmp/ca-bundle.crt SSL_CERT_FILE=/tmp/ca-bundle.crt; \
    fi && \
    pip install --no-cache-dir -r requirements.txt && \
    rm -f /tmp/ca-bundle.crt

# Copy application source
COPY . .

# Run as non-root user
RUN mkdir -p /app/data \
    && useradd --uid 1000 --create-home --shell /usr/sbin/nologin app \
    && chown -R app:app /app
USER app

EXPOSE 8000

CMD ["uvicorn", "server:app", "--host", "0.0.0.0", "--port", "8000"]

