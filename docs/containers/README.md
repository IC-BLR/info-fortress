# OCI container standard

Organization-wide rules for **building**, **optimizing**, **validating**, and **running** OCI images via Docker and Compose. Not tied to a single IDE or CI vendor.

- **Quick start:** [QUICKSTART.md](QUICKSTART.md)
- **Tools:** [TOOLS.md](TOOLS.md)
- **Reference skills (distilled):** [REFERENCE_SKILLS.md](REFERENCE_SKILLS.md)
- **Handoff to another repo:** [ADOPTION.md](ADOPTION.md)
- **Install script pack:** [BOOTSTRAP.md](BOOTSTRAP.md)

## Share this standard

**Give teammates the entire `docs/containers/` directory** (tar, submodule, or copy). It includes human docs, agent templates, and installable automation under `_pack/`.

```bash
bash docs/containers/bootstrap-adopt.sh   # from repo root — installs Makefile, scripts/, deploy/oci examples
```

Optional for Cursor: `.cursor/skills/oci-containers/SKILL.md`.

## Authority

| Layer | Location |
|-------|----------|
| Human standard | This file + [templates/](templates/) |
| Image registry (manifest) | `deploy/oci/images.yaml` |
| CVE policy | `deploy/oci/policy/trivy.yaml` (fail **CRITICAL** + **HIGH**) |
| Automation | `make` targets, `scripts/build-*.sh`, `scripts/validate-*.sh`, `scripts/*-compose.sh` |

[Docker Skills](https://docs.docker.com/ai/skills/) and community packs are **considered** in [REFERENCE_SKILLS.md](REFERENCE_SKILLS.md) only. Compliance is **this README + manifest + scripts**.

**On conflict:** this README wins.

## Image naming

```
{registry}/{org}/{product}/{component}:{tag}
```

- **tag:** git SHA (immutable) or semver on release — not `:latest` alone in production.
- **Labels:** `org.opencontainers.image.source`, `revision`, `version`, `created` (set via build scripts / `--label`).

## Dockerfile rules

1. `.dockerignore` beside every Dockerfile (no secrets, `.env`, venvs, logs).
2. Layer order: dependency manifests → install → copy application source.
3. Multi-stage when build tools are not needed at runtime.
4. Digest-pinned `FROM` when practical.
5. Non-root `USER` where feasible.
6. Linux OCI images: `linux/amd64` and/or `linux/arm64` — see [QUICKSTART.md](QUICKSTART.md).

## Compose vs image work

| Concern | Owned by |
|---------|----------|
| Image quality (layers, user, ignore, labels) | This README + Dockerfile templates |
| Local orchestration (ports, env, depends_on, healthchecks) | `docker-compose.yml` — see [templates/docker-compose.service.md](templates/docker-compose.service.md) |
| Running the stack | `scripts/run-compose.sh`, `make run` |
| Building images from manifest | `scripts/build-image.sh`, `make build` / `make build-all` |

Compose does **not** replace the validation pipeline; it consumes images built to this standard.

Optional manifest key: `compose_file: docker-compose.yml` (or set `OCI_COMPOSE_FILE`).

## Validation pipeline

```text
hadolint → buildx build → dockle → syft (SPDX) → trivy (CRITICAL,HIGH)
```

Reports: `.run/oci-reports/*-sbom.json`

## Manifest (`deploy/oci/images.yaml`)

Each image entry:

| Field | Meaning |
|-------|---------|
| `id` | Short name for scripts (`make build ID=<id>`) |
| `context` | Build context directory relative to repo root |
| `dockerfile` | Dockerfile path under `context` |
| `local_image` | Tag used locally and in compose `image:` |
| `platforms` | Default platform for local build (first entry) |

Example lives in [`_pack/deploy/oci/images.yaml.example`](_pack/deploy/oci/images.yaml.example).

## Scope (build phase)

**In scope:** Dockerfiles, manifest, validate/build/run scripts, dev compose.

**Out of scope for image work:** Kubernetes, new observability endpoints, new app endpoints solely for metrics/traces, production compose splits (separate initiatives).