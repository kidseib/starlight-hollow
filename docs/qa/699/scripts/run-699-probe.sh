#!/usr/bin/env bash
# Piece 699 audit probe (windowed, real GPU, stills). Writes logs to docs/qa/699/logs,
# stills to docs/qa/699/stills, data root under C:/Users/error/freebuff/build/699-audit.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B=/c/Users/error/freebuff/build/699-audit
WB="C:/Users/error/freebuff/build/699-audit"
L=docs/qa/699/logs
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/699/scripts"
ST="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/699/stills"
mkdir -p "$B/data" "$L" "$ST"
rm -rf "$B/data"; mkdir -p "$B/data"
export STARLIGHT_QA_699_STILLS="$ST"
timeout 560 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_699_audit.gd" -- "$ST" > "$L/probe-699-windowed.log" 2>&1
code=$?
{
  echo "probe_699_windowed exit=$code"
  grep -a "AUDIT699\|^PASS\|^ERROR: FAIL\|QA probe" "$L/probe-699-windowed.log"
} > "$L/probe-699-summary.txt"
echo "exit=$code PASS=$(grep -ac '^PASS' "$L/probe-699-windowed.log") FAIL=$(grep -ac '^ERROR: FAIL' "$L/probe-699-windowed.log")"
grep -a "QA probe" "$L/probe-699-windowed.log"
