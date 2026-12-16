#!/usr/bin/env bash
set -u
GODOT='/c/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe'
T='/c/Users/error/AppData/Local/Temp/359'
OUT='/c/Users/error/freebuff/projects/StarlightHollow/godot/build/qa/359-cove'
mkdir -p "$OUT/views-before" "$OUT/views-after356" "$OUT/views-after358" "$T/shots"
for pair in "before:views-before" "after356:views-after356" "after358:views-after358"; do
  tree="${pair%%:*}"; sub="${pair##*:}"
  echo "start $sub $(date -u +%H:%M:%S)"
  STARLIGHT_QA_GRABBER=0 "$GODOT" --path "$T/$tree/godot" --audio-driver Dummy \
    --resolution 1280x720 --qa-no-focus-pause \
    --script res://tools/qa/qa_356_cove_views.gd -- "$OUT/$sub" \
    > "$T/shots/$sub.log" 2>&1
  echo "done $sub exit=$? $(date -u +%H:%M:%S)"
done
echo VIEWS_DONE
