#!/usr/bin/env bash
# 732 audit: full suite on the clean clone at e39f1ab, logs kept in docs/qa/732/.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/AppData/Local/Temp/732audit/clone
EV="$MAIN/docs/qa/732/logs"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV"
date -u '+start=%Y-%m-%d %H:%M:%S UTC' > "$EV/suite-start.txt"
echo "HEAD=$(git -C "$CLONE" rev-parse HEAD) tracked_status=$(git -C "$CLONE" status --porcelain --untracked-files=no | tr '\n' ' ')" >> "$EV/suite-start.txt"
cd "$CLONE" || exit 9
GODOT="$G" QA_LOG_DIR="$CLONE/godot/build/qa/732-suite" bash godot/tools/qa/run_suite.sh > "$EV/suite-console.txt" 2>&1
rc=$?
date -u '+end=%Y-%m-%d %H:%M:%S UTC' > "$EV/suite-end.txt"
echo "HEAD=$(git -C "$CLONE" rev-parse HEAD) tracked_status=$(git -C "$CLONE" status --porcelain --untracked-files=no | tr '\n' ' ')" >> "$EV/suite-end.txt"
echo "exit=$rc" >> "$EV/suite-end.txt"
cp "$CLONE/godot/build/qa/732-suite/suite-summary.txt" "$EV/suite-summary.txt" 2>/dev/null
mkdir -p "$MAIN/docs/qa/732/suite"
cp "$CLONE/godot/build/qa/732-suite/"*.log "$CLONE/godot/build/qa/732-suite/suite-summary.txt" "$MAIN/docs/qa/732/suite/" 2>/dev/null
echo "SUITEDONE rc=$rc" > /c/Users/error/AppData/Local/Temp/732audit/suite-done.txt
exit $rc
