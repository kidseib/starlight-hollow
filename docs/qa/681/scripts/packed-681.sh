#!/bin/bash
# 681: packed-EXE proof on the sealed 11.121 EXE (mode=main-pack), fresh copy
# and fresh data root per run, Dummy audio.
#   1. boots: headless (37/0), windowed D3D12 1200x690 (38/0), GL fallback
#   2. hours: island_hours_smoke.gd headless on the pack (290/0)
#   3. life680: godot/tools/qa/qa_680_ambient_life.gd windowed 1200x690 on the
#      pack (counts, reaction, stills to scratch, perf)
#   4. words: qa_opening_loop on the EXE with STARLIGHT_QA_ARRIVAL_STALL_MS=4000
#      x2 (forced stall pair)
#   5. arrival: docs/qa/665/scripts/qa_665_words_arrival.gd -> 2 stills
#   6. jetty: docs/qa/652/scripts/qa_652_jetty_walk.gd -> walking view
#   7. ending: qa_643_ending windowed 1200x690 (card and back to title)
# usage: packed-681.sh boots|hours|life680|words|arrival|jetty|ending
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.121
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.121-2026-12-29
EXE="$STAMP/StarlightHollow.exe"
TOOLS="$CLONE/godot/tools/qa"
EV="$MAIN/docs/qa/681/logs"
S=/c/Users/error/freebuff/build/681-run
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
[ -f "$EXE" ] || { echo "packed-681.sh: sealed EXE not found" >&2; exit 2; }
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
STEP="${1:-boots}"
mkdir -p "$S" "$EV" "$STAMP/stills"

run_boot() {
  local mode="$1"; shift
  local dir="$S/boot/$mode"
  rm -rf "$dir"
  mkdir -p "$dir"
  cp -r "$STAMP" "$dir/app"
  local data="$dir/data"
  local t0=$(date +%s)
  ( cd "$dir/app" && ./StarlightHollow.exe "$@" --data-root="$(cygpath -w "$data")" \
      > "$EV/$mode.log" 2> "$EV/$mode-stderr.log" )
  local rc=$?
  local t1=$(date +%s)
  local errb=$(stat -c %s "$EV/$mode-stderr.log")
  echo "$mode exit=$rc sec=$((t1-t0)) stderr_bytes=$errb version=$(grep -m1 -ao 'version=godot-alpha[^ ]*' "$EV/$mode.log") :: $(grep -aE 'BUILD170_EXPORT ok=|START294 summary' "$EV/$mode.log" | tail -1 | cut -c1-150)" | tee -a "$EV/packed-console.txt"
}

# run_win <logname> <src script path> <out dir or "-"> <res> [env K=V ...]
run_win() {
  local logname="$1" src="$2" out="$3" res="$4"; shift 4
  local base=$(basename "$src" .gd)
  local dir="$S/win/$logname"
  rm -rf "$dir"; mkdir -p "$dir/out" "$dir/data"
  cp "$src" "$dir/$base.gd"
  cp "$TOOLS/qa_base.gd" "$dir/qa_base.gd"
  sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$dir/$base.gd"
  local log="$EV/$logname.log" err="$EV/$logname-stderr.log"
  local t0=$(date +%s)
  echo "PROBE_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$log"
  local outdir="$dir/out"
  [ "$out" != "-" ] && outdir="$out"
  ( cd "$dir" && env STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$@" \
      "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$dir/data")" --windowed --rendering-driver d3d12 \
      --resolution "$res" --position 0,0 --script "$(cygpath -w "$dir/$base.gd")" -- "$(cygpath -w "$outdir")" >> "$log" 2> "$err" )
  local rc=$? t1=$(date +%s)
  local tail_line=$(grep -aE "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|guard:" "$log" | tail -1 | tr -d '\r')
  echo "packed $res $logname exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) pack_sha256=$EXE_SHA :: $tail_line" | tee -a "$EV/packed-console.txt"
}

if [ "$STEP" = "boots" ]; then
  run_boot headless --headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy --qa-out="$(cygpath -w "$S/boot/headless/stills")"
  run_boot window --qa-build-170 --qa-no-focus-pause --resolution 1200x690 --windowed --rendering-driver d3d12 --audio-driver Dummy --qa-out="$(cygpath -w "$S/boot/window-stills")"
  mkdir -p "$S/gl-stills"
  run_boot gl-fallback --qa-start294 --qa-tag=gl --qa-no-focus-pause --resolution 1200x690 --windowed --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 --qa-out="$(cygpath -w "$S/gl-stills")"
elif [ "$STEP" = "hours" ]; then
  local_dir="$S/hours"; rm -rf "$local_dir"; mkdir -p "$local_dir/data"
  log="$EV/hours-exe.log"; err="$EV/hours-exe-stderr.log"
  echo "PROBE_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$log"
  t0=$(date +%s)
  ( cd "$local_dir" && "$G" --main-pack "$(cygpath -w "$EXE")" --headless --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$local_dir/data")" --script "$CLONE/godot/tests/island_hours_smoke.gd" >> "$log" 2> "$err" )
  rc=$?; t1=$(date +%s)
  echo "packed-headless hours exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) pack_sha256=$EXE_SHA PASS=$(grep -ac '^PASS:' "$log") FAIL=$(cat "$log" "$err" | grep -ac 'FAIL:') :: $(grep -aE 'Island hours smoke|check\(s\)' "$log" | tail -1 | tr -d '\r')" | tee -a "$EV/packed-console.txt"
elif [ "$STEP" = "life680" ]; then
  run_win life680-1200x690 "$TOOLS/qa_680_ambient_life.gd" "$S/life680-stills" 1200x690
  grep -aE "QA680_LIFE|QA680_REACT|QA680_SETTLE|QA680_PERF zone=.*life=on pair=0|QA680_TICK|AMBIENT680|QA680_DONE" "$EV/life680-1200x690.log" | cut -c1-190 | tee -a "$EV/packed-console.txt"
  ls "$S/life680-stills" 2>/dev/null | wc -l
elif [ "$STEP" = "words" ]; then
  run_win words-1200x690-run1 "$TOOLS/qa_opening_loop.gd" "-" 1200x690 STARLIGHT_QA_ARRIVAL_STALL_MS=4000 STARLIGHT_QA_STORY_TRACE=1
  sleep 20
  run_win words-1200x690-run2 "$TOOLS/qa_opening_loop.gd" "-" 1200x690 STARLIGHT_QA_ARRIVAL_STALL_MS=4000 STARLIGHT_QA_STORY_TRACE=1
elif [ "$STEP" = "arrival" ]; then
  run_win arrival-1200x690 "$MAIN/docs/qa/665/scripts/qa_665_words_arrival.gd" "$STAMP/stills" 1200x690 STARLIGHT_QA_ARRIVAL_STALL_MS=4000 STARLIGHT_QA_STORY_TRACE=1
elif [ "$STEP" = "jetty" ]; then
  run_win jetty-exe "$MAIN/docs/qa/652/scripts/qa_652_jetty_walk.gd" "-" 1200x690
elif [ "$STEP" = "ending" ]; then
  run_win ending-1200x690 "$TOOLS/qa_643_ending.gd" "-" 1200x690
fi
