# Stage 4A Final Verdict

## Verdict: CONDITIONAL GO — LIMITED FORMAL EXECUTION AUTHORIZED

Stage 4A recovered and qualified an operational sequential formal backend for bounded model checking and k-induction using Yosys 0.71 and Z3 5.4.2. Positive BMC, positive and negative k-induction, post-repair WIDTH=8 Yosys SAT, and a bounded WIDTH=8 execution-unit pilot are valid evidence.

Comprehensive Stage 4B execution is not authorized because cover witnesses, complete ghost transaction modeling, WIDTH=16/32 production pilots, production negative-control mutations, and reachable counterexample replay remain incomplete. Verilator also remains unavailable.

No production RTL defect was demonstrated and no production RTL was modified during Stage 4A.
