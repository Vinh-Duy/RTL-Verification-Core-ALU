# Stage 4A Backend Qualification

## Qualified backend

- Engine: SymbiYosys/YoWASP SBY front end using the `smtbmc z3` engine.
- Yosys: 0.71, git `b4c586fd3`.
- Solver: Z3 5.4.2, executable in the retained Stage 3B virtualenv.
- Qualifying proof modes: bounded model checking and k-induction.
- Cover mode: supported, with witness capability, but must be independently interpreted per cover.

## Qualification controls

- BMC positive: combinational XOR design passed depth 5.
- BMC negative: bounded and induction designs below were run independently.
- K-induction positive: `inv_pass` passed base case and temporal induction.
- K-induction negative: `inv_fail` reported induction failure and generated a counterexample trace, while base case passed depth 4. This is not a reachable-DUT result unless replay proves reachability.
- Yosys SAT positive: post-repair WIDTH=8 non-DIV-compatible miter returned `SAT proof finished - no model found: SUCCESS!`.
- Yosys SAT negative: historical pre-repair artifacts and negative-control SAT logs remain preserved; no stale result was used for the Stage 4A positive result.

## Tool limitations

- No Verilator executable.
- No Docker/Podman runtime demonstrated.
- ABC PDR was not operationally demonstrated in this environment.
- YoWASP SBY is operational only with the explicit executable aliases and `z3` solver configuration documented here.
