#!/usr/bin/env bash
# Piece 688 smoke (headless unless marked "win" = windowed). One data root per run.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64.exe
B=/c/Users/error/freebuff/build/688-smoke
L=docs/qa/688/logs
mkdir -p "$B" "$L"

run() {
  local name="$1"; shift
  local mode="$1"; shift
  local script="$1"; shift
  local root="/c/Users/error/freebuff/build/688-smoke/$name"
  local wroot="C:/Users/error/freebuff/build/688-smoke/$name"
  rm -rf "$root"; mkdir -p "$root"
  if [ "$mode" = "win" ]; then
    timeout 420 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --data-root="$wroot" "$@" --path godot --script "$script" > "$L/smoke-$name.log" 2>&1
  else
    timeout 420 "$G" --headless --audio-driver Dummy --qa-no-focus-pause --data-root="$wroot" "$@" --path godot --script "$script" > "$L/smoke-$name.log" 2>&1
  fi
  local code=$?
  local pass fail
  pass=$(grep -ac '^PASS' "$L/smoke-$name.log")
  fail=$(grep -ac '^FAIL' "$L/smoke-$name.log")
  echo "$name exit=$code PASS=$pass FAIL=$fail :: $(grep -a 'failure(s)\|checks=\|checks:\|QA qa_\|BUILD170' "$L/smoke-$name.log" | tail -1 | cut -c1-120)" >> "$L/smoke-summary.txt"
}

HALF="${1:-a}"
if [ "$HALF" = "a" ]; then
  : > "$L/smoke-summary.txt"
  run boot_hl hl res://world/qa_170_build.gd --qa-build-170
  run boot_win win res://world/qa_170_build.gd --qa-build-170
  run third_hl hl res://tools/qa/qa_third_person.gd
  run island_hours hl res://tests/island_hours_smoke.gd
  run movement hl res://tests/movement_smoke.gd
  run movement_feel hl res://tests/movement_feel_smoke.gd
  run pad_arc hl res://tools/qa/qa_pad_arc.gd
  run touch_arc hl res://tools/qa/qa_touch_arc.gd
  echo DONE_A >> "$L/smoke-summary.txt"
else
  run first_five win res://world/qa_first_five.gd
  run third_win win res://tools/qa/qa_third_person.gd
  run collision hl res://tests/collision_smoke.gd
  run collision_audit hl res://tests/collision_audit.gd
  run reachability hl res://tools/qa/qa_327_reach.gd
  run finds win res://tools/qa/qa_238_secrets.gd
  run ground_sites hl res://tools/qa/qa_ground_sites.gd
  echo DONE_B >> "$L/smoke-summary.txt"
fi
