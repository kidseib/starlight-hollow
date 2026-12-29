#!/bin/bash
# 660: smoke set on the dev project (no export): qa_643_ending (the gate entry
# `ending643|window|tools/qa/qa_643_ending.gd`) started the way run_suite.sh
# starts a window entry, plus qa_third_person headless and windowed 1200x690,
# boots headless and windowed 1200x690, qa_492_hit_miss_guard.
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/660/logs"
S=/c/Users/error/freebuff/build/660-smoke
rm -rf "$S"; mkdir -p "$S" "$L"
: > "$L/smoke-console.txt"
run_probe() {
  local mode=$1 name=$2
  local dir="$S/probes/$name-$mode"
  mkdir -p "$dir/out" "$dir/data"
  local args=(--path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$dir/data")")
  if [ "$mode" = windowed ]; then args+=(--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0); else args+=(--headless); fi
  local log="$L/smoke-$name-$mode.log" err="$L/smoke-$name-$mode-stderr.log"
  local t0=$(date +%s)
  STARLIGHT_QA_GRABBER=0 timeout 300 "$G" "${args[@]}" --script "res://tools/qa/$name.gd" -- "$(cygpath -w "$dir/out")" > "$log" 2> "$err"
  local rc=$? t1=$(date +%s)
  echo "$mode $name exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$err") :: $(grep -aE 'check\(s\), [0-9]+ failure|guard:|failure\(s\)' "$log" | tail -1 | tr -d '\r')" | tee -a "$L/smoke-console.txt"
  grep -a "FAIL\|SCRIPT ERROR" "$log" "$err" | head -5 | tr -d '\r' | tee -a "$L/smoke-console.txt"
}
run_boot() {
  local mode=$1
  local dir="$S/boot-$mode"
  rm -rf "$dir"; mkdir -p "$dir/data" "$dir/stills"
  local args=(--path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$dir/data")")
  if [ "$mode" = windowed ]; then args+=(--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0); else args+=(--headless); fi
  local log="$L/smoke-boot-$mode.log" err="$L/smoke-boot-$mode-stderr.log"
  local t0=$(date +%s)
  timeout 300 "$G" "${args[@]}" -- --qa-build-170 --qa-no-focus-pause --qa-out="$(cygpath -w "$dir/stills")" > "$log" 2> "$err"
  local rc=$? t1=$(date +%s)
  echo "boot-$mode exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$err") :: $(grep -aE 'BUILD170_EXPORT' "$log" | tail -1 | tr -d '\r' | cut -c1-100)" | tee -a "$L/smoke-console.txt"
  grep -a "FAIL\|SCRIPT ERROR\|ERROR:" "$log" "$err" | head -5 | tr -d '\r' | tee -a "$L/smoke-console.txt"
}
# Gate entry ending643: 1280x720, as run_suite.sh starts a window entry.
run_ending() {
  local dir="$S/ending643"
  mkdir -p "$dir/data"
  local log="$L/smoke-ending643.log" err="$L/smoke-ending643-stderr.log"
  local t0=$(date +%s)
  timeout 900 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
    --data-root="$(cygpath -w "$dir/data")" --path "$ROOT/godot" \
    --script "res://tools/qa/qa_643_ending.gd" > "$log" 2> "$err"
  local rc=$? t1=$(date +%s)
  echo "windowed ending643 (qa_643_ending.gd, 1280x720) exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$err") :: $(grep -aE 'check\(s\), [0-9]+ failure|failure\(s\)' "$log" | tail -1 | tr -d '\r')" | tee -a "$L/smoke-console.txt"
  grep -a "END643 probe\|^FAIL\|SCRIPT ERROR" "$log" "$err" | head -8 | tr -d '\r' | tee -a "$L/smoke-console.txt"
}
run_probe headless qa_third_person
run_probe windowed qa_third_person
run_boot headless
run_boot windowed
run_probe headless qa_492_hit_miss_guard
run_ending
echo SMOKE_DONE
