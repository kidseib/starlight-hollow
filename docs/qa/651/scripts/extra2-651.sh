#!/bin/bash
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
EV="$MAIN/docs/qa/651/logs"
S=/c/Users/error/freebuff/build/651-run/extra
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EXE=/c/Users/error/freebuff/build/StarlightHollow-11.116-2026-12-28/StarlightHollow.exe
TOOLS=/c/Users/error/freebuff/build/starlight-build-11.116/godot/tools/qa
tag=116-1280-run2; d="$S/$tag"; rm -rf "$d"; mkdir -p "$d/out" "$d/data"
cp "$TOOLS/qa_opening_loop.gd" "$d/qa_opening_loop.gd"; cp "$TOOLS/qa_base.gd" "$d/qa_base.gd"
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$d/qa_opening_loop.gd"
log="$EV/extra-$tag.log"; err="$EV/extra-$tag-stderr.log"
echo "PROBE_BIN pack=$EXE sha=$(sha256sum "$EXE" | awk '{print $1}')" > "$log"
t0=$(date +%s)
( cd "$d" && STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$G" --main-pack "$(cygpath -w "$EXE")" \
    --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$d/data")" \
    --windowed --rendering-driver d3d12 --resolution 1280x720 --position 0,0 \
    --script "$(cygpath -w "$d/qa_opening_loop.gd")" -- "$(cygpath -w "$d/out")" >> "$log" 2> "$err" )
rc=$?; t1=$(date +%s)
echo "$tag exit=$rc sec=$((t1-t0)) $(grep -aE 'check\(s\), [0-9]+ failure\(s\)|^PAYOFF_FRAME|^START_WINDOW' "$log" | tr -d '\r' | tr '\n' ' ')" >> "$EV/extra-console.txt"
cd "$MAIN" && bash docs/qa/651/scripts/packed-651.sh headless
date -u +%H:%M:%S
cat "$EV/extra-console.txt"
