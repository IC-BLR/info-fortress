#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/oci-common.sh
source "${SCRIPT_DIR}/lib/oci-common.sh"
ID="${1:-}"
PUSH=false
PLATFORM=""
shift || true
while [ $# -gt 0 ]; do
  case "$1" in
    --push) PUSH=true ;;
    --platform)
      shift
      PLATFORM="${1:-}"
      ;;
    *)
      oci_die "Unknown arg: $1"
      ;;
  esac
  shift
done
[ -n "$ID" ] || oci_die "Usage: build-image.sh <id> [--platform PLAT] [--push]"
SPEC="$(oci_image_spec "$ID")" || oci_die "Unknown id: $ID"
IFS='|' read -r CONTEXT DOCKERFILE LOCAL_IMAGE DEF <<<"$SPEC"
PLATFORM="${PLATFORM:-$DEF}"
oci_require_docker
L=()
while IFS= read -r line; do
  L+=("$line")
done < <(oci_label_args)
A=(buildx build -f "${OCI_ROOT}/${CONTEXT}/${DOCKERFILE}" -t "$LOCAL_IMAGE" --platform="$PLATFORM" "${L[@]}")
if [ -s "${OCI_ROOT}/.run/zscaler-root-ca.pem" ]; then
  A+=(--secret "id=zscaler_ca,src=${OCI_ROOT}/.run/zscaler-root-ca.pem")
fi
[ "$PUSH" = true ] && A+=(--push) || A+=(--load)
docker "${A[@]}" "${OCI_ROOT}/${CONTEXT}"
oci_log "Built $LOCAL_IMAGE ($ID)"