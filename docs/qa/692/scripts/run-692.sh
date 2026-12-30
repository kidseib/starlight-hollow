#!/usr/bin/env bash
# Piece 692 audit runner: the three read-only audit probes on the current tree.
# Usage: bash docs/qa/692/scripts/run-692.sh
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
OUT=/c/Users/error/freebuff/build/692-run
WD="C:/Users/error/freebuff/build/692-run"
L=docs/qa/692/logs
SC="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/692/scripts"
mkdir -p "$OUT" "$L"
: > "$L/run-692-summary.txt"

# 1. Save class semantics (no game scene).
"$G" --headless --path godot --script "$SC/probe_692_saveclass.gd" -- "$WD/saveclass" > "$L/saveclass.log" 2>&1
echo "saveclass exit=$? $(grep -a 'QA692_SAVECLASS' "$L/saveclass.log" | tail -1) FAIL=$(grep -ac '^FAIL' "$L/saveclass.log")" >> "$L/run-692-summary.txt"

# 2. Warm quad.
rm -rf "$OUT/warm" "$OUT/out_warm"; mkdir -p "$OUT/warm" "$OUT/out_warm"
STARLIGHT_QA_SAVE_BASE="$WD/warm/save" timeout 300 "$G" --headless --audio-driver Dummy --qa-no-focus-pause \
  --data-root="$WD/warm/data" --qa-out="$WD/out_warm" --path godot --script "$SC/probe_692_warm.gd" > "$L/warm.log" 2>&1
echo "warm exit=$? $(grep -a 'QA probe_692_warm' "$L/warm.log" | tail -1) FAIL=$(grep -ac 'ERROR: FAIL' "$L/warm.log")" >> "$L/run-692-summary.txt"

# 3. Save paths through the game. Each run uses its own absolute save base,
#    so the shell can read the files after the process has exited.
for case in delayed zone zone_control plain second quit_early quit_late; do
  rm -rf "$OUT/$case" "$OUT/out_$case"; mkdir -p "$OUT/$case" "$OUT/out_$case"
  QA692_CASE="$case" STARLIGHT_QA_KEEP_SAVE=1 STARLIGHT_QA_SAVE_BASE="$WD/$case/save" timeout 300 "$G" --headless --audio-driver Dummy --qa-no-focus-pause \
    --data-root="$WD/$case/data" --qa-out="$WD/out_$case" --path godot --script "$SC/probe_692_saves.gd" > "$L/save-$case.log" 2>&1
  code=$?
  flagdisk=no; tmp=0; revs=""
  for f in "$OUT/$case"/save-*.json; do
    [ -f "$f" ] || continue
    if grep -q '"story":\[[^]]*"roll-grove"' "$f"; then flagdisk=yes; fi
    revs="$revs $(basename "$f")=$(grep -ao '"revision":[0-9]*' "$f" | head -1)"
  done
  tmp=$(ls "$OUT/$case"/save-*.json.tmp 2>/dev/null | wc -l)
  echo "save_$case exit=$code on_disk_flag=$flagdisk tmp=$tmp revs:$revs FAIL=$(grep -ac 'ERROR: FAIL' "$L/save-$case.log") :: $(grep -a 'QA692_SAVE' "$L/save-$case.log" | tail -1)" >> "$L/run-692-summary.txt"
done
cat "$L/run-692-summary.txt"
