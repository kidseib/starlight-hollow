#!/bin/bash
# 654: packed-EXE proof on the sealed 11.117 EXE (mode=main-pack), fresh copy
# and fresh data root per run, Dummy audio.
#   1. boots: headless, windowed D3D12 1200x690 (9 land stills into STAMP/stills),
#      GL fallback title boot (2 title stills into scratch gl-stills)
#   2. ending stills: qa_644_ending_stills.gd on the EXE at 1200x690 (4 stills)
#   3. windowed probes 1200x690: qa_opening_loop x2, qa_third_person
#   4. headless probes on the EXE: qa_492_hit_miss_guard, island_hours_smoke,
#      qa_third_person
#   5. jetty walk in the packed EXE: docs/qa/652/scripts/qa_652_jetty_walk.gd on
#      the EXE at 1200x690 (stills to scratch, not the stamp)
# usage: packed-654.sh boots|ending|windowed|headless|jetty
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.117
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.117-2026-12-28
EXE="$STAMP/StarlightHollow.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
TOOLS="$CLONE/godot/tools/qa"
EV="$MAIN/docs/qa/654/logs"
S=/c/Users/error/freebuff/build/654-run
[ -f "$EXE" ] || { echo "packed-654.sh: sealed EXE not found" >&2; exit 2; }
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

run_probe() {
  local name="$1" res="$2" w="${2%%x*}" h="${2#*x}" tag="$3"
  local dir="$S/probes/$name-$res-$tag"
  rm -rf "$dir"
  mkdir -p "$dir/out" "$dir/data"
  cp "$TOOLS/$name.gd" "$dir/$name.gd"
  cp "$TOOLS/qa_base.gd" "$dir/qa_base.gd"
  sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$dir/$name.gd"
  local log="$EV/probes-$res-$name-run$tag.log" err="$EV/probes-$res-$name-run$tag-stderr.log"
  local t0=$(date +%s)
  echo "PROBE_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$log"
  ( cd "$dir" && STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$G" --main-pack "$(cygpath -w "$EXE")" \
      --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$dir/data")" \
      --windowed --rendering-driver d3d12 --resolution "$res" --position 0,0 \
      --script "$(cygpath -w "$dir/$name.gd")" -- "$(cygpath -w "$dir/out")" >> "$log" 2> "$err" )
  local rc=$? t1=$(date +%s)
  local sw=$(grep -m1 -a '^START_WINDOW' "$log" | tr -d '\r')
  local realw=$(echo "$sw" | sed -n 's/.*window=\([0-9]*x[0-9]*\).*/\1/p')
  local payoff=$(grep -a '^PAYOFF_FRAME' "$log" | tr -d '\r')
  local tail_line=$(grep -aE "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|guard:" "$log" | tail -1 | tr -d '\r')
  echo "packed $res $name run$tag exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) pack_sha256=$EXE_SHA real_window=${realw:-none} :: $tail_line :: $payoff" | tee -a "$EV/packed-console.txt"
}

run_headless() {
  local name="$1" src="$2"
  local dir="$S/headless/$name"
  rm -rf "$dir"; mkdir -p "$dir/data"
  cp "$CLONE/godot/$src" "$dir/$name.gd"
  if grep -q '^extends "res://tools/qa/qa_base.gd"' "$dir/$name.gd"; then
    cp "$TOOLS/qa_base.gd" "$dir/qa_base.gd"
    sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$dir/$name.gd"
  fi
  local log="$EV/headless-$name.log" err="$EV/headless-$name-stderr.log"
  local t0=$(date +%s)
  echo "PROBE_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$log"
  ( cd "$dir" && STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$G" --main-pack "$(cygpath -w "$EXE")" --headless \
      --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$dir/data")" \
      --script "$(cygpath -w "$dir/$name.gd")" >> "$log" 2> "$err" )
  local rc=$? t1=$(date +%s)
  local p=$(grep -a -c '^PASS' "$log"); local f=$(grep -a -c '^FAIL' "$log")
  local tail_line=$(grep -aE "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|guard:" "$log" | tail -1 | tr -d '\r')
  echo "packed-headless $name exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) pack_sha256=$EXE_SHA pass_lines=$p fail_lines=$f :: $tail_line" | tee -a "$EV/packed-console.txt"
}

