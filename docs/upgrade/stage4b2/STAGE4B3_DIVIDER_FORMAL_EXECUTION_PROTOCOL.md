# Stage 4B.3 Divider Formal Execution Protocol

Stage 4B.3 must prove the iterative nonzero restoring-divider implementation, not merely the standalone combinational DIV operator.

Required obligations: initialization, iteration-counter bounds, trial/remainder widths, quotient/remainder updates, invariant preservation `N_prefix=Q*D+R`, finalization, reset interruption, and public quotient/remainder response relation. Use WIDTH=8 first, then 16/32 decomposed lemmas. Do not claim success from bounded checks or simulation alone.
