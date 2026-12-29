#!/bin/bash
# 657: qa_opening_loop on the dev project at 1200x690, 37 checks. Optional CPU
# load (N `yes` processes) makes the host busy. usage: final-657.sh <tag> [load_n] [capture_dir]
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/657/logs"
TAG="${1:-final}"
N="${2:-0}"
CAP="${3:-}"
mkdir -p "$L"
PIDS=()
if [ "$N" -gt 0 ]; then
  for i in $(seq 1 "$N"); do yes > /dev/null & PIDS+=($!); done
  echo "load: $N yes processes (${PIDS[*]})" > "$L/$TAG-load.txt"
  sleep 2
fi
ARGS=(--path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script res://tools/qa/qa_opening_loop.gd)
if [ -n "$CAP" ]; then ARGS+=(-- "$CAP"); fi
STARLIGHT_QA_GRABBER=0 "$G" "${ARGS[@]}" > "$L/$TAG.log" 2> "$L/$TAG-stderr.log"
RC=$?
for p in "${PIDS[@]:-}"; do [ -n "$p" ] && kill "$p" 2>/dev/null; done
echo "$TAG exit=$RC load=$N $(grep -aE 'check\(s\), [0-9]+ failure|PAYOFF_FRAME' "$L/$TAG.log" | tr -d '\r' | tr '\n' ' ')"
echo "== stderr FAILs"
grep -a "ERROR: FAIL\|SCRIPT ERROR" "$L/$TAG-stderr.log" | tr -d '\r'
echo "== words arrival window"
grep -a "WORDS_ARRIVAL\|No worksheet instruction is visible at Words" "$L/$TAG.log" | tr -d '\r'
