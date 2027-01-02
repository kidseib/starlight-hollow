#!/usr/bin/env bash
# Piece 751 probe: Pattern Peaks crystal reach, tree solidity, lane walk and
# noon stills. Windowed D3D12 on the real GPU, same flags as 750's windowed
# probe (--resolution 1280x720 --position 0,0 --rendering-driver d3d12).
# Usage: bash docs/qa/751/scripts/run-751.sh before|after
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-before}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B="/c/Users/error/freebuff/build/751-probe-$TAG"
WB="C:/Users/error/freebuff/build/751-probe-$TAG"
OUT="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/751"
L=docs/qa/751/logs
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/751/scripts"
mkdir -p "$B/data" "$B/out" "$L" "$OUT"
rm -rf "$B/data"; mkdir -p "$B/data"
export STARLIGHT_QA_751_TAG="$TAG"
export STARLIGHT_QA_GRABBER=0
timeout 700 "$G" --audio-driver Dummy --resolution 1280x720 --position 0,0 \
  --rendering-driver d3d12 --qa-no-focus-pause \
  --data-root="$WB/data" --qa-out="$WB/out" \
  --path godot --script "$SC/probe_751.gd" -- "$OUT" > "$L/probe-751-$TAG.log" 2> "$L/probe-751-$TAG-stderr.log"
code=$?
{
  echo "probe_751_$TAG exit=$code stderr_bytes=$(stat -c %s "$L/probe-751-$TAG-stderr.log")"
  grep -a "QA751\|^PASS\|^ERROR: FAIL\|QA probe" "$L/probe-751-$TAG.log"
} > "$L/probe-751-$TAG-summary.txt"
echo "exit=$code PASS=$(grep -ac '^PASS' "$L/probe-751-$TAG.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-751-$TAG.log")"
grep -a "QA751 window\|QA751 reach\|QA751 tree_target\|QA751 treewalk\|QA751 lanewalk\|QA751 straightlane\|QA751 width\|QA751 acrosslane\|QA751 counts\|QA751 overlap\|QA751 block\|QA751 cand\|QA751 ground\|QA751 stats\|QA751 crystal idx\|QA751 tree near\|QA751 still\|QA probe" "$L/probe-751-$TAG.log"
