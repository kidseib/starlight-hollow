#!/bin/bash
# 755 audit: clean shallow clone at 5543fb3 with sparse checkout of godot/,
# then headless editor import.
set -x
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
TMP=/c/Users/error/freebuff/build/audit755
G="/c/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
rm -rf "$TMP/clone"
git clone --depth 1 --single-branch --branch godot-development --sparse "$MAIN" "$TMP/clone"
cd "$TMP/clone" || exit 9
git sparse-checkout set --cone godot
echo "CLONE_HEAD=$(git rev-parse HEAD)"
echo "CLONE_STATUS=$(git status --porcelain | wc -l)"
echo "CLONE_FILES=$(git ls-files godot | wc -l)"
ls godot | head -5
date -u
"$G" --headless --path "$TMP/clone/godot" --editor --quit > "$TMP/logs/clone-import.log" 2>&1
echo "IMPORT_RC=$?"
date -u
tail -3 "$TMP/logs/clone-import.log"
ls "$TMP/clone/godot/.godot" | head -3
