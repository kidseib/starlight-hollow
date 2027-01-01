#!/usr/bin/env bash
# 735: seat frame time, three runs. qa_roll_stand (windowed 1280x720 D3D12)
# run on this tree at the product commit, alone on the GPU, fresh data root
# and out dir per run. No ceiling or bar raised; bar 16.66 / 16.66 / 16.67 ms.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/735/logs"
B=/c/Users/error/freebuff/build/735-seat
WB=C:/Users/error/freebuff/build/735-seat
mkdir -p "$B" "$EV"
: > "$EV/seat-summary.txt"
echo "tree head: $(git -C "$MAIN" rev-parse HEAD)" >> "$EV/seat-summary.txt"
echo "tree version: $(tr -d '\r\n' < "$MAIN/godot/VERSION")" >> "$EV/seat-summary.txt"
echo "tracked dirty: $(git -C "$MAIN" status --porcelain --untracked-files=no | wc -l)" >> "$EV/seat-summary.txt"
for i in 1 2 3; do
  rm -rf "$B/root$i" "$B/out$i"; mkdir -p "$B/root$i" "$B/out$i"
  t0=$(date +%s)
  timeout 700 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
    --data-root="$WB/root$i" --qa-out="$WB/out$i" --path "$MAIN/godot" \
    --script "res://tools/qa/qa_roll_stand.gd" -- "$WB/out$i" \
    > "$EV/seat-$i.log" 2>&1
  rc=$?
  pass=$(grep -ac '^PASS' "$EV/seat-$i.log")
  fail=$(grep -ac 'ERROR: FAIL' "$EV/seat-$i.log")
  echo "seat run $i exit=$rc sec=$(( $(date +%s) - t0 )) PASS=$pass FAIL=$fail" >> "$EV/seat-summary.txt"
  grep -a 'COST688 frames_seat\|COST688 view pairs\|ROLL688 mesh' "$EV/seat-$i.log" >> "$EV/seat-summary.txt"
done
echo SEATDONE >> "$EV/seat-summary.txt"
cat "$EV/seat-summary.txt"
