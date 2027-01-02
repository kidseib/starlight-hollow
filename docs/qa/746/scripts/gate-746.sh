#!/bin/bash
# 746 build: full gate suite on a fresh clone of godot-development at the pushed
# 11.130 bump commit (godot-alpha.11.130), using run_suite.sh with GODOT and a
# fresh QA_LOG_DIR (the clone's ignored godot/build/qa/746-gate).
# No -Fast, no threshold touched.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.130
EV="$MAIN/docs/qa/746/logs"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV"
if [ -d "$CLONE" ]; then
  echo "REFUSED: clone folder $CLONE already exists" > "$EV/gate-clone.txt"
  exit 2
fi
git clone -q -b godot-development --no-hardlinks "$MAIN" "$CLONE" > "$EV/clone.log" 2>&1
cd "$CLONE" || exit 1
git config core.autocrlf false
{
  echo "before: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  git fetch -q origin godot-development 2>&1 | tail -2
  git checkout -f -B godot-development FETCH_HEAD 2>&1 | tail -2
  echo "after: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  echo "version: $(tr -d '\r\n' < godot/VERSION)"
  git status --short | head -5
} > "$EV/gate-clone.txt" 2>&1
git rev-parse HEAD > "$EV/gate-head.txt"
GATE_HEAD=$(tr -d '\r\n' < "$EV/gate-head.txt")
if [ "$GATE_HEAD" != "$(git rev-parse HEAD)" ]; then
  echo "REFUSED: clone head $(git rev-parse HEAD) is not gate-head $GATE_HEAD" >> "$EV/gate-clone.txt"
  exit 2
fi
if [ "$(tr -d '\r\n' < godot/VERSION)" != "godot-alpha.11.130" ]; then
  echo "REFUSED: version is not godot-alpha.11.130" >> "$EV/gate-clone.txt"
  exit 2
fi
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-start-utc.txt"
"$GODOT" --headless --path "$CLONE/godot" --import > "$EV/gate-import.log" 2>&1
git checkout -f -q -- .
git ls-files --others --exclude-standard | grep "\.uid$" | xargs -r rm -f
grep -q "\*.uid" .git/info/exclude 2>/dev/null || echo "*.uid" >> .git/info/exclude
git status --short | head -10 > "$EV/gate-status-before.txt"
QA_DIR="$CLONE/godot/build/qa/746-gate"
rm -rf "$QA_DIR"
GODOT="$GODOT" QA_LOG_DIR="$QA_DIR" bash "$CLONE/godot/tools/qa/run_suite.sh" > "$EV/gate-console.log" 2>&1
rc=$?
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-end-utc.txt"
echo "$rc" > "$EV/gate-exit.txt"
git status --short | head -10 > "$EV/gate-status-after.txt"
cp "$QA_DIR/suite-summary.txt" "$EV/gate-summary.txt" 2>/dev/null
cp "$QA_DIR/roll_stand.log" "$EV/roll_stand-gate.log" 2>/dev/null
cp "$QA_DIR/solid_props742.log" "$EV/solid_props742-gate.log" 2>/dev/null
echo "QA_DIR=$QA_DIR" > "$EV/gate-logs-dir.txt"
echo "log files: $(ls -1 "$QA_DIR"/*.log 2>/dev/null | wc -l)" >> "$EV/gate-logs-dir.txt"
echo "GATE746 rc=$rc"
cat "$EV/gate-summary.txt" 2>/dev/null
exit "$rc"
