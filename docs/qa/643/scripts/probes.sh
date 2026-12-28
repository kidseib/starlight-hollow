#!/bin/bash
# Sealed-EXE probes: the 624c list plus qa_bridge_cross (windowed and headless).
# Each probe runs as a scratch copy with `extends "qa_base.gd"` beside qa_base.gd,
# against --main-pack <sealed EXE>, fresh data root, one at a time.
# usage: probes.sh <sealed-exe> <engine-console-exe> <clone-godot-tools-qa-dir> <scratch-dir> <evidence-probes-dir>
#
# 633: every probe log and every probe-runs.txt line now names the pack (the
# sealed EXE) and the engine it ran under, with the SHA-256 of each, so a log
# proves which binary produced its numbers. The probe itself also prints a
# PROBE_BIN line from qa_base.gd (or tests/island_hours_smoke.gd); this runner
# line covers probes that extend SceneTree directly and old sealed builds.
set -u
EXE="$1"
G="$2"
TOOLS="$3"
S="$4"
EV="$5"
if [ ! -f "$EXE" ] || [ ! -f "$G" ]; then
  echo "probes.sh: sealed EXE or engine binary not found" >&2
  exit 2
fi
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
# The console wrapper starts its sibling engine exe, and that sibling is what
# OS.get_executable_path() reports in the probe's own PROBE_BIN line; hash both.
G_ENG="$G"
case "$G" in *_console.exe) [ -f "${G%_console.exe}.exe" ] && G_ENG="${G%_console.exe}.exe" ;; esac
G_SHA=$(sha256sum "$G_ENG" | awk '{print $1}')
G_CON_SHA=$(sha256sum "$G" | awk '{print $1}')
BIN_LINE="mode=main-pack engine=$G_ENG engine_sha256=$G_SHA engine_console=$G engine_console_sha256=$G_CON_SHA pack=$EXE pack_sha256=$EXE_SHA"
mkdir -p "$S/probes" "$EV"
: > "$EV/probe-runs.txt"
echo "PROBES_BIN $BIN_LINE" >> "$EV/probe-runs.txt"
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
  # 643 audit (owed from 11.112): --resolution 1280x720 equalled the project
  # start size, so hud.gd `_start_window` maximized the window to 1920x1044.
  # Windowed sealed probes now run at 1200x690 with STARLIGHT_QA_GRABBER=0 (the
  # same marker qa.ps1 sets), so the runner always owns the window.
  if [ "$mode" = "windowed" ]; then
    args+=(--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0)
  else
    args+=(--headless)
  fi
  local log="$EV/$name-$mode.log"
  local err="$EV/$name-$mode-stderr.log"
  [ "$mode" = "headless" ] && { log="$EV/$name.log"; err="$EV/$name-stderr.log"; }
  	local t0=$(date +%s)
  echo "PROBE_BIN_RUNNER $BIN_LINE" > "$log"
  # 635: the engine strips --main-pack from OS.get_cmdline_args(); name the pack for the probe.
  ( cd "$dir" && STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$G" "${args[@]}" --script "$(cygpath -w "$dir/$name.gd")" -- "$(cygpath -w "$dir/out")" >> "$log" 2> "$err" )
  local rc=$?
  local t1=$(date +%s)
  local errb=$(stat -c %s "$err")
  local tail_line=$(grep -E "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|DONE|Hub clarity guard" "$log" | tail -1 | tr -d '\r')
  echo "$mode $name exit=$rc sec=$((t1-t0)) stderr=$errb pack_sha256=$EXE_SHA engine_sha256=$G_SHA :: $tail_line" >> "$EV/probe-runs.txt"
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
