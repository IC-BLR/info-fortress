# Template: Compose service block

Register the image in `deploy/oci/images.yaml` first (`local_image` must match `image:` below).

## Build from Dockerfile (dev)

```yaml
services:
  api:
    build:
      context: ./services/api
      dockerfile: Dockerfile
    image: my-org/api:dev   # same as manifest local_image
    ports:
      - "8000:8000"
    env_file:
      - .env.example       # never commit real secrets
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 30s
      timeout: 5s
      retries: 3
    depends_on:
      db:
        condition: service_healthy
```

## Pre-built image only (CI / prod-like local)

```yaml
  api:
    image: my-org/api:dev
    pull_policy: never    # use locally built tag
```

## Rules

- `image:` tag equals manifest `local_image` for manifest-driven `make build` / `make status`.
- Secrets via env files or Docker secrets — not `COPY` in Dockerfile.
- Use `docker compose up --build` or `make run BUILD=1` when Dockerfile changes.
- Keep database and broker images on official tags with digest pin when feasible.