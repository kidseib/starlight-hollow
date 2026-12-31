#!/usr/bin/env bash
# 727: seat frame time, three runs. qa_roll_stand (windowed 1280x720 D3D12),
# alone on the GPU, fresh data root and out dir per run, on the working tree
# with the 727 change applied. Same script and flags as docs/qa/723/scripts/cost-723.sh.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
G=C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe
EV=docs/qa/727/logs
B=/c/Users/error/freebuff/build/727-seat
WB=C:/Users/error/freebuff/build/727-seat
mkdir -p "$B" "$EV"
: > "$EV/seat-summary.txt"
for i in 1 2 3; do
  rm -rf "$B/root$i" "$B/out$i"; mkdir -p "$B/root$i" "$B/out$i"
  t0=$(date +%s)
  timeout 700 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
    --data-root="$WB/root$i" --qa-out="$WB/out$i" --path godot \
    --script "res://tools/qa/qa_roll_stand.gd" -- "$WB/out$i" \
    > "$EV/seat-$i.log" 2>&1
  rc=$?
  pass=$(grep -ac '^PASS' "$EV/seat-$i.log")
  fail=$(grep -ac 'ERROR: FAIL' "$EV/seat-$i.log")
  echo "seat run $i exit=$rc sec=$(( $(date +%s) - t0 )) PASS=$pass FAIL=$fail" >> "$EV/seat-summary.txt"
  grep -a 'COST688 frames_seat\|COST688 view pairs\|ROLL688 mesh' "$EV/seat-$i.log" >> "$EV/seat-summary.txt"
done
cat "$EV/seat-summary.txt"
