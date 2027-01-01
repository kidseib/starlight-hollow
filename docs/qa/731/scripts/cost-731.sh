#!/usr/bin/env bash
# 731: seat frame time, three runs. qa_roll_stand (windowed 1280x720 D3D12)
# run on the clean 731 worktree at the product commit, alone on the GPU, fresh
# data root and out dir per run. No bar or ceiling moved; same command as cost-730.sh.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/AppData/Local/Temp/731suite/clone
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/731/logs"
B=/c/Users/error/AppData/Local/Temp/731suite/seat
WB=C:/Users/error/AppData/Local/Temp/731suite/seat
mkdir -p "$B" "$EV"
: > "$EV/seat-summary.txt"
echo "clone head: $(git -C "$CLONE" rev-parse HEAD)" >> "$EV/seat-summary.txt"
echo "clone version: $(tr -d '\r\n' < "$CLONE/godot/VERSION")" >> "$EV/seat-summary.txt"
echo "clone tracked dirty: $(git -C "$CLONE" status --porcelain | grep -vc '^??')" >> "$EV/seat-summary.txt"
for i in 1 2 3; do
  rm -rf "$B/root$i" "$B/out$i"; mkdir -p "$B/root$i" "$B/out$i"
  t0=$(date +%s)
  STARLIGHT_QA_GRABBER=0 timeout 700 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
    --data-root="$WB/root$i" --qa-out="$WB/out$i" --path "$CLONE/godot" \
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
