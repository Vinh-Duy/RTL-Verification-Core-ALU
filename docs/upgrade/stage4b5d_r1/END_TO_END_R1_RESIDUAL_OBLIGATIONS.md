# Stage 4B.5D-R1 — Residual Obligations

## Required Stage 4B.5D obligations

**None remain open for the requested sampled-model scope.** The 24 standalone ALU obligations, 24 sequential operation premises, composition premises, scoreboard, reset scenario, targeted mutation controls, and evidence reproduction are all represented in the R1 evidence index and bundle.

## Explicit scope limits

- No arbitrary physical asynchronous timing or metastability claim is made. The between-edge reset pulse is digital Icarus validation; reset behavior in the theorem is the sampled/reset model.
- No unconditional eventual external transfer is claimed. Indefinite `resp_ready=0` permits a correct response to remain available indefinitely.
- The end-to-end theorem applies to reset-initialized histories of the supported sampled model and WIDTH values 8, 16, and 32. It is not a theorem for arbitrary uninitialized hardware state or unsupported parameters.
- Randomized scoreboard traces are reproducible validation, not exhaustive enumeration of all transaction histories. Unbounded correctness comes from the composed formal/inductive premises, not simulation coverage.
- R0's 42 invalid proof classifications remain withdrawn. Their archived runner and outputs are preserved for audit only and are excluded from acceptance evidence.

## Deferred work

No deferred work is needed to satisfy Stage 4B.5D-R1. Stage 4C is not started by this result.
