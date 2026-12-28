#!/bin/bash
# 646: qa_opening_loop on the sealed 11.114 EXE at 1280x720, the resolution it
# was written for (its destination checks were not touched; the 1200x690
# visible=false result stays an open finding). Same run_probe body as
# docs/qa/646/scripts/probes-windowed-646.sh, single probe, 1280x720.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.114
EXE="$CLONE/godot/build/windows-11.114-final/StarlightHollow.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
TOOLS="$CLONE/godot/tools/qa"
S=/c/Users/error/freebuff/build/646-probes-1280
EV="$MAIN/docs/qa/646/logs/probes-1280"
NAME=qa_opening_loop
rm -rf "$S"
mkdir -p "$S/out" "$S/data" "$EV"
cp "$TOOLS/$NAME.gd" "$S/$NAME.gd"
cp "$TOOLS/qa_base.gd" "$S/qa_base.gd"
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$S/$NAME.gd"
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
t0=$(date +%s)
( cd "$S" && STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy --qa-no-focus-pause \
    --data-root="$(cygpath -w "$S/data")" --windowed --rendering-driver d3d12 --resolution 1280x720 --position 0,0 \
    --script "$(cygpath -w "$S/$NAME.gd")" -- "$(cygpath -w "$S/out")" > "$EV/$NAME-1280x720.log" 2> "$EV/$NAME-1280x720-stderr.log" )
rc=$?
t1=$(date +%s)
{
  echo "windowed $NAME 1280x720 exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$EV/$NAME-1280x720-stderr.log") pack_sha256=$EXE_SHA start_window=$(grep -m1 -a '^START_WINDOW' "$EV/$NAME-1280x720.log" | tr -d '\r') :: $(grep -aE "check\(s\), [0-9]+ failure\(s\)" "$EV/$NAME-1280x720.log" | tail -1 | tr -d '\r')"
  grep -a "DESTINATION_\|PAYOFF_FRAME\|OPENING_LOOP: \|^PASS: The destination" "$EV/$NAME-1280x720.log" | cut -c1-230
} > "$EV/probe-runs-1280.txt"
cat "$EV/probe-runs-1280.txt"