if [ "$STEP" = "boots" ]; then
  run_boot headless --headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy --qa-out="$(cygpath -w "$S/boot/headless/stills")"
  run_boot window --qa-build-170 --qa-no-focus-pause --resolution 1200x690 --windowed --rendering-driver d3d12 --audio-driver Dummy --qa-out="$(cygpath -w "$STAMP/stills")"
  mkdir -p "$S/gl-stills"
  run_boot gl-fallback --qa-start294 --qa-tag=gl --qa-no-focus-pause --resolution 1200x690 --windowed --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 --qa-out="$(cygpath -w "$S/gl-stills")"
  cp "$S/gl-stills/start-picture.png" "$S/gl-stills/control.png" "$STAMP/stills/" 2>&1
elif [ "$STEP" = "ending" ]; then
  local_dir="$S/ending"
  rm -rf "$local_dir"; mkdir -p "$local_dir/out" "$local_dir/data"
  cp "$EXE" "$local_dir/pack.exe"
  cp "$TOOLS/qa_base.gd" "$local_dir/qa_base.gd"
  sed 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$TOOLS/qa_644_ending_stills.gd" > "$local_dir/qa_644_ending_stills.gd"
  t0=$(date +%s)
  ( cd "$local_dir" && STARLIGHT_QA_GRABBER=0 "$G" --main-pack "$(cygpath -w "$local_dir/pack.exe")" --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$local_dir/data")" --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 \
      --script "$(cygpath -w "$local_dir/qa_644_ending_stills.gd")" -- "$(cygpath -w "$local_dir/out")" > "$EV/ending-1200x690.log" 2> "$EV/ending-1200x690-stderr.log" )
  rc=$?; t1=$(date +%s)
  cp "$local_dir/out/"*.png "$STAMP/stills/" 2>/dev/null
  echo "packed ending-stills 1200x690 exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$EV/ending-1200x690-stderr.log") )) :: $(grep -aE 'check\(s\), [0-9]+ failure\(s\)' "$EV/ending-1200x690.log" | tail -1 | tr -d '\r')" | tee -a "$EV/packed-console.txt"
elif [ "$STEP" = "windowed" ]; then
  run_probe qa_opening_loop 1200x690 1
  run_probe qa_opening_loop 1200x690 2
  run_probe qa_third_person 1200x690 1
elif [ "$STEP" = "headless" ]; then
  run_headless qa_492_hit_miss_guard tools/qa/qa_492_hit_miss_guard.gd
  run_headless island_hours_smoke tests/island_hours_smoke.gd
  run_headless qa_third_person tools/qa/qa_third_person.gd
elif [ "$STEP" = "jetty" ]; then
  local_dir="$S/jetty"
  rm -rf "$local_dir"; mkdir -p "$local_dir/out" "$local_dir/data"
  cp "$MAIN/docs/qa/652/scripts/qa_652_jetty_walk.gd" "$local_dir/qa_652_jetty_walk.gd"
  cp "$TOOLS/qa_base.gd" "$local_dir/qa_base.gd"
  sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$local_dir/qa_652_jetty_walk.gd"
  log="$EV/jetty-exe.log"; err="$EV/jetty-exe-stderr.log"
  echo "PROBE_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$log"
  t0=$(date +%s)
  ( cd "$local_dir" && STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$G" --main-pack "$(cygpath -w "$EXE")" \
      --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$local_dir/data")" \
      --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 \
      --script "$(cygpath -w "$local_dir/qa_652_jetty_walk.gd")" -- "$(cygpath -w "$local_dir/out")" >> "$log" 2> "$err" )
  rc=$?; t1=$(date +%s)
  echo "packed jetty-walk 1200x690 exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) pack_sha256=$EXE_SHA :: $(grep -aE 'check\(s\), [0-9]+ failure\(s\)' "$log" | tail -1 | tr -d '\r')" | tee -a "$EV/packed-console.txt"
fi
