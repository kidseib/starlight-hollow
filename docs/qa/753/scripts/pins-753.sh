#!/usr/bin/env bash
# 753: Hollow pins and five-view draws at window 1422x800 (windowed 1280x720
# D3D12), same commands as 751: qa_742_solid_props pins mode + probe_731 world.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/753/checks"
B=/c/Users/error/freebuff/build/753-pins
WB=C:/Users/error/freebuff/build/753-pins
mkdir -p "$EV" "$B"
rm -rf "$B/pins-root" "$B/pins-out"; mkdir -p "$B/pins-root" "$B/pins-out"
STARLIGHT_QA_GRABBER=0 STARLIGHT_QA_742_STATE=after STARLIGHT_QA_742_MODE=pins timeout 400 "$G" \
  --audio-driver Dummy --resolution 1280x720 --position 0,0 --rendering-driver d3d12 --qa-no-focus-pause \
  --data-root="$WB/pins-root" --qa-out="$WB/pins-out" \
  --path "$MAIN/godot" --script res://tools/qa/qa_742_solid_props.gd -- "$WB/pins-out" \
  > "$EV/solid_props742-pins.log" 2> "$EV/solid_props742-pins-stderr.log"
echo "solid_props742_pins exit=$? at=$(date -u '+%H:%M:%S UTC')"
rm -rf "$B/pw-root" "$B/pw-out"; mkdir -p "$B/pw-root" "$B/pw-out"
SRC="$MAIN/docs/qa/731/scripts/probe_731.gd"
DST="$MAIN/godot/tools/qa/qa_731_probe.gd"
cp "$SRC" "$DST" || exit 9
unset STARLIGHT_QA_NO_MERGE STARLIGHT_QA_735_MODE STARLIGHT_QA_750_MODE
STARLIGHT_QA_731_MODE=world STARLIGHT_QA_731_STATE=after STARLIGHT_QA_731_TAG=753 STARLIGHT_QA_GRABBER=0 timeout 300 "$G" \
  --audio-driver Dummy --resolution 1280x720 --position 0,0 --rendering-driver d3d12 --qa-no-focus-pause \
  --data-root="$WB/pw-root" --qa-out="$WB/pw-out" \
  --path "$MAIN/godot" --script "res://tools/qa/qa_731_probe.gd" -- "$WB/pw-out" \
  > "$EV/probe731-world.log" 2> "$EV/probe731-world-stderr.log"
echo "probe731_world exit=$? at=$(date -u '+%H:%M:%S UTC')"
rm -f "$DST" "$DST.uid"
echo "residue: $(ls "$MAIN/godot/tools/qa/" | grep -c qa_731_probe)"
grep -a "PIN\|pin\|DRAW\|draw" "$EV/solid_props742-pins.log" | grep -a "QA\|hollow\|Hollow" | tail -12
grep -a "PIN\|DRAW\|draw" "$EV/probe731-world.log" | tail -12
