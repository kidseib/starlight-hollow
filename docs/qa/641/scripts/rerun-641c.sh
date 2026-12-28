#!/bin/bash
# 641c: reset the kept clone to the pushed 641-star-tree-placement HEAD and
# re-run every entry touched by the re-pins, plus the entries that read the
# meadow fun-pass pickups (the 3.0 m pickup separation change).
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.112
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/641b/logs
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
cd "$CLONE" || exit 1
{
  echo "before: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  git -c core.autocrlf=false -c core.eol=lf fetch origin 641-star-tree-placement:refs/remotes/origin/641-star-tree-placement 2>&1 | tail -2
  git checkout -f -B 641-star-tree-placement FETCH_HEAD 2>&1 | tail -2
  echo "after: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  git status --short | head -5
} > "$EV/rerun-checkout.txt" 2>&1
git rev-parse HEAD > "$EV/rerun-head.txt"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/rerun-start-utc.txt"
"$GODOT" --headless --path "$CLONE/godot" --import > "$EV/rerun-import.log" 2>&1
git ls-files --others --exclude-standard | grep "\.uid$" | xargs -r rm -f
grep -q "\*\.uid" .git/info/exclude 2>/dev/null || echo "*.uid" >> .git/info/exclude
: > "$EV/rerun-exit.txt"
run_headless() {
  name="$1"; shift
  "$GODOT" --headless --audio-driver Dummy --qa-no-focus-pause --path "$CLONE/godot" "$@" > "$EV/rerun-$name.log" 2>&1
  echo "$name exit=$?" >> "$EV/rerun-exit.txt"
}
run_window() {
  name="$1"; shift
  STARLIGHT_QA_GRABBER=0 "$GODOT" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --path "$CLONE/godot" "$@" > "$EV/rerun-$name.log" 2>&1
  echo "$name exit=$?" >> "$EV/rerun-exit.txt"
}
run_window flow_386 --script res://tools/qa/qa_386_flow.gd
run_headless third_person --script res://tools/qa/qa_third_person.gd
run_headless finale --script res://tests/finale_smoke.gd
run_headless first_five_guide --script res://tools/qa/qa_495_first_guide.gd
run_headless whisk_clicks --script res://tools/qa/qa_534_whisk_clicks.gd
run_window flow_380 --script res://tools/qa/qa_380_flow.gd
run_headless adventure --fixed-fps 60 --script res://tests/adventure_smoke.gd
run_headless quest_campaign --fixed-fps 60 --script res://tests/quest_campaign_smoke.gd
run_headless first_sixty --script res://tests/first_sixty_smoke.gd
run_headless game_feel --script res://tests/game_feel_smoke.gd
run_headless reachability --script res://tools/qa/qa_327_reach.gd
run_headless close_clean --script res://tools/qa/qa_234_close_clean.gd
run_headless hint_prompt --script res://tools/qa/qa_429_hint_prompt.gd
run_headless look_cuts --script res://tools/qa/qa_441_look_cuts.gd
run_headless mossy_puff --script res://tools/qa/qa_453_mossy_puff.gd
run_window aim_491 --script res://tools/qa/qa_491_3p_aim.gd
run_window look_flicker --script res://tools/qa/qa_489_look_flicker.gd
run_window audit579_aim --script res://tools/qa/qa_579_aim_quest_objects.gd
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/rerun-end-utc.txt"
echo RERUNDONE >> "$EV/rerun-exit.txt"
