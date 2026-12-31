#!/usr/bin/env bash
# Piece 727: run the before probe, the focused set and the smoke set on the
# UNMODIFIED HEAD product tree, then put the two changed product files back.
# The two files are copied to build/727-save first so nothing is lost if the
# job is interrupted. Marker: build/727-before-done (holds the exit code).
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
SAVE=/c/Users/error/freebuff/build/727-save
LOG=docs/qa/727/logs
mkdir -p "$SAVE" "$LOG"
cp godot/world/storybook_scenery.gd "$SAVE/storybook_scenery.gd"
cp godot/world/adventure/island_runtime.gd "$SAVE/island_runtime.gd"
if ! cmp -s godot/world/storybook_scenery.gd "$SAVE/storybook_scenery.gd" || ! cmp -s godot/world/adventure/island_runtime.gd "$SAVE/island_runtime.gd"; then
  echo "save failed" > "$LOG/before-727-status.txt"; exit 2
fi
git checkout -- godot/world/storybook_scenery.gd godot/world/adventure/island_runtime.gd
echo "reverted=$(git status --porcelain -- godot/world/storybook_scenery.gd godot/world/adventure/island_runtime.gd | wc -l)" > "$LOG/before-727-status.txt"
bash docs/qa/727/scripts/run-727.sh before > "$LOG/run-727-before-console.txt" 2>&1
echo "probe=$?" >> "$LOG/before-727-status.txt"
bash docs/qa/727/scripts/focused-727.sh before
echo "focused=$?" >> "$LOG/before-727-status.txt"
bash docs/qa/727/scripts/smoke-727.sh before all
echo "smoke=$?" >> "$LOG/before-727-status.txt"
cp "$SAVE/storybook_scenery.gd" godot/world/storybook_scenery.gd
cp "$SAVE/island_runtime.gd" godot/world/adventure/island_runtime.gd
cmp -s godot/world/storybook_scenery.gd "$SAVE/storybook_scenery.gd" && cmp -s godot/world/adventure/island_runtime.gd "$SAVE/island_runtime.gd"
echo "restored=$?" >> "$LOG/before-727-status.txt"
echo "done" >> "$LOG/before-727-status.txt"
