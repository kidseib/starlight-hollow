#!/usr/bin/env bash
# 732 audit: run the audit probe on a tree (main tree for after, temp worktree for before).
# Usage: run-732-probe.sh <tree_root> <state> <mode> <out_log> [window]
set -u
TREE="$1"
STATE="$2"
MODE="$3"
OUT="$4"
WINDOW="${5:-}"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
D=/c/Users/error/AppData/Local/Temp/732audit
cp "$MAIN/docs/qa/732/scripts/probe_732.gd" "$TREE/godot/tools/qa/qa_732_probe.gd" || exit 9
mkdir -p "$D/root-$STATE-$MODE-$WINDOW" "$D/out-$STATE-$MODE-$WINDOW"
TW="C:/Users/error/AppData/Local/Temp/732audit"
export STARLIGHT_QA_732_MODE="$MODE"
export STARLIGHT_QA_732_STATE="$STATE"
if [ "$WINDOW" = "window" ]; then
  STARLIGHT_QA_GRABBER=0 timeout 420 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
    --data-root="$TW/root-$STATE-$MODE-$WINDOW" --qa-out="$TW/out-$STATE-$MODE-$WINDOW" \
    --path "$TREE/godot" --script res://tools/qa/qa_732_probe.gd -- "$TW/out-$STATE-$MODE-$WINDOW" \
    > "$OUT" 2>&1
else
  STARLIGHT_QA_NO_MERGE=1 timeout 420 "$G" --headless --audio-driver Dummy \
    --data-root="$TW/root-$STATE-$MODE-$WINDOW" --qa-out="$TW/out-$STATE-$MODE-$WINDOW" \
    --path "$TREE/godot" --script res://tools/qa/qa_732_probe.gd -- "$TW/out-$STATE-$MODE-$WINDOW" \
    > "$OUT" 2>&1
fi
rc=$?
echo "exit=$rc" >> "$OUT"
exit $rc
