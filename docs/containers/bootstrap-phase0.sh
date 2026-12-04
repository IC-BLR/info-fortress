#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
echo "Prefer: bash docs/containers/bootstrap-adopt.sh"
bash "${ROOT}/docs/containers/bootstrap-adopt.sh" "$@"