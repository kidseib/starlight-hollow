#!/bin/bash
# 659: qa_opening_loop (or the pause-hold probe) at 1200x690; optional N `yes`
# CPU burners make the host busy. usage: run-659.sh <tag> [load_n] [script_res_path]
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/659/logs"
TAG="${1:-run}"
N="${2:-0}"
SCRIPT="${3:-res://tools/qa/qa_opening_loop.gd}"
mkdir -p "$L"
PIDS=()
if [ "$N" -gt 0 ]; then
  for i in $(seq 1 "$N"); do yes > /dev/null & PIDS+=($!); done
  echo "load: $N yes processes (${PIDS[*]})" > "$L/$TAG-load.txt"
  sleep 2
fi
STARLIGHT_QA_GRABBER=0 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script "$SCRIPT" > "$L/$TAG.log" 2> "$L/$TAG-stderr.log"
RC=$?
for p in "${PIDS[@]:-}"; do [ -n "$p" ] && kill "$p" 2>/dev/null; done
echo "$TAG exit=$RC load=$N $(grep -aE 'check\(s\), [0-9]+ failure|PAYOFF_FRAME' "$L/$TAG.log" | tr -d '\r' | tr '\n' ' ')"
echo "== words arrival"
grep -a "WORDS_ARRIVAL\|No worksheet instruction is visible at Words\|PAUSE659" "$L/$TAG.log" | tr -d '\r'
echo "== stderr"
grep -a "ERROR: FAIL\|SCRIPT ERROR\|FAIL:" "$L/$TAG-stderr.log" "$L/$TAG.log" | tr -d '\r' | head -10
