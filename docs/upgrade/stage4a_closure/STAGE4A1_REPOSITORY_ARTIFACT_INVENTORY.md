# Repository Artifact Inventory

## Git state

- Branch: `main`
- HEAD remains `dc5c792b602c7b476c98d3b6678ae47405d81c37`
- Tracked modifications: 2 files (`Makefile`, `README.md`)
- Untracked files: 1627
- Untracked source categories: upgrade documentation/evidence, formal utilities, RTL, scripts, tests, and testbenches.
- The majority of untracked file count is the preserved Stage 3B virtual environment and evidence, approximately 266 MiB under `docs/upgrade/stage3b`.

## Storage

- `docs/upgrade`: 292 MiB
- `docs/upgrade/stage3b`: 266 MiB, mainly 258 MiB evidence/venv
- `results`: 159 MiB
- `docs/upgrade/stage4a`: 1.1 MiB

## Category

- Engineering source: upgraded RTL, scripts, testbenches, verification model, formal harness/utilities.
- Compact documentation: `docs/upgrade/stage4a_closure` reports and JSON manifests.
- Generated raw evidence: Stage 3B/4A work directories, logs, VCD, witness and SBY worktrees.
- Dependency/toolchain: `docs/upgrade/stage3b/evidence/venv`.
- Temporary output: `/tmp/stage4*` aliases and generated runner output; `/tmp` only.
