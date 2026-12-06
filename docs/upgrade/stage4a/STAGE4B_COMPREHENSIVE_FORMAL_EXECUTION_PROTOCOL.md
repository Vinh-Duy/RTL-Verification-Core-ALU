# Stage 4B Comprehensive Formal Execution Protocol

## Dependency order

1. Freeze environment and executable hashes; recover/validate aliases.
2. Validate assumptions, clock/reset sampling, and ghost transaction model.
3. Prove P-family and R-family safety properties.
4. Prove T-family latency and bounded progress, with no unjustified eventuality guarantee.
5. Prove individual arithmetic operations at widths 8, 16, and 32.
6. Prove divider D01-D12 with compositional lemmas.
7. Compose arithmetic/divider guarantees into top-level response correctness.
8. Run negative controls, witness reachability, and counterexample replay.

## Mandatory proof obligations

All P01-P12, R01-R07, T01-T08, A/ADD-A/DIV and D01-D12 obligations remain mandatory. No obligation may be removed because a monolithic proof is expensive.

## Decomposition strategy

- Eliminate no irrelevant logic during arithmetic equivalence unless elaboration records black-box dependencies.
- Separate fast operations from divide state.
- Separate divider initialization, iteration invariants, final response, and reset interruption.
- Use mathematically sufficient wider intermediate arithmetic for divisor/remainder proofs.
- Discharge every assumed lemma in a topological dependency list.

## Engine selection

- Primary bounded engine: SBY `smtbmc z3`.
- Unbounded safety: SBY temporal induction by `smtbmc z3`, only when base and induction obligations pass.
- Combinational equivalence: Yosys SAT, with counterexample replay.
- Cover: SBY cover, with witness replay and status NOT_REACHED_WHERE no witness.

## Resource policy

Use width-specific timeouts, isolated work directories, source and harness hashes, and fail-closed classifier. Stop if assumptions become contradictory, elaboration omits properties, or a production defect is demonstrated. Escalate a demonstrated defect into a separate repair specification without modifying production RTL.
