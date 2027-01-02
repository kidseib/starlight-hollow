#!/usr/bin/env bash
# 752: run qa_roll_stand on a tree (main or the before archive) the same way
# the suite runs its windowed entry, and save the log. Run alone (GPU).
# Usage: TREE_ROOT=<tree> roll-752.sh <tag:before|after> <runs>
set -u
TAG="$1"
RUNS="${2:-3}"
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
TREE="${TREE_ROOT:-$MAIN}"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/752/logs"
export STARLIGHT_QA_GRABBER=0
for i in $(seq 1 "$RUNS"); do
  OUT="$EV/roll-stand-$TAG-$i.log"
  timeout 900 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
    --path "$TREE/godot" --script res://tools/qa/qa_roll_stand.gd > "$OUT" 2>&1
  rc=$?
  echo "ROLL752 tag=$TAG run=$i exit=$rc $(grep -a 'COST688 frames_seat' "$OUT" | tail -1)"
  grep -a '^QA qa_roll_stand' "$OUT" | tail -1
done
