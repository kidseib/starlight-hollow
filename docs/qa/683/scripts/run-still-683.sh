#!/bin/bash
# 683: stills of the carry stand at the failed distance, one hour per launch.
# usage: run-still-683.sh <tag> <project godot dir> <out dir>
# Runs dawn and green-noon on the tree at <project godot dir>; logs to
# docs/qa/683/logs/reach-<tag>-<hour>.log(-stderr.log).
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
EV="$MAIN/docs/qa/683/logs"
S=/c/Users/error/freebuff/build/683-still
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
TAG="${1:?tag}"; PROJ="${2:?project godot dir}"; OUT="${3:?out dir}"
mkdir -p "$EV" "$OUT"
for hour in dawn green-noon; do
  dir="$S/$TAG-$hour"; rm -rf "$dir"; mkdir -p "$dir/data"
  log="$EV/reach-$TAG-$hour.log"; err="$EV/reach-$TAG-$hour-stderr.log"
  t0=$(date +%s)
  ( cd "$dir" && env STARLIGHT_QA_HOUR=$hour timeout 300 "$G" --path "$PROJ" --windowed --rendering-driver d3d12 \
      --resolution 1200x690 --position 0,0 --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$dir/data")" --script "$MAIN/docs/qa/683/scripts/qa_683_reach_still.gd" -- "$(cygpath -w "$OUT")" \
      > "$log" 2> "$err" )
  rc=$?; t1=$(date +%s)
  echo "reach $TAG $hour exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) :: $(grep -aE 'REACH683 hour|check\(s\), [0-9]+ failure|FAIL:' "$log" "$err" | tr -d '\r' | tr '\n' '|' | cut -c1-330)" | tee -a "$EV/reach-still-683.txt"
done
