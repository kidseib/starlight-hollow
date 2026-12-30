#!/usr/bin/env bash
# Piece 695 runner: the stand notice / ring size measurement, windowed 1280x720.
# Usage: bash docs/qa/695/scripts/run-695.sh <tag>   (tag: before | after)
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
TAG="${1:-cur}"
B=/c/Users/error/freebuff/build/695-$TAG
WB="C:/Users/error/freebuff/build/695-$TAG"
L=docs/qa/695/logs
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/695/scripts"
ST="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/695/stills"
mkdir -p "$B" "$L" "$ST"
rm -rf "$B/data" "$B/out"; mkdir -p "$B/data" "$B/out"
STARLIGHT_QA_695_TAG="$TAG" STARLIGHT_QA_695_STILLS=1 STARLIGHT_QA_695_DIFF="${2:-0}" timeout 420 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "$SC/probe_695_notice.gd" -- "$ST" > "$L/probe-$TAG.log" 2>&1
echo "probe_$TAG exit=$? PASS=$(grep -ac '^PASS' "$L/probe-$TAG.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-$TAG.log")" | tee "$L/probe-$TAG-summary.txt"
grep -a "ROLL695" "$L/probe-$TAG.log" | tee -a "$L/probe-$TAG-summary.txt"
