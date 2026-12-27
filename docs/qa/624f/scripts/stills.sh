#!/bin/bash
# Sealed-EXE stills: 170-06 boot camera and the 623 look shots, windowed D3D12.
# usage: stills.sh <sealed-exe> <engine-console-exe> <clone-godot-tools-qa-dir> <scratch-dir> <evidence-probes-dir> <evidence-stills-dir>
set -u
EXE="$1"
G="$2"
TOOLS="$3"
S="$4"
EVP="$5"
EVS="$6"
mkdir -p "$S/stills" "$EVP" "$EVS"
run_still() {
  local tag="$1" name="$2" prefix="$3"; shift 3
  local dir="$S/stills/$tag"
  rm -rf "$dir"
  mkdir -p "$dir/out" "$dir/data"
  cp "$TOOLS/$name.gd" "$dir/$name.gd"
  cp "$TOOLS/qa_base.gd" "$dir/qa_base.gd"
  sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$dir/$name.gd"
  local t0=$(date +%s)
  ( cd "$dir" && env "$@" "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$dir/data")" --windowed --rendering-driver d3d12 --resolution 1280x720 --position 0,0 \
      --script "$(cygpath -w "$dir/$name.gd")" -- "$(cygpath -w "$dir/out")" > "$EVP/stills-$tag.log" 2> "$EVP/stills-$tag-stderr.log" )
  local rc=$?
  local t1=$(date +%s)
  local errb=$(stat -c %s "$EVP/stills-$tag-stderr.log")
  mkdir -p "$EVS"
  cp "$dir/out/"*.png "$EVS/" 2>/dev/null
  local line=$(grep -E "check\(s\), [0-9]+ failure\(s\)" "$EVP/stills-$tag.log" | tail -1 | tr -d '\r')
  echo "windowed stills-$tag exit=$rc sec=$((t1-t0)) stderr=$errb :: $line" >> "$EVP/probe-runs.txt"
}
run_still 17006 qa_621_stills 624f S621_17006=1 S621_PREFIX=624f
run_still 623 qa_623_stills 624f S623_PREFIX=624f S623_SHOTS=bridge,spawn,archpath,tree15,market
cat "$EVP/probe-runs.txt"
