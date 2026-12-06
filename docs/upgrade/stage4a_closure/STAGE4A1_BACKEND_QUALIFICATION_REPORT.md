# Backend Qualification Report

## Recovered environment

- Yosys 0.71, git `b4c586fd3`
- Z3 5.4.2
- Icarus 13.0
- SBY front-end executed with conventional aliases in `/tmp/stage4a1-bin`
- Fresh-shell activation script: `formal/activate_stage4a1.sh`

## Qualified

- BMC: true property, reachable multi-cycle false property, and Icarus replay.
- K-induction: positive base and induction pass; negative induction-step-only result retained as UNKNOWN diagnostic.
- Cover: reachable cover witness at depth 8; insufficient depth remains explicitly not reached rather than proven unreachable.
- Yosys SAT: WIDTH=8 non-DIV compatible proof rerun successfully.

## Not yet qualified

- ABC PDR
- Cover unreachable proof
- Verilator
