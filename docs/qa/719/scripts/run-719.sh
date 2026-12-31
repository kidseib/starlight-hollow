#!/usr/bin/env bash
# Piece 719 probe: Whispering Grove (Letterleaf Grove) open up, before/after counts, stills, walks.
# Windowed, real GPU, 1280x720 request. Saves stills/logs under docs/qa/719/<tag>/.
# Usage: bash docs/qa/719/scripts/run-719.sh before|after
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-before}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B="/c/Users/error/freebuff/build/719-probe-$TAG"
WB="C:/Users/error/freebuff/build/719-probe-$TAG"
OUT="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/719/$TAG"
L=docs/qa/719/logs
SC="res://../docs/qa/719/scripts"
mkdir -p "$B" "$L" "$OUT"
rm -rf "$B/data"; mkdir -p "$B/data"
export STARLIGHT_QA_719_TAG="$TAG"
export STARLIGHT_QA_GRABBER=0
timeout 560 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_719.gd" -- "$OUT" > "$L/probe-719-$TAG.log" 2>&1
code=$?
{
  echo "probe_719_$TAG exit=$code"
  grep -a "QA719\|^PASS\|^FAIL\|QA probe\|ERROR: FAIL" "$L/probe-719-$TAG.log"
} > "$L/probe-719-$TAG-summary.txt"
echo "exit=$code PASS=$(grep -ac '^PASS' "$L/probe-719-$TAG.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-719-$TAG.log")"
grep -a "QA probe\|QA719 stats\|QA719 targets\|QA719 dress\|QA719 grove_story\|QA719 world\|QA719 pickups\|QA719 overlap\|QA719 ground\|QA719 stops\|QA719 solids\|QA719 near" "$L/probe-719-$TAG.log"
