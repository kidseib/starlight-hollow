#!/bin/bash
# 648: windowed probes on the sealed 11.115 EXE (mode=main-pack) at a REAL size.
# Same run_probe body as docs/qa/646/scripts/probes-windowed-646.sh:
# --windowed --rendering-driver d3d12 --resolution WxH --position 0,0,
# STARLIGHT_QA_GRABBER=0, STARLIGHT_PROBE_PACK, fresh data root, one at a time.
# Every run writes the REQUESTED size, the REAL window size read from the probe
# log's own START_WINDOW line (DisplayServer.window_get_size), and the viewport
# measured by size_check.gd at the same launch flags for that size.
# usage: probes-648.sh <1200x690|1280x720> <1200|1280>
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.115
EXE="$CLONE/godot/build/windows-11.115-final/StarlightHollow.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
TOOLS="$CLONE/godot/tools/qa"
RES="$1"
LIST="${2:-1200}"
S="/c/Users/error/freebuff/build/648-probes-$RES"
EV="$MAIN/docs/qa/648/logs/probes-$RES"
if [ ! -f "$EXE" ] || [ ! -f "$G" ]; then
  echo "probes-648.sh: sealed EXE or engine binary not found" >&2
  exit 2
fi
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
G_ENG="$G"
case "$G" in *_console.exe) [ -f "${G%_console.exe}.exe" ] && G_ENG="${G%_console.exe}.exe" ;; esac
G_SHA=$(sha256sum "$G_ENG" | awk '{print $1}')
BIN_LINE="mode=main-pack engine=$G_ENG engine_sha256=$G_SHA pack=$EXE pack_sha256=$EXE_SHA"
mkdir -p "$S/probes" "$EV"
: > "$EV/probe-runs.txt"
echo "PROBES_BIN $BIN_LINE" >> "$EV/probe-runs.txt"
# Real viewport at this size, measured with the sealed pack and the same flags.
SZ="$S/sizecheck"
rm -rf "$SZ"; mkdir -p "$SZ/data"
cp "$MAIN/docs/qa/648/scripts/size_check.gd" "$SZ/size_check.gd"
( cd "$SZ" && "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy --qa-no-focus-pause \
    --data-root="$(cygpath -w "$SZ/data")" --windowed --rendering-driver d3d12 --resolution "$RES" --position 0,0 \
    --script "$(cygpath -w "$SZ/size_check.gd")" > "$EV/size-check.log" 2>&1 )
SIZE_LINE=$(grep -m1 -a '^SIZE655' "$EV/size-check.log" | tr -d '\r')
echo "SIZE ask=$RES $SIZE_LINE" >> "$EV/probe-runs.txt"
VP="viewport=$(echo "$SIZE_LINE" | sed -n 's/.*viewport=\([0-9]*x[0-9]*\).*/\1/p')"
WANT_W="${RES%%x*}"; WANT_H="${RES#*x}"
run_probe() {
  local name="$1"
  local dir="$S/probes/$name-$RES"
  rm -rf "$dir"
  mkdir -p "$dir/out" "$dir/data"
  cp "$TOOLS/$name.gd" "$dir/$name.gd"
  cp "$TOOLS/qa_base.gd" "$dir/qa_base.gd"
  sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$dir/$name.gd"
  local args=(--main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy --qa-no-focus-pause
    --data-root="$(cygpath -w "$dir/data")")
  args+=(--windowed --rendering-driver d3d12 --resolution "$RES" --position 0,0)
  local log="$EV/$name.log"
  local err="$EV/$name-stderr.log"
  local t0=$(date +%s)
  echo "PROBE_BIN_RUNNER $BIN_LINE" > "$log"
  ( cd "$dir" && STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$G" "${args[@]}" --script "$(cygpath -w "$dir/$name.gd")" -- "$(cygpath -w "$dir/out")" >> "$log" 2> "$err" )
  local rc=$?
  local t1=$(date +%s)
  local errb=$(stat -c %s "$err")
  local tail_line=$(grep -aE "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|DONE|Hub clarity guard" "$log" | tail -1 | tr -d '\r')
  local sw=$(grep -m1 -a '^START_WINDOW' "$log" | tr -d '\r')
  # The real window size from the probe's own START_WINDOW (DisplayServer.window_get_size).
  local realw=$(echo "$sw" | sed -n 's/.*window=\([0-9]*x[0-9]*\).*/\1/p')
  local szok="false"
  if [ "$realw" = "$RES" ]; then szok="true"; fi
  echo "PROBE_SIZE ask=$RES real_window=${realw:-none} size_ok=$szok $VP start_window=$sw" >> "$EV/$name.log"
  echo "$name exit=$rc sec=$((t1-t0)) stderr=$errb pack_sha256=$EXE_SHA ask=$RES real_window=${realw:-none} size_ok=$szok $VP start_window=$sw :: $tail_line" >> "$EV/probe-runs.txt"
  echo "== $name exit=$rc ask=$RES real_window=${realw:-none} size_ok=$szok $VP :: $tail_line"
}
if [ "$LIST" = "1200" ]; then
  run_probe qa_opening_loop
  run_probe qa_bridge_cross
  run_probe qa_611_windperch
  run_probe qa_372_market_check
  run_probe qa_623d_pickups
  run_probe qa_feel
  run_probe qa_579_aim_quest_objects
  run_probe qa_579_vines_pointer
  run_probe qa_599_closing_card
  run_probe qa_599_desktop_menus
  run_probe qa_574_a5_seed_aim_redirect
  run_probe qa_541_cam_occluders
  run_probe qa_534_whisk_clicks
  run_probe qa_first_fifteen
  run_probe qa_331_perf
  run_probe qa_331_stills
  run_probe qa_356_cove_check
  run_probe qa_637_pad_touch_hold
  run_probe qa_637_words_rim
  run_probe qa_643_ending
  run_probe qa_third_person
else
  run_probe qa_opening_loop
  run_probe qa_third_person
  run_probe qa_356_cove_check
  run_probe qa_331_stills
  run_probe qa_331_perf
fi
