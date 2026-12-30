#!/usr/bin/env bash
# Piece 695b geometry + lit-hold stills probe. Usage: run-clear.sh [win|hl]
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
MODE="${1:-win}"
B=/c/Users/error/freebuff/build/695b-clear-$MODE
WB="C:/Users/error/freebuff/build/695b-clear-$MODE"
L=docs/qa/695b/logs
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/695b/scripts"
ST="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/695b/stills"
mkdir -p "$B" "$L" "$ST"
rm -rf "$B/data"; mkdir -p "$B/data"
if [ "$MODE" = "win" ]; then
  STARLIGHT_QA_695B_STILLS="$ST" timeout 300 "$G" --audio-driver Dummy --resolution 1280x720 \
    --qa-no-focus-pause --data-root="$WB/data" \
    --path godot --script "$SC/probe_695b_clear.gd" > "$L/probe-clear-windowed.log" 2>&1
  LOG="$L/probe-clear-windowed.log"
else
  STARLIGHT_QA_695B_STILLS="" timeout 300 "$G" --headless --audio-driver Dummy \
    --qa-no-focus-pause --data-root="$WB/data" \
    --path godot --script "$SC/probe_695b_clear.gd" > "$L/probe-clear-headless.log" 2>&1
  LOG="$L/probe-clear-headless.log"
fi
code=$?
echo "probe_clear_$MODE exit=$code PASS=$(grep -ac '^PASS' "$LOG") FAIL=$(grep -ac 'ERROR: FAIL' "$LOG")" | tee "$L/probe-clear-$MODE-summary.txt"
grep -a "CLEAR695B\|QA probe" "$LOG" | tee -a "$L/probe-clear-$MODE-summary.txt"
