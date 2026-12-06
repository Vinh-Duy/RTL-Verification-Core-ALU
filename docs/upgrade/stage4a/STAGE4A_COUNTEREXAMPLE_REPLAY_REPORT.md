# Stage 4A Counterexample Replay Report

A real reachable sequential negative-control replay was not completed against the production RTL. The induction-fail control produced an induction trace, but induction traces alone do not establish reachability from the reset state.

The replay utility in `formal/counterexample_replay.py` is intended to validate SBY VCD/trace artifacts. Stage 4A did not claim replay success until the utility and at least one reachable control are demonstrated.

The existing Icarus simulation infrastructure is available for replay once a formal witness is extracted. Four-state versus two-state semantics will require explicit X handling and no convenient replacement of unconstrained formal values.
