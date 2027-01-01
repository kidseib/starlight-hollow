#!/usr/bin/env bash
# 740 audit: run other probes from INSIDE the sealed 11.129 pack (--main-pack):
#   probe_731.gd mode world   -> pins and the five-view draw/tris numbers
#   probe_738.gd modes geom, batches -> metadata, orbs, batch list
# Arguments: <tag> <source.gd> <mode>
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.129-2027-01-01
EXE="$STAMP/StarlightHollow.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/740/logs"
S=/c/Users/error/freebuff/build/740-audit/pack2
TAG="$1"; SRC="$2"; MODE="$3"
[ -f "$EXE" ] || { echo "pack: sealed EXE not found" >&2; exit 2; }
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
mkdir -p "$S" "$EV"
cp "$MAIN/$SRC" "$S/probe.gd" || exit 2
cp "$MAIN/godot/tools/qa/qa_base.gd" "$S/qa_base.gd" || exit 2
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$S/probe.gd"
export STARLIGHT_QA_GRABBER=0
export STARLIGHT_QA_731_MODE="$MODE" STARLIGHT_QA_731_STATE=pack STARLIGHT_QA_731_TAG=740
export STARLIGHT_QA_738_MODE="$MODE" STARLIGHT_QA_738_STATE=pack
rm -rf "$S/data-$TAG"; mkdir -p "$S/data-$TAG"
OUT="$EV/pack-$TAG.log"
echo "PROBE_BIN mode=main-pack probe=$SRC mode=$MODE engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$OUT"
( cd "$S" && timeout 700 "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy \
    --qa-no-focus-pause --data-root="$(cygpath -w "$S/data-$TAG")" --windowed --rendering-driver d3d12 \
    --resolution 1280x720 --position 0,0 \
    --script "$(cygpath -w "$S/probe.gd")" -- "$(cygpath -w "$S")" ) >> "$OUT" 2>&1
echo "pack $TAG exit=$? PASS=$(grep -ac '^PASS' "$OUT") FAIL=$(grep -ac 'ERROR: FAIL' "$OUT")"
grep -a "QA731 world\|QA731 stats\|QA738 geom\|QA738 batch\|ERROR: FAIL\|QA probe\|^PASS: .*pack\|^PASS: .*finished" "$OUT" | cut -c1-330
