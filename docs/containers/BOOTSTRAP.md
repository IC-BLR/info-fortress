# Bootstrap — install `_pack` at repo root

Run **once** from the **repository root** (or after copying `docs/containers/` into a new repo):

```bash
bash docs/containers/bootstrap-adopt.sh
```

Options:

- `--force` — replace `deploy/oci/images.yaml` from `images.yaml.example`
- `--help` — usage

## What it installs

| Path | Role |
|------|------|
| `Makefile` | `lint-all`, `validate-all`, `build`, `build-all`, `run`, `stop`, `status` |
| `deploy/oci/images.yaml` | From example if missing (or with `--force`) |
| `deploy/oci/policy/trivy.yaml` | CRITICAL+HIGH policy reference |
| `scripts/lib/oci-common.sh` | Manifest parsing, labels, compose file |
| `scripts/build-image.sh`, `build-all-images.sh` | buildx builds from manifest |
| `scripts/validate-image.sh`, `validate-all-images.sh` | hadolint → build → dockle → syft → trivy |
| `scripts/run-compose.sh`, `stop-compose.sh`, `status-compose.sh` | Compose up/down/status |
| `AGENTS.md` | From template if not present |
| `.run/oci-reports/` | SBOM output directory |

Source templates live under `docs/containers/_pack/` and are **not** removed by bootstrap; re-run bootstrap to refresh scripts after upgrading the share pack.

## After bootstrap

```bash
# Edit manifest for your services
vim deploy/oci/images.yaml

make lint-all
make build-all
make validate-all
make run
```

See [QUICKSTART.md](QUICKSTART.md).

## Legacy note

`bootstrap-phase0.sh` only chmods existing root scripts. Prefer **`bootstrap-adopt.sh`** when adopting the full share pack on a new repository.