# Stage 4A Formal Toolchain Recovery

## Environment

- macOS 13.7.8 (Darwin 22.6.0), x86_64 native process, 8 GiB RAM, 233 GiB filesystem.
- Icarus Verilog 13.0 operational.
- YoWASP Yosys 0.71 operational (`b4c586fd3`) from Python package `yowasp-yosys 0.71.0.0.post1285`.
- Z3 5.4.2 operational via Python package and retained virtualenv CLI.
- Verilator unavailable.
- Docker/Podman unavailable.
- Native package manager is Homebrew but no privileged/global install was required.

## Root cause

The previous SBY-style workflow failed in two demonstrable stages:

1. The historical config used `yowasp-yosys-smtbmc` as the SBY engine/solver spelling. This caused `yosys-smtbmc: command not found` after elaboration because the SBY wrapper searches for the conventional executable name.
2. When isolated executable aliases were supplied, SBY reached a second incompatibility: `yowasp-yosys-smtbmc -s yowasp-yosys-smtbmc` attempted to launch an external solver and failed inside `SmtIo` with a missing `popen_vargs` attribute. The YoWASP SMBMC wrapper is not a drop-in external-solver process backend for that invocation.

Using conventional `yosys-smtbmc` aliases plus `-s z3` recovered actual SBY execution. Z3 is the executable solver, while YoWASP Yosys provides elaboration and SMT2 generation.

## Recovered commands

```sh
ln -s <venv>/bin/yowasp-sby /tmp/stage4-bin/sby
ln -s <venv>/bin/yowasp-yosys /tmp/stage4-bin/yosys
ln -s <venv>/bin/yowasp-yosys-smtbmc /tmp/stage4-bin/yosys-smtbmc
ln -s <venv>/bin/z3 /tmp/stage4-bin/z3
PATH=/tmp/stage4-bin:$PATH sby -f <job.sby>
```

This is an isolated local configuration, not a production RTL change.
