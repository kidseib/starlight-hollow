#!/usr/bin/env bash
# Piece 697 audit: own probe only (headless + windowed with stills).
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
L=docs/qa/697/logs
ROOT=/c/Users/error/freebuff/build/697-audit
WR="C:/Users/error/freebuff/build/697-audit"
ST="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/697/stills"
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/697/scripts"
mkdir -p "$L" "$ST" "$ROOT"
rm -rf "$ROOT"/p_hl "$ROOT"/p_win; mkdir -p "$ROOT"/p_hl "$ROOT"/p_win

STARLIGHT_QA_697_STILLS="" timeout 240 "$G" --headless --audio-driver Dummy \
  --qa-no-focus-pause --data-root="$WR/p_hl/data" \
  --path godot --script "$SC/probe_697_audit.gd" > "$L/probe-697-headless.log" 2>&1
echo "probe697_hl exit=$? PASS=$(grep -ac '^PASS' "$L/probe-697-headless.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-697-headless.log")" > "$L/summary.txt"
grep -a 'AUDIT697\|QA probe' "$L/probe-697-headless.log" >> "$L/summary.txt"

STARLIGHT_QA_697_STILLS="$ST" timeout 300 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WR/p_win/data" \
  --path godot --script "$SC/probe_697_audit.gd" > "$L/probe-697-windowed.log" 2>&1
echo "probe697_win exit=$? PASS=$(grep -ac '^PASS' "$L/probe-697-windowed.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-697-windowed.log")" >> "$L/summary.txt"
grep -a 'AUDIT697\|QA probe' "$L/probe-697-windowed.log" >> "$L/summary.txt"
echo PROBE697_DONE >> "$L/summary.txt"
