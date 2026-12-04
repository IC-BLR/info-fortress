#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/oci-common.sh
source "${SCRIPT_DIR}/lib/oci-common.sh"
FAIL=0
while IFS= read -r id; do
  [ -n "$id" ] || continue
  bash "${SCRIPT_DIR}/build-image.sh" "$id" "$@" || FAIL=$((FAIL + 1))
done < <(oci_list_image_ids)
[ "$FAIL" -eq 0 ] || oci_die "$FAIL image(s) failed to build"
oci_log "All images built"