#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/oci-common.sh
source "${SCRIPT_DIR}/lib/oci-common.sh"
oci_require_docker
command -v docker >/dev/null && docker compose version >/dev/null 2>&1 || oci_die "docker compose plugin required"
COMPOSE_FILE="$(oci_compose_path)"
ARGS=(-f "$COMPOSE_FILE" up -d)
while [ $# -gt 0 ]; do
  case "$1" in
    --build) ARGS+=(--build) ;;
    --pull) ARGS+=(--pull) ;;
    *)
      oci_die "Unknown: $1 (supported: --build, --pull)"
      ;;
  esac
  shift
done
oci_log "Starting stack: ${COMPOSE_FILE}"
docker compose "${ARGS[@]}"
oci_log "Stack started (docker compose ps)"