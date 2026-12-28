#!/bin/bash
# 646: THE PROOF - closing-card rect check and card stills from the sealed
# 11.114 EXE (mode=main-pack) at 1200x690 and 1280x720. Probe:
# tools/qa/qa_644_ending_stills.gd (12 checks: panel + 3 labels + button wholly
# inside root.get_visible_rect(), card node count, all-inside, 4 stills, save).
# usage: card-check-646.sh
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.114
STAMP="$CLONE/godot/build/windows-11.114-final"
EXE="$STAMP/StarlightHollow.exe"
S=/c/Users/error/freebuff/build/646-export-scratch/card
EV="$MAIN/docs/qa/646/logs"
IMG="$MAIN/docs/qa/646-build/stills"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV" "$IMG"
: > "$EV/card-console.txt"
run_res() {
  local res="$1" w="$2" h="$3"
  local d="$S/$res"
  rm -rf "$d"
  mkdir -p "$d/out" "$d/data" "$IMG/$res"
  cp "$EXE" "$d/pack.exe"
  cp "$CLONE/godot/tools/qa/qa_base.gd" "$d/qa_base.gd"
  sed 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$CLONE/godot/tools/qa/qa_644_ending_stills.gd" > "$d/qa_644_ending_stills.gd"
  local t0=$(date +%s)
  ( cd "$d" && STARLIGHT_QA_GRABBER=0 "$G" --main-pack "$(cygpath -w "$d/pack.exe")" --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$d/data")" --windowed --rendering-driver d3d12 --resolution "${w}x${h}" --position 0,0 \
      --script "$(cygpath -w "$d/qa_644_ending_stills.gd")" -- "$(cygpath -w "$d/out")" > "$EV/card-$res.log" 2> "$EV/card-$res-stderr.log" )
  local rc=$?
  local t1=$(date +%s)
  cp "$d/out/"*.png "$IMG/$res/" 2>/dev/null
  echo "card-$res exit=$rc sec=$((t1-t0)) pack_sha256=$(sha256sum "$d/pack.exe" | awk '{print $1}') stderr=$(stat -c %s "$EV/card-$res-stderr.log") :: $(grep -aE 'check\(s\), [0-9]+ failure\(s\)' "$EV/card-$res.log" | tail -1 | tr -d '\r')" >> "$EV/card-console.txt"
  grep -a "END645_CARD card panel\|END645_CARD card label 'Every\|END645_CARD card button\|END644_STILL window" "$EV/card-$res.log" | cut -c1-230 >> "$EV/card-console.txt"
}
run_res 1200x690 1200 690
run_res 1280x720 1280 720
cat "$EV/card-console.txt"
ls -l "$IMG/1200x690" "$IMG/1280x720" >> "$EV/card-console.txt"
