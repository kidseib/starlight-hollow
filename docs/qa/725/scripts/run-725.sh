#!/usr/bin/env bash
# Piece 725 probe: Pebblecount Cove open up + harbour vignette, before/after counts, stills, walks.
# Windowed, real GPU, 1280x720 request. Saves stills/logs under docs/qa/725/<tag>/.
# Usage: bash docs/qa/725/scripts/run-725.sh before|after
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-before}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B="/c/Users/error/freebuff/build/725-probe-$TAG"
WB="C:/Users/error/freebuff/build/725-probe-$TAG"
OUT="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/725/$TAG"
L=docs/qa/725/logs
SC="res://../docs/qa/725/scripts"
mkdir -p "$B" "$L" "$OUT"
rm -rf "$B/data"; mkdir -p "$B/data"
export STARLIGHT_QA_725_TAG="$TAG"
export STARLIGHT_QA_GRABBER=0
timeout 560 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_725.gd" -- "$OUT" > "$L/probe-725-$TAG.log" 2>&1
code=$?
{
  echo "probe_725_$TAG exit=$code"
  grep -a "QA725\|^PASS\|^FAIL\|QA probe\|ERROR: FAIL" "$L/probe-725-$TAG.log"
} > "$L/probe-725-$TAG-summary.txt"
echo "exit=$code PASS=$(grep -ac '^PASS' "$L/probe-725-$TAG.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-725-$TAG.log")"
grep -a "QA probe\|QA725 dress\|QA725 scatter\|QA725 booths\|QA725 harbour\|QA725 world\|QA725 targets\|QA725 stats\|QA725 ground \|QA725 ground_family\|QA725 solids\|QA725 overlap\|QA725 pickups\|QA725 stops\|QA725 harbour_sight" "$L/probe-725-$TAG.log"
