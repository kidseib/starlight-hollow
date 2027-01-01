#!/usr/bin/env bash
# 736 audit: run a probe on the clean audit clone (736 / 735 / 731). The probe
# is copied into the clone's godot/tools/qa/ for the run and removed afterwards.
# Usage: run-736-probe.sh <736|735|731> <state> <mode> <out_log> [window] [nomerge] [still_dir]
set -u
WHICH="$1"
STATE="$2"
MODE="$3"
OUT="$4"
WINDOW="${5:-}"
NOMERGE="${6:-}"
STILL="${7:-}"
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
TREE="${TREE_ROOT:-/c/Users/error/freebuff/build/736-audit/repo}"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
unset STARLIGHT_QA_735_MODE STARLIGHT_QA_735_STATE STARLIGHT_QA_731_MODE STARLIGHT_QA_731_STATE STARLIGHT_QA_736_MODE
if [ "$WHICH" = "736" ]; then
  SRC="$MAIN/docs/qa/736/scripts/probe_736.gd"
  DST="$TREE/godot/tools/qa/qa_736_probe.gd"
  RES="res://tools/qa/qa_736_probe.gd"
  export STARLIGHT_QA_736_MODE="$MODE"
elif [ "$WHICH" = "735" ]; then
  SRC="$MAIN/docs/qa/735/scripts/probe_735.gd"
  DST="$TREE/godot/tools/qa/qa_735_probe.gd"
  RES="res://tools/qa/qa_735_probe.gd"
  export STARLIGHT_QA_735_MODE="$MODE"
  export STARLIGHT_QA_735_STATE="$STATE"
else
  SRC="$MAIN/docs/qa/731/scripts/probe_731.gd"
  DST="$TREE/godot/tools/qa/qa_731_probe.gd"
  RES="res://tools/qa/qa_731_probe.gd"
  export STARLIGHT_QA_731_MODE="$MODE"
  export STARLIGHT_QA_731_STATE="$STATE"
fi
cp "$SRC" "$DST" || exit 9
D=/c/Users/error/freebuff/build/736-audit/run
mkdir -p "$D/root-$STATE-$WHICH-$MODE-$WINDOW" "$D/out-$STATE-$WHICH-$MODE-$WINDOW"
DW="C:/Users/error/freebuff/build/736-audit/run"
if [ "$NOMERGE" = "nomerge" ]; then
  export STARLIGHT_QA_NO_MERGE=1
else
  unset STARLIGHT_QA_NO_MERGE
fi
echo "PROBE736 which=$WHICH state=$STATE mode=$MODE window=${WINDOW:-no} merge=${NOMERGE:-on} clone_head=$(git -C "$TREE" rev-parse HEAD)" > "$OUT"
if [ "$WINDOW" = "window" ]; then
  if [ -n "$STILL" ]; then
    SW="$(cygpath -w "$STILL")"
  else
    SW="$(cygpath -w "$D/out-$STATE-$WHICH-$MODE-$WINDOW")"
  fi
  STARLIGHT_QA_GRABBER=0 timeout 500 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
    --data-root="$DW/root-$STATE-$WHICH-$MODE-$WINDOW" --qa-out="$DW/out-$STATE-$WHICH-$MODE-$WINDOW" \
    --path "$TREE/godot" --script "$RES" -- "$SW" \
    >> "$OUT" 2>&1
else
  timeout 500 "$G" --headless --audio-driver Dummy \
    --data-root="$DW/root-$STATE-$WHICH-$MODE-$WINDOW" --qa-out="$DW/out-$STATE-$WHICH-$MODE-$WINDOW" \
    --path "$TREE/godot" --script "$RES" -- "$(cygpath -w "$D/out-$STATE-$WHICH-$MODE-$WINDOW")" \
    >> "$OUT" 2>&1
fi
rc=$?
rm -f "$DST" "$DST.uid"
echo "exit=$rc" >> "$OUT"
exit $rc
