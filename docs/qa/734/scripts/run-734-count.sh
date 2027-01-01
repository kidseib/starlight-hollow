#!/usr/bin/env bash
# 734 audit: measure the Hollow StaticBody3D count on this tree (c8e03d4)
# headless with my own copy of the 733 measure script as a project probe.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/734/logs"
S=/c/Users/error/freebuff/build/734-count
mkdir -p "$S/data" "$EV"
cp "$MAIN/docs/qa/734/scripts/measure_body_count_734.gd" "$S/measure_body_count_734.gd"
cp "$MAIN/godot/tools/qa/qa_base.gd" "$S/qa_base.gd"
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$S/measure_body_count_734.gd"
echo "PROBE_BIN mode=project engine=$G tree_head=$(git -C "$MAIN" rev-parse HEAD)" > "$EV/body-count.log"
( cd "$S" && timeout 300 "$G" --headless --path "$(cygpath -w "$MAIN/godot")" --audio-driver Dummy \
    --qa-no-focus-pause --data-root="$(cygpath -w "$S/data")" \
    --script "$(cygpath -w "$S/measure_body_count_734.gd")" ) >> "$EV/body-count.log" 2>&1
echo "count exit=$?" >> "$EV/body-count.log"
grep -a "QA734 count\|QA probe_measure\|ERROR: FAIL\|count exit" "$EV/body-count.log"
