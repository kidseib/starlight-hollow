#!/usr/bin/env bash
# 755 audit: run the audit gate/hoop probe on a tree (main or a temp archive).
# Usage: TREE_ROOT=<tree> probe-755.sh <tag> <mode> <out_log> [reps]
set -u
TAG="$1"; MODE="$2"; OUT="$3"; REPS="${4:-7}"
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
TREE="${TREE_ROOT:-$MAIN}"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
SRC="$MAIN/docs/qa/755/scripts/qa_755_probe.gd"
DST="$TREE/godot/tools/qa/qa_755_probe.gd"
PATHP="$(cygpath -m "$TREE/godot")"
OUTP="$(cygpath -m "$TREE/godot/build/qa/755-$TAG-$MODE")"
mkdir -p "$TREE/godot/build/qa"
cp "$SRC" "$DST" || exit 9
echo "PROBE755 tag=$TAG mode=$MODE tree=$TREE start_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$OUT"
STARLIGHT_QA_755_MODE="$MODE" STARLIGHT_QA_755_TAG="$TAG" STARLIGHT_QA_755_REPS="$REPS" timeout 900 "$G" --headless --audio-driver Dummy --qa-no-focus-pause \
  --path "$PATHP" --script res://tools/qa/qa_755_probe.gd -- "$OUTP" >> "$OUT" 2>&1
rc=$?
echo "exit=$rc end_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$OUT"
rm -f "$DST" "$DST.uid"
exit $rc
