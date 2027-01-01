#!/bin/bash
# 744: full suite on a fresh clone of godot-development at the 744 product commit,
# using run_suite.sh with GODOT and a fresh QA_LOG_DIR (the clone's ignored
# godot/build/qa/744-suite).
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/744-suite-clone
EV="$MAIN/docs/qa/744/logs"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV"
if [ -d "$CLONE" ]; then
  echo "REFUSED: clone folder $CLONE already exists" > "$EV/suite-clone.txt"
  exit 2
fi
EXPECT_HEAD=$(git -C "$MAIN" rev-parse HEAD)
echo "$EXPECT_HEAD" > "$EV/suite-head.txt"
git clone -q -b godot-development --shared "$MAIN" "$CLONE" > "$EV/clone.log" 2>&1
cd "$CLONE" || exit 1
git config core.autocrlf false
{
  echo "before: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  echo "expected: $EXPECT_HEAD"
  echo "version: $(tr -d '\r\n' < godot/VERSION)"
  git status --short | head -5
} > "$EV/suite-clone.txt" 2>&1
SUITE_HEAD=$(git rev-parse HEAD)
if [ "$SUITE_HEAD" != "$EXPECT_HEAD" ]; then
  echo "REFUSED: clone head $SUITE_HEAD is not expected head $EXPECT_HEAD" >> "$EV/suite-clone.txt"
  exit 2
fi
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/suite-start-utc.txt"
"$GODOT" --headless --path "$CLONE/godot" --import > "$EV/suite-import.log" 2>&1
echo "import rc=$?" >> "$EV/suite-import.log"
git checkout -f -q -- .
git ls-files --others --exclude-standard | grep "\.uid$" | xargs -r rm -f
grep -q "\*.uid" .git/info/exclude 2>/dev/null || echo "*.uid" >> .git/info/exclude
git status --short | head -10 > "$EV/suite-status-before.txt"
T0=$(date +%s)
QA_DIR="$CLONE/godot/build/qa/744-suite"
rm -rf "$QA_DIR"
GODOT="$GODOT" QA_LOG_DIR="$QA_DIR" bash "$CLONE/godot/tools/qa/run_suite.sh" > "$EV/suite-console.log" 2>&1
rc=$?
T1=$(date +%s)
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/suite-end-utc.txt"
echo "$rc" > "$EV/suite-exit.txt"
echo "$((T1 - T0))" > "$EV/suite-wall-seconds.txt"
git status --short | head -10 > "$EV/suite-status-after.txt"
cp "$QA_DIR/suite-summary.txt" "$EV/suite-summary.txt" 2>/dev/null
cp "$QA_DIR/solid_props742.log" "$EV/suite-solid_props742.log" 2>/dev/null
cp "$QA_DIR/roll_stand.log" "$EV/suite-roll_stand.log" 2>/dev/null
cp "$QA_DIR/wind_lift.log" "$EV/suite-wind_lift.log" 2>/dev/null
echo "QA_DIR=$QA_DIR" > "$EV/suite-logs-dir.txt"
echo "log files: $(ls -1 "$QA_DIR"/*.log 2>/dev/null | wc -l)" >> "$EV/suite-logs-dir.txt"
echo "GATE744 rc=$rc wall=$((T1 - T0))s"
cat "$EV/suite-summary.txt" 2>/dev/null
exit "$rc"
