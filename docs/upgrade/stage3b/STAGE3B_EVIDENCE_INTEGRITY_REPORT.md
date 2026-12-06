# Stage 3B — Evidence Integrity Report

## Repository state

Initial/final status retained the same pre-existing modifications. No production RTL or historical evidence was overwritten. The current branch/HEAD was `main` / `dc5c792` at the start.

## Historical bundles

- Stage 2 SHA-256: `47f98499e4284e8f9743738213423c9b2abd662697b06e4bd1114f242a880873` — matches.
- Stage 3A SHA-256: `9b74fde033c0da29b5eb5094ac614f1c58a0894e1f3c3052989c8ea666756ad5` — matches.
- Preserved pre-repair RTL: `f99e53c6a6a5418bb89fe864b147e300666ae9d765a5cdf2ff59f6d9f83630ea` — matches.
- Post-repair RTL: `48d8b149d3aadac90d1b36578c70f140014e3275af0c2b0ddffb9423303b8a26` — matches.
- Execution unit: `794d2b735a26b4048b9577313578f4824ea411c1bce6599ea1a262bc7ba241a0` — matches.

## Source-truth conclusions

Historical bundle hashes and the pre/post snapshots are intact. Independent vectors, logs, and reports were written only under `docs/upgrade/stage3b/` or normal result directories.
