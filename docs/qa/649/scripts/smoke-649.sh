#!/bin/bash
# 649 colour pass: dev-tree smoke, boots, stills and windowed probes (no export
# this turn). usage: smoke-649.sh <headless|boots|ending|probes|all>
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
cd "$MAIN" || exit 2
GC="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64.exe"
LOGS="$MAIN/docs/qa/649/logs"
IMG="$MAIN/docs/qa/649/stills-15"
S="$TEMP/649-run"
mkdir -p "$LOGS" "$IMG" "$S"
step="${1:-all}"
[ "$step" = "headless" ] && : > "$LOGS/smoke-console.txt"

if [ "$step" = "headless" ] || [ "$step" = "all" ]; then
  for item in "qa_492_hit_miss_guard:res://tools/qa/qa_492_hit_miss_guard.gd" "island_hours_smoke:res://tests/island_hours_smoke.gd" "qa_third_person:res://tools/qa/qa_third_person.gd"; do
    name="${item%%:*}"; script="${item#*:}"
    t0=$(date +%s)
    "$GC" --headless --path godot --audio-driver Dummy --qa-no-focus-pause --script "$script" -- "$(cygpath -w "$S/out-$name")" > "$LOGS/smoke-$name.log" 2>&1
    rc=$?; t1=$(date +%s)
    line=$(grep -aE "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|guard:" "$LOGS/smoke-$name.log" | tail -1 | tr -d '\r')
    echo "headless $name exit=$rc sec=$((t1-t0)) stderr_errors=$(grep -a -c 'SCRIPT ERROR' "$LOGS/smoke-$name.log") :: $line" >> "$LOGS/smoke-console.txt"
  done
  cat "$LOGS/smoke-console.txt"
fi

if [ "$step" = "boots" ] || [ "$step" = "all" ]; then
  t0=$(date +%s)
  "$GC" --headless --path godot --audio-driver Dummy --qa-build-170 --qa-no-focus-pause --qa-out="$(cygpath -w "$S/boot-headless")" > "$LOGS/boot-headless.log" 2>&1
  rc=$?; t1=$(date +%s)
  echo "boot-headless exit=$rc sec=$((t1-t0)) :: $(grep -a 'BUILD170_EXPORT ok=' "$LOGS/boot-headless.log" | tail -1 | tr -d '\r')" >> "$LOGS/smoke-console.txt"
  t0=$(date +%s)
  "$G" --path godot --audio-driver Dummy --qa-build-170 --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --qa-out="$(cygpath -w "$IMG")" > "$LOGS/boot-window.log" 2>&1
  rc=$?; t1=$(date +%s)
  echo "boot-window exit=$rc sec=$((t1-t0)) :: $(grep -a 'BUILD170_EXPORT ok=' "$LOGS/boot-window.log" | tail -1 | tr -d '\r')" >> "$LOGS/smoke-console.txt"
  echo "boot-window window: $(grep -a 'BUILD170_EXPORT engine=' "$LOGS/boot-window.log" | grep -o 'window=([0-9, ]*)' | head -1) $(grep -a 'START_WINDOW' "$LOGS/boot-window.log" | head -1 | tr -d '\r')" >> "$LOGS/smoke-console.txt"
  t0=$(date +%s)
  "$G" --path godot --audio-driver Dummy --qa-start294 --qa-tag=gl --qa-no-focus-pause --windowed --rendering-method gl_compatibility --rendering-driver opengl3 --resolution 1200x690 --position 0,0 --qa-out="$(cygpath -w "$S/gl-stills")" > "$LOGS/boot-gl.log" 2>&1
  rc=$?; t1=$(date +%s)
  echo "boot-gl exit=$rc sec=$((t1-t0)) :: $(grep -a 'START294 summary' "$LOGS/boot-gl.log" | tail -1 | cut -c1-200 | tr -d '\r')" >> "$LOGS/smoke-console.txt"
  echo "boot-gl stills: $(ls "$S/gl-stills" 2>/dev/null | tr '\n' ' ')" >> "$LOGS/smoke-console.txt"
  tail -6 "$LOGS/smoke-console.txt"
fi

if [ "$step" = "ending" ] || [ "$step" = "all" ]; then
  t0=$(date +%s)
  STARLIGHT_QA_GRABBER=0 "$G" --path godot --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script "res://tools/qa/qa_644_ending_stills.gd" -- "$(cygpath -w "$IMG")" > "$LOGS/ending-stills.log" 2>&1
  rc=$?; t1=$(date +%s)
  echo "ending-stills exit=$rc sec=$((t1-t0)) :: $(grep -aE 'check\(s\), [0-9]+ failure\(s\)' "$LOGS/ending-stills.log" | tail -1 | tr -d '\r')" >> "$LOGS/smoke-console.txt"
  echo "ending-stills window: $(grep -a 'START_WINDOW' "$LOGS/ending-stills.log" | head -1 | tr -d '\r')"
  ls "$IMG" | tr '\n' ' '; echo
fi

if [ "$step" = "probes" ] || [ "$step" = "all" ]; then
  mkdir -p "$S/gl-stills"
  cp "$S/gl-stills/"*.png "$IMG/" 2>/dev/null
  for name in qa_opening_loop qa_third_person; do
    t0=$(date +%s)
    STARLIGHT_QA_GRABBER=0 "$G" --path godot --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --script "res://tools/qa/$name.gd" -- "$(cygpath -w "$S/out-win-$name")" > "$LOGS/probes-1200-$name.log" 2>&1
    rc=$?; t1=$(date +%s)
    echo "windowed $name exit=$rc sec=$((t1-t0)) $(grep -a 'START_WINDOW' "$LOGS/probes-1200-$name.log" | head -1 | tr -d '\r') :: $(grep -aE 'check\(s\), [0-9]+ failure\(s\)' "$LOGS/probes-1200-$name.log" | tail -1 | tr -d '\r')" >> "$LOGS/smoke-console.txt"
  done
  grep -a "windowed " "$LOGS/smoke-console.txt"
fi
