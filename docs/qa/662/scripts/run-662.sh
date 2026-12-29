#!/bin/bash
# 662: opening loop at 1200x690, Dummy audio, optional forced long Words travel frame.
# usage: run-662.sh <tag> [stall_ms] [burners]
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/662/logs"
TAG=$1
STALL=${2:-0}
BURN=${3:-0}
mkdir -p "$L" /c/Users/error/freebuff/build/662-$TAG/data
rm -rf /c/Users/error/freebuff/build/662-$TAG
mkdir -p /c/Users/error/freebuff/build/662-$TAG/data
PIDS=()
for i in $(seq 1 "$BURN"); do yes > /dev/null & PIDS+=($!); done
STARLIGHT_QA_GRABBER=0 STARLIGHT_QA_ARRIVAL_STALL_MS=$STALL STARLIGHT_QA_STORY_TRACE=1 \
  timeout 320 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed \
  --rendering-driver d3d12 --resolution 1200x690 --position 0,0 \
  --data-root="$(cygpath -w /c/Users/error/freebuff/build/662-$TAG/data)" \
  --script res://tools/qa/qa_opening_loop.gd > "$L/$TAG.log" 2> "$L/$TAG-stderr.log"
RC=$?
for p in "${PIDS[@]:-}"; do [ -n "$p" ] && kill "$p" 2>/dev/null; done
echo "$TAG stall=$STALL exit=$RC stderr=$(stat -c %s "$L/$TAG-stderr.log") $(grep -aE 'check\(s\), [0-9]+ failure|PAYOFF_FRAME' "$L/$TAG.log" | tr -d '\r' | tr '\n' ' ')"
grep -a "WORDS_ARRIVAL_STALL|WORDS_FARWARM|SKY_WARM|STORY_INTRO|No worksheet\|SKY_WARM\|STORY_INTRO\|No worksheet instruction is visible at Words" "$L/$TAG.log" | tr -d '\r' | cut -c1-300
grep -a "WORDS_ARRIVAL" "$L/$TAG.log" | head -1 | tr -d '\r' | cut -c1-330
grep -a "WORDS_ARRIVAL" "$L/$TAG.log" | grep -a "hold=true" | tail -1 | tr -d '\r' | cut -c1-330
grep -a "WORDS_ARRIVAL" "$L/$TAG.log" | grep -a "voice_clip=chapter93-story-guide" | grep -a "voice_playing=true" | head -1 | tr -d '\r' | cut -c1-330
grep -a "^FAIL\|SCRIPT ERROR" "$L/$TAG.log" "$L/$TAG-stderr.log" | head -4 | tr -d '\r'
