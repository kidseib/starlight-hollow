#!/usr/bin/env bash
# Piece 697 audit runs (read-only, engine from the tree):
# 1. own audit probe headless (geometry from real mesh vertices + real W walks)
# 2. own audit probe windowed with stills
# 3. re-run of the 695b notice probe (same as 695's) for the visibility numbers
# 4. qa_roll_stand windowed and headless on the 695b tree (lit frame + cost)
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
L=docs/qa/697/logs
ROOT=/c/Users/error/freebuff/build/697-audit
WR="C:/Users/error/freebuff/build/697-audit"
ST="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/697/stills"
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/697/scripts"
NOTICE="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/695b/scripts/probe_695b_notice.gd"
mkdir -p "$L" "$ST" "$ROOT"
rm -rf "$ROOT"/*; mkdir -p "$ROOT"/{p_hl,p_win,notice,roll_win/out,roll_hl/out}

STARLIGHT_QA_697_STILLS="" timeout 240 "$G" --headless --audio-driver Dummy \
  --qa-no-focus-pause --data-root="$WR/p_hl/data" \
  --path godot --script "$SC/probe_697_audit.gd" > "$L/probe-697-headless.log" 2>&1
echo "probe697_hl exit=$? PASS=$(grep -ac '^PASS' "$L/probe-697-headless.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-697-headless.log")" > "$L/summary.txt"
grep -a 'AUDIT697\|QA probe' "$L/probe-697-headless.log" >> "$L/summary.txt"

STARLIGHT_QA_697_STILLS="$ST" timeout 300 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WR/p_win/data" \
  --path godot --script "$SC/probe_697_audit.gd" > "$L/probe-697-windowed.log" 2>&1
echo "probe697_win exit=$? PASS=$(grep -ac '^PASS' "$L/probe-697-windowed.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-697-windowed.log")" >> "$L/summary.txt"
grep -a 'AUDIT697\|QA probe' "$L/probe-697-windowed.log" >> "$L/summary.txt"

STARLIGHT_QA_695_TAG=audit697 STARLIGHT_QA_695_STILLS=0 STARLIGHT_QA_695_DIFF=0 timeout 420 "$G" \
  --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --data-root="$WR/notice/data" \
  --path godot --script "$NOTICE" -- "$ST" > "$L/probe-notice-rerun.log" 2>&1
echo "notice_rerun exit=$? PASS=$(grep -ac '^PASS' "$L/probe-notice-rerun.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/probe-notice-rerun.log")" >> "$L/summary.txt"
grep -a 'ROLL695' "$L/probe-notice-rerun.log" >> "$L/summary.txt"

timeout 600 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
  --data-root="$WR/roll_win" --qa-out="$WR/roll_win/out" --path godot \
  --script "res://tools/qa/qa_roll_stand.gd" -- "$WR/roll_win/out" > "$L/roll_win.log" 2>&1
echo "roll_win exit=$? PASS=$(grep -ac '^PASS' "$L/roll_win.log") FAIL=$(grep -ac '^FAIL' "$L/roll_win.log")" >> "$L/summary.txt"
grep -a 'COST688\|ROLL688 seat \|QA qa_roll_stand' "$L/roll_win.log" >> "$L/summary.txt"

timeout 420 "$G" --headless --audio-driver Dummy --qa-no-focus-pause \
  --data-root="$WR/roll_hl" --qa-out="$WR/roll_hl/out" --path godot \
  --script "res://tools/qa/qa_roll_stand.gd" -- "$WR/roll_hl/out" > "$L/roll_hl.log" 2>&1
echo "roll_hl exit=$? PASS=$(grep -ac '^PASS' "$L/roll_hl.log") FAIL=$(grep -ac '^FAIL' "$L/roll_hl.log")" >> "$L/summary.txt"
grep -a 'QA qa_roll_stand' "$L/roll_hl.log" >> "$L/summary.txt"
echo AUDIT697_DONE >> "$L/summary.txt"
