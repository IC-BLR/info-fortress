# Adopting this standard on another codebase

## Share folder

**Distribute `docs/containers/`** (the whole directory). It contains:

- This README tree (standards, quick start, reference skills)
- [templates/](templates/) for agents and humans
- [`_pack/`](_pack/) — Makefile, scripts, and `deploy/oci` templates installed by bootstrap
- [`bootstrap-adopt.sh`](bootstrap-adopt.sh)

Optional for Cursor: copy [`.cursor/skills/oci-containers/SKILL.md`](../../.cursor/skills/oci-containers/SKILL.md) into the target repo.

Do **not** use a root `skills.md` as the standard name — there is no cross-IDE spec. Use `AGENTS.md` + `docs/containers/REFERENCE_SKILLS.md`.

## Teammate workflow

```bash
# 1) Copy share folder into the repo
cp -R <source>/docs/containers ./docs/containers

# 2) Install automation at repo root
bash docs/containers/bootstrap-adopt.sh

# 3) Configure images and compose
#    Edit deploy/oci/images.yaml (from images.yaml.example if first run)
#    Author docker-compose.yml from templates/

# 4) Build, validate, run
make lint-all
make build-all
make validate-all
make run
make stop
```

`bootstrap-adopt.sh` is idempotent: it does not replace an existing `deploy/oci/images.yaml` unless you pass `--force`.

## What travels unchanged

- `docs/containers/**` (except team-specific notes you add)
- `_pack/**` inside `docs/containers/`
- `AGENTS.md` created from `_pack/AGENTS.md.template` when missing

## What you customize

| File | Action |
|------|--------|
| `deploy/oci/images.yaml` | List your `id`, `context`, `dockerfile`, `local_image`, `platforms`; set `compose_file` if needed |
| `docker-compose.yml` | Wire services to manifest `local_image` tags and build contexts |
| Dockerfiles | Follow [README.md](README.md) and [templates/](templates/) |

## Phases after bootstrap

| Phase | Work |
|-------|------|
| **1** | Align Dockerfiles (labels, digest `FROM`, non-root, cache order) |
| **2** | Registry push with SHA tags, SBOM referrers, signing |
| **Later** | Compose prod split, observability, K8s — separate initiatives |