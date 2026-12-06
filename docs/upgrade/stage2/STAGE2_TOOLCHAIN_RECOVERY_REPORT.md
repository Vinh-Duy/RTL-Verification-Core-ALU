# Stage 2 Toolchain Recovery Report

Environment: macOS 13.7.8, x86_64 native Darwin, Homebrew 4.x-compatible package manager.

Available: Icarus Verilog 13.0 and vvp `/usr/local/bin`.

Missing at audit start: Verilator, Yosys, ABC, SymbiYosys, yosys-smtbmc, Z3.

Recovery: Homebrew installation `brew install yosys verilator z3` was started, without sudo and from official formulae. Installation was still compiling dependencies at report creation, so operational smoke tests are BLOCKED rather than inferred from version/package availability.

No tool executable is considered operational until compile/simulate/pass-false-counterexample/synthesis smoke tests complete.

## Recovered tools

- YoWASP Yosys 0.71: PASS synthesis smoke and SAT pass/fail smoke.
- Z3 Python 5.4.2: PASS solver smoke.
- yosys-smtbmc executable package: INSTALLED, but SBY engine smoke returned TOOL_ERROR due SMT solver/popen configuration; not classified PASS.
- Verilator: NOT RECOVERED; native source/build attempt stopped due excessive macOS 13 dependency compilation.
- Native ABC: NOT RECOVERED separately, though Yosys 0.71 includes internal synthesis use.
- SymbiYosys: wrapper installed through YoWASP, but full solver backend did not complete successfully.
