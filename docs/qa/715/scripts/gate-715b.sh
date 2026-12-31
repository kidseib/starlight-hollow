#!/bin/bash
# 715 build: full 127-entry gate suite, run 2, on the same clean fresh clone
# build/starlight-build-11.125 at the pushed 11.125 bump commit
# (godot-alpha.11.125), fresh QA_LOG_DIR godot/build/qa/715-gate. First run was
# stopped after roll_stand hit one 114 ms hitch frame while host read commands
# were running; nothing is changed except a fresh gate folder. No -Fast.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.125
EV="$MAIN/docs/qa/715/logs"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
cd "$CLONE" || exit 1
GATE_HEAD=$(tr -d '\r\n' < "$EV/gate-head.txt")
if [ "$GATE_HEAD" != "$(git rev-parse HEAD)" ]; then
  echo "REFUSED: clone head $(git rev-parse HEAD) is not gate-head $GATE_HEAD" > "$EV/gate2-clone.txt"
  exit 2
fi
if [ "$(tr -d '\r\n' < godot/VERSION)" != "godot-alpha.11.125" ]; then
  echo "REFUSED: version is not godot-alpha.11.125" > "$EV/gate2-clone.txt"
  exit 2
fi
{
  echo "run 2 on cloned head $(git rev-parse HEAD) branch=$(git branch --show-current)"
  echo "version: $(tr -d '\r\n' < godot/VERSION)"
  echo "status: $(git status --porcelain | wc -l) lines"
} > "$EV/gate2-clone.txt" 2>&1
QA_DIR="$CLONE/godot/build/qa/715-gate"
rm -rf "$QA_DIR"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-start-utc.txt"
git status --short | head -10 > "$EV/gate-status-before.txt"
GODOT="$GODOT" QA_LOG_DIR="$QA_DIR" bash "$CLONE/godot/tools/qa/run_suite.sh" > "$EV/gate-console.log" 2>&1
rc=$?
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-end-utc.txt"
echo "$rc" > "$EV/gate-exit.txt"
git status --short | head -10 > "$EV/gate-status-after.txt"
cp "$QA_DIR/suite-summary.txt" "$EV/gate-summary.txt" 2>/dev/null
cp "$QA_DIR/roll_stand.log" "$EV/roll_stand-gate.log" 2>/dev/null
echo "QA_DIR=$QA_DIR" > "$EV/gate-logs-dir.txt"
echo "log files: $(ls -1 "$QA_DIR"/*.log 2>/dev/null | wc -l)" >> "$EV/gate-logs-dir.txt"
echo "GATE715b rc=$rc"
cat "$EV/gate-summary.txt" 2>/dev/null
exit "$rc"
