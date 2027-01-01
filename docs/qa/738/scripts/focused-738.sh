#!/usr/bin/env bash
# 738 audit: focused checks on the clean audit clone (6070a9f):
# tests/slice_smoke.gd and tools/qa/qa_445_look_cuts_3.gd, headless, exit codes kept.
set -u
CLONE=/c/Users/error/freebuff/build/738-audit/repo
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/738/logs
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV"
echo "FOCUSED738 clone_head=$(git -C "$CLONE" rev-parse HEAD)" > "$EV/focused-summary.txt"
for spec in "slice:res://tests/slice_smoke.gd" "look_cuts_3:res://tools/qa/qa_445_look_cuts_3.gd"; do
  name="${spec%%:*}"
  script="${spec#*:}"
  timeout 300 "$G" --headless --audio-driver Dummy --path "$CLONE/godot" --script "$script" \
    > "$EV/focused-$name.log" 2>&1
  rc=$?
  pass=$(grep -ac '^PASS' "$EV/focused-$name.log")
  fail=$(grep -ac 'ERROR: FAIL' "$EV/focused-$name.log")
  echo "focused $name exit=$rc PASS=$pass FAIL=$fail" >> "$EV/focused-summary.txt"
done
cat "$EV/focused-summary.txt"
