#!/usr/bin/env bash
# Piece 703 probe: stand lit hoop night look before/after. Windowed, real GPU,
# D3D12, 1280x720 request (1920x1044 capture at 150% DPI). Saves stills and a
# log for the tag given (before | after) under docs/qa/703/<tag>/ and logs/.
# Usage: bash docs/qa/703/scripts/run-703.sh before|after
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-before}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B="/c/Users/error/freebuff/build/703-probe-$TAG"
WB="C:/Users/error/freebuff/build/703-probe-$TAG"
OUT="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/703/$TAG"
L=docs/qa/703/logs
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/703/scripts"
mkdir -p "$B" "$L" "$OUT"
rm -rf "$B/data"; mkdir -p "$B/data"
export STARLIGHT_QA_703_TAG="$TAG"
timeout 560 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_703.gd" -- "$OUT" > "$L/probe-703-$TAG.log" 2>&1
code=$?
{
  echo "probe_703_$TAG exit=$code"
  grep -a "QA703\|^PASS\|^ERROR: FAIL\|QA probe" "$L/probe-703-$TAG.log"
} > "$L/probe-703-$TAG-summary.txt"
echo "exit=$code PASS=$(grep -ac '^PASS' "$L/probe-703-$TAG.log") FAIL=$(grep -ac '^ERROR: FAIL' "$L/probe-703-$TAG.log")"
grep -a "QA probe" "$L/probe-703-$TAG.log"
