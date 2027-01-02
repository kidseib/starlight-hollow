#!/usr/bin/env bash
# 750: focused checks on this tree: the slice smoke and qa_445_look_cuts_3,
# the same two entries the 737 record ran as its focused slice.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/750/logs"
B=/c/Users/error/freebuff/build/750-focused
WB=C:/Users/error/freebuff/build/750-focused
mkdir -p "$EV" "$B/root" "$B/out"
export STARLIGHT_QA_GRABBER=0
timeout 700 "$G" --headless --audio-driver Dummy \
  --data-root="$WB/root" --qa-out="$WB/out" --path "$MAIN/godot" \
  --script "res://tests/slice_smoke.gd" > "$EV/focused-slice.log" 2>&1
echo "slice exit=$? PASS=$(grep -ac '^PASS' "$EV/focused-slice.log") FAIL=$(grep -ac 'ERROR: FAIL' "$EV/focused-slice.log")"
rm -rf "$B/root" "$B/out"; mkdir -p "$B/root" "$B/out"
timeout 700 "$G" --headless --audio-driver Dummy \
  --data-root="$WB/root" --qa-out="$WB/out" --path "$MAIN/godot" \
  --script "res://tools/qa/qa_445_look_cuts_3.gd" > "$EV/focused-look_cuts_3.log" 2>&1
echo "look_cuts_3 exit=$? PASS=$(grep -ac '^PASS' "$EV/focused-look_cuts_3.log") FAIL=$(grep -ac 'ERROR: FAIL' "$EV/focused-look_cuts_3.log")"
grep -a "QA445 hollow materials\|QA qa_445_look_cuts_3" "$EV/focused-look_cuts_3.log" | tail -2
