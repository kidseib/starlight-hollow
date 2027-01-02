#!/usr/bin/env bash
# 753: focused checks on the tree at HEAD: qa_solid_props (solid_props742),
# qa_roll_stand (windowed, 116 checks), focused smoke (slice + look_cuts_3).
# The same commands and flags the suite uses; logs in docs/qa/753/checks.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/753/checks"
B=/c/Users/error/freebuff/build/753-check
WB=C:/Users/error/freebuff/build/753-check
mkdir -p "$EV" "$B/root" "$B/out"
{
  echo "head: $(git -C "$MAIN" rev-parse HEAD)"
  echo "branch: $(git -C "$MAIN" branch --show-current)"
  echo "tracked dirty: $(git -C "$MAIN" status --porcelain --untracked-files=no | wc -l)"
} > "$EV/checks-start.txt"
t0=$(date +%s)
timeout 600 "$G" --headless --audio-driver Dummy --path "$MAIN/godot" \
  --script "res://tools/qa/qa_742_solid_props.gd" > "$EV/solid_props742.log" 2>&1
rc=$?
echo "solid_props742 exit=$rc PASS=$(grep -ac '^PASS' "$EV/solid_props742.log") FAIL=$(grep -ac '^FAIL' "$EV/solid_props742.log") t=$(( $(date +%s) - t0 ))s" >> "$EV/checks-start.txt"
t0=$(date +%s)
timeout 900 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
  --path "$MAIN/godot" --script "res://tools/qa/qa_roll_stand.gd" > "$EV/roll_stand.log" 2>&1
rc=$?
echo "roll_stand exit=$rc PASS=$(grep -ac '^PASS' "$EV/roll_stand.log") FAIL=$(grep -ac '^FAIL' "$EV/roll_stand.log") t=$(( $(date +%s) - t0 ))s" >> "$EV/checks-start.txt"
grep -a "failures\|checks\|16\.6" "$EV/roll_stand.log" | tail -4 >> "$EV/checks-start.txt"
rm -rf "$B/root" "$B/out"; mkdir -p "$B/root" "$B/out"
t0=$(date +%s)
STARLIGHT_QA_GRABBER=0 timeout 700 "$G" --headless --audio-driver Dummy \
  --data-root="$WB/root" --qa-out="$WB/out" --path "$MAIN/godot" \
  --script "res://tests/slice_smoke.gd" > "$EV/focused-slice.log" 2>&1
rc=$?
echo "slice exit=$rc PASS=$(grep -ac '^PASS' "$EV/focused-slice.log") FAIL=$(grep -ac 'ERROR: FAIL' "$EV/focused-slice.log") t=$(( $(date +%s) - t0 ))s" >> "$EV/checks-start.txt"
rm -rf "$B/root" "$B/out"; mkdir -p "$B/root" "$B/out"
t0=$(date +%s)
STARLIGHT_QA_GRABBER=0 timeout 700 "$G" --headless --audio-driver Dummy \
  --data-root="$WB/root" --qa-out="$WB/out" --path "$MAIN/godot" \
  --script "res://tools/qa/qa_445_look_cuts_3.gd" > "$EV/focused-look_cuts_3.log" 2>&1
rc=$?
echo "look_cuts_3 exit=$rc PASS=$(grep -ac '^PASS' "$EV/focused-look_cuts_3.log") FAIL=$(grep -ac 'ERROR: FAIL' "$EV/focused-look_cuts_3.log") t=$(( $(date +%s) - t0 ))s" >> "$EV/checks-start.txt"
grep -a "QA445 hollow materials" "$EV/focused-look_cuts_3.log" | tail -1 >> "$EV/checks-start.txt"
echo "CHECKS753 done"
cat "$EV/checks-start.txt"
