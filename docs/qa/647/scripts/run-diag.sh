#!/bin/bash
# 647: run the diagnostic copy of qa_opening_loop on the dev tree (no pack).
# usage: run-diag.sh <res> <tag>  (e.g. 1200x690 r1200)
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
D=/c/Users/error/freebuff/build/647-diag/run
EV=/c/Users/error/freebuff/build/647-diag/ev
RES="$1"; TAG="$2"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV" "$D/data-$TAG" "$D/out-$TAG"
t0=$(date +%s)
( cd "$D" && STARLIGHT_QA_GRABBER=0 "$G" --path "C:/Users/error/freebuff/projects/StarlightHollow/godot" --audio-driver Dummy --qa-no-focus-pause \
    --data-root="$(cygpath -w "$D/data-$TAG")" --windowed --rendering-driver d3d12 --resolution "$RES" --position 0,0 \
    --script "$(cygpath -w "$D/qa_opening_loop.gd")" -- "$(cygpath -w "$D/out-$TAG")" > "$EV/diag-$TAG.log" 2> "$EV/diag-$TAG-stderr.log" )
rc=$?
t1=$(date +%s)
echo "diag $TAG res=$RES exit=$rc sec=$((t1-t0))"
grep -a "DIAG_\|DESTINATION_\|PAYOFF_FRAME\|HANDOFF\|QA qa_opening_loop" "$EV/diag-$TAG.log" | cut -c1-330
