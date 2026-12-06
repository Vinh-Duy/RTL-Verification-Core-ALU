# Stage 4B.5A-R3 Residual Obligations

- A machine-proven Euclidean invariant is still unresolved: partial remainder `< D`, prefix identity, exact WIDTH termination, and Euclidean uniqueness.
- Reset is directly checked for reset-to-IDLE and divide-by-zero, but reset interruption in intermediate/final/pending-response states is only a residual obligation.
- Transaction-level arbitrary response backpressure is not compositionally proven; the local response payload forwarding is proven by transition BMC/k-induction.
- Full 12-mutant formal SBY sensitivity remains to be expanded; compilation/elaboration was checked and comparison-boundary SBY counterexamples are proven.
- Historical counter-final, dividend-capture and divzero witnesses remain distinguishable historical evidence and are not represented as this R3 operation theorem.
