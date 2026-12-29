#!/bin/bash
# 652b: run (not read) the probes that touch the Cove after the rim ribbon cut,
# plus the corridor proof. usage: probes-652b.sh headless | windowed | corridor
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/652/logs"
W="$ROOT/godot/build/qa/652-work"
mkdir -p "$L" "$W"
STEP="${1:-headless}"
if [ "$STEP" = "headless" ]; then
  echo "== qa_541_cam_occluders $(date -u +%H:%M:%S)"
  "$G" --headless --audio-driver Dummy --path "$ROOT/godot" --script res://tools/qa/qa_541_cam_occluders.gd > "$L/p2-qa_541_cam_occluders.log" 2> "$L/p2-qa_541_cam_occluders-stderr.log"
  echo "qa_541 exit=$?"
  echo "== zone_lift $(date -u +%H:%M:%S)"
  "$G" --headless --audio-driver Dummy --path "$ROOT/godot" --script res://tests/zone_lift_smoke.gd > "$L/p2-zone_lift.log" 2> "$L/p2-zone_lift-stderr.log"
  echo "zone_lift exit=$?"
  echo "== zone_flow $(date -u +%H:%M:%S)"
  "$G" --headless --audio-driver Dummy --path "$ROOT/godot" --script res://tools/qa/qa_493_zone_flow.gd > "$L/p2-zone_flow.log" 2> "$L/p2-zone_flow-stderr.log"
  echo "zone_flow exit=$?"
  echo "== reachability $(date -u +%H:%M:%S)"
  "$G" --headless --audio-driver Dummy --path "$ROOT/godot" --script res://tools/qa/qa_327_reach.gd > "$L/p2-qa_327_reach.log" 2> "$L/p2-qa_327_reach-stderr.log"
  echo "reachability exit=$?"
  echo "== headless batch done $(date -u +%H:%M:%S)"
elif [ "$STEP" = "windowed" ]; then
  echo "== qa_359_scene $(date -u +%H:%M:%S)"
  STARLIGHT_QA_GRABBER=0 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script res://tools/qa/qa_359_scene.gd > "$L/p2-qa_359_scene.log" 2> "$L/p2-qa_359_scene-stderr.log"
  echo "qa_359_scene exit=$?"
  echo "== look_cuts_3 $(date -u +%H:%M:%S)"
  STARLIGHT_QA_GRABBER=0 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script res://tools/qa/qa_445_look_cuts_3.gd > "$L/p2-look_cuts_3.log" 2> "$L/p2-look_cuts_3-stderr.log"
  echo "look_cuts_3 exit=$?"
  echo "== finds $(date -u +%H:%M:%S)"
  STARLIGHT_QA_GRABBER=0 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script res://tools/qa/qa_238_secrets.gd > "$L/p2-qa_238_secrets.log" 2> "$L/p2-qa_238_secrets-stderr.log"
  echo "finds exit=$?"
  echo "== windowed batch done $(date -u +%H:%M:%S)"
elif [ "$STEP" = "corridor" ]; then
  cp "$ROOT/docs/qa/652/scripts/qa_652b_corridor.gd" "$W/qa_652b_corridor.gd"
  echo "== corridor $(date -u +%H:%M:%S)"
  STARLIGHT_QA_GRABBER=0 "$G" --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script res://build/qa/652-work/qa_652b_corridor.gd -- "C:/Users/error/freebuff/projects/StarlightHollow/godot/build/qa/652-work/shots-corridor" > "$L/p2-corridor.log" 2> "$L/p2-corridor-stderr.log"
  echo "corridor exit=$?"
fi
