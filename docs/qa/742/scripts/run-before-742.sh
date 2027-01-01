#!/usr/bin/env bash
# 742: run every "before" probe on the HEAD (78c6d2f) product tree.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
OUT=/tmp/qa742
cd "$MAIN" || exit 1
git stash push -q -- godot/world/roll_stand.gd godot/world/adventure/island_runtime.gd godot/tools/qa/qa_roll_stand.gd || exit 2
echo "stashed: $(git diff --stat | tail -1)"
"$G" --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_wind_lift.gd > "$OUT/wind_lift_before.log" 2>&1; echo "wind_lift before exit=$?"
STARLIGHT_QA_742_STATE=before "$G" --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_742_solid_props.gd -- "$OUT" > "$OUT/probe_before.log" 2>&1; echo "probe before exit=$?"
export STARLIGHT_QA_GRABBER=0
STARLIGHT_QA_742_STATE=before STARLIGHT_QA_742_MODE=pins "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --path godot --script res://tools/qa/qa_742_solid_props.gd -- "$OUT" > "$OUT/pins_before.log" 2>&1; echo "pins before exit=$?"
STARLIGHT_QA_742_STATE=before STARLIGHT_QA_742_MODE=stills "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --path godot --script res://tools/qa/qa_742_solid_props.gd -- "C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/742" > "$OUT/stills_before.log" 2>&1; echo "stills before exit=$?"
cp docs/qa/731/scripts/probe_731.gd godot/tools/qa/qa_731_probe.gd
STARLIGHT_QA_731_MODE=world STARLIGHT_QA_731_STATE=before STARLIGHT_QA_731_TAG=742 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --path godot --script res://tools/qa/qa_731_probe.gd -- "$OUT" > "$OUT/world731_before.log" 2>&1; echo "world731 before exit=$?"
rm -f godot/tools/qa/qa_731_probe.gd
TREE_ROOT="$MAIN" bash docs/qa/737/scripts/run-737-probe.sh 737 before aim "$OUT/aim737_before.log"; echo "737 aim before exit=$?"
TREE_ROOT="$MAIN" bash docs/qa/738/scripts/run-738-probe.sh 738 before camscan "$OUT/camscan738_before.log"; echo "738 camscan before exit=$?"
git stash pop -q; echo "restored: $(git diff --stat | tail -1)"
