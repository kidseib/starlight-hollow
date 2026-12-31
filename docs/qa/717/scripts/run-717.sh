#!/usr/bin/env bash
# Piece 717 probe: Sunbeam Meadow open up, before/after counts, stills, walks.
# Windowed, real GPU, 1280x720 request. Saves stills/logs under docs/qa/717/<tag>/.
# Usage: bash docs/qa/717/scripts/run-717.sh before|after
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-before}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B="/c/Users/error/freebuff/build/717-probe-$TAG"
WB="C:/Users/error/freebuff/build/717-probe-$TAG"
OUT="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/717/$TAG"
L=docs/qa/717/logs
SC="res://../docs/qa/717/scripts"
mkdir -p "$B" "$L" "$OUT"
rm -rf "$B/data"; mkdir -p "$B/data"
export STARLIGHT_QA_717_TAG="$TAG"
export STARLIGHT_QA_GRABBER=0
timeout 560 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_717.gd" -- "$OUT" > "$L/probe-717-$TAG.log" 2>&1
code=$?
{
  echo "probe_717_$TAG exit=$code"
  grep -a "QA717\|^PASS\|^FAIL\|QA probe\|ERROR: FAIL" "$L/probe-717-$TAG.log"
} > "$L/probe-717-$TAG-summary.txt"
echo "exit=$code PASS=$(grep -ac '^PASS' "$L/probe-717-$TAG.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-717-$TAG.log")"
grep -a "QA probe\|QA717 stats\|QA717 open\|QA717 targets\|QA717 dress\|QA717 world\|QA717 pickups\|QA717 overlap\|QA717 ground\|QA717 stops\|QA717 solids" "$L/probe-717-$TAG.log"
