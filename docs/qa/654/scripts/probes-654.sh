#!/bin/bash
# 654: sealed-EXE probes list (scripts/probes.sh) on the 11.117 Desktop copy,
# including qa_356_cove_check (must be 90/0). Scratch: build/654-run/probes;
# evidence: docs/qa/654/logs/probes (probe-runs.txt + every probe log).
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.117
EXE=/c/Users/error/freebuff/build/StarlightHollow-11.117-2026-12-28/StarlightHollow.exe
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
S=/c/Users/error/freebuff/build/654-run
EV="$MAIN/docs/qa/654/logs"
mkdir -p "$EV/probes"
# copy the per-probe logs to the flat logs dir too, for the stamp
bash "$MAIN/scripts/probes.sh" "$EXE" "$G" "$CLONE/godot/tools/qa" "$S/probes" "$EV/probes" > "$EV/probes-console.log" 2>&1
rc=$?
cp "$EV/probes/probe-runs.txt" "$EV/probe-runs.txt" 2>/dev/null
cp "$EV/probes"/*.log "$EV/" 2>/dev/null
echo "probes rc=$rc $(date -u +%H:%M:%S)"
grep -E "qa_356_cove_check|exit=1 " "$EV/probe-runs.txt" 2>/dev/null | head -20
exit "$rc"
