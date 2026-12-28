#!/bin/bash
# 644: the full sealed windowed probe list on the 11.113 EXE. Same run_probe
# body as scripts/probes.sh: --resolution 1200x690, STARLIGHT_QA_GRABBER=0,
# STARLIGHT_PROBE_PACK, fresh data root, one at a time. Windowed probes only
# (the user asked for the windowed list; headless probes are in the suite).
# usage: probes-windowed-644.sh <sealed-exe> <engine-console-exe> <tools-qa-dir> <scratch-dir> <evidence-dir>
set -u
EXE="$1"
G="$2"
TOOLS="$3"
S="$4"
EV="$5"
if [ ! -f "$EXE" ] || [ ! -f "$G" ]; then
  echo "probes-windowed-644.sh: sealed EXE or engine binary not found" >&2
  exit 2
fi
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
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
  args+=(--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0)
  local log="$EV/$name-$mode.log"
  local err="$EV/$name-$mode-stderr.log"
  local t0=$(date +%s)
  echo "PROBE_BIN_RUNNER $BIN_LINE" > "$log"
  ( cd "$dir" && STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$G" "${args[@]}" --script "$(cygpath -w "$dir/$name.gd")" -- "$(cygpath -w "$dir/out")" >> "$log" 2> "$err" )
  local rc=$?
  local t1=$(date +%s)
  local errb=$(stat -c %s "$err")
  local tail_line=$(grep -E "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|DONE|Hub clarity guard" "$log" | tail -1 | tr -d '\r')
  echo "$mode $name exit=$rc sec=$((t1-t0)) stderr=$errb pack_sha256=$EXE_SHA engine_sha256=$G_SHA start_window=$(grep -m1 -a '^START_WINDOW' "$log" | tr -d '\r') :: $tail_line" >> "$EV/probe-runs.txt"
}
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
run_probe windowed qa_first_fifteen
run_probe windowed qa_opening_loop
run_probe windowed qa_331_perf
run_probe windowed qa_331_stills
run_probe windowed qa_356_cove_check
run_probe windowed qa_637_pad_touch_hold
run_probe windowed qa_637_words_rim
run_probe windowed qa_643_ending
cat "$EV/probe-runs.txt"
