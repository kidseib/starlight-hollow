#!/bin/bash
# 675: packed-EXE proof on the sealed 11.120 EXE (mode=main-pack), fresh copy
# and fresh data root per run, Dummy audio.
#   1. boots: headless, windowed D3D12 1200x690 (stills to scratch), GL fallback
#   2. words: qa_opening_loop on the EXE with STARLIGHT_QA_ARRIVAL_STALL_MS=4000
#      x2 (hold armed, hint shown, guide once at the tail)
#   3. arrival: docs/qa/665/scripts/qa_665_words_arrival.gd -> 2 stills (hint held, guide)
#   4. ending: qa_643_ending windowed 1200x690 (card and back to title)
#   5. hold659: probe_hold_659.gd headless on the EXE
#   6. jetty: docs/qa/652/scripts/qa_652_jetty_walk.gd windowed 1200x690
#   7. plinth: docs/qa/665/scripts/qa_665_plinth_pair.gd -> 4 stills (lit/unlit near/far)
#   8. probe671: docs/qa/671/scripts/probe_ending_gate.gd headless on the EXE
#   9. probe674: docs/qa/674/scripts/probe_ending_overlap.gd headless on the EXE
# usage: packed-675.sh boots|words|arrival|ending|hold659|jetty|plinth|probe671|probe674
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.120
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.120-2026-12-29
EXE="$STAMP/StarlightHollow.exe"
TOOLS="$CLONE/godot/tools/qa"
EV="$MAIN/docs/qa/675/logs"
S=/c/Users/error/freebuff/build/675-run
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
[ -f "$EXE" ] || { echo "packed-675.sh: sealed EXE not found" >&2; exit 2; }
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
  local payoff=$(grep -a '^PAYOFF_FRAME' "$log" | tr -d '\r' | tr '\n' ' ')
  local extra=$(grep -a '^PAYOFF_FRAME_EXTRA' "$log" | tr -d '\r')
  local tail_line=$(grep -aE "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|guard:" "$log" | tail -1 | tr -d '\r')
  echo "packed $res $logname exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) pack_sha256=$EXE_SHA :: $tail_line :: $payoff :: $extra" | tee -a "$EV/packed-console.txt"
}

# run_headless_probe <logname> <src script path>
run_headless_probe() {
  local logname="$1" src="$2"
  local base=$(basename "$src" .gd)
  local dir="$S/headless/$logname"
  rm -rf "$dir"; mkdir -p "$dir/out" "$dir/data"
  cp "$src" "$dir/$base.gd"
  cp "$TOOLS/qa_base.gd" "$dir/qa_base.gd"
  sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$dir/$base.gd"
  local log="$EV/$logname.log" err="$EV/$logname-stderr.log"
  local t0=$(date +%s)
  echo "PROBE_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$log"
  ( cd "$dir" && env STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" \
      "$G" --main-pack "$(cygpath -w "$EXE")" --headless --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$dir/data")" --script "$(cygpath -w "$dir/$base.gd")" -- "$(cygpath -w "$dir/out")" >> "$log" 2> "$err" )
  local rc=$? t1=$(date +%s)
  local tail_line=$(grep -aE "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|QA probe_[0-9a-z_]+:" "$log" | tail -1 | tr -d '\r')
  echo "packed-headless $logname exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) pack_sha256=$EXE_SHA PASS=$(grep -ac '^PASS:' "$log") FAIL=$(cat "$log" "$err" | grep -ac 'FAIL:') :: $tail_line" | tee -a "$EV/packed-console.txt"
}

if [ "$STEP" = "boots" ]; then
  run_boot headless --headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy --qa-out="$(cygpath -w "$S/boot/headless/stills")"
  run_boot window --qa-build-170 --qa-no-focus-pause --resolution 1200x690 --windowed --rendering-driver d3d12 --audio-driver Dummy --qa-out="$(cygpath -w "$S/boot/window-stills")"
  mkdir -p "$S/gl-stills"
  run_boot gl-fallback --qa-start294 --qa-tag=gl --qa-no-focus-pause --resolution 1200x690 --windowed --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 --qa-out="$(cygpath -w "$S/gl-stills")"
elif [ "$STEP" = "words" ]; then
  run_win words-1200x690-run1 "$TOOLS/qa_opening_loop.gd" "-" 1200x690 STARLIGHT_QA_ARRIVAL_STALL_MS=4000 STARLIGHT_QA_STORY_TRACE=1
  sleep 20
  run_win words-1200x690-run2 "$TOOLS/qa_opening_loop.gd" "-" 1200x690 STARLIGHT_QA_ARRIVAL_STALL_MS=4000 STARLIGHT_QA_STORY_TRACE=1
elif [ "$STEP" = "arrival" ]; then
  run_win arrival-1200x690 "$MAIN/docs/qa/665/scripts/qa_665_words_arrival.gd" "$STAMP/stills" 1200x690 STARLIGHT_QA_ARRIVAL_STALL_MS=4000 STARLIGHT_QA_STORY_TRACE=1
elif [ "$STEP" = "ending" ]; then
  run_win ending-1200x690 "$TOOLS/qa_643_ending.gd" "-" 1200x690
elif [ "$STEP" = "hold659" ]; then
  local_dir="$S/hold659"; rm -rf "$local_dir"; mkdir -p "$local_dir/data"
  log="$EV/hold659-exe.log"; err="$EV/hold659-exe-stderr.log"
  t0=$(date +%s)
  echo "PROBE_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$log"
  ( cd "$local_dir" && "$G" --main-pack "$(cygpath -w "$EXE")" --headless --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$local_dir/data")" --script "$MAIN/docs/qa/659/scripts/probe_hold_659.gd" >> "$log" 2> "$err" )
  rc=$?; t1=$(date +%s)
  echo "packed-headless hold659 exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) pack_sha256=$EXE_SHA :: $(grep -aE 'HOLD659 done|[0-9]+ PASS|fails=' "$log" | tail -1 | tr -d '\r')" | tee -a "$EV/packed-console.txt"
elif [ "$STEP" = "jetty" ]; then
  run_win jetty-exe "$MAIN/docs/qa/652/scripts/qa_652_jetty_walk.gd" "-" 1200x690
elif [ "$STEP" = "plinth" ]; then
  run_win plinth-1200x690 "$MAIN/docs/qa/665/scripts/qa_665_plinth_pair.gd" "$STAMP/stills" 1200x690
elif [ "$STEP" = "probe671" ]; then
  run_headless_probe probe671-exe "$MAIN/docs/qa/671/scripts/probe_ending_gate.gd"
elif [ "$STEP" = "probe674" ]; then
  run_headless_probe probe674-exe "$MAIN/docs/qa/674/scripts/probe_ending_overlap.gd"
fi
