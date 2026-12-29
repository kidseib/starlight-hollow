#!/bin/bash
# 661: smoke set (dev project, no export) plus the ending gates:
# qa_third_person headless+windowed, boots headless+windowed, hit_miss,
# finale_smoke (headless gate), qa_643_ending (windowed ending probe).
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/661/logs"
S=/c/Users/error/freebuff/build/661-smoke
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
  STARLIGHT_QA_GRABBER=0 "$G" "${args[@]}" --script "res://tools/qa/$name.gd" -- "$(cygpath -w "$dir/out")" > "$log" 2> "$err"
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
  "$G" "${args[@]}" -- --qa-build-170 --qa-no-focus-pause --qa-out="$(cygpath -w "$dir/stills")" > "$log" 2> "$err"
  local rc=$? t1=$(date +%s)
  echo "boot-$mode exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$err") :: $(grep -aE 'BUILD170_EXPORT' "$log" | tail -1 | tr -d '\r' | cut -c1-100)" | tee -a "$L/smoke-console.txt"
  grep -a "FAIL\|SCRIPT ERROR\|ERROR:" "$log" "$err" | head -5 | tr -d '\r' | tee -a "$L/smoke-console.txt"
}
run_finale() {
  local log="$L/smoke-finale_smoke-headless.log" err="$L/smoke-finale_smoke-headless-stderr.log"
  local t0=$(date +%s)
  "$G" --headless --path "$ROOT/godot" --audio-driver Dummy --script res://tests/finale_smoke.gd > "$log" 2> "$err"
  local rc=$? t1=$(date +%s)
  echo "headless finale_smoke exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$err") :: $(grep -aE 'QA finale' "$log" | tail -1 | tr -d '\r')" | tee -a "$L/smoke-console.txt"
  grep -a "FAIL\|SCRIPT ERROR" "$log" "$err" | head -5 | tr -d '\r' | tee -a "$L/smoke-console.txt"
}
run_probe headless qa_third_person
run_probe windowed qa_third_person
run_boot headless
run_boot windowed
run_probe headless qa_492_hit_miss_guard
run_finale
run_probe windowed qa_643_ending
echo SMOKE_DONE >> "$L/smoke-console.txt"
