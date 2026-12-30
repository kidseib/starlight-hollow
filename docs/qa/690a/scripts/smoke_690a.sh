#!/usr/bin/env bash
# Piece 690a smoke re-run on the 690a tree (not the 688 export): boot headless,
# boot windowed, first_five windowed. One fresh data root and out dir per run.
# Usage: bash docs/qa/690a/scripts/smoke_690a.sh
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B=/c/Users/error/freebuff/build/690a-smoke
L=docs/qa/690a/logs
WB="C:/Users/error/freebuff/build/690a-smoke"
mkdir -p "$B" "$L"
: > "$L/smoke-summary.txt"

run() {
  local name="$1"; shift
  local mode="$1"; shift
  local root="$B/$name"
  local wroot="$WB/$name"
  local out="$B/out_$name"
  local wout="$WB/out_$name"
  rm -rf "$root" "$out"; mkdir -p "$root" "$out"
  if [ "$mode" = "win" ]; then
    timeout 420 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
      --data-root="$wroot" --qa-out="$wout" "$@" --path godot > "$L/smoke-$name.log" 2>&1
  else
    timeout 420 "$G" --headless --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$wroot" --qa-out="$wout" "$@" --path godot > "$L/smoke-$name.log" 2>&1
  fi
  local code=$?
  local pass fail
  pass=$(grep -ac '^PASS' "$L/smoke-$name.log")
  fail=$(grep -ac '^FAIL' "$L/smoke-$name.log")
  echo "$name exit=$code PASS=$pass FAIL=$fail :: $(grep -a 'BUILD170_EXPORT ok=\|failure(s)\|checks=\|checks:\|QA qa_\|beat_gate_pass\|report written' "$L/smoke-$name.log" | tail -1 | cut -c1-160)" >> "$L/smoke-summary.txt"
}

run boot_hl hl --qa-build-170
run boot_win win --qa-build-170
run first_five win --qa-first-five
echo SMOKEDONE >> "$L/smoke-summary.txt"
