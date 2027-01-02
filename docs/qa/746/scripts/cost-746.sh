#!/usr/bin/env bash
# 746 build: seat frame time, three runs. qa_roll_stand (windowed 1280x720 D3D12)
# run on the clean gate clone build/starlight-build-11.130 at the gate head
# (the exact commit exported for 11.130), alone on the GPU, fresh data root
# and out dir per run. The qa script is not in the pack; this is the suite's
# own probe on the shipped source commit.
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.130
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/746/logs
B=/c/Users/error/freebuff/build/746-seat
WB=C:/Users/error/freebuff/build/746-seat
mkdir -p "$B" "$EV"
: > "$EV/seat-summary.txt"
echo "clone head: $(git -C "$CLONE" rev-parse HEAD)" >> "$EV/seat-summary.txt"
echo "clone version: $(tr -d '\r\n' < "$CLONE/godot/VERSION")" >> "$EV/seat-summary.txt"
for i in 1 2 3; do
  rm -rf "$B/root$i" "$B/out$i"; mkdir -p "$B/root$i" "$B/out$i"
  t0=$(date +%s)
  timeout 700 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
    --data-root="$WB/root$i" --qa-out="$WB/out$i" --path "$CLONE/godot" \
    --script "res://tools/qa/qa_roll_stand.gd" -- "$WB/out$i" \
    > "$EV/seat-$i.log" 2>&1
  rc=$?
  pass=$(grep -ac '^PASS' "$EV/seat-$i.log")
  fail=$(grep -ac 'ERROR: FAIL' "$EV/seat-$i.log")
  echo "seat run $i exit=$rc sec=$(( $(date +%s) - t0 )) PASS=$pass FAIL=$fail" >> "$EV/seat-summary.txt"
  grep -a 'COST688 frames_seat\|COST688 view pairs\|ROLL688 mesh\|QA qa_roll_stand' "$EV/seat-$i.log" >> "$EV/seat-summary.txt"
done
cat "$EV/seat-summary.txt"
