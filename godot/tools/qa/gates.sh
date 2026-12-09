#!/usr/bin/env bash
# The five milestone gates, serialised and self-cleaning.
#
# Usage: tools/qa/gates.sh <log-dir>
#
# - One run at a time: a lock directory makes a second run wait, never overlap.
# - Every run gets its own save base, so a cold chapter 2 cannot inherit a
#   chapter 1 save from an earlier run of this script.
# - Chapter 2's resume pass reuses that same fresh base on purpose.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ENGINE="${GODOT:-$ROOT/../.toolchain/Godot_v4.7.2-stable_win64_console.exe}"
LOG_DIR="${1:-$ROOT/build/qa/gates}"
LOCK="$ROOT/build/qa/.gates.lock"

mkdir -p "$LOG_DIR" "$ROOT/build/qa"
while ! mkdir "$LOCK" 2>/dev/null; do
  echo "another gate run holds $LOCK; waiting"
  sleep 15
done
trap 'rmdir "$LOCK" 2>/dev/null' EXIT

RUN="$(date +%Y%m%d-%H%M%S)-$$"
BASE="user://qa-gates-$RUN"
echo "gates run $RUN base=$BASE"

run() {
  local name="$1" script="$2" out="$3"
  shift 3
  STARLIGHT_QA_GRABBER=0 "$ENGINE" --path "$ROOT" --audio-driver Dummy \
    --resolution 1600x900 --qa-no-focus-pause --script "res://$script" -- "$out" \
    > "$LOG_DIR/$name.log" 2>&1
  local code=$?
  grep -E "QA qa_|OPENING_LOOP:" "$LOG_DIR/$name.log" | tail -2
  echo "$name exit=$code"
}

rm -rf "$LOG_DIR"/ch1 "$LOG_DIR"/ch2 "$LOG_DIR"/ch2r "$LOG_DIR"/route "$LOG_DIR"/walk
run ch1 tools/qa/qa_opening_loop.gd "$ROOT/build/qa/gates/ch1"
STARLIGHT_QA_SAVE_BASE="$BASE" STARLIGHT_QA_KEEP_SAVE=1 \
  run ch2 tools/qa/qa_chapter_two.gd "$ROOT/build/qa/gates/ch2"
STARLIGHT_QA_SAVE_BASE="$BASE" STARLIGHT_QA_KEEP_SAVE=1 STARLIGHT_QA_RESUME=1 \
  run ch2r tools/qa/qa_chapter_two.gd "$ROOT/build/qa/gates/ch2r"
run route tools/qa/qa_meadow_route.gd "$ROOT/build/qa/gates/route"
run walk tools/qa/qa_returns_walk.gd "$ROOT/build/qa/gates/walk"
echo "GATES DONE $RUN"
