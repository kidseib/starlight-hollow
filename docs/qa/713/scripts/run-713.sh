#!/usr/bin/env bash
# Piece 713 probe: The Singing Falls open up, before/after counts, stills, walks.
# Windowed, real GPU, 1280x720 request. Saves stills/logs under docs/qa/713/<tag>/.
# Usage: bash docs/qa/713/scripts/run-713.sh before|after
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-before}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B="/c/Users/error/freebuff/build/713-probe-$TAG"
WB="C:/Users/error/freebuff/build/713-probe-$TAG"
OUT="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/713/$TAG"
L=docs/qa/713/logs
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/713/scripts"
mkdir -p "$B" "$L" "$OUT"
rm -rf "$B/data"; mkdir -p "$B/data"
export STARLIGHT_QA_713_TAG="$TAG"
export STARLIGHT_QA_GRABBER=0
timeout 560 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_713.gd" -- "$OUT" > "$L/probe-713-$TAG.log" 2>&1
code=$?
{
  echo "probe_713_$TAG exit=$code"
  grep -a "QA713\|^PASS\|^FAIL\|QA probe\|ERROR: FAIL" "$L/probe-713-$TAG.log"
} > "$L/probe-713-$TAG-summary.txt"
echo "exit=$code PASS=$(grep -ac '^PASS' "$L/probe-713-$TAG.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-713-$TAG.log")"
grep -a "QA probe" "$L/probe-713-$TAG.log"
