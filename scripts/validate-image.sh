#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/oci-common.sh
source "${SCRIPT_DIR}/lib/oci-common.sh"
ID="${1:-}"
LINT_ONLY=false
SKIP_SCAN=false
SKIP_BUILD="${VALIDATE_SKIP_BUILD:-}"
shift || true
while [ $# -gt 0 ]; do
  case "$1" in
    --lint-only) LINT_ONLY=true ;;
    --skip-scan) SKIP_SCAN=true ;;
    --skip-build) SKIP_BUILD=1 ;;
    *)
      oci_die "Unknown: $1"
      ;;
  esac
  shift
done
[ -n "$ID" ] || oci_die "Usage: validate-image.sh <id> [--lint-only] [--skip-build] [--skip-scan]"
SPEC="$(oci_image_spec "$ID")" || oci_die "Unknown id $ID"
IFS='|' read -r CONTEXT DOCKERFILE LOCAL_IMAGE PLATFORM <<<"$SPEC"
DF_PATH="${OCI_ROOT}/${CONTEXT}/${DOCKERFILE}"
[ -f "$DF_PATH" ] || oci_die "No $DF_PATH"
mkdir -p "$OCI_REPORT_DIR"
oci_log "=== $ID ==="
if oci_check_tool hadolint; then
  hadolint - <"$DF_PATH" || exit 1
else
  oci_log "WARN: no hadolint"
fi
[ "$LINT_ONLY" = false ] || exit 0
oci_require_docker
if [ "$SKIP_BUILD" != 1 ]; then
  L=()
  while IFS= read -r line; do
    L+=("$line")
  done < <(oci_label_args)
  SECRET_ARGS=()
  if [ -s "${OCI_ROOT}/.run/zscaler-root-ca.pem" ]; then
    SECRET_ARGS=(--secret "id=zscaler_ca,src=${OCI_ROOT}/.run/zscaler-root-ca.pem")
  fi
  docker buildx build --load --platform="$PLATFORM" -f "$DF_PATH" -t "$LOCAL_IMAGE" "${L[@]}" "${SECRET_ARGS[@]}" "${OCI_ROOT}/${CONTEXT}"
else
  docker image inspect "$LOCAL_IMAGE" >/dev/null || oci_die "missing image $LOCAL_IMAGE"
fi
[ "$SKIP_SCAN" = false ] || exit 0
oci_check_tool dockle && dockle --exit-code 1 "$LOCAL_IMAGE" || oci_log "WARN: dockle skipped or failed"
oci_check_tool syft && syft packages "docker:${LOCAL_IMAGE}" -o spdx-json >"${OCI_REPORT_DIR}/${ID}-sbom.json" || true
oci_check_tool trivy && trivy image --severity CRITICAL,HIGH --exit-code 1 "$LOCAL_IMAGE" || oci_die "trivy"
oci_log "OK $ID"