#!/usr/bin/env bash
# Piece 695b: same view/size/brightness probe as 695, on the 695b tree.
# Windowed 1280x720 (real host window 1920x1044), fresh data root.
# Usage: bash docs/qa/695b/scripts/run-notice.sh
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B=/c/Users/error/freebuff/build/695b-notice
WB="C:/Users/error/freebuff/build/695b-notice"
L=docs/qa/695b/logs
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/695b/scripts"
ST="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/695b/stills"
mkdir -p "$B" "$L" "$ST"
rm -rf "$B/data"; mkdir -p "$B/data"
STARLIGHT_QA_695_TAG="after" STARLIGHT_QA_695_STILLS=1 STARLIGHT_QA_695_DIFF=0 timeout 420 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_695b_notice.gd" -- "$ST" > "$L/probe-notice.log" 2>&1
echo "probe_notice exit=$? PASS=$(grep -ac '^PASS' "$L/probe-notice.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-notice.log")" | tee "$L/probe-notice-summary.txt"
grep -a "ROLL695" "$L/probe-notice.log" | tee -a "$L/probe-notice-summary.txt"
