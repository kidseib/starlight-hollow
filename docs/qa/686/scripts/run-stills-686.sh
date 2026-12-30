#!/bin/bash
# 686: four stills of the Grove glide gap (take-off, mid-glide, landing, reward)
# at two Grove hours. usage: run-stills-686.sh [green-noon dusk]
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$MAIN/docs/qa/686/logs"; S=/c/Users/error/freebuff/build/686-stills; OUT="$MAIN/docs/qa/686/stills"
mkdir -p "$L" "$S" "$OUT"
HOURS="${*:-green-noon dusk}"
for hour in $HOURS; do
  dir="$S/$hour"; rm -rf "$dir"; mkdir -p "$dir/data"
  t0=$(date +%s)
  ( cd "$dir" && env STARLIGHT_QA_GLIDE_STILLS=1 STARLIGHT_QA_HOUR=$hour STARLIGHT_QA_GRABBER=0 timeout 300 "$G" --path "$MAIN/godot" \
      --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$dir/data")" --script res://tools/qa/qa_glide.gd -- "$(cygpath -w "$OUT")" \
      > "$L/stills-$hour.log" 2> "$L/stills-$hour-stderr.log" )
  rc=$?; t1=$(date +%s)
  echo "stills $hour exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$L/stills-$hour-stderr.log") )) :: $(grep -aE 'QA qa_glide|GLIDE686 stills' "$L/stills-$hour.log" | tr -d '\r' | tr '\n' '|' | cut -c1-200)" | tee -a "$L/stills-686.txt"
done
