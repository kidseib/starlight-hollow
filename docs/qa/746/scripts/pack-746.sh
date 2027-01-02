#!/usr/bin/env bash
# 746 build: proof from inside the exported 11.130 pack.
#   pack-746.sh   : own probe_746_pack.gd (version, pack, Grove StandRing shapes,
#                   Hollow dress/moon pins) on the sealed EXE, headless and windowed.
#   world-746.sh  : probe_731.gd mode world on the sealed EXE (windowed) for pins
#                   and the five-view draw/triangle numbers measured on the pack.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.130-2027-01-01
EXE="$STAMP/StarlightHollow.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/746/logs"
S=/c/Users/error/freebuff/build/746-pack
[ -f "$EXE" ] || { echo "pack-746.sh: sealed EXE not found" >&2; exit 2; }
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
mkdir -p "$S" "$EV"
cp "$MAIN/docs/qa/746/scripts/probe_746_pack.gd" "$S/probe_746_pack.gd" || exit 2
cp "$MAIN/godot/tools/qa/qa_base.gd" "$S/qa_base.gd" || exit 2
export STARLIGHT_QA_GRABBER=0
for run in headless windowed; do
  rm -rf "$S/data-$run"; mkdir -p "$S/data-$run"
  OUT="$EV/pack-probe-$run.log"
  echo "PROBE_BIN mode=main-pack probe=probe_746_pack.gd engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$OUT"
  if [ "$run" = headless ]; then
    ( cd "$S" && timeout 400 "$G" --main-pack "$(cygpath -w "$EXE")" --headless --audio-driver Dummy \
        --qa-no-focus-pause --data-root="$(cygpath -w "$S/data-$run")" \
        --script "$(cygpath -w "$S/probe_746_pack.gd")" -- "$(cygpath -w "$S")" ) >> "$OUT" 2>&1
  else
    ( cd "$S" && timeout 700 "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy \
        --qa-no-focus-pause --data-root="$(cygpath -w "$S/data-$run")" --windowed --rendering-driver d3d12 \
        --resolution 1280x720 --position 0,0 \
        --script "$(cygpath -w "$S/probe_746_pack.gd")" -- "$(cygpath -w "$S")" ) >> "$OUT" 2>&1
  fi
  echo "pack746 $run exit=$? PASS=$(grep -ac '^PASS' "$OUT") FAIL=$(grep -ac 'ERROR: FAIL' "$OUT")"
done
{
  echo "pack_probe_headless exit=$(grep -ac '^PASS' "$EV/pack-probe-headless.log") pass_lines pack_sha256=$EXE_SHA"
  grep -a "QA746\|^PASS\|^ERROR: FAIL\|QA probe" "$EV/pack-probe-headless.log"
  echo "pack_probe_windowed pack_sha256=$EXE_SHA"
  grep -a "QA746\|^PASS\|^ERROR: FAIL\|QA probe" "$EV/pack-probe-windowed.log"
} > "$EV/pack-probe-summary.txt"
grep -a "QA746\|^PASS\|^ERROR: FAIL\|QA probe\|pack746" "$EV/pack-probe-summary.txt" | cut -c1-300

# --- pins and draws measured on the packed build (probe_731 mode world) ------
if [ "${1:-}" = "world" ]; then
  W=/c/Users/error/freebuff/build/746-pack-world
  mkdir -p "$W"
  cp "$MAIN/docs/qa/731/scripts/probe_731.gd" "$W/probe.gd" || exit 2
  cp "$MAIN/godot/tools/qa/qa_base.gd" "$W/qa_base.gd" || exit 2
  sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$W/probe.gd"
  rm -rf "$W/data"; mkdir -p "$W/data"
  export STARLIGHT_QA_731_MODE=world STARLIGHT_QA_731_STATE=pack STARLIGHT_QA_731_TAG=746
  OUT="$EV/pack-world-746.log"
  echo "PROBE_BIN mode=main-pack probe=probe_731.gd mode=world engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$OUT"
  ( cd "$W" && timeout 700 "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy \
      --qa-no-focus-pause --data-root="$(cygpath -w "$W/data")" --windowed --rendering-driver d3d12 \
      --resolution 1280x720 --position 0,0 \
      --script "$(cygpath -w "$W/probe.gd")" -- "$(cygpath -w "$W")" ) >> "$OUT" 2>&1
  echo "pack world exit=$? PASS=$(grep -ac '^PASS' "$OUT") FAIL=$(grep -ac 'ERROR: FAIL' "$OUT")"
  grep -a "QA731 world tag\|QA731 stats tag\|ERROR: FAIL\|QA probe" "$OUT" | cut -c1-330
fi
