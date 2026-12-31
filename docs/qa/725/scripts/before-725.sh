#!/usr/bin/env bash
# Piece 725: run the before probe, the focused set and the smoke set on the
# UNMODIFIED HEAD product tree, then put the two changed product files back.
# The two files are copied to build/725-save first so nothing is lost if the
# job is interrupted. Marker: build/725-before-done (holds the exit code).
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
SAVE=/c/Users/error/freebuff/build/725-save
LOG=docs/qa/725/logs
mkdir -p "$SAVE" "$LOG"
cp godot/world/storybook_scenery.gd "$SAVE/storybook_scenery.gd"
cp godot/world/adventure/island_runtime.gd "$SAVE/island_runtime.gd"
if ! cmp -s godot/world/storybook_scenery.gd "$SAVE/storybook_scenery.gd" || ! cmp -s godot/world/adventure/island_runtime.gd "$SAVE/island_runtime.gd"; then
  echo "save failed" > "$LOG/before-725-status.txt"; exit 2
fi
git checkout -- godot/world/storybook_scenery.gd godot/world/adventure/island_runtime.gd
echo "reverted=$(git status --porcelain -- godot/world/storybook_scenery.gd godot/world/adventure/island_runtime.gd | wc -l)" > "$LOG/before-725-status.txt"
bash docs/qa/725/scripts/run-725.sh before > "$LOG/run-725-before-console.txt" 2>&1
echo "probe=$?" >> "$LOG/before-725-status.txt"
bash docs/qa/725/scripts/focused-725.sh before
echo "focused=$?" >> "$LOG/before-725-status.txt"
bash docs/qa/725/scripts/smoke-725.sh before all
echo "smoke=$?" >> "$LOG/before-725-status.txt"
cp "$SAVE/storybook_scenery.gd" godot/world/storybook_scenery.gd
cp "$SAVE/island_runtime.gd" godot/world/adventure/island_runtime.gd
cmp -s godot/world/storybook_scenery.gd "$SAVE/storybook_scenery.gd" && cmp -s godot/world/adventure/island_runtime.gd "$SAVE/island_runtime.gd"
echo "restored=$?" >> "$LOG/before-725-status.txt"
echo "done" >> "$LOG/before-725-status.txt"
