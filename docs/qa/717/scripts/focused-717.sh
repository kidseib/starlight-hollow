#!/usr/bin/env bash
# Piece 717 focused probes (Meadow open up): the asked set qa_441, qa_443,
# qa_444, qa_362, qa_366, qa_611, qa_493 zone flow, collision_smoke,
# island_hours_smoke, plus the Meadow's own suite probes: path_lanterns,
# village_stalls, hub_clarity, first_sixty, crown_density, ground_sites,
# collision_audit.
# Headless, fresh data root per probe, logs under docs/qa/717/logs/focused-<tag>-*.log.
# Usage: bash docs/qa/717/scripts/focused-717.sh <before|after>
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-after}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
L=docs/qa/717/logs
B="/c/Users/error/freebuff/build/717-focused-$TAG"
WB="C:/Users/error/freebuff/build/717-focused-$TAG"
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
  local sig=$(grep -a 'QA441 meadow\|QA441 words\|QA441 falls\|QA444\|QA362\|FLOWGUARD\|P611 PARTS\|LANTERN posts=\|STALLS\|FIRST_SIXTY\|HUB490\|CROWN\|audit' "$L/focused-$TAG-$name.log" | tr '\n' '|' | cut -c1-700)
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
runone path_lanterns tools/qa/qa_path_lanterns.gd 240
runone village_stalls tools/qa/qa_village_stalls.gd 240
runone hub_clarity tools/qa/qa_490_hub_guard.gd 240
runone first_sixty tests/first_sixty_smoke.gd 420
runone crown_density tools/qa/qa_crown_density.gd 240
runone ground_sites tools/qa/qa_ground_sites.gd 240
runone collision_audit tests/collision_audit.gd 420
echo FOCUSEDDONE >> "$L/focused-$TAG-summary.txt"
