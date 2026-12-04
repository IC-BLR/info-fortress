# Required and optional CLIs

## Required for full `make validate-all`

| Tool | Purpose | Install hints |
|------|---------|---------------|
| **Docker** + **buildx** | Build OCI images | Docker Desktop, Colima, or engine on Linux/WSL |
| **hadolint** | Dockerfile lint | `brew install hadolint` / [GitHub releases](https://github.com/hadolint/hadolint) |
| **trivy** | CVE scan (CRITICAL+HIGH) | `brew install trivy` / [aquasecurity/trivy](https://github.com/aquasecurity/trivy) |

## Recommended

| Tool | Purpose |
|------|---------|
| **dockle** | Image misconfiguration (CIS-style) |
| **syft** | SPDX SBOM → `.run/oci-reports/` |

## Versions

Use current stable releases; scripts do not pin tool versions. Re-run `make validate-all` after upgrading scanners.

## Compose

**Docker Compose V2** (`docker compose`) is required for `make run` / `scripts/run-compose.sh`.

## Optional environment managers

**mise** / **asdf** — pin hadolint, trivy, syft locally; not required for CI if tools are on PATH.

## Corporate TLS (Zscaler)

Build may need corp root CA in image build context (`zscaler_root.pem`). See [INSTALL.md](../../INSTALL.md). Build-time bypass (`pip --trusted-host`, `npm strict-ssl false`) should be exceptional — document via build-arg when needed.