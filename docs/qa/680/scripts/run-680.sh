#!/bin/bash
# 677: look check across every island at every hour the game has (dev tree,
# no export, VERSION untouched).
#   look       qa_677_look_hours.gd: 7 islands x 7 hours x (arrival + walk) stills
#              into docs/qa/677/stills/ at 1200x690, HUD visible
#   look-after same probe, after the fix, into docs/qa/677/stills-after/
#   boot-headless  game --qa-build-170 headless
#   boot-window    game --qa-build-170 windowed 1200x690 D3D12
#   first_five     res://tools/qa/qa_first_five.gd (headless)
#   third-headless qa_third_person headless
#   third-window   qa_third_person windowed 1200x690
#   island_hours   tests/island_hours_smoke.gd headless
#   stills-guard   qa_491_3p_aim.gd windowed 1200x690 (reticle stills guard)
# Usage: docs/qa/677/scripts/run-677.sh <task> [<task> ...]
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/680/logs"
S=/c/Users/error/freebuff/build/680-run
mkdir -p "$L" "$S"
: >> "$L/console.txt"

run_gui() {
  # run_gui <tag> <script path> <out dir or "-"> <timeout> [env...]
  local tag=$1 script=$2 out=$3 lim=$4; shift 4
  local dir="$S/$tag"
  rm -rf "$dir"; mkdir -p "$dir/data" "$dir/out"
  local outdir="$dir/out"
  [ "$out" != "-" ] && outdir="$out"
  local log="$L/$tag.log" err="$L/$tag-stderr.log"
  local t0=$(date +%s)
  local extra=()
  [ -n "${GUI_EXTRA_ARG:-}" ] && extra=("${GUI_EXTRA_ARG}")
  ( cd "$dir" && env STARLIGHT_QA_GRABBER=0 STARLIGHT_QA_KEEP_SAVE=1 "$@" \
      timeout "$lim" "$G" --path "$ROOT/godot" --windowed --rendering-driver d3d12 \
      --resolution 1200x690 --position 0,0 --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$dir/data")" --script "$script" -- "$(cygpath -w "$outdir")" "${extra[@]}" > "$log" 2> "$err" )
  local rc=$? t1=$(date +%s)
  echo "gui $tag exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) :: $(grep -aE 'QA [a-z0-9_]+: [0-9]+ check|QA680_DONE|BUILD170_EXPORT ok=' "$log" | tail -1 | tr -d '\r')" | tee -a "$L/console.txt"
  grep -a "FAIL\|SCRIPT ERROR" "$log" "$err" | head -5 | tr -d '\r' | tee -a "$L/console.txt"
}

run_headless() {
  local tag=$1 script=$2 lim=$3
  local dir="$S/$tag"
  rm -rf "$dir"; mkdir -p "$dir/data" "$dir/out"
  local log="$L/$tag.log" err="$L/$tag-stderr.log"
  local t0=$(date +%s)
  ( cd "$dir" && STARLIGHT_QA_GRABBER=0 STARLIGHT_QA_KEEP_SAVE=1 timeout "$lim" "$G" --path "$ROOT/godot" \
      --headless --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$dir/data")" \
      --script "$script" -- "$(cygpath -w "$dir/out")" > "$log" 2> "$err" )
  local rc=$? t1=$(date +%s)
  echo "headless $tag exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) :: $(grep -aE 'QA [a-z0-9_]+: [0-9]+ check|Island hours smoke|BUILD170_EXPORT ok=' "$log" | tail -1 | tr -d '\r')" | tee -a "$L/console.txt"
  grep -a "FAIL\|SCRIPT ERROR" "$log" "$err" | head -5 | tr -d '\r' | tee -a "$L/console.txt"
}

