#!/usr/bin/env bash
# 740 audit: re-run 739's stills probe (byte-unchanged) on the sealed EXE into a
# scratch folder, then compare each new frame with docs/qa/739-build/ (PSNR).
# Writes nothing into docs/qa/739-build.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.129-2027-01-01
EXE="$STAMP/StarlightHollow.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
FF=/c/Users/error/.config/freebuff-desktop/runtimes/ffmpeg/b6.1.1/win32-x64/ffmpeg
EV="$MAIN/docs/qa/740/logs"
S=/c/Users/error/freebuff/build/740-audit/stills
OUT="$S/out"
rm -rf "$S"; mkdir -p "$OUT" "$S/data" "$EV"
cp "$MAIN/docs/qa/739/scripts/probe_739_stills.gd" "$S/probe_739_stills.gd" || exit 2
cp "$MAIN/godot/tools/qa/qa_base.gd" "$S/qa_base.gd" || exit 2
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$S/probe_739_stills.gd"
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
export STARLIGHT_QA_GRABBER=0
export STARLIGHT_QA_739_STILLS="$(cygpath -w "$OUT")"
LOG="$EV/stills-repro.log"
echo "STILLS_BIN mode=main-pack probe=probe_739_stills.gd engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$LOG"
( cd "$S" && timeout 400 "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy \
    --qa-no-focus-pause --data-root="$(cygpath -w "$S/data")" --windowed --rendering-driver d3d12 \
    --resolution 1280x720 --position 0,0 \
    --script "$(cygpath -w "$S/probe_739_stills.gd")" -- "$(cygpath -w "$OUT")" ) >> "$LOG" 2>&1
echo "stills repro exit=$? PASS=$(grep -ac '^PASS' "$LOG") FAIL=$(grep -ac 'ERROR: FAIL' "$LOG") files=$(ls -1 "$OUT"/739-*.png 2>/dev/null | wc -l)" | tee "$EV/stills-repro-summary.txt"
for f in "$MAIN"/docs/qa/739-build/*.png; do
  b=$(basename "$f")
  if [ -f "$OUT/$b" ]; then
    p=$("$FF" -hide_banner -i "$f" -i "$OUT/$b" -lavfi psnr -f null - 2>&1 | grep -o "average:[0-9.a-z]*" | head -1)
    echo "$b psnr $p sha_739=$(sha256sum "$f" | cut -c1-12) sha_repro=$(sha256sum "$OUT/$b" | cut -c1-12)" >> "$EV/stills-repro-summary.txt"
  else
    echo "$b MISSING in repro" >> "$EV/stills-repro-summary.txt"
  fi
done
cat "$EV/stills-repro-summary.txt"
