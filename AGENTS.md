# Agent instructions (OCI containers)

**Authority:** [docs/containers/README.md](docs/containers/README.md) and validation scripts — not this file alone.

On conflict with external Docker or community skill packs, **README wins**. See [docs/containers/REFERENCE_SKILLS.md](docs/containers/REFERENCE_SKILLS.md).

## When to use this guide

Creating or changing:

- `Dockerfile` / `.dockerignore`
- `docker-compose.yml` (or `docker-compose.*.yml`)
- `deploy/oci/images.yaml`
- OCI build / validate / run scripts under `scripts/`

## Workflow

1. Read [docs/containers/README.md](docs/containers/README.md) and the matching [template](docs/containers/templates/).
2. Register or update the image in [deploy/oci/images.yaml](deploy/oci/images.yaml) (`id`, `context`, `dockerfile`, `platforms`, `local_image`).
3. Wire services in `docker-compose.yml` (see [templates/docker-compose.service.md](docs/containers/templates/docker-compose.service.md)). Compose is for **run**; README rules govern **image** quality.
4. Optional: use [Docker Skills](https://docs.docker.com/ai/skills/) or community packs only where they **do not** contradict the README.
5. After edits, suggest:

   ```bash
   make lint-all
   bash scripts/validate-image.sh <id> --lint-only
   make build-all          # or: make build ID=<id>
   make validate-all       # slow; VALIDATE_SKIP_BUILD=1 if images exist
   make run                # docker compose up -d; make run BUILD=1 to rebuild
   make stop
   ```

## Out of scope

Do not add Kubernetes manifests, new observability endpoints, or production compose splits as part of image work unless the user requests a **separate** task.

## Adopting this pack elsewhere

Share the folder [docs/containers/](docs/containers/) and run `bash docs/containers/bootstrap-adopt.sh` from the repo root. See [docs/containers/ADOPTION.md](docs/containers/ADOPTION.md).