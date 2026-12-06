# Stage 4B.5A-R4 Residual Obligations

- WIDTH=32 combined-transition k-induction did not complete; the WIDTH=32 combined BMC passed at depth 36, not full operation coverage.
- Active-state remainder bound R<D, trial width, and range preservation are not yet machine-proven at all three actual widths.
- Exact WIDTH-transition termination and no-early/no-late completion are not discharged for an uninterrupted operation.
- Dividend/quotient representation, Euclidean identity, and Euclidean uniqueness remain composed-theorem dependencies.
- Reset assertions cover reset-to-IDLE and divide-by-zero only; explicit intermediate/final/pending-response reset reachability and recovery remain incomplete.
- Eleven additional mutation sources need completed formal negative-control campaigns; compilation does not constitute a semantic kill.
- Icarus comparison-mutant replay is directed simulation, not exact replay of the formal WIDTH=16/32 witnesses.
