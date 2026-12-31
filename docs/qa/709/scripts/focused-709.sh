#!/usr/bin/env bash
# Piece 709 focused probes: collision_smoke, island_hours_smoke, qa_444_look_cuts_2.
# Headless, fresh data root per probe, logs under docs/qa/709/logs/focused-*.log.
# Usage: bash docs/qa/709/scripts/focused-709.sh
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
L=docs/qa/709/logs
B=/c/Users/error/freebuff/build/709-focused
WB="C:/Users/error/freebuff/build/709-focused"
mkdir -p "$B" "$L"
: > "$L/focused-summary.txt"
runone() {
  local name="$1" script="$2" tmo="$3"
  local root="$B/$name" wroot="$WB/$name"
  rm -rf "$root"; mkdir -p "$root/data"
  local t0=$(date +%s)
  STARLIGHT_QA_GRABBER=0 timeout "$tmo" "$G" --headless --audio-driver Dummy \
    --qa-no-focus-pause --data-root="$wroot/data" --path godot \
    --script "res://$script" > "$L/focused-$name.log" 2>&1
  local code=$?
  local pass=$(grep -ac '^PASS' "$L/focused-$name.log")
  local fail=$(grep -ac 'ERROR: FAIL' "$L/focused-$name.log")
  local result=$(grep -a 'failure(s)\|check(s)\|Peaks solids\|PASS$' "$L/focused-$name.log" | tail -1 | cut -c1-180)
  echo "$name exit=$code sec=$(( $(date +%s) - t0 )) PASS=$pass FAIL=$fail :: $result" >> "$L/focused-summary.txt"
}
runone collision tests/collision_smoke.gd 420
runone island_hours tests/island_hours_smoke.gd 420
runone look_cuts_444 tools/qa/qa_444_look_cuts_2.gd 240
echo FOCUSEDDONE >> "$L/focused-summary.txt"
