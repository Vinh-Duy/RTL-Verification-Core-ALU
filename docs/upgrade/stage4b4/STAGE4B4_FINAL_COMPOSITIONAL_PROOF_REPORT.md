# Stage 4B.4 Final Compositional Proof Report

## Verdict
**CONDITIONAL GO — PARTIAL FORMAL CLOSURE WITH EXPLICIT RESIDUAL OBLIGATIONS**

## Executed closures
- Historical evidence archives for STAGE4B1/2/3 verified by complete SHA-256 match.
- Production fingerprints matched the reported values for `rtl/alu_parametric.sv` and `rtl/execution_unit.sv`.
- A fresh independent Yosys-SAT recheck proved all 24 standalone arithmetic combinations (8/16/32 × 8 opcodes).
- Actual SBY/Z3 BMC depth-40 protocol runs passed at WIDTH=8 and WIDTH=16.
- WIDTH=32 was executed but stopped after 300 seconds and is therefore **RESOURCE_STOP**, not PASS.
- The observed divider copy differs from production only by added exported observation outputs; no control or datapath expression changed.

## Evidence archive
- `/Users/vinhduy/Documents/RTL-Verification-Evidence/STAGE4B4_EVIDENCE_BUNDLE.zip`
- SHA-256: `9a90d60a652da9dd0913c41ba1d52eddd8a362ac678e2184f7e8de4b6389b6ab`
- 85 files, 168803 compressed bytes

## Residual mandatory obligations
The width32 protocol bound, unbounded transaction conservation, sequential multiplication, divider invariant/termination/final correctness, reset/recovery, and end-to-end composition remain unresolved. No comprehensive closure is claimed.
