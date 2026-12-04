#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/oci-common.sh
source "${SCRIPT_DIR}/lib/oci-common.sh"
oci_require_docker
COMPOSE_FILE="$(oci_compose_path)"
oci_log "Compose file: ${COMPOSE_FILE}"
docker compose -f "$COMPOSE_FILE" ps
MISSING=0
while IFS= read -r img; do
  [ -n "$img" ] || continue
  if ! docker image inspect "$img" >/dev/null 2>&1; then
    oci_log "WARN: manifest image not present locally: $img"
    MISSING=$((MISSING + 1))
  fi
done < <(oci_list_local_images)
[ "$MISSING" -eq 0 ] || oci_log "WARN: $MISSING manifest image(s) missing — run make build-all or compose --build"