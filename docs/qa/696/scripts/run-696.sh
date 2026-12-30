#!/usr/bin/env bash
# Piece 696 audit runner: windowed 1280x720 (real host window 1920x1044), fresh
# data root under build/696-audit, stills + log under docs/qa/696/.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B=/c/Users/error/freebuff/build/696-audit
WB="C:/Users/error/freebuff/build/696-audit"
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/696/scripts"
ST="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/696/stills"
L=docs/qa/696/logs
mkdir -p "$B/data" "$ST" "$L"
rm -rf "$B/data"; mkdir -p "$B/data"
STARLIGHT_QA_696_STILLS="$ST" timeout 420 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" --path godot \
  --script "$SC/probe_696_audit.gd" > "$L/probe-696.log" 2>&1
echo "probe_696 exit=$? PASS=$(grep -ac '^PASS' "$L/probe-696.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-696.log")"
grep -a "AUD696\|START_WINDOW\|error(s)\|ERROR: FAIL\|SCRIPT ERROR\|check(s)" "$L/probe-696.log" | tr -d '\r'
