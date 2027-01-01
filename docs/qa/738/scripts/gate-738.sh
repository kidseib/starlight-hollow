#!/bin/bash
# 738 audit: full 127-entry suite on the clean audit clone at 6070a9f
# (godot-alpha.11.128), run_suite.sh with GODOT and a fresh QA_LOG_DIR inside
# the clone. No -Fast, no threshold touched. Read-only audit: writes only under
# docs/qa/738/ in the main repo and scratch under build/738-* outside the tree.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/738-audit/repo
EV="$MAIN/docs/qa/738/logs"
SU="$MAIN/docs/qa/738/suite"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
AUDIT_COMMIT=6070a9f2ab16ba295420901787b6c80b7e8e5807
mkdir -p "$EV" "$SU"
cd "$CLONE" || exit 1
{
  echo "before: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  echo "version: $(tr -d '\r\n' < godot/VERSION)"
  echo "tracked dirty before: $(git status --porcelain --untracked-files=no | wc -l)"
} > "$EV/gate-clone.txt"
GATE_HEAD=$(git rev-parse HEAD)
if [ "$GATE_HEAD" != "$AUDIT_COMMIT" ]; then
  echo "REFUSED: clone head $GATE_HEAD is not audit commit $AUDIT_COMMIT" >> "$EV/gate-clone.txt"
  exit 2
fi
if [ "$(tr -d '\r\n' < godot/VERSION)" != "godot-alpha.11.128" ]; then
  echo "REFUSED: version is not godot-alpha.11.128" >> "$EV/gate-clone.txt"
  exit 2
fi
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-start-utc.txt"
QA_DIR="$CLONE/godot/build/qa/738-gate"
rm -rf "$QA_DIR"
GODOT="$GODOT" QA_LOG_DIR="$QA_DIR" bash "$CLONE/godot/tools/qa/run_suite.sh" > "$EV/gate-console.log" 2>&1
rc=$?
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-end-utc.txt"
echo "$rc" > "$EV/gate-exit.txt"
echo "tracked dirty after: $(git status --porcelain --untracked-files=no | wc -l)" >> "$EV/gate-clone.txt"
echo "QA_DIR=$QA_DIR" > "$EV/gate-logs-dir.txt"
echo "log files: $(ls -1 "$QA_DIR"/*.log 2>/dev/null | wc -l)" >> "$EV/gate-logs-dir.txt"
rm -f "$SU"/*.log "$SU/suite-summary.txt"
cp "$QA_DIR"/*.log "$SU"/ 2>/dev/null
cp "$QA_DIR/suite-summary.txt" "$EV/gate-summary.txt" 2>/dev/null
cp "$QA_DIR/suite-summary.txt" "$SU/suite-summary.txt" 2>/dev/null
cp "$QA_DIR/roll_stand.log" "$EV/roll_stand-gate.log" 2>/dev/null
echo "GATE738 rc=$rc"
cat "$EV/gate-summary.txt" 2>/dev/null
exit "$rc"
