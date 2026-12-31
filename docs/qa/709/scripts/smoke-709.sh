#!/usr/bin/env bash
# Piece 709 smoke set: qa_roll_stand headless + windowed, qa_third_person
# headless + windowed, boot headless + windowed (--qa-build-170), hit_miss,
# qa_feel. One fresh data root and out dir per run. Logs under docs/qa/709/logs.
# Usage: bash docs/qa/709/scripts/smoke-709.sh [all|headless|windowed]
#   all      - full set (default), truncates smoke-summary.txt
#   headless - headless four only (roll_hl, tp_hl, boot_hl, hit_miss)
#   windowed - windowed four only (roll_win, tp_win, boot_win, feel_win), appends
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
MODE="${1:-all}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B=/c/Users/error/freebuff/build/709-smoke
WB="C:/Users/error/freebuff/build/709-smoke"
L=docs/qa/709/logs
mkdir -p "$B" "$L"
if [ "$MODE" = "all" ] || [ "$MODE" = "headless" ]; then : > "$L/smoke-summary.txt"; fi

sum() {
  local name="$1" code="$2" t0="$3" log="$L/smoke-$name.log"
  local pass fail tail1
  pass=$(grep -ac '^PASS' "$log")
  fail=$(grep -ac 'ERROR: FAIL' "$log")
  tail1=$(grep -a 'failure(s)\|checks=\|checks:\|BUILD170\|QA_DONE\|DONE ' "$log" | tail -1 | cut -c1-150)
  echo "$name exit=$code sec=$(( $(date +%s) - t0 )) PASS=$pass FAIL=$fail :: $tail1" >> "$L/smoke-summary.txt"
  grep -a 'COST688 frames_seat\|COST688 view pairs\|ROLL688 mesh\|p95_ms' "$log" | tail -4 >> "$L/smoke-summary.txt"
}

runq() {
  local name="$1" mode="$2" script="$3" tmo="$4"
  local root="$B/$name" wroot="$WB/$name" out="$B/out_$name" wout="$WB/out_$name"
  rm -rf "$root" "$out"; mkdir -p "$root" "$out"
  local t0=$(date +%s)
  if [ "$mode" = "win" ]; then
    timeout "$tmo" "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
      --data-root="$wroot" --qa-out="$wout" --path godot --script "res://$script" -- "$wout" > "$L/smoke-$name.log" 2>&1
  else
    timeout "$tmo" "$G" --headless --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$wroot" --qa-out="$wout" --path godot --script "res://$script" -- "$wout" > "$L/smoke-$name.log" 2>&1
  fi
  sum "$name" $? "$t0"
}

runboot() {
  local name="$1" mode="$2"
  local root="$B/$name" wroot="$WB/$name" out="$B/out_$name" wout="$WB/out_$name"
  rm -rf "$root" "$out"; mkdir -p "$root" "$out"
  local t0=$(date +%s)
  if [ "$mode" = "win" ]; then
    timeout 300 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
      --data-root="$wroot" --qa-out="$wout" --qa-build-170 --path godot > "$L/smoke-$name.log" 2>&1
  else
    timeout 300 "$G" --headless --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$wroot" --qa-out="$wout" --qa-build-170 --path godot > "$L/smoke-$name.log" 2>&1
  fi
  sum "$name" $? "$t0"
}

if [ "$MODE" = "all" ] || [ "$MODE" = "windowed" ]; then
  runq roll_win win tools/qa/qa_roll_stand.gd 700
  runq tp_win win tools/qa/qa_third_person.gd 420
  runboot boot_win win
  runq feel_win win tools/qa/qa_feel.gd 420
fi
if [ "$MODE" = "all" ] || [ "$MODE" = "headless" ]; then
  runq roll_hl hl tools/qa/qa_roll_stand.gd 420
  runq tp_hl hl tools/qa/qa_third_person.gd 300
  runboot boot_hl hl
  runq hit_miss hl tools/qa/qa_492_hit_miss_guard.gd 240
fi
if [ "$MODE" = "all" ] || [ "$MODE" = "windowed" ]; then
  echo SMOKEDONE >> "$L/smoke-summary.txt"
fi
