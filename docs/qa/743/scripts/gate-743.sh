#!/bin/bash
# 743 audit: full suite on a fresh clone of godot-development at 6bcc59c
# (the 742 record follow-up; product tree of 39f5005), using run_suite.sh with
# GODOT and a fresh QA_LOG_DIR (the clone's ignored godot/build/qa/743-suite).
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/743-suite-clone
EV="$MAIN/docs/qa/743/logs"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
AUDIT_HEAD=6bcc59c14d0d8e6cc7d6edfc5ceac8c8d4751988
mkdir -p "$EV"
if [ -d "$CLONE" ]; then
  echo "REFUSED: clone folder $CLONE already exists" > "$EV/suite-clone.txt"
  exit 2
fi
git clone -q -b godot-development --no-hardlinks "$MAIN" "$CLONE" > "$EV/clone.log" 2>&1
cd "$CLONE" || exit 1
git config core.autocrlf false
{
  echo "before: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  echo "after: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  echo "version: $(tr -d '\r\n' < godot/VERSION)"
  git status --short | head -5
} > "$EV/suite-clone.txt" 2>&1
git rev-parse HEAD > "$EV/suite-head.txt"
SUITE_HEAD=$(tr -d '\r\n' < "$EV/suite-head.txt")
if [ "$SUITE_HEAD" != "$AUDIT_HEAD" ]; then
  echo "REFUSED: clone head $SUITE_HEAD is not audit head $AUDIT_HEAD" >> "$EV/suite-clone.txt"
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
QA_DIR="$CLONE/godot/build/qa/743-suite"
rm -rf "$QA_DIR"
GODOT="$GODOT" QA_LOG_DIR="$QA_DIR" bash "$CLONE/godot/tools/qa/run_suite.sh" > "$EV/suite-console.log" 2>&1
rc=$?
T1=$(date +%s)
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/suite-end-utc.txt"
echo "$rc" > "$EV/suite-exit.txt"
echo "$((T1 - T0))" > "$EV/suite-wall-seconds.txt"
git status --short | head -10 > "$EV/suite-status-after.txt"
cp "$QA_DIR/suite-summary.txt" "$EV/suite-summary.txt" 2>/dev/null
echo "QA_DIR=$QA_DIR" > "$EV/suite-logs-dir.txt"
echo "log files: $(ls -1 "$QA_DIR"/*.log 2>/dev/null | wc -l)" >> "$EV/suite-logs-dir.txt"
echo "GATE743 rc=$rc wall=$((T1 - T0))s"
cat "$EV/suite-summary.txt" 2>/dev/null
exit "$rc"
