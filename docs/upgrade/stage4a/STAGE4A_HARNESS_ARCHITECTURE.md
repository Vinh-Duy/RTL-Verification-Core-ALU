# Stage 4A Formal Harness Architecture

The Stage 4A harness is intentionally verification-only:

- `formal/execution_unit/harnesses/`: bounded and eventual response/protocol harnesses.
- `formal/execution_unit/configs/`: isolated SBY configs.
- `formal/execution_unit/qualification/`: unrelated positive/negative qualification designs.
- `formal/execution_unit/negative_controls/`: deliberately defective verification-only variants.
- `formal/proof_runner.py`: fail-closed result classifier.

The production RTL is read directly by the harness. It is not copied or replaced for the pilot. Clock/reset, width, and interface ports are carried directly into the harness. Elaboration succeeded for WIDTH=8 and the bounded execution pilot reached depth 39.

No ghost transaction model is claimed complete by Stage 4A. Its required architecture is specified in `STAGE4B_COMPREHENSIVE_FORMAL_EXECUTION_PROTOCOL.md` rather than inferred from this pilot.
