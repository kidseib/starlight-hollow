#!/usr/bin/env bash
# Piece 751 checks on the changed tree:
#   - qa_742_solid_props (headless, after state)
#   - qa_roll_stand (windowed 1280x720 D3D12)
#   - slice_smoke + qa_445_look_cuts_3 (headless)
#   - probe_731 mode world (windowed, 1280x720, 1422x800 capture window) for the
#     Hollow pins and five-view draws against 746's 11.130 numbers
# Logs under docs/qa/751/logs/. Fresh data root and out dir per run.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/751/logs"
B=/c/Users/error/freebuff/build/751-checks
WB=C:/Users/error/freebuff/build/751-checks
mkdir -p "$EV" "$B"
SUM="$EV/checks-751-summary.txt"
: > "$SUM"
run() {
  local name="$1"; shift
  local tmo="$1"; shift
  local t0=$(date +%s)
  timeout "$tmo" "$@"
  local rc=$?
  local t1=$(date +%s)
  echo "$name exit=$rc sec=$((t1-t0)) $(date -u '+%H:%M:%S UTC')" >> "$SUM"
}
echo "start $(date -u '+%Y-%m-%d %H:%M:%S UTC') head=$(git -C "$MAIN" rev-parse HEAD) diff=$(git -C "$MAIN" diff --numstat | tr '\n' ' ')" >> "$SUM"

# A. qa_742_solid_props, headless, after state
rm -rf "$B/sp-root" "$B/sp-out"; mkdir -p "$B/sp-root" "$B/sp-out"
STARLIGHT_QA_742_STATE=after run solid_props742 400 "$G" --headless --audio-driver Dummy \
  --data-root="$WB/sp-root" --qa-out="$WB/sp-out" \
  --path "$MAIN/godot" --script res://tools/qa/qa_742_solid_props.gd -- "$WB/sp-out" \
  > "$EV/solid_props742.log" 2> "$EV/solid_props742-stderr.log"

# B. qa_742_solid_props pins mode, windowed 1280x720, for the Hollow pins + draws
rm -rf "$B/pins-root" "$B/pins-out"; mkdir -p "$B/pins-root" "$B/pins-out"
STARLIGHT_QA_742_STATE=after STARLIGHT_QA_742_MODE=pins STARLIGHT_QA_GRABBER=0 run solid_props742_pins 400 "$G" \
  --audio-driver Dummy --resolution 1280x720 --position 0,0 --rendering-driver d3d12 --qa-no-focus-pause \
  --data-root="$WB/pins-root" --qa-out="$WB/pins-out" \
  --path "$MAIN/godot" --script res://tools/qa/qa_742_solid_props.gd -- "$WB/pins-out" \
  > "$EV/solid_props742-pins.log" 2> "$EV/solid_props742-pins-stderr.log"

# C. qa_roll_stand, windowed 1280x720, fresh data root and out dir
rm -rf "$B/rs-root" "$B/rs-out"; mkdir -p "$B/rs-root" "$B/rs-out"
STARLIGHT_QA_GRABBER=0 run roll_stand 400 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
  --data-root="$WB/rs-root" --qa-out="$WB/rs-out" \
  --path "$MAIN/godot" --script res://tools/qa/qa_roll_stand.gd -- "$WB/rs-out" \
  > "$EV/roll_stand.log" 2> "$EV/roll_stand-stderr.log"

# D. focused smoke: slice_smoke and qa_445_look_cuts_3, headless
rm -rf "$B/slice-root" "$B/slice-out"; mkdir -p "$B/slice-root" "$B/slice-out"
STARLIGHT_QA_GRABBER=0 run slice_smoke 400 "$G" --headless --audio-driver Dummy \
  --data-root="$WB/slice-root" --qa-out="$WB/slice-out" \
  --path "$MAIN/godot" --script res://tests/slice_smoke.gd \
  > "$EV/focused-slice.log" 2> "$EV/focused-slice-stderr.log"
rm -rf "$B/445-root" "$B/445-out"; mkdir -p "$B/445-root" "$B/445-out"
STARLIGHT_QA_GRABBER=0 run look_cuts_3 400 "$G" --headless --audio-driver Dummy \
  --data-root="$WB/445-root" --qa-out="$WB/445-out" \
  --path "$MAIN/godot" --script res://tools/qa/qa_445_look_cuts_3.gd \
  > "$EV/focused-look_cuts_3.log" 2> "$EV/focused-look_cuts_3-stderr.log"

# E. probe_731 mode world, windowed 1280x720 (1422x800 capture window)
rm -rf "$B/pw-root" "$B/pw-out"; mkdir -p "$B/pw-root" "$B/pw-out"
SRC="$MAIN/docs/qa/731/scripts/probe_731.gd"
DST="$MAIN/godot/tools/qa/qa_731_probe.gd"
cp "$SRC" "$DST" || exit 9
unset STARLIGHT_QA_NO_MERGE STARLIGHT_QA_735_MODE STARLIGHT_QA_750_MODE
STARLIGHT_QA_731_MODE=world STARLIGHT_QA_731_STATE=after STARLIGHT_QA_731_TAG=751 STARLIGHT_QA_GRABBER=0 run probe731_world 300 "$G" \
  --audio-driver Dummy --resolution 1280x720 --position 0,0 --rendering-driver d3d12 --qa-no-focus-pause \
  --data-root="$WB/pw-root" --qa-out="$WB/pw-out" \
  --path "$MAIN/godot" --script res://tools/qa/qa_731_probe.gd -- "$WB/pw-out" \
  > "$EV/probe731-world.log" 2> "$EV/probe731-world-stderr.log"
rc=$?
rm -f "$DST" "$DST.uid"
echo "probe731_world_residue $(ls "$MAIN/godot/tools/qa/" | grep -c qa_731_probe) $(ls "$MAIN/godot/tools/qa/" | grep -c 'qa_731_probe.gd.uid')" >> "$SUM"
for name in solid_props742 solid_props742_pins roll_stand slice_smoke look_cuts_3 probe731_world; do
  f="$EV/$name.log"
  if [ -f "$f" ]; then
    echo "$name PASS=$(grep -ac '^PASS' "$f") FAIL=$(grep -ac 'ERROR: FAIL' "$f") $(grep -a 'QA probe' "$f" | tail -1)" >> "$SUM"
  fi
done
echo "end $(date -u '+%Y-%m-%d %H:%M:%S UTC')" >> "$SUM"
echo DONE751 >> "$SUM"
