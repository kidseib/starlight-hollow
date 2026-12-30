#!/usr/bin/env bash
# Piece 693 audit proof: the close-path save flush, run through the game's real
# close paths as child processes of qa_roll_stand.gd (--qa-roll-close-child),
# then read back from disk by this shell (a fresh process).
# Usage: bash docs/qa/693/scripts/run-693.sh
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
OUT=/c/Users/error/freebuff/build/693-run
WD="C:/Users/error/freebuff/build/693-run"
L=docs/qa/693/logs
mkdir -p "$OUT" "$L"
: > "$L/close-path-summary.txt"

for mode in early late idle devquit; do
  rm -rf "$OUT/close_$mode"; mkdir -p "$OUT/close_$mode"
  base="$WD/close_$mode/save"
  extra=""
  [ "$mode" = "devquit" ] && extra="--dev"
  # No --data-root here: it forces the save profile to normal, and the devquit
  # mode needs the dev profile (dev console) for its real quit verb.
  STARLIGHT_QA_SAVE_BASE="$base" timeout 300 "$G" --headless $extra --audio-driver Dummy --qa-no-focus-pause \
    --path godot --script res://tools/qa/qa_roll_stand.gd \
    -- "--qa-roll-close-child=$mode" > "$L/close-$mode.log" 2>&1
  code=$?
  flagdisk=no; tmp=0; revs=""
  for f in "$OUT/close_$mode"/save-*.json; do
    [ -f "$f" ] || continue
    if grep -q '"story":\[[^]]*"roll-grove"' "$f"; then flagdisk=yes; fi
    revs="$revs $(basename "$f")=$(grep -ao '"revision":[0-9]*' "$f" | head -1)"
  done
  tmp=$(ls "$OUT/close_$mode"/save-*.json.tmp 2>/dev/null | wc -l)
  side="$(tr '\n' ' ' < "$OUT/close_$mode/save.child" 2>/dev/null)"
  echo "close_$mode exit=$code on_disk_flag=$flagdisk tmp=$tmp revs:$revs side: $side :: $(grep -a 'ROLL693 close_child' "$L/close-$mode.log" | tail -1)" >> "$L/close-path-summary.txt"
done
cat "$L/close-path-summary.txt"
