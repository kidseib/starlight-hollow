#!/usr/bin/env bash
# 738 audit: run a probe on the clean audit clone (after 6070a9f, before 5ca9952)
# or the main repo. The probe is copied into <tree>/godot/tools/qa/ for the run
# and removed afterwards, so the tree stays clean.
# Usage: TREE_ROOT=<tree> run-738-probe.sh <738|731|735> <state> <mode> <out_log> [window] [nomerge] [still_dir]
set -u
WHICH="$1"
STATE="$2"
MODE="$3"
OUT="$4"
WINDOW="${5:-}"
NOMERGE="${6:-}"
STILL="${7:-}"
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
TREE="${TREE_ROOT:-/c/Users/error/freebuff/build/738-audit/repo}"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
unset STARLIGHT_QA_735_MODE STARLIGHT_QA_735_STATE STARLIGHT_QA_731_MODE STARLIGHT_QA_731_STATE STARLIGHT_QA_738_MODE STARLIGHT_QA_738_STATE
if [ "$WHICH" = "738" ]; then
  SRC="$MAIN/docs/qa/738/scripts/probe_738.gd"
  DST="$TREE/godot/tools/qa/qa_738_probe.gd"
  RES="res://tools/qa/qa_738_probe.gd"
  export STARLIGHT_QA_738_MODE="$MODE"
  export STARLIGHT_QA_738_STATE="$STATE"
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
D=/c/Users/error/freebuff/build/738-audit/run
mkdir -p "$D/root-$STATE-$WHICH-$MODE-$WINDOW" "$D/out-$STATE-$WHICH-$MODE-$WINDOW"
DW="C:/Users/error/freebuff/build/738-audit/run"
if [ "$NOMERGE" = "nomerge" ]; then
  export STARLIGHT_QA_NO_MERGE=1
else
  unset STARLIGHT_QA_NO_MERGE
fi
echo "PROBE738 which=$WHICH state=$STATE mode=$MODE window=${WINDOW:-no} merge=${NOMERGE:-on} tree=$TREE head=$(git -C "$TREE" rev-parse --short HEAD 2>/dev/null)" > "$OUT"
if [ "$WINDOW" = "window" ]; then
  if [ -n "$STILL" ]; then
    SW="$(cygpath -w "$STILL")"
  else
    SW="$(cygpath -w "$D/out-$STATE-$WHICH-$MODE-$WINDOW")"
  fi
  STARLIGHT_QA_GRABBER=0 timeout 900 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
    --data-root="$DW/root-$STATE-$WHICH-$MODE-$WINDOW" --qa-out="$DW/out-$STATE-$WHICH-$MODE-$WINDOW" \
    --path "$TREE/godot" --script "$RES" -- "$SW" \
    >> "$OUT" 2>&1
else
  timeout 900 "$G" --headless --audio-driver Dummy \
    --data-root="$DW/root-$STATE-$WHICH-$MODE-$WINDOW" --qa-out="$DW/out-$STATE-$WHICH-$MODE-$WINDOW" \
    --path "$TREE/godot" --script "$RES" -- "$(cygpath -w "$D/out-$STATE-$WHICH-$MODE-$WINDOW")" \
    >> "$OUT" 2>&1
fi
rc=$?
rm -f "$DST" "$DST.uid"
echo "exit=$rc" >> "$OUT"
exit $rc
