#!/bin/bash
# Sealed-EXE probes: the 624c list plus qa_bridge_cross (windowed and headless).
# Each probe runs as a scratch copy with `extends "qa_base.gd"` beside qa_base.gd,
# against --main-pack <sealed EXE>, fresh data root, one at a time.
# usage: probes.sh <sealed-exe> <engine-console-exe> <clone-godot-tools-qa-dir> <scratch-dir> <evidence-probes-dir>
set -u
EXE="$1"
G="$2"
TOOLS="$3"
S="$4"
EV="$5"
mkdir -p "$S/probes" "$EV"
: > "$EV/probe-runs.txt"
run_probe() {
  local mode="$1" name="$2"
  local dir="$S/probes/$name-$mode"
  rm -rf "$dir"
  mkdir -p "$dir/out" "$dir/data"
  cp "$TOOLS/$name.gd" "$dir/$name.gd"
  cp "$TOOLS/qa_base.gd" "$dir/qa_base.gd"
  sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$dir/$name.gd"
  local args=(--main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy --qa-no-focus-pause
    --data-root="$(cygpath -w "$dir/data")")
  if [ "$mode" = "windowed" ]; then
    args+=(--windowed --rendering-driver d3d12 --resolution 1280x720 --position 0,0)
  else
    args+=(--headless)
  fi
  local log="$EV/$name-$mode.log"
  local err="$EV/$name-$mode-stderr.log"
  [ "$mode" = "headless" ] && { log="$EV/$name.log"; err="$EV/$name-stderr.log"; }
  local t0=$(date +%s)
  ( cd "$dir" && "$G" "${args[@]}" --script "$(cygpath -w "$dir/$name.gd")" -- "$(cygpath -w "$dir/out")" > "$log" 2> "$err" )
  local rc=$?
  local t1=$(date +%s)
  local errb=$(stat -c %s "$err")
  local tail_line=$(grep -E "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|DONE|Hub clarity guard" "$log" | tail -1 | tr -d '\r')
  echo "$mode $name exit=$rc sec=$((t1-t0)) stderr=$errb :: $tail_line" >> "$EV/probe-runs.txt"
}
# suite list (624c) + bridge cross
run_probe headless qa_490_hub_guard
run_probe headless qa_553_d29_star_seed
run_probe headless qa_bridge_cross
run_probe windowed qa_bridge_cross
run_probe windowed qa_611_windperch
run_probe windowed qa_372_market_check
run_probe windowed qa_623d_pickups
run_probe windowed qa_feel
run_probe windowed qa_579_aim_quest_objects
run_probe windowed qa_579_vines_pointer
run_probe windowed qa_599_closing_card
run_probe windowed qa_599_desktop_menus
run_probe windowed qa_574_a5_seed_aim_redirect
run_probe windowed qa_541_cam_occluders
run_probe windowed qa_534_whisk_clicks
run_probe headless qa_327_reach
run_probe headless island_hours_smoke
run_probe windowed qa_first_fifteen
run_probe windowed qa_opening_loop
run_probe windowed qa_331_perf
run_probe windowed qa_331_stills
run_probe windowed qa_356_cove_check
cat "$EV/probe-runs.txt"
