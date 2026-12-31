#!/usr/bin/env bash
# Piece 713 focused probes (Falls open up): qa_441, qa_443, qa_444, qa_362,
# qa_366, qa_611, qa_493 zone flow, collision_smoke, island_hours_smoke.
# Headless, fresh data root per probe, logs under docs/qa/713/logs/focused-<tag>-*.log.
# Usage: bash docs/qa/713/scripts/focused-713.sh <before|after>
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-after}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
L=docs/qa/713/logs
B="/c/Users/error/freebuff/build/713-focused-$TAG"
WB="C:/Users/error/freebuff/build/713-focused-$TAG"
mkdir -p "$B" "$L"
: > "$L/focused-$TAG-summary.txt"
runone() {
  local name="$1" script="$2" tmo="$3"
  local root="$B/$name" wroot="$WB/$name"
  rm -rf "$root"; mkdir -p "$root/data"
  local t0=$(date +%s)
  STARLIGHT_QA_GRABBER=0 timeout "$tmo" "$G" --headless --audio-driver Dummy \
    --qa-no-focus-pause --data-root="$wroot/data" --path godot \
    --script "res://$script" > "$L/focused-$TAG-$name.log" 2>&1
  local code=$?
  local pass=$(grep -ac '^PASS' "$L/focused-$TAG-$name.log")
  local fail=$(grep -ac 'ERROR: FAIL' "$L/focused-$TAG-$name.log")
  local result=$(grep -a 'failure(s)\|check(s)\|PASS$\|Zone flow guard\|solids\|Peaks solids' "$L/focused-$TAG-$name.log" | tail -1 | cut -c1-200)
  local sig=$(grep -a 'QA441 falls\|QA444 falls\|QA362\|FLOWGUARD zone=falls\|P611 PARTS\|the island keeps its\|FallsDress\|dress pieces=' "$L/focused-$TAG-$name.log" | tr '\n' '|' | cut -c1-400)
  echo "$name exit=$code sec=$(( $(date +%s) - t0 )) PASS=$pass FAIL=$fail :: $result :: $sig" >> "$L/focused-$TAG-summary.txt"
}
runone look_cuts_441 tools/qa/qa_441_look_cuts.gd 240
runone words_landmarks_443 tools/qa/qa_443_words_landmarks.gd 240
runone look_cuts_444 tools/qa/qa_444_look_cuts_2.gd 240
runone words_362 tools/qa/qa_362_words_check.gd 240
runone falls_366 tools/qa/qa_366_falls_check.gd 300
runone windperch_611 tools/qa/qa_611_windperch.gd 240
runone zone_flow tools/qa/qa_493_zone_flow.gd 300
runone collision tests/collision_smoke.gd 420
runone island_hours tests/island_hours_smoke.gd 420
echo FOCUSEDDONE >> "$L/focused-$TAG-summary.txt"
