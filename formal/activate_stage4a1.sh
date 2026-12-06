#!/bin/sh
# Activation for the Stage 4A.1 recovered formal toolchain.
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
VENV=${STAGE4A_VENV:-"$REPO_ROOT/docs/upgrade/stage3b/evidence/venv"}
if [ ! -x "$VENV/bin/yowasp-sby" ]; then
  echo "Missing Stage 4A YoWASP SBY environment: $VENV" >&2
  return 1 2>/dev/null || exit 1
fi
export STAGE4A_VENV="$VENV"
export STAGE4A_BINDIR=${STAGE4A_BINDIR:-"${TMPDIR:-/tmp}/stage4a1-bin"}
mkdir -p "$STAGE4A_BINDIR"
ln -sf "$VENV/bin/yowasp-sby" "$STAGE4A_BINDIR/sby"
ln -sf "$VENV/bin/yowasp-yosys" "$STAGE4A_BINDIR/yosys"
ln -sf "$VENV/bin/yowasp-yosys-smtbmc" "$STAGE4A_BINDIR/yosys-smtbmc"
ln -sf "$VENV/bin/yowasp-yosys-witness" "$STAGE4A_BINDIR/yosys-witness"
ln -sf "$VENV/bin/z3" "$STAGE4A_BINDIR/z3"
export PATH="$STAGE4A_BINDIR:$PATH"
command -v sby
command -v yosys
command -v yosys-smtbmc
command -v z3
