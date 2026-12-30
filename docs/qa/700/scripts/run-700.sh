#!/usr/bin/env bash
# Piece 700 default-arrival probe. Usage: run-700.sh [before|after]
# before: tree still at (8.80, 26.00), measures the before column + candidate sides.
# after: tree moved in source, measures the after column and checks collider/counts.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
TAG="${1:-before}"
B=/c/Users/error/freebuff/build/700-$TAG
WB="C:/Users/error/freebuff/build/700-$TAG"
L=docs/qa/700/logs
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/700/scripts"
ST="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/700/stills"
mkdir -p "$B" "$L" "$ST"
rm -rf "$B/data"; mkdir -p "$B/data"
export R700_EXPECT_MOVED=0
if [ "$TAG" = "after" ]; then
  OUT="$ST"; export R700_EXPECT_MOVED=1
else
  OUT="C:/Users/error/freebuff/build/700-before-stills"; mkdir -p "$OUT"
fi
timeout 560 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_700_arrival.gd" -- "$OUT" > "$L/probe-$TAG-windowed.log" 2>&1
code=$?
{
  echo "probe_700_$TAG exit=$code"
  grep -a "R700\|^PASS\|^ERROR: FAIL\|QA probe" "$L/probe-$TAG-windowed.log"
} > "$L/probe-$TAG-summary.txt"
echo "exit=$code PASS=$(grep -ac '^PASS' "$L/probe-$TAG-windowed.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-$TAG-windowed.log")"
grep -a "QA probe" "$L/probe-$TAG-windowed.log"
