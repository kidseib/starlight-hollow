#!/bin/bash
# 661: opening-loop busy runs (8 yes burners) at 1200x690, Dummy audio.
# usage: busy-661.sh [tag ...]   (logs append to logs/busy-console.txt)
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/661/logs"
mkdir -p "$L"
touch "$L/busy-console.txt"
TAGS=("$@")
[ ${#TAGS[@]} -eq 0 ] && TAGS=(busy1 busy2)
for TAG in "${TAGS[@]}"; do
  PIDS=()
  for i in $(seq 1 8); do yes > /dev/null & PIDS+=($!); done
  sleep 2
  STARLIGHT_QA_GRABBER=0 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script res://tools/qa/qa_opening_loop.gd > "$L/$TAG.log" 2> "$L/$TAG-stderr.log"
  RC=$?
  for p in "${PIDS[@]:-}"; do [ -n "$p" ] && kill "$p" 2>/dev/null; done
  {
    echo "$TAG exit=$RC $(grep -aE 'check\(s\), [0-9]+ failure|PAYOFF_FRAME' "$L/$TAG.log" | tr -d '\r' | tr '\n' ' ')"
    grep -a "No worksheet instruction is visible at Words\|No worksheet instruction is visible at Grove" "$L/$TAG.log" | tr -d '\r'
    grep -a "WORDS_ARRIVAL" "$L/$TAG.log" | head -1 | cut -c1-330
    grep -a "WORDS_ARRIVAL" "$L/$TAG.log" | grep -a "hold=true" | tail -1 | cut -c1-260
    grep -a "WORDS_ARRIVAL" "$L/$TAG.log" | grep -a "chapter93" | head -1 | cut -c1-330
    echo "stderr=$(stat -c %s "$L/$TAG-stderr.log") bytes"
    grep -a "FAIL\|SCRIPT ERROR" "$L/$TAG-stderr.log" "$L/$TAG.log" | head -4 | tr -d '\r'
  } >> "$L/busy-console.txt" 2>&1
  sleep 3
done
echo "BUSY_DONE $TAG" >> "$L/busy-console.txt"
