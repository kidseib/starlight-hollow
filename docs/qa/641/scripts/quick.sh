#!/bin/bash
# 641 quick set on the working tree: glide, hub_clarity, zone_flow, words_rim, headless boot.
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$ROOT/docs/qa/641b/logs"
mkdir -p "$EV"
cd "$ROOT"
: > "$EV/quick-exit.txt"
for entry in "glide:tools/qa/qa_237_glide.gd" "hub_clarity:tools/qa/qa_490_hub_guard.gd" "zone_flow:tools/qa/qa_493_zone_flow.gd" "words_rim:tools/qa/qa_637_words_rim.gd"; do
  name="${entry%%:*}"; script="${entry#*:}"
  "$GODOT" --headless --audio-driver Dummy --qa-no-focus-pause --path "$ROOT/godot" --script "res://$script" > "$EV/$name.log" 2>&1
  echo "$name exit=$?" >> "$EV/quick-exit.txt"
done
BOOTDATA="$ROOT/docs/qa/641b/boot-data"
rm -rf "$BOOTDATA"; mkdir -p "$BOOTDATA"
"$GODOT" --headless --audio-driver Dummy --path "$ROOT/godot" --data-root="$BOOTDATA" -- --qa-build-170 --qa-no-focus-pause > "$EV/headless-boot.log" 2>&1
echo "boot exit=$?" >> "$EV/quick-exit.txt"
echo "ALLDONE" >> "$EV/quick-exit.txt"
