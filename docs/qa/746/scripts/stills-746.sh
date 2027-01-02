#!/usr/bin/env bash
# 746 build: 3 stills from inside the sealed 11.130 pack (engine --main-pack on
# the sealed EXE), windowed D3D12 1280x720, into docs/qa/746-build/:
#   grove-hoop-east    : third person on the east approach, looking west at the
#                        Grove hoop stand (hoop, 2 posts, base ring, trough, nook)
#   stand-ring         : third person close three-quarter on the same stand ring
#   hollow-observatory : one Hollow view (moon orb and observatory, low-tide day)
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.130-2027-01-01
EXE="$STAMP/StarlightHollow.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/746/logs"
ST="$MAIN/docs/qa/746-build"
S=/c/Users/error/freebuff/build/746-stills
[ -f "$EXE" ] || { echo "stills-746.sh: sealed EXE not found" >&2; exit 2; }
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
mkdir -p "$S" "$EV" "$ST"
rm -f "$ST"/746-*.png
rm -rf "$S/data"; mkdir -p "$S/data"
cp "$MAIN/docs/qa/746/scripts/probe_746_stills.gd" "$S/probe_746_stills.gd"
cp "$MAIN/godot/tools/qa/qa_base.gd" "$S/qa_base.gd"
export STARLIGHT_QA_GRABBER=0
export STARLIGHT_QA_746_STILLS="$(cygpath -w "$ST")"
echo "STILLS_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$EV/stills.log"
( cd "$S" && timeout 600 "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy \
    --qa-no-focus-pause --data-root="$(cygpath -w "$S/data")" --windowed --rendering-driver d3d12 \
    --resolution 1280x720 --position 0,0 \
    --script "$(cygpath -w "$S/probe_746_stills.gd")" -- "$(cygpath -w "$ST")" ) >> "$EV/stills.log" 2>&1
RC=$?
{
  echo "stills exit=$RC pack_sha256=$EXE_SHA"
  grep -a "QA746\|^PASS\|^FAIL\|^ERROR: FAIL\|QA probe" "$EV/stills.log"
} > "$EV/stills-summary.txt"
echo "stills exit=$RC PASS=$(grep -ac '^PASS' "$EV/stills.log") FAIL=$(grep -ac 'ERROR: FAIL' "$EV/stills.log") files=$(ls -1 "$ST"/746-*.png 2>/dev/null | wc -l)"
ls -1 "$ST"
