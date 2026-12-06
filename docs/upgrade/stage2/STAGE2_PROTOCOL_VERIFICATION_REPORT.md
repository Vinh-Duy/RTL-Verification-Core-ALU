# Protocol Verification Report

Independent Icarus transactions were run using three deterministic seeds:

- WIDTH=8: 10,000 accepted transactions, 0 failures.
- WIDTH=16: 10,000 accepted transactions, 0 failures.
- WIDTH=32: 10,000 accepted transactions, 0 failures.

The existing transaction bench also exercised backpressure and reset interruption. Divider replay passed 65,536 exhaustive pairs at WIDTH=8.

This does not prove unbounded protocol liveness or response stability, and no formal proof is claimed. Reset/response race coverage remains dependent on the independent trace scenario matrix; formal readiness will refine the exact proof scope once tools are available.