run_boot() {
  local mode=$1
  local dir="$S/boot-$mode"
  rm -rf "$dir"; mkdir -p "$dir/data" "$dir/stills"
  local args=(--path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$dir/data")")
  if [ "$mode" = window ]; then args+=(--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0); else args+=(--headless); fi
  local log="$L/boot-$mode.log" err="$L/boot-$mode-stderr.log"
  local t0=$(date +%s)
  timeout 300 "$G" "${args[@]}" -- --qa-build-170 --qa-no-focus-pause --qa-out="$(cygpath -w "$dir/stills")" > "$log" 2> "$err"
  local rc=$? t1=$(date +%s)
  echo "boot-$mode exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) :: $(grep -aE 'BUILD170_EXPORT ok=' "$log" | tail -1 | tr -d '\r' | cut -c1-100)" | tee -a "$L/console.txt"
  grep -a "FAIL\|SCRIPT ERROR\|ERROR:" "$log" "$err" | head -5 | tr -d '\r' | tee -a "$L/console.txt"
}

for task in "$@"; do
  case "$task" in
    before) run_gui life-before "$ROOT/godot/tools/qa/qa_680_ambient_life.gd" "$ROOT/docs/qa/680/stills-before" 420 ;;
    before2) run_gui life-before2 "$ROOT/godot/tools/qa/qa_680_ambient_life.gd" "$ROOT/docs/qa/680/stills-before" 420 ;;
    after) run_gui life-after "$ROOT/godot/tools/qa/qa_680_ambient_life.gd" "$ROOT/docs/qa/680/stills-after" 420 ;;
    after2) run_gui life-after2 "$ROOT/godot/tools/qa/qa_680_ambient_life.gd" "$ROOT/docs/qa/680/stills-after" 420 ;;
    boot-headless) run_boot headless ;;
    boot-window) run_boot window ;;
    first_five)
      dir="$S/first_five"; rm -rf "$dir"; mkdir -p "$dir/data"
      t0=$(date +%s)
      ( cd "$dir" && timeout 420 "$G" --path "$ROOT/godot" --windowed --rendering-driver d3d12 \
          --resolution 1200x690 --position 0,0 --audio-driver Dummy --qa-no-focus-pause \
          --data-root="$(cygpath -w "$dir/data")" -- --qa-first-five --qa-out="$(cygpath -w "$dir/data")" \
          --qa-first-five-budget=240 > "$L/first_five.log" 2> "$L/first_five-stderr.log" )
      rc=$?; t1=$(date +%s)
      echo "first_five exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$L/first_five-stderr.log") )) report=$(ls "$dir/data"/first_five.json 2>/dev/null | wc -l) :: $(grep -aE 'FIRSTFIVE|ROUTE_REPORT|check\(s\)|route (ok|failed|PASS|FAIL)' "$L/first_five.log" | tail -2 | tr -d '\r' | cut -c1-160)" | tee -a "$L/console.txt"
      grep -a "FAIL\|SCRIPT ERROR" "$L/first_five.log" "$L/first_five-stderr.log" | head -6 | tr -d '\r' | tee -a "$L/console.txt" ;;
    third-headless) run_headless third-headless res://tools/qa/qa_third_person.gd 300 ;;
    third-window) run_gui third-window res://tools/qa/qa_third_person.gd - 300 ;;
    island_hours)
      t0=$(date +%s)
      timeout 300 "$G" --headless --path "$ROOT/godot" --audio-driver Dummy --script res://tests/island_hours_smoke.gd > "$L/island_hours.log" 2> "$L/island_hours-stderr.log"
      rc=$?; t1=$(date +%s)
      echo "headless island_hours exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$L/island_hours-stderr.log") )) :: $(grep -aE 'QA island_hours|check\(s\)' "$L/island_hours.log" | tail -1 | tr -d '\r')" | tee -a "$L/console.txt"
      grep -a "FAIL\|SCRIPT ERROR" "$L/island_hours.log" "$L/island_hours-stderr.log" | head -5 | tr -d '\r' | tee -a "$L/console.txt" ;;
    stills-guard) run_gui stills-guard res://tools/qa/qa_581_hud_legibility.gd - 400 ;;
    aim-guard) run_gui aim-guard res://tools/qa/qa_491_3p_aim.gd - 300 ;;
    look-guard) run_gui look-guard res://tools/qa/qa_489_look_flicker.gd - 300 ;;
    sign-guard) run_gui sign-guard res://tools/qa/qa_515_sign_depth.gd - 600 ;;
    *) echo "unknown task: $task" >&2; exit 2 ;;
  esac
done
