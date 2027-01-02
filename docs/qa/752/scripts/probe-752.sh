#!/usr/bin/env bash
# 752: run the kill / corrupt driver or the reader on a tree (main or the
# before archive). The scripts are copied into <tree>/godot/tools/qa/ for the
# run and removed afterwards, so the tree stays clean.
# Usage: TREE_ROOT=<tree> probe-752.sh <kill|corrupt> <tag> <out_log>
#        TREE_ROOT=<tree> probe-752.sh read <tag> <out_log> <save_base>
set -u
MODE="$1"
TAG="$2"
OUT="$3"
BASE="${4:-}"
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
TREE="${TREE_ROOT:-$MAIN}"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
SRC="$MAIN/docs/qa/752/scripts"
DST="$TREE/godot/tools/qa"
for f in qa_752.gd drv_752.gd wri_752.gd; do
  cp "$SRC/$f" "$DST/$f" || exit 9
done
ROOT="user://qa752-$TAG"
if [ "$MODE" = "read" ]; then
  echo "PROBE752 mode=read tag=$TAG base=$BASE tree=$TREE" > "$OUT"
  STARLIGHT_QA_SAVE_BASE="$BASE" STARLIGHT_QA_KEEP_SAVE=1 timeout 300 "$G" --headless --audio-driver Dummy --qa-no-focus-pause \
    --path "$TREE/godot" --script res://tools/qa/qa_752.gd -- --qa-752-child=read user://qa752-shots >> "$OUT" 2>&1
  rc=$?
else
  echo "PROBE752 mode=$MODE tag=$TAG root=$ROOT tree=$TREE commit=$(git -C "$TREE" rev-parse HEAD 2>/dev/null || echo archive) start_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$OUT"
  timeout 900 "$G" --headless --audio-driver Dummy --path "$TREE/godot" \
    --script res://tools/qa/drv_752.gd -- --qa-752-drv="$MODE" --qa-752-tag="$TAG" --qa-752-root="$ROOT" >> "$OUT" 2>&1
  rc=$?
fi
echo "exit=$rc end_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$OUT"
for f in qa_752.gd drv_752.gd wri_752.gd; do
  rm -f "$DST/$f" "$DST/$f.uid"
done
exit $rc
