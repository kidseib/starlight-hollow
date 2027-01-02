#!/usr/bin/env bash
# 750: run a probe on the main tree or the before archive (probe_750.gd or
# probe_731.gd). The probe is copied into <tree>/godot/tools/qa/ for the run and
# removed afterwards, so the tree stays clean.
# Usage: TREE_ROOT=<tree> run-750-probe.sh <750|731> <state> <mode> <out_log> [window] [nomerge] [still_dir] [tag]
set -u
WHICH="$1"
STATE="$2"
MODE="$3"
OUT="$4"
WINDOW="${5:-}"
NOMERGE="${6:-}"
STILL="${7:-}"
TAG="${8:-$STATE}"
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
TREE="${TREE_ROOT:-$MAIN}"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
unset STARLIGHT_QA_735_MODE STARLIGHT_QA_735_STATE STARLIGHT_QA_731_MODE STARLIGHT_QA_731_STATE STARLIGHT_QA_750_MODE STARLIGHT_QA_750_STATE STARLIGHT_QA_750_TAG
if [ "$WHICH" = "750" ]; then
  SRC="$MAIN/docs/qa/750/scripts/probe_750.gd"
  DST="$TREE/godot/tools/qa/qa_750_probe.gd"
  RES="res://tools/qa/qa_750_probe.gd"
  export STARLIGHT_QA_750_MODE="$MODE"
  export STARLIGHT_QA_750_STATE="$STATE"
  export STARLIGHT_QA_750_TAG="$TAG"
else
  SRC="$MAIN/docs/qa/731/scripts/probe_731.gd"
  DST="$TREE/godot/tools/qa/qa_731_probe.gd"
  RES="res://tools/qa/qa_731_probe.gd"
  export STARLIGHT_QA_731_MODE="$MODE"
  export STARLIGHT_QA_731_STATE="$STATE"
  export STARLIGHT_QA_731_TAG="$TAG"
fi
cp "$SRC" "$DST" || exit 9
D=/c/Users/error/freebuff/build/750-run
mkdir -p "$D/root-$TAG-$WHICH-$MODE-$WINDOW" "$D/out-$TAG-$WHICH-$MODE-$WINDOW"
DW="C:/Users/error/freebuff/build/750-run"
if [ "$NOMERGE" = "nomerge" ]; then
  export STARLIGHT_QA_NO_MERGE=1
else
  unset STARLIGHT_QA_NO_MERGE
fi
echo "PROBE750 which=$WHICH state=$STATE tag=$TAG mode=$MODE window=${WINDOW:-no} merge=${NOMERGE:-on} tree=$TREE" > "$OUT"
if [ "$WINDOW" = "window" ]; then
  if [ -n "$STILL" ]; then
    SW="$(cygpath -w "$STILL")"
  else
    SW="$(cygpath -w "$D/out-$TAG-$WHICH-$MODE-$WINDOW")"
  fi
  STARLIGHT_QA_GRABBER=0 timeout 900 "$G" --audio-driver Dummy --resolution 1280x720 --position 0,0 \
    --rendering-driver d3d12 --qa-no-focus-pause \
    --data-root="$DW/root-$TAG-$WHICH-$MODE-$WINDOW" --qa-out="$DW/out-$TAG-$WHICH-$MODE-$WINDOW" \
    --path "$TREE/godot" --script "$RES" -- "$SW" \
    >> "$OUT" 2>> "$OUT.stderr"
else
  timeout 900 "$G" --headless --audio-driver Dummy \
    --data-root="$DW/root-$TAG-$WHICH-$MODE-$WINDOW" --qa-out="$DW/out-$TAG-$WHICH-$MODE-$WINDOW" \
    --path "$TREE/godot" --script "$RES" -- "$(cygpath -w "$D/out-$TAG-$WHICH-$MODE-$WINDOW")" \
    >> "$OUT" 2>> "$OUT.stderr"
fi
rc=$?
rm -f "$DST" "$DST.uid"
echo "exit=$rc stderr_bytes=$(stat -c %s "$OUT.stderr" 2>/dev/null || echo 0)" >> "$OUT"
exit $rc
