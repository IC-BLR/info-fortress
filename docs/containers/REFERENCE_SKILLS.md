# Reference skills (consider → enforce in-repo)

Skill packs are **inputs**; **authority** is [README.md](README.md) + `deploy/oci/` + validation scripts.

| Skill family | Consider | Enforced in-repo by |
|--------------|----------|---------------------|
| [Docker Skills](https://docs.docker.com/ai/skills/) / [docker/skills](https://github.com/docker/skills) | Agent workflows for build, test, optimize, Compose setup | README + templates; optional install in Cursor or other agents |
| **docker-best-practices / dockerfile-optimise** | Layers, multi-stage, non-root, `.dockerignore`, slim bases | README Dockerfile rules + **hadolint** + **dockle** |
| **docker-validation** | Lint → build → scan sequencing | `scripts/validate-image.sh`, `make validate-all` |
| **docker & docker-ops-toolkit** | buildx, multi-arch, compose up/down, image ops | QUICKSTART, `build-image.sh`, `run-compose.sh` / `stop-compose.sh` |
| **Community (DeepSkill, GitHub)** | Cherry-pick patterns only | Notes below; no marketplace as compliance source — e.g. [DeepSkill Docker topics](https://www.deepskill.market/skill/topics/docker-skills-en) |

## Agent usage order

1. Read `docs/containers/README.md` and [templates/](templates/).
2. Run `make lint-all` or `bash scripts/validate-image.sh <id> --lint-only` while iterating.
3. Optionally load Docker official Skills or community packs — must **not** contradict (1).

## Adopted practices (from skill families)

- Dependency-before-source in Dockerfiles (manifests → install → app source).
- Multi-stage for compiled or bundled frontends (build stage → minimal runtime).
- Non-root runtime user when feasible.
- No secrets in build context (`.dockerignore`).
- OCI image labels on build (`org.opencontainers.image.*`).
- Compose for local run; manifest-driven builds for reproducible tags.

## Deferred / rejected (build phase)

- Kubernetes / Helm as part of image build (deferred).
- New Prometheus/OpenTelemetry endpoints as part of image build (deferred).
- Proprietary skill marketplaces as compliance source (rejected).
- Production-only compose variants mixed into Dockerfile tasks (deferred — separate initiative).
- `:latest` as the only production tag (rejected).

## When external skills disagree

Follow README. If a skill suggests skipping non-root, checking in secrets, or disabling scans, **do not** adopt without an explicit human exception documented outside this standard.

Review this file when the Docker Skills catalog or community repos change; update README or scripts if adopting new rules.