#!/bin/bash
# 647: qa_opening_loop on the dev tree (no pack exists for the fixed code) at
# one window size. Same args as the sealed runner: Dummy audio, fresh data root,
# windowed D3D12, STARLIGHT_QA_GRABBER=0, one run at a time.
# usage: probe-647.sh <1200x690|1280x720>
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
RES="$1"
SHORT="${RES%%x*}"
S=/c/Users/error/freebuff/build/647-probes/run-$RES
EV="$MAIN/docs/qa/647c/logs"
ST="$MAIN/docs/qa/647c/stills-$SHORT"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
rm -rf "$S"; mkdir -p "$S/out" "$S/data" "$EV" "$ST"
cp "$MAIN/godot/tools/qa/qa_base.gd" "$S/qa_base.gd"
sed 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$MAIN/godot/tools/qa/qa_opening_loop.gd" > "$S/qa_opening_loop.gd"
t0=$(date +%s)
( cd "$S" && STARLIGHT_QA_GRABBER=0 "$G" --path "C:/Users/error/freebuff/projects/StarlightHollow/godot" --audio-driver Dummy --qa-no-focus-pause \
    --data-root="$(cygpath -w "$S/data")" --windowed --rendering-driver d3d12 --resolution "$RES" --position 0,0 \
    --script "$(cygpath -w "$S/qa_opening_loop.gd")" -- "$(cygpath -w "$S/out")" > "$EV/qa_opening_loop-$RES.log" 2> "$EV/qa_opening_loop-$RES-stderr.log" )
rc=$?
t1=$(date +%s)
cp "$S/out/"*.png "$ST/" 2>/dev/null
: > "$EV/probe-runs-$RES.txt"
echo "PROBE_BIN mode=dev-tree tree=$MAIN/godot head=$(cd "$MAIN" && git rev-parse --short HEAD) res=$RES engine=$G" > "$EV/probe-runs-$RES.txt"
echo "windowed qa_opening_loop exit=$rc sec=$((t1-t0)) stderr_bytes=$(stat -c %s "$EV/qa_opening_loop-$RES-stderr.log") start_window=$(grep -m1 -a '^START_WINDOW' "$EV/qa_opening_loop-$RES.log" | tr -d '\r') :: $(grep -a 'check(s),' "$EV/qa_opening_loop-$RES.log" | tail -1 | tr -d '\r')" >> "$EV/probe-runs-$RES.txt"
cat "$EV/probe-runs-$RES.txt"
grep -a "DESTINATION_\|PAYOFF_FRAME\|HANDOFF\|^ERROR: FAIL\|FAIL:" "$EV/qa_opening_loop-$RES.log" "$EV/qa_opening_loop-$RES-stderr.log" | cut -c1-230
ls "$ST"
