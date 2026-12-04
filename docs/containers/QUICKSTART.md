# Container standard — quick start

## New repo or laptop

1. Clone the repo (or copy the share folder — see [ADOPTION.md](ADOPTION.md)).
2. Install tools: [TOOLS.md](TOOLS.md).
3. Install the script pack (once per repo):

   ```bash
   bash docs/containers/bootstrap-adopt.sh
   ```

4. Configure `deploy/oci/images.yaml` from [`_pack/deploy/oci/images.yaml.example`](_pack/deploy/oci/images.yaml.example).
5. Add `docker-compose.yml` using [templates/docker-compose.yml.example](templates/docker-compose.yml.example).

## Validate

```bash
# Fast: Dockerfiles only (no image build)
make lint-all
# or: bash scripts/validate-all-images.sh --lint-only

# Full pipeline (build + scan — can be slow)
make validate-all

# Full but skip build if images already exist
VALIDATE_SKIP_BUILD=1 make validate-all
```

## Single image

```bash
bash scripts/validate-image.sh <id> --lint-only
bash scripts/validate-image.sh <id>
bash scripts/build-image.sh <id>
```

## Build all manifest images

```bash
make build-all
# or: bash scripts/build-all-images.sh
```

## Run stack (Compose)

```bash
make run                  # docker compose up -d
make run BUILD=1          # rebuild then start
bash scripts/run-compose.sh --build --pull
make status               # compose ps + manifest image check
make stop
```

Compose file: `compose_file` in `images.yaml`, or `OCI_COMPOSE_FILE`, default `docker-compose.yml`.

## Multi-platform (release prep)

```bash
docker buildx create --name oci-builder --driver docker-container --bootstrap 2>/dev/null || true
docker buildx use oci-builder
bash scripts/build-image.sh <id> --platform linux/amd64,linux/arm64 --push
# Requires registry; for local dev use single platform and --load (default).
```

## Onboarding another codebase

Copy **`docs/containers/`** only, then bootstrap. See [ADOPTION.md](ADOPTION.md).