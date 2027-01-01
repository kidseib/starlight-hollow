#!/usr/bin/env bash
# 739 build: proof from inside the exported 11.129 pack (engine --main-pack on
# the sealed StarlightHollow.exe, mode=main-pack), headless and windowed D3D12.
#   probe_739_pack.gd = probe_733_pack.gd with the expected pack version string
#     changed 11.128 -> 11.129, plus 739 checks for the 735 orb seats/stems and
#     the 737 stone shapes and moon metadata. Other checks identical.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.129-2027-01-01
EXE="$STAMP/StarlightHollow.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/739/logs"
S=/c/Users/error/freebuff/build/739-pack
[ -f "$EXE" ] || { echo "run-739-pack.sh: sealed EXE not found" >&2; exit 2; }
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
mkdir -p "$S/out" "$S/stills739" "$EV"

run_probe() {
  local probe="probe_739_pack.gd" prefix="739" outprefix="pack-probe"
  rm -rf "$S/data-$prefix-hl" "$S/data-$prefix-win"; mkdir -p "$S/data-$prefix-hl" "$S/data-$prefix-win"
  cp "$MAIN/docs/qa/739/scripts/$probe" "$S/$probe" || { echo "run-739-pack.sh: cannot copy $probe" >&2; exit 2; }
  cp "$MAIN/godot/tools/qa/qa_base.gd" "$S/qa_base.gd"
  sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$S/$probe"
  export STARLIGHT_QA_GRABBER=0
  export STARLIGHT_QA_729_STILLS="$(cygpath -w "$S/stills739")"
  echo "PROBE_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$EV/$outprefix-headless.log"
  ( cd "$S" && timeout 600 "$G" --main-pack "$(cygpath -w "$EXE")" --headless --audio-driver Dummy \
      --qa-no-focus-pause --data-root="$(cygpath -w "$S/data-$prefix-hl")" \
      --script "$(cygpath -w "$S/$probe")" -- "$(cygpath -w "$S/out")" ) >> "$EV/$outprefix-headless.log" 2>&1
  local rc_hl=$?
  echo "PROBE_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$EV/$outprefix-windowed.log"
  ( cd "$S" && timeout 700 "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy \
      --qa-no-focus-pause --data-root="$(cygpath -w "$S/data-$prefix-win")" --windowed --rendering-driver d3d12 \
      --resolution 1280x720 --position 0,0 \
      --script "$(cygpath -w "$S/$probe")" -- "$(cygpath -w "$S/stills739")" ) >> "$EV/$outprefix-windowed.log" 2>&1
  local rc_win=$?
  {
    echo "pack_probe_headless exit=$rc_hl pack_sha256=$EXE_SHA"
    grep -a "QA729\|QA739\|^PASS\|^FAIL\|^ERROR: FAIL\|QA probe\|^QA " "$EV/$outprefix-headless.log"
    echo "pack_probe_windowed exit=$rc_win pack_sha256=$EXE_SHA"
    grep -a "QA729\|QA739\|^PASS\|^FAIL\|^ERROR: FAIL\|QA probe\|^QA " "$EV/$outprefix-windowed.log"
  } > "$EV/$outprefix-summary.txt"
  echo "$probe headless exit=$rc_hl PASS=$(grep -ac '^PASS' "$EV/$outprefix-headless.log") FAIL=$(grep -ac 'ERROR: FAIL' "$EV/$outprefix-headless.log")"
  echo "$probe windowed exit=$rc_win PASS=$(grep -ac '^PASS' "$EV/$outprefix-windowed.log") FAIL=$(grep -ac 'ERROR: FAIL' "$EV/$outprefix-windowed.log")"
}

run_probe
ls -1 "$S/stills739"
