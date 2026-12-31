#!/usr/bin/env bash
# 711 build: proof from inside the exported pack (engine --main-pack on the
# exported StarlightHollow.exe, mode=main-pack) + record stills in
# docs/qa/711/stills/.
#   headless: version, stand ring values, seat, Peaks counts/ground/overlap/walk,
#             Words counts/stops/overlap
#   windowed: same checks + the 703/706/709 stills
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.124-2026-12-30
EXE="$STAMP/StarlightHollow.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/711/logs"
ST="$MAIN/docs/qa/711/stills"
S=/c/Users/error/freebuff/build/711-pack
[ -f "$EXE" ] || { echo "run-711-pack.sh: exported EXE not found" >&2; exit 2; }
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
mkdir -p "$S/out" "$EV" "$ST"
rm -rf "$S/data-hl" "$S/data-win"; mkdir -p "$S/data-hl" "$S/data-win"
cp "$MAIN/docs/qa/711/scripts/probe_711_pack.gd" "$S/probe_711_pack.gd"
cp "$MAIN/godot/tools/qa/qa_base.gd" "$S/qa_base.gd"
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$S/probe_711_pack.gd"
rm -f "$ST"/711-*.png
export STARLIGHT_QA_GRABBER=0
export STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")"
export STARLIGHT_QA_711_STILLS="$(cygpath -w "$ST")"
echo "PROBE_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$EV/pack-probe-headless.log"
( cd "$S" && timeout 500 "$G" --main-pack "$(cygpath -w "$EXE")" --headless --audio-driver Dummy \
    --qa-no-focus-pause --data-root="$(cygpath -w "$S/data-hl")" \
    --script "$(cygpath -w "$S/probe_711_pack.gd")" -- "$(cygpath -w "$S/out")" ) >> "$EV/pack-probe-headless.log" 2>&1
RC_HL=$?
echo "PROBE_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$EV/pack-probe-windowed.log"
( cd "$S" && timeout 600 "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy \
    --qa-no-focus-pause --data-root="$(cygpath -w "$S/data-win")" --windowed --rendering-driver d3d12 \
    --resolution 1280x720 --position 0,0 \
    --script "$(cygpath -w "$S/probe_711_pack.gd")" -- "$(cygpath -w "$ST")" ) >> "$EV/pack-probe-windowed.log" 2>&1
RC_WIN=$?
{
  echo "pack_probe_headless exit=$RC_HL pack_sha256=$EXE_SHA"
  grep -a "QA711\|^PASS\|^FAIL\|^ERROR: FAIL\|QA probe" "$EV/pack-probe-headless.log"
  echo "pack_probe_windowed exit=$RC_WIN pack_sha256=$EXE_SHA"
  grep -a "QA711\|^PASS\|^FAIL\|^ERROR: FAIL\|QA probe" "$EV/pack-probe-windowed.log"
} > "$EV/pack-probe-summary.txt"
echo "headless exit=$RC_HL PASS=$(grep -ac '^PASS' "$EV/pack-probe-headless.log") FAIL=$(grep -ac 'ERROR: FAIL' "$EV/pack-probe-headless.log")"
echo "windowed exit=$RC_WIN PASS=$(grep -ac '^PASS' "$EV/pack-probe-windowed.log") FAIL=$(grep -ac 'ERROR: FAIL' "$EV/pack-probe-windowed.log")"
ls -la "$ST"
