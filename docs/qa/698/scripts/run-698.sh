#!/usr/bin/env bash
# Piece 698 geometry + views probe. Usage: run-698.sh [win|hl] [before|after]
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
MODE="${1:-win}"
TAG="${2:-after}"
B=/c/Users/error/freebuff/build/698-$TAG-$MODE
WB="C:/Users/error/freebuff/build/698-$TAG-$MODE"
L=docs/qa/698/logs
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/698/scripts"
ST="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/698/stills"
OUT="$ST"
mkdir -p "$B" "$OUT" "$L" "$ST"
rm -rf "$B/data"; mkdir -p "$B/data"
if [ "$TAG" = "before" ]; then OUT="C:/Users/error/freebuff/build/698-before-out"; mkdir -p "$OUT"; fi
if [ "$MODE" = "hl" ]; then OUT="C:/Users/error/freebuff/build/698-hl-out"; mkdir -p "$OUT"; fi
if [ "$MODE" = "win" ]; then
  timeout 900 "$G" --audio-driver Dummy --resolution 1280x720 \
    --qa-no-focus-pause --data-root="$WB/data" \
    --path godot --script "$SC/probe_698_stand.gd" -- "$OUT" > "$L/probe-$TAG-windowed.log" 2>&1
  LOG="$L/probe-$TAG-windowed.log"
else
  timeout 600 "$G" --headless --audio-driver Dummy \
    --qa-no-focus-pause --data-root="$WB/data" \
    --path godot --script "$SC/probe_698_stand.gd" -- "$OUT" > "$L/probe-$TAG-headless.log" 2>&1
  LOG="$L/probe-$TAG-headless.log"
fi
code=$?
echo "probe_698_${TAG}_${MODE} exit=$code PASS=$(grep -ac '^PASS' "$LOG") FAIL=$(grep -ac 'ERROR: FAIL' "$LOG")" > "$L/probe-$TAG-$MODE-summary.txt"
grep -a "R698\|QA probe" "$LOG" >> "$L/probe-$TAG-$MODE-summary.txt"
