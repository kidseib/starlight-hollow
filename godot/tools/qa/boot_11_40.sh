#!/usr/bin/env bash
# Boot the 11.40 exe from its own folder and time three moments: the engine's
# first line, the world built, and the process exit.
set -u
cd "C:/Users/error/freebuff/projects/StarlightHollow/godot/build/windows-11.40-hold" || exit 1
LOG="../../build/qa/160-boot.log"
rm -f "$LOG"
start=$(date +%s%N)
./StarlightHollow.exe --quit-after 240 >"$LOG" 2>&1 &
pid=$!
first=""
world=""
while kill -0 $pid 2>/dev/null; do
	now=$(date +%s%N)
	if [ -z "$first" ] && [ -s "$LOG" ]; then
		first=$(( (now - start) / 1000000 ))
	fi
	if [ -z "$world" ] && grep -q "OPENING_LAMP build" "$LOG" 2>/dev/null; then
		world=$(( (now - start) / 1000000 ))
	fi
	sleep 0.05
done
wait $pid
status=$?
end=$(date +%s%N)
echo "BOOT exit=$status first_log_ms=${first:-none} world_built_ms=${world:-none} total_ms=$(( (end - start) / 1000000 ))"
grep -c "OPENING_LAMP" "$LOG" 2>/dev/null | sed 's/^/BOOT opening_lamp_lines=/'
ls
