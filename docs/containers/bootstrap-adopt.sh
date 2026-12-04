#!/usr/bin/env bash
# Install OCI script pack from docs/containers/_pack into the repository root.
set -euo pipefail

PACK_DIR="$(cd "$(dirname "$0")" && pwd)"
PACK_SRC="${PACK_DIR}/_pack"
ROOT="$(cd "${PACK_DIR}/../.." && pwd)"
FORCE=false

usage() {
  cat <<'EOF'
Usage: bash docs/containers/bootstrap-adopt.sh [--force]

  Copies _pack/Makefile, deploy/oci/, and scripts/ to the repo root.
  Creates AGENTS.md from AGENTS.md.template when AGENTS.md is missing.
  With --force, overwrites deploy/oci/images.yaml from images.yaml.example.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --force) FORCE=true ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown: $1" >&2; usage; exit 1 ;;
  esac
  shift
done

[ -d "$PACK_SRC" ] || { echo "Missing $PACK_SRC" >&2; exit 1; }

copy_file() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
}

# Makefile
copy_file "${PACK_SRC}/Makefile" "${ROOT}/Makefile"

# deploy/oci
mkdir -p "${ROOT}/deploy/oci/policy"
copy_file "${PACK_SRC}/deploy/oci/policy/trivy.yaml" "${ROOT}/deploy/oci/policy/trivy.yaml"
if [ ! -f "${ROOT}/deploy/oci/images.yaml" ] || [ "$FORCE" = true ]; then
  if [ -f "${PACK_SRC}/deploy/oci/images.yaml.example" ]; then
    copy_file "${PACK_SRC}/deploy/oci/images.yaml.example" "${ROOT}/deploy/oci/images.yaml"
    echo "[oci-adopt] deployed deploy/oci/images.yaml (edit for your services)"
  fi
else
  echo "[oci-adopt] kept existing deploy/oci/images.yaml (use --force to replace from example)"
fi

# scripts
mkdir -p "${ROOT}/scripts/lib"
for f in build-image.sh build-all-images.sh validate-image.sh validate-all-images.sh \
  run-compose.sh stop-compose.sh status-compose.sh; do
  copy_file "${PACK_SRC}/scripts/${f}" "${ROOT}/scripts/${f}"
done
copy_file "${PACK_SRC}/scripts/lib/oci-common.sh" "${ROOT}/scripts/lib/oci-common.sh"
chmod +x "${ROOT}/scripts/"*.sh "${ROOT}/scripts/lib/"*.sh 2>/dev/null || true

# AGENTS.md
if [ ! -f "${ROOT}/AGENTS.md" ]; then
  copy_file "${PACK_SRC}/AGENTS.md.template" "${ROOT}/AGENTS.md"
  echo "[oci-adopt] created AGENTS.md from template"
else
  echo "[oci-adopt] kept existing AGENTS.md"
fi

mkdir -p "${ROOT}/.run/oci-reports"
echo "[oci-adopt] Ready. Edit deploy/oci/images.yaml, then: make lint-all"