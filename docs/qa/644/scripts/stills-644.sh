#!/bin/bash
# 644: stills of the ending from inside the sealed EXE (mode=main-pack, 1200x690
# D3D12, STARLIGHT_QA_GRABBER=0). Probe: qa_644_ending_stills.gd.
# usage: stills-644.sh <stamp-dir> <scratch-dir> <out-image-dir> <evidence-logs-dir>
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
STAMP="$1"
S="$2"
OUTIMG="$3"
EV="$4"
CLONE=/c/Users/error/freebuff/build/starlight-build-11.113
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
rm -rf "$S"
mkdir -p "$S/out" "$S/data" "$OUTIMG" "$EV"
cp "$STAMP/StarlightHollow.exe" "$S/pack.exe"
cp "$CLONE/godot/tools/qa/qa_base.gd" "$S/qa_base.gd"
sed 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$CLONE/godot/tools/qa/qa_644_ending_stills.gd" > "$S/qa_644_ending_stills.gd"
t0=$(date +%s)
( cd "$S" && STARLIGHT_QA_GRABBER=0 "$G" --main-pack "$(cygpath -w "$S/pack.exe")" --audio-driver Dummy --qa-no-focus-pause \
    --data-root="$(cygpath -w "$S/data")" --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 \
    --script "$(cygpath -w "$S/qa_644_ending_stills.gd")" -- "$(cygpath -w "$S/out")" > "$EV/qa_644_ending_stills.log" 2> "$EV/qa_644_ending_stills-stderr.log" )
rc=$?
t1=$(date +%s)
cp "$S/out/"*.png "$OUTIMG/" 2>/dev/null
echo "qa_644_ending_stills exit=$rc sec=$((t1-t0)) pack_sha256=$(sha256sum "$S/pack.exe" | awk '{print $1}') :: $(grep -aE 'check\(s\), [0-9]+ failure\(s\)' "$EV/qa_644_ending_stills.log" | tail -1 | tr -d '\r')" > "$EV/stills-console.txt"
grep -a "END644_STILL\|START_WINDOW\|PROBE_BIN " "$EV/qa_644_ending_stills.log" | cut -c1-220 >> "$EV/stills-console.txt"
ls -l "$OUTIMG" >> "$EV/stills-console.txt"
cat "$EV/stills-console.txt"
