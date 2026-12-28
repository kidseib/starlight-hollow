#!/bin/bash
# 651: extra payoff runs at 1200x690 - a third run of the packed 11.116 EXE and a
# like-for-like control run of the 11.115 EXE (Desktop copy) on the same host at
# the same hour, both with the same probe flags and the tree's own qa_opening_loop.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
EV="$MAIN/docs/qa/651/logs"
S=/c/Users/error/freebuff/build/651-run/extra
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
runp() {
  local exe="$1" tools="$2" tag="$3" res="$4"
  local d="$S/$tag"
  rm -rf "$d"; mkdir -p "$d/out" "$d/data"
  cp "$tools/qa_opening_loop.gd" "$d/qa_opening_loop.gd"
  cp "$tools/qa_base.gd" "$d/qa_base.gd"
  sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$d/qa_opening_loop.gd"
  local log="$EV/extra-$tag.log" err="$EV/extra-$tag-stderr.log"
  echo "PROBE_BIN pack=$exe sha=$(sha256sum "$exe" | awk '{print $1}')" > "$log"
  local t0=$(date +%s)
  ( cd "$d" && STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$exe")" "$G" --main-pack "$(cygpath -w "$exe")" \
      --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$d/data")" \
      --windowed --rendering-driver d3d12 --resolution "$res" --position 0,0 \
      --script "$(cygpath -w "$d/qa_opening_loop.gd")" -- "$(cygpath -w "$d/out")" >> "$log" 2> "$err" )
  local rc=$? t1=$(date +%s)
  echo "$tag exit=$rc sec=$((t1-t0)) $(grep -aE 'check\(s\), [0-9]+ failure\(s\)|^PAYOFF_FRAME|^START_WINDOW' "$log" | tr -d '\r' | tr '\n' ' ')" >> "$EV/extra-console.txt"
}
: > "$EV/extra-console.txt"
runp "/c/Users/error/freebuff/build/StarlightHollow-11.116-2026-12-28/StarlightHollow.exe" "/c/Users/error/freebuff/build/starlight-build-11.116/godot/tools/qa" 116-1200-run3 1200x690
runp "/c/Users/error/Desktop/StarlightHollow-11.115-2026-12-28/StarlightHollow.exe" "/c/Users/error/freebuff/build/starlight-build-11.115/godot/tools/qa" 115-1200-control 1200x690
cat "$EV/extra-console.txt"
date -u +%H:%M:%S
