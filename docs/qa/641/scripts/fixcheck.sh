#!/bin/bash
# 641b: reset the kept clone to the fixed branch HEAD and rerun the entries that
# failed in the first 641b gate, with the same flags the gate uses.
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.112
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/641b/logs
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
cd "$CLONE" || exit 1
git -c core.autocrlf=false -c core.eol=lf fetch origin 641-star-tree-placement:refs/remotes/origin/641-star-tree-placement > /dev/null 2>&1
git checkout -f -B 641-star-tree-placement FETCH_HEAD > "$EV/fixcheck-checkout.txt" 2>&1
git rev-parse HEAD > "$EV/fixcheck-head.txt"
"$GODOT" --headless --path "$CLONE/godot" --import > "$EV/fixcheck-import.log" 2>&1
git ls-files --others --exclude-standard | grep "\.uid$" | xargs -r rm -f
: > "$EV/fixcheck-exit.txt"
run_headless() {
  name="$1"; shift
  "$GODOT" --headless --audio-driver Dummy --qa-no-focus-pause --path "$CLONE/godot" "$@" > "$EV/fix-early-$name.log" 2>&1
  echo "$name exit=$?" >> "$EV/fixcheck-exit.txt"
}
run_window() {
  name="$1"; shift
  STARLIGHT_QA_GRABBER=0 "$GODOT" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --path "$CLONE/godot" "$@" > "$EV/fix-early-$name.log" 2>&1
  echo "$name exit=$?" >> "$EV/fixcheck-exit.txt"
}
run_headless third_person --script res://tools/qa/qa_third_person.gd
run_headless finale --script res://tests/finale_smoke.gd
run_headless first_sixty --script res://tests/first_sixty_smoke.gd
run_headless whisk_clicks --script res://tools/qa/qa_534_whisk_clicks.gd
run_window flow_380 --script res://tools/qa/qa_380_flow.gd
run_window flow_386 --script res://tools/qa/qa_386_flow.gd
run_headless adventure --fixed-fps 60 --script res://tests/adventure_smoke.gd
run_headless quest_campaign --fixed-fps 60 --script res://tests/quest_campaign_smoke.gd
echo FIXDONE >> "$EV/fixcheck-exit.txt"
