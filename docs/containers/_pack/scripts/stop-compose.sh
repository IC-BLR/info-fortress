#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/oci-common.sh
source "${SCRIPT_DIR}/lib/oci-common.sh"
oci_require_docker
COMPOSE_FILE="$(oci_compose_path)"
oci_log "Stopping stack: ${COMPOSE_FILE}"
docker compose -f "$COMPOSE_FILE" down "$@"