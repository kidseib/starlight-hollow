#!/bin/bash
# 671: the ending ownership gate runs and re-proofs (dev project, no export).
# Usage: docs/qa/671/run-671.sh <task> [<task> ...]
#   new-headless-a | new-headless-b   new probe, headless, Dummy audio
#   new-windowed                      new probe, windowed, the host's real audio
#   659 | 661 | 663 | 663b            the plan's re-proof probes (headless)
# Logs go to docs/qa/671/logs/, scratch saves to build/671-run/.
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/671/logs"
S=/c/Users/error/freebuff/build/671-run
mkdir -p "$L" "$S"

# run_probe <headless|windowed> <base> <script> <timeout>
run_probe() {
  local mode=$1 base=$2 script=$3 lim=$4
  local dir="$S/$base-$mode"
  rm -rf "$dir"; mkdir -p "$dir/out" "$dir/data"
  local args=(--path "$ROOT/godot" --qa-no-focus-pause --data-root="$(cygpath -w "$dir/data")")
  if [ "$mode" = windowed ]; then
    args+=(--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0)
  else
    args+=(--headless --audio-driver Dummy)
  fi
  local log="$L/$base-$mode.log" err="$L/$base-$mode-stderr.log"
  local t0=$(date +%s)
  STARLIGHT_QA_GRABBER=0 timeout "$lim" "$G" "${args[@]}" --script "$script" -- "$(cygpath -w "$dir/out")" > "$log" 2> "$err"
  local rc=$? t1=$(date +%s)
  echo "$base-$mode exit=$rc sec=$((t1-t0)) PASS=$(grep -ac '^PASS:' "$log") FAIL=$(cat "$log" "$err" | grep -ac 'FAIL:') stderr_bytes=$(stat -c %s "$err") :: $(grep -aE 'QA probe_[0-9a-z_]+:' "$log" | tail -1 | tr -d '\r')"
}

for task in "$@"; do
  case "$task" in
    new-headless-a) run_probe headless probe_ending_gate_a "$ROOT/docs/qa/671/scripts/probe_ending_gate.gd" 600 ;;
    new-headless-b) run_probe headless probe_ending_gate_b "$ROOT/docs/qa/671/scripts/probe_ending_gate.gd" 600 ;;
    new-windowed)   run_probe windowed probe_ending_gate_w "$ROOT/docs/qa/671/scripts/probe_ending_gate.gd" 600 ;;
    661) run_probe headless probe_661 "$ROOT/docs/qa/661/scripts/probe_661_ending_stall.gd" 420 ;;
    663) run_probe headless probe_663 "$ROOT/docs/qa/663/scripts/probe_663_ending_interrupt.gd" 600 ;;
    663b) run_probe headless probe_663b "$ROOT/docs/qa/663/scripts/probe_663b_strand.gd" 600 ;;
    659) {
      log659="$L/probe_659.log"; err659="$L/probe_659-stderr.log"
      t0=$(date +%s)
      timeout 120 "$G" --headless --path "$ROOT/godot" --script "$ROOT/docs/qa/659/scripts/probe_hold_659.gd" > "$log659" 2> "$err659"
      rc=$?; t1=$(date +%s)
      echo "probe_659 exit=$rc sec=$((t1-t0)) PASS=$(grep -ac 'HOLD659 CHECK PASS' "$log659") FAIL=$(grep -ac 'FAIL' "$log659") stderr_bytes=$(stat -c %s "$err659") :: $(grep -aE 'HOLD659 done' "$log659" | tail -1 | tr -d '\r')"
    } ;;
    *) echo "unknown task: $task" >&2; exit 2 ;;
  esac
done
