#!/usr/bin/env bash
# Piece 721 probe: Grove keyhole back north + StopTufts rings, stills and measurements.
# Windowed, real GPU, 1280x720 request. Saves stills/logs under docs/qa/721/<tag>/.
# Usage: bash docs/qa/721/scripts/run-721.sh before|after
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-before}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B="/c/Users/error/freebuff/build/721-probe-$TAG"
WB="C:/Users/error/freebuff/build/721-probe-$TAG"
OUT="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/721/$TAG"
L=docs/qa/721/logs
SC="res://../docs/qa/721/scripts"
mkdir -p "$B" "$L" "$OUT"
rm -rf "$B/data"; mkdir -p "$B/data"
export STARLIGHT_QA_721_TAG="$TAG"
export STARLIGHT_QA_GRABBER=0
timeout 560 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_721.gd" -- "$OUT" > "$L/probe-721-$TAG.log" 2>&1
code=$?
{
  echo "probe_721_$TAG exit=$code"
  grep -a "QA721\|^PASS\|^FAIL\|QA probe\|ERROR: FAIL" "$L/probe-721-$TAG.log"
} > "$L/probe-721-$TAG-summary.txt"
echo "exit=$code PASS=$(grep -ac '^PASS' "$L/probe-721-$TAG.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-721-$TAG.log")"
grep -a "QA probe\|QA721 keyhole\|QA721 dress\|QA721 stop_\|QA721 solids" "$L/probe-721-$TAG.log"
