#!/bin/bash
# 674: the ending-interrupt overlap probe and the proof set (dev project, no export).
# Usage: docs/qa/674/run-674.sh <task> [<task> ...]
#   probe-headless-a | probe-headless-b   probe_ending_overlap.gd, headless Dummy audio
#   probe-windowed                        probe_ending_overlap.gd, windowed, host real audio
#   659                                   docs/qa/659/scripts/probe_hold_659.gd headless
#   661                                   docs/qa/661/scripts/probe_661_ending_stall.gd headless
#   finale                                res://tests/finale_smoke.gd headless
#   ending643                             res://tools/qa/qa_643_ending.gd windowed 1200x690
#   third_person-headless | third_person-windowed
#   boot-headless | boot-windowed         -- --qa-build-170
#   hit_miss                              res://tools/qa/qa_492_hit_miss_guard.gd headless
#   probe671                              docs/qa/671/scripts/probe_ending_gate.gd headless
#   all                                   the whole proof set in order
# Logs go to docs/qa/674/logs/, scratch to build/674-run/.
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/674/logs"
S=/c/Users/error/freebuff/build/674-run
mkdir -p "$L" "$S"
: >> "$L/smoke-console.txt"

# run_script <headless|windowed|windowed-audio> <logname> <script path or res://> <timeout> [grabber]
run_script() {
  local mode=$1 logname=$2 script=$3 lim=$4 grab=${5:-0}
  local dir="$S/$logname"
  rm -rf "$dir"; mkdir -p "$dir/out" "$dir/data"
  local args=(--path "$ROOT/godot" --qa-no-focus-pause --data-root="$(cygpath -w "$dir/data")")
  case "$mode" in
    headless) args+=(--headless --audio-driver Dummy) ;;
    windowed) args+=(--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --audio-driver Dummy) ;;
    windowed-audio) args+=(--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0) ;;
  esac
  local log="$L/$logname.log" err="$L/$logname-stderr.log"
  local t0=$(date +%s)
  STARLIGHT_QA_GRABBER=$grab timeout "$lim" "$G" "${args[@]}" --script "$script" -- "$(cygpath -w "$dir/out")" > "$log" 2> "$err"
  local rc=$? t1=$(date +%s)
  echo "$mode $logname exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$err") :: $(grep -aE 'QA probe_[0-9a-z_]+:|check\(s\), [0-9]+ failure|guard:|failure\(s\)' "$log" | tail -1 | tr -d '\r')" | tee -a "$L/smoke-console.txt"
  grep -a "FAIL\|SCRIPT ERROR" "$log" "$err" | head -5 | tr -d '\r' | tee -a "$L/smoke-console.txt"
}
run_rule659() {
  local log="$L/659.log" err="$L/659-stderr.log"
  local t0=$(date +%s)
  timeout 120 "$G" --headless --path "$ROOT/godot" --script "$ROOT/docs/qa/659/scripts/probe_hold_659.gd" > "$log" 2> "$err"
  local rc=$? t1=$(date +%s)
  echo "headless 659 exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$err") PASS=$(grep -ac 'HOLD659 CHECK PASS' "$log") FAIL=$(grep -ac 'FAIL' "$log") :: $(grep -aE 'HOLD659 done' "$log" | tail -1 | tr -d '\r')" | tee -a "$L/smoke-console.txt"
  grep -a "FAIL\|SCRIPT ERROR" "$log" "$err" | head -5 | tr -d '\r' | tee -a "$L/smoke-console.txt"
}
run_finale() {
  local log="$L/finale.log" err="$L/finale-stderr.log"
  local t0=$(date +%s)
  timeout 180 "$G" --headless --path "$ROOT/godot" --audio-driver Dummy --script res://tests/finale_smoke.gd > "$log" 2> "$err"
  local rc=$? t1=$(date +%s)
  echo "headless finale exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$err") :: $(grep -aE 'QA finale' "$log" | tail -1 | tr -d '\r')" | tee -a "$L/smoke-console.txt"
  grep -a "FAIL\|SCRIPT ERROR" "$log" "$err" | head -5 | tr -d '\r' | tee -a "$L/smoke-console.txt"
}
run_boot() {
  local mode=$1
  local dir="$S/boot-$mode"
  rm -rf "$dir"; mkdir -p "$dir/data" "$dir/stills"
  local args=(--path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$dir/data")")
  if [ "$mode" = windowed ]; then args+=(--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0); else args+=(--headless); fi
  local log="$L/boot-$mode.log" err="$L/boot-$mode-stderr.log"
  local t0=$(date +%s)
  timeout 300 "$G" "${args[@]}" -- --qa-build-170 --qa-no-focus-pause --qa-out="$(cygpath -w "$dir/stills")" > "$log" 2> "$err"
  local rc=$? t1=$(date +%s)
  echo "boot-$mode exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$err") :: $(grep -aE 'BUILD170_EXPORT ok=' "$log" | tail -1 | tr -d '\r' | cut -c1-100)" | tee -a "$L/smoke-console.txt"
  grep -a "FAIL\|SCRIPT ERROR\|ERROR:" "$log" "$err" | head -5 | tr -d '\r' | tee -a "$L/smoke-console.txt"
}
run_task() {
  case "$1" in
    probe-headless-a) run_script headless probe-674-headless-a "$ROOT/docs/qa/674/scripts/probe_ending_overlap.gd" 900 ;;
    probe-headless-b) run_script headless probe-674-headless-b "$ROOT/docs/qa/674/scripts/probe_ending_overlap.gd" 900 ;;
    probe-windowed)   run_script windowed-audio probe-674-windowed "$ROOT/docs/qa/674/scripts/probe_ending_overlap.gd" 900 ;;
    659) run_rule659 ;;
    661) run_script headless 661 "$ROOT/docs/qa/661/scripts/probe_661_ending_stall.gd" 300 ;;
    finale) run_finale ;;
    ending643) run_script windowed ending643 res://tools/qa/qa_643_ending.gd 180 1 ;;
    third_person-headless) run_script headless third_person-headless res://tools/qa/qa_third_person.gd 300 ;;
    third_person-windowed) run_script windowed third_person-windowed res://tools/qa/qa_third_person.gd 300 ;;
    boot-headless) run_boot headless ;;
    boot-windowed) run_boot windowed ;;
    hit_miss) run_script headless hit_miss res://tools/qa/qa_492_hit_miss_guard.gd 180 ;;
    probe671) run_script headless probe671 "$ROOT/docs/qa/671/scripts/probe_ending_gate.gd" 600 ;;
    all)
      run_task probe-headless-a
      run_task probe-headless-b
      run_task probe-windowed
      run_task 659
      run_task 661
      run_task finale
      run_task ending643
      run_task third_person-headless
      run_task third_person-windowed
      run_task boot-headless
      run_task boot-windowed
      run_task hit_miss
      run_task probe671
      echo "ALL_DONE $(date -u '+%Y-%m-%d %H:%M:%S UTC')" | tee -a "$L/smoke-console.txt"
      ;;
    *) echo "unknown task: $1" >&2; exit 2 ;;
  esac
}
for t in "$@"; do run_task "$t"; done
