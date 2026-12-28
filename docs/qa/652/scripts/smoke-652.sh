#!/bin/bash
# 652: Cove jetty hand-walk at both sizes, qa_356 after the fix, then the smoke
# probes (windowed boot, headless boot, hit_miss, third_person, island_hours).
# Runs on the dev project (godot/) at the working tree, not an export.
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/652/logs"
S="$ROOT/docs/qa/652/stills"
W="$ROOT/godot/build/qa/652-work"
mkdir -p "$L" "$S" "$W/shots-1280"
cp "$ROOT/docs/qa/652/scripts/qa_652_jetty_walk.gd" "$W/qa_652_jetty_walk.gd"

echo "== walk 1200x690 $(date -u +%H:%M:%S)"
STARLIGHT_QA_GRABBER=0 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script res://build/qa/652-work/qa_652_jetty_walk.gd -- "C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/652/stills" > "$L/walk-1200x690.log" 2> "$L/walk-1200x690-stderr.log"
echo "walk-1200 exit=$?"

echo "== walk 1280x720 $(date -u +%H:%M:%S)"
STARLIGHT_QA_GRABBER=0 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1280x720 --position 0,0 --script res://build/qa/652-work/qa_652_jetty_walk.gd -- "C:/Users/error/freebuff/projects/StarlightHollow/godot/build/qa/652-work/shots-1280" > "$L/walk-1280x720.log" 2> "$L/walk-1280x720-stderr.log"
echo "walk-1280 exit=$?"

echo "== qa_356 1200x690 $(date -u +%H:%M:%S)"
STARLIGHT_QA_GRABBER=0 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script res://tools/qa/qa_356_cove_check.gd > "$L/after-qa_356-1200x690.log" 2> "$L/after-qa_356-1200x690-stderr.log"
echo "qa_356 exit=$?"

echo "== windowed boot $(date -u +%H:%M:%S)"
STARLIGHT_QA_GRABBER=0 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --quit-after 900 > "$L/windowed-boot.log" 2> "$L/windowed-boot-stderr.log"
echo "windowed-boot exit=$? lines=$(grep -ac . "$L/windowed-boot.log")"

echo "== headless boot $(date -u +%H:%M:%S)"
"$G" --headless --audio-driver Dummy --path "$ROOT/godot" --quit-after 900 > "$L/headless-boot.log" 2> "$L/headless-boot-stderr.log"
echo "headless-boot exit=$? lines=$(grep -ac . "$L/headless-boot.log")"

echo "== hit_miss $(date -u +%H:%M:%S)"
"$G" --headless --audio-driver Dummy --path "$ROOT/godot" --script res://tools/qa/qa_492_hit_miss_guard.gd > "$L/headless-qa_492_hit_miss_guard.log" 2> "$L/headless-qa_492_hit_miss_guard-stderr.log"
echo "hit_miss exit=$?"

echo "== third_person $(date -u +%H:%M:%S)"
"$G" --headless --audio-driver Dummy --path "$ROOT/godot" --script res://tools/qa/qa_third_person.gd > "$L/headless-qa_third_person.log" 2> "$L/headless-qa_third_person-stderr.log"
echo "third_person exit=$?"

echo "== island_hours $(date -u +%H:%M:%S)"
"$G" --headless --audio-driver Dummy --path "$ROOT/godot" --script res://tests/island_hours_smoke.gd > "$L/headless-island_hours_smoke.log" 2> "$L/headless-island_hours_smoke-stderr.log"
echo "island_hours exit=$?"

echo "== done $(date -u +%H:%M:%S)"
