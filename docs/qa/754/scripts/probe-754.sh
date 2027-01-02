#!/usr/bin/env bash
# 754: run the nook gate corner probe on a tree (main or a before archive).
# Usage: TREE_ROOT=<tree> probe-754.sh <tag> <out_log> [reps]
set -u
TAG="$1"; MODE="${4:-walk}"
OUT="$2"
REPS="${3:-7}"
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
TREE="${TREE_ROOT:-$MAIN}"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
SRC="$MAIN/docs/qa/754/scripts/qa_754_probe.gd"
DST="$TREE/godot/tools/qa/qa_754_probe.gd"
cp "$SRC" "$DST" || exit 9
echo "PROBE754 tag=$TAG tree=$TREE commit=$(git -C "$TREE" rev-parse --short HEAD 2>/dev/null || echo archive) start_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$OUT"
STARLIGHT_QA_754_MODE="$MODE" STARLIGHT_QA_754_TAG="$TAG" STARLIGHT_QA_754_REPS="$REPS" timeout 600 "$G" --headless --audio-driver Dummy --qa-no-focus-pause \
  --path "$TREE/godot" --script res://tools/qa/qa_754_probe.gd -- "$TREE/godot/build/qa/754-$TAG" >> "$OUT" 2>&1
rc=$?
echo "exit=$rc end_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$OUT"
rm -f "$DST" "$DST.uid"
exit $rc
