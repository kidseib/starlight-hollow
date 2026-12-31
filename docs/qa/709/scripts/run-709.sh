#!/usr/bin/env bash
# Piece 709 probe: The Whispering Words before/after counts, stills and walks.
# Windowed, real GPU, 1280x720 request. Saves stills/logs under docs/qa/709/<tag>/.
# Usage: bash docs/qa/709/scripts/run-709.sh before|after
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-before}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B="/c/Users/error/freebuff/build/709-probe-$TAG"
WB="C:/Users/error/freebuff/build/709-probe-$TAG"
OUT="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/709/$TAG"
L=docs/qa/709/logs
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/709/scripts"
mkdir -p "$B" "$L" "$OUT"
rm -rf "$B/data"; mkdir -p "$B/data"
export STARLIGHT_QA_709_TAG="$TAG"
export STARLIGHT_QA_GRABBER=0
timeout 560 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_709.gd" -- "$OUT" > "$L/probe-709-$TAG.log" 2>&1
code=$?
{
  echo "probe_709_$TAG exit=$code"
  grep -a "QA709\|^PASS\|^FAIL\|QA probe\|ERROR: FAIL" "$L/probe-709-$TAG.log"
} > "$L/probe-709-$TAG-summary.txt"
echo "exit=$code PASS=$(grep -ac '^PASS' "$L/probe-709-$TAG.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-709-$TAG.log")"
grep -a "QA probe" "$L/probe-709-$TAG.log"
