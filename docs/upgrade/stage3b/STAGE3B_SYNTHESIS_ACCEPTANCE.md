# Stage 3B — Synthesis Acceptance

Using isolated YoWASP Yosys 0.71, standalone parameterized cores and execution units at widths 8, 16, and 32 all elaborated and passed hierarchy/proc/opt/check. No latch was inferred.

Post-repair core logs retain required `$div` and `$mod` cells for standalone DIV/MOD functionality. Execution-unit hierarchy logs contain iterative remainder/quotient logic and do not contain a combinational divider/modulo datapath. Pre/post core synthesis logs are preserved for comparison.

These results are structural simulation/synthesis checks. They are not silicon area or timing PPA claims.
