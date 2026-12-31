#!/usr/bin/env bash
# 715: clean-window re-run of qa_roll_stand (windowed 1280x720 D3D12) on the
# tracked tree at HEAD (713 product + version bump), alone on the GPU, to read
# the real COST688 view pairs / frames_seat / ROLL688 lines.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B=/c/Users/error/freebuff/build/715-cost
WB=C:/Users/error/freebuff/build/715-cost
L=docs/qa/715/logs
mkdir -p "$B" "$L"
rm -rf "$B/root" "$B/out"; mkdir -p "$B/root" "$B/out"
t0=$(date +%s)
timeout 700 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
  --data-root="$WB/root" --qa-out="$WB/out" --path godot --script "res://tools/qa/qa_roll_stand.gd" -- "$WB/out" \
  > "$L/cost-roll_win.log" 2>&1
rc=$?
echo "cost-roll_win exit=$rc sec=$(( $(date +%s) - t0 )) PASS=$(grep -ac '^PASS' "$L/cost-roll_win.log") FAIL=$(grep -ac 'ERROR: FAIL' "$L/cost-roll_win.log")"
grep -a 'COST688 view pairs\|COST688 frames_seat\|ROLL688 mesh' "$L/cost-roll_win.log"
