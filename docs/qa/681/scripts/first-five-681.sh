#!/bin/bash
# 681: repeat qa_first_five with the same runner flags as piece 680, on one
# tree, N times. Fresh data root per run. usage: first-five-681.sh <tag> <project godot dir> <runs>
# Logs: docs/qa/681/logs/ff-<tag>-run<k>.log and -stderr.log; summary appended to
# docs/qa/681/logs/first-five-681.txt
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
EV="$MAIN/docs/qa/681/logs"
S=/c/Users/error/freebuff/build/681-ff
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
TAG="${1:?tag}"; PROJ="${2:?project godot dir}"; RUNS="${3:-3}"
mkdir -p "$EV"
for k in $(seq 1 "$RUNS"); do
  dir="$S/$TAG-$k"; rm -rf "$dir"; mkdir -p "$dir/data"
  log="$EV/ff-$TAG-run$k.log"; err="$EV/ff-$TAG-run$k-stderr.log"
  t0=$(date +%s)
  ( cd "$dir" && timeout 420 "$G" --path "$PROJ" --windowed --rendering-driver d3d12 \
      --resolution 1200x690 --position 0,0 --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$dir/data")" -- --qa-first-five --qa-out="$(cygpath -w "$dir/data")" \
      --qa-first-five-budget=240 > "$log" 2> "$err" )
  rc=$?; t1=$(date +%s)
  fails=$(grep -ac "^FAIL:" "$log")
  beats=$(grep -a "ROUTE_REPORT" "$log" | grep -ao '"beat_gate_pass":[a-z]*' | head -1)
  reached=$(grep -ac "PASS: The route reached the lesson" "$log")
  solved=$(grep -ac "PASS: The physical lesson is solved on foot" "$log")
  route=$(grep -a "ROUTE_REPORT" "$log" | grep -ao '"route_ok":[a-z]*\|"ok":[a-z]*\|"result":"[a-z_]*"' | head -2 | tr '\n' ' ')
  line="ff $TAG run=$k exit=$rc sec=$((t1-t0)) stderr=$(( $(stat -c %s "$err") )) FAIL=$fails reached=$reached solved=$solved $beats $route :: $(grep -a 'FAIL:' "$log" | head -2 | tr -d '\r' | tr '\n' '|' | cut -c1-120)"
  echo "$line" | tee -a "$EV/first-five-681.txt"
done
