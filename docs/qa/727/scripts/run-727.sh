#!/usr/bin/env bash
# Piece 727 probe: Lantern Hollow open up, before/after counts, stills, walks.
# Windowed, real GPU, 1280x720 request. Saves stills/logs under docs/qa/727/<tag>/.
# Usage: bash docs/qa/727/scripts/run-727.sh before|after
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-before}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B="/c/Users/error/freebuff/build/727-probe-$TAG"
WB="C:/Users/error/freebuff/build/727-probe-$TAG"
OUT="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/727/$TAG"
L=docs/qa/727/logs
SC="res://../docs/qa/727/scripts"
mkdir -p "$B" "$L" "$OUT"
rm -rf "$B/data"; mkdir -p "$B/data"
export STARLIGHT_QA_727_TAG="$TAG"
export STARLIGHT_QA_GRABBER=0
timeout 700 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_727.gd" -- "$OUT" > "$L/probe-727-$TAG.log" 2>&1
code=$?
{
  echo "probe_727_$TAG exit=$code"
  grep -a "QA727\|^PASS\|^FAIL\|QA probe\|ERROR: FAIL" "$L/probe-727-$TAG.log"
} > "$L/probe-727-$TAG-summary.txt"
echo "exit=$code PASS=$(grep -ac '^PASS' "$L/probe-727-$TAG.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-727-$TAG.log")"
grep -aE "QA probe|QA727 window|QA727 spawn|QA727 scatter|QA727 world|QA727 stations|QA727 obs |QA727 obs_reach|QA727 obs_aim|QA727 court|QA727 dress|QA727 targets|QA727 stats|QA727 ground |QA727 ground_family|QA727 solids|QA727 overlap|QA727 walk" "$L/probe-727-$TAG.log"
