#!/usr/bin/env bash
# Piece 727 focused probes (Hollow open up): the asked set
# qa_441, qa_443, qa_444, qa_362, qa_366, qa_611, qa_493 zone flow,
# collision_smoke, island_hours_smoke, first_sixty, opening_smoke, arrival_view_smoke,
# hollow_chapter_smoke, plus the suite probes look_cuts_3 (qa_445, which pins
# Hollow scatter), ground_sites, collision_audit, village_stalls, path_lanterns,
# hub_clarity and crown_density.
# Headless, fresh data root per probe, logs under docs/qa/727/logs/focused-<tag>-*.log.
# Usage: bash docs/qa/727/scripts/focused-727.sh <before|after>
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-after}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
L=docs/qa/727/logs
B="/c/Users/error/freebuff/build/727-focused-$TAG"
WB="C:/Users/error/freebuff/build/727-focused-$TAG"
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
  local sig=$(grep -aE 'QA445 cove|QA445 hollow|QA444 grove|QA441 meadow|FLOWGUARD zone=cove|LANTERN posts=|STALLS|FIRST_SIXTY|HUB490|CROWN|audit|SITE site=|SITES_DONE' "$L/focused-$TAG-$name.log" | tr '\n' '|' | cut -c1-900)
  echo "$name exit=$code sec=$(( $(date +%s) - t0 )) PASS=$pass FAIL=$fail :: $result :: $sig" >> "$L/focused-$TAG-summary.txt"
}
runone look_cuts_441 tools/qa/qa_441_look_cuts.gd 240
runone words_landmarks_443 tools/qa/qa_443_words_landmarks.gd 240
runone look_cuts_444 tools/qa/qa_444_look_cuts_2.gd 240
runone look_cuts_3 tools/qa/qa_445_look_cuts_3.gd 300
runone words_362 tools/qa/qa_362_words_check.gd 240
runone falls_366 tools/qa/qa_366_falls_check.gd 300
runone windperch_611 tools/qa/qa_611_windperch.gd 240
runone zone_flow tools/qa/qa_493_zone_flow.gd 300
runone collision tests/collision_smoke.gd 420
runone island_hours tests/island_hours_smoke.gd 420
runone ground_sites tools/qa/qa_ground_sites.gd 300
runone crown_density tools/qa/qa_crown_density.gd 240
runone collision_audit tests/collision_audit.gd 420
runone village_stalls tools/qa/qa_village_stalls.gd 240
runone path_lanterns tools/qa/qa_path_lanterns.gd 240
runone hub_clarity tools/qa/qa_490_hub_guard.gd 240
runone first_sixty tests/first_sixty_smoke.gd 420
runone opening tests/opening_smoke.gd 420
runone arrival_view tests/arrival_view_smoke.gd 420
runone hollow_chapter tests/hollow_chapter_smoke.gd 420
echo FOCUSEDDONE >> "$L/focused-$TAG-summary.txt"
