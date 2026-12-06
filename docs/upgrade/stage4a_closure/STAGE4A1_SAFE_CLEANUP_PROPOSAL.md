# Safe Cleanup Proposal

No deletion or movement was performed.

## Preservation

- Preserve all production RTL and historical evidence ZIPs.
- Preserve `docs/upgrade/stage3b/evidence/venv` for exact historical provenance unless a separate owner-approved migration occurs.
- Preserve every SBY work directory and witness referenced by a report.
- Do not add broad ignore rules such as `*.vvp`, `*.log`, or `docs/upgrade/` that could hide source/configuration changes.

## Proposed future cleanup, owner approval required

- Move large raw Stage 3B evidence from source-controlled/untracked workspace paths to external evidence storage, using a narrowly scoped migration script.
- Add specific ignores for `**/venv/`, `**/test/`, `**/work*/`, `*.vvp`, and `*.pyc` only if the repository decides these are generated products.
- Keep production RTL, harness `.sv`, `.sby`, `.py`, compact reports, and JSON manifests tracked.
- Remove only `/tmp/stage4*` aliases and caches after the external archive is verified.
