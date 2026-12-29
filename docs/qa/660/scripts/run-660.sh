#!/bin/bash
# 660: plinth stills and frame meter at 1200x690 in Words at the ending's dusk
# light. usage: run-660.sh <tag> <out-stills-dir>
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/660/logs"
TAG="${1:-run}"
OUT="${2:-$ROOT/docs/qa/660/stills/$TAG}"
mkdir -p "$L" "$OUT"
STARLIGHT_QA_GRABBER=0 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script "C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/660/scripts/qa_660_plinth.gd" -- "$(cygpath -w "$OUT")" > "$L/$TAG.log" 2> "$L/$TAG-stderr.log"
RC=$?
echo "$TAG exit=$RC $(grep -aE 'check\(s\), [0-9]+ failure|PLINTH660 out|FRAME660' "$L/$TAG.log" | tr -d '\r' | tr '\n' ' ')"
echo "== plinth"
grep -a "PLINTH660\|POSE660\|FRAME660\|PASS:\|FAIL:" "$L/$TAG.log" | tr -d '\r'
echo "== stderr"
grep -a "ERROR: FAIL\|SCRIPT ERROR\|FAIL:" "$L/$TAG-stderr.log" | tr -d '\r' | head -10
