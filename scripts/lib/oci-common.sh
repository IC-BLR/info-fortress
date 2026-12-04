#!/usr/bin/env bash
set -euo pipefail

oci_repo_root() {
  local shell_dir
  shell_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  (cd "${shell_dir}/../.." && pwd)
}

OCI_ROOT="$(oci_repo_root)"
OCI_MANIFEST="${OCI_ROOT}/deploy/oci/images.yaml"
OCI_REPORT_DIR="${OCI_ROOT}/.run/oci-reports"

oci_log() { printf '[oci] %s\n' "$*"; }
oci_die() { oci_log "ERROR: $*"; exit 1; }

oci_require_docker() {
  command -v docker >/dev/null 2>&1 || oci_die "docker not found"
  docker info >/dev/null 2>&1 || oci_die "Docker daemon not available"
}

oci_git_revision() {
  git -C "$OCI_ROOT" rev-parse --short HEAD 2>/dev/null || echo unknown
}

oci_manifest_value() {
  local key="$1"
  python3 - "$OCI_MANIFEST" "$key" <<'PY'
import sys
path, key = sys.argv[1], sys.argv[2]
if not __import__("os").path.isfile(path):
    sys.exit(0)
val = None
with open(path, encoding="utf-8") as f:
    for raw in f:
        line = raw.strip()
        if line.startswith("#") or not line:
            continue
        if ":" not in line:
            continue
        k, v = line.split(":", 1)
        if k.strip() == key:
            val = v.strip()
            break
if val:
    print(val)
PY
}

oci_compose_file() {
  if [ -n "${OCI_COMPOSE_FILE:-}" ]; then
    printf '%s\n' "$OCI_COMPOSE_FILE"
    return
  fi
  local from_manifest
  from_manifest="$(oci_manifest_value compose_file 2>/dev/null || true)"
  if [ -n "$from_manifest" ]; then
    printf '%s\n' "$from_manifest"
  else
    printf '%s\n' "docker-compose.yml"
  fi
}

oci_compose_path() {
  local f
  f="$(oci_compose_file)"
  if [ -f "${OCI_ROOT}/${f}" ]; then
    printf '%s\n' "${OCI_ROOT}/${f}"
  else
    oci_die "Compose file not found: ${OCI_ROOT}/${f}"
  fi
}

oci_image_spec() {
  python3 - "$OCI_MANIFEST" "$1" <<'PY'
import sys
path, target = sys.argv[1], sys.argv[2]
in_images=False; current=None; found=None
def parse_platforms(lines, start):
    plats=[]; i=start
    while i<len(lines):
        line=lines[i]
        if line.strip() and not line.startswith((" ","\t")) and not line.strip().startswith("-"):
            break
        s=line.strip()
        if s.startswith("- "): plats.append(s[2:].strip())
        i+=1
    return plats
try:
    with open(path, encoding="utf-8") as f:
        lines=f.readlines()
except FileNotFoundError:
    sys.exit(1)
for i, raw in enumerate(lines):
    line=raw.strip()
    if line=="images:": in_images=True; continue
    if not in_images or not line or line.startswith("#"): continue
    if line.startswith("- id:"):
        if current and current.get("id")==target: found=current; break
        current={"id": line.split(":",1)[1].strip()}
    elif current and ":" in line:
        k,v=line.split(":",1); k,v=k.strip(),v.strip()
        if k=="platforms": current["platforms"]=parse_platforms(lines,i+1)
        elif k in ("context","dockerfile","local_image"): current[k]=v
if current and current.get("id")==target and not found: found=current
if not found: sys.exit(1)
plat=(found.get("platforms") or ["linux/amd64"])[0]
print("|".join([found.get("context",""), found.get("dockerfile","Dockerfile"), found.get("local_image",""), plat]))
PY
}

oci_list_image_ids() {
  python3 - "$OCI_MANIFEST" <<'PY'
import sys
try:
    with open(sys.argv[1]) as f:
        pass
except FileNotFoundError:
    sys.exit(0)
with open(sys.argv[1]) as f:
  for line in f:
    s=line.strip()
    if s.startswith("- id:"): print(s.split(":",1)[1].strip())
PY
}

oci_list_local_images() {
  python3 - "$OCI_MANIFEST" <<'PY'
import sys
try:
    with open(sys.argv[1]) as f:
        pass
except FileNotFoundError:
    sys.exit(0)
in_images = False
with open(sys.argv[1]) as f:
    for line in f:
        s = line.strip()
        if s == "images:":
            in_images = True
            continue
        if not in_images or not s or s.startswith("#"):
            continue
        if s.startswith("local_image:"):
            print(s.split(":", 1)[1].strip())
PY
}

oci_check_tool() { command -v "$1" >/dev/null 2>&1; }

oci_label_args() {
  local r c
  r="$(oci_git_revision)"
  c="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '%s\n' "--label=org.opencontainers.image.revision=${r}" \
    "--label=org.opencontainers.image.created=${c}" \
    "--label=org.opencontainers.image.source=${OCI_ROOT}"
}