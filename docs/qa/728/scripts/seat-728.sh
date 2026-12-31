#!/usr/bin/env bash
# 728 audit: three own qa_roll_stand windowed seat runs on the clean clone at 8dc89d5.
set -u
WG=C:/Users/error/AppData/Local/Temp/728audit/clone/godot
EV=/c/Users/error/AppData/Local/Temp/728audit/logs/seat
B=/c/Users/error/AppData/Local/Temp/728audit/data/seat
WB=C:/Users/error/AppData/Local/Temp/728audit/data/seat
G=C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe
mkdir -p "$B" "$EV"
: > "$EV/seat-summary.txt"
for i in 1 2 3; do
  rm -rf "$B/root$i" "$B/out$i"; mkdir -p "$B/root$i" "$B/out$i"
  t0=$(date +%s)
  timeout 700 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
    --data-root="$WB/root$i" --qa-out="$WB/out$i" --path "$WG" \
    --script "res://tools/qa/qa_roll_stand.gd" -- "$WB/out$i" \
    > "$EV/seat-$i.log" 2>&1
  rc=$?
  pass=$(grep -ac '^PASS' "$EV/seat-$i.log")
  fail=$(grep -ac 'ERROR: FAIL' "$EV/seat-$i.log")
  echo "seat run $i exit=$rc sec=$(( $(date +%s) - t0 )) PASS=$pass FAIL=$fail" >> "$EV/seat-summary.txt"
  grep -a 'COST688 frames_seat\|COST688 view pairs\|ROLL688 mesh' "$EV/seat-$i.log" >> "$EV/seat-summary.txt"
done
echo "SEAT728DONE" >> "$EV/seat-summary.txt"
date -u '+SEAT_DONE %H:%M:%S UTC' >> "$EV/seat-summary.txt"
