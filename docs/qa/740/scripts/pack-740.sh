#!/usr/bin/env bash
# 740 audit: run own probe_740_pack.gd from inside the sealed 11.129 pack
# (engine --main-pack on the sealed StarlightHollow.exe), headless and windowed.
# Also runs probe_738.gd modes geom, batches, camera on the same pack.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.129-2027-01-01
EXE="$STAMP/StarlightHollow.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/740/logs"
S=/c/Users/error/freebuff/build/740-audit/pack
[ -f "$EXE" ] || { echo "pack-740.sh: sealed EXE not found" >&2; exit 2; }
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
mkdir -p "$S" "$EV"
cp "$MAIN/docs/qa/740/scripts/probe_740_pack.gd" "$S/probe_740_pack.gd" || exit 2
cp "$MAIN/godot/tools/qa/qa_base.gd" "$S/qa_base.gd" || exit 2
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$S/probe_740_pack.gd"
export STARLIGHT_QA_GRABBER=0
for run in headless windowed; do
  rm -rf "$S/data-$run"; mkdir -p "$S/data-$run"
  OUT="$EV/pack-740-$run.log"
  echo "PROBE_BIN mode=main-pack probe=probe_740_pack.gd engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$OUT"
  if [ "$run" = headless ]; then
    ( cd "$S" && timeout 400 "$G" --main-pack "$(cygpath -w "$EXE")" --headless --audio-driver Dummy \
        --qa-no-focus-pause --data-root="$(cygpath -w "$S/data-$run")" \
        --script "$(cygpath -w "$S/probe_740_pack.gd")" -- "$(cygpath -w "$S")" ) >> "$OUT" 2>&1
  else
    ( cd "$S" && timeout 700 "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy \
        --qa-no-focus-pause --data-root="$(cygpath -w "$S/data-$run")" --windowed --rendering-driver d3d12 \
        --resolution 1280x720 --position 0,0 \
        --script "$(cygpath -w "$S/probe_740_pack.gd")" -- "$(cygpath -w "$S")" ) >> "$OUT" 2>&1
  fi
  echo "pack740 $run exit=$? PASS=$(grep -ac '^PASS' "$OUT") FAIL=$(grep -ac 'ERROR: FAIL' "$OUT")"
done
grep -a "QA740\|^PASS\|^ERROR: FAIL\|QA probe" "$EV/pack-740-windowed.log" | cut -c1-330
