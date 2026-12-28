#!/bin/bash
# 641b run 2: stills from the sealed EXE (mode=main-pack): the two record
# stills (hub arrival, Star Tree portrait) from the fresh gate-d tree probes,
# plus the PATH5 arrival still again (pad2 now on the west shoulder).
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.112
STAMP="$CLONE/godot/build/windows-11.112-final"
S=/c/Users/error/freebuff/build/641b-export-scratch/stills-d
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/641b/logs/export-d"
OUTIMG="$MAIN/docs/qa/641b/stills/export"
ARV="$MAIN/docs/qa/641b/stills/arrival-d"
rm -rf "$S"
mkdir -p "$S/out" "$S/data" "$OUTIMG" "$ARV" "$EV"
cp "$STAMP/StarlightHollow.exe" "$S/pack.exe"
cp "$CLONE/godot/tools/qa/qa_base.gd" "$S/qa_base.gd"
for name in qa_641_stills qa_641_arrival_still; do
  sed 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$CLONE/godot/tools/qa/$name.gd" > "$S/$name.gd"
done
: > "$EV/stills-console.txt"
run_still() {
  local name="$1"
  rm -f "$S/out/"*.png
  local t0=$(date +%s)
  ( cd "$S" && STARLIGHT_QA_GRABBER=0 "$G" --main-pack "$(cygpath -w "$S/pack.exe")" --audio-driver Dummy --qa-no-focus-pause \
      --data-root="$(cygpath -w "$S/data")" --windowed --rendering-driver d3d12 --resolution 1280x720 --position 0,0 \
      --script "$(cygpath -w "$S/$name.gd")" -- "$(cygpath -w "$S/out")" > "$EV/$name.log" 2> "$EV/$name-stderr.log" )
  local rc=$?
  local t1=$(date +%s)
  echo "$name exit=$rc sec=$((t1-t0)) pack_sha256=$(sha256sum "$S/pack.exe" | awk '{print $1}') :: $(grep -aE 'check\(s\), [0-9]+ failure\(s\)' "$EV/$name.log" | tail -1 | tr -d '\r')" >> "$EV/stills-console.txt"
}
run_still qa_641_stills
cp "$S/out/641-hub-load-in.png" "$S/out/641-star-tree-close.png" "$OUTIMG/"
run_still qa_641_arrival_still
cp "$S/out/641-arrival-path5.png" "$ARV/"
grep -a "ARR641\|STILL641" "$EV/qa_641_stills.log" "$EV/qa_641_arrival_still.log" | cut -c1-200 >> "$EV/stills-console.txt"
cat "$EV/stills-console.txt"
