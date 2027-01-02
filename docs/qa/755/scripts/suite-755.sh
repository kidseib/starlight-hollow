#!/bin/bash
# 755 audit: full suite from a clean clone of 5543fb3 (shallow, sparse godot/),
# same runner and full list as 750/754: godot/tools/qa/run_suite.sh, no --fast,
# no threshold touched. Logs go to docs/qa/755/suite/logs (outside the clone),
# so the clone stays clean (suite-summary tree=clean).
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
TMP=/c/Users/error/freebuff/build/audit755
CLONE="$TMP/clone"
EV="$MAIN/docs/qa/755/suite"
SU="$EV/logs"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV" "$SU"
{
  echo "head: $(git -C "$CLONE" rev-parse HEAD)"
  echo "version: $(tr -d '\r\n' < "$CLONE/godot/VERSION")"
  echo "branch: $(git -C "$CLONE" branch --show-current)"
  echo "tracked dirty before: $(git -C "$CLONE" status --porcelain | wc -l)"
  echo "clone: shallow depth 1, branch godot-development, sparse checkout godot/"
} > "$EV/suite-start.txt"
rm -f "$SU"/*.log "$EV/suite-summary.txt"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/suite-start-utc.txt"
t0=$(date +%s)
GODOT="$GODOT" QA_LOG_DIR="$SU" bash "$CLONE/godot/tools/qa/run_suite.sh" > "$EV/suite-console.log" 2>&1
rc=$?
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/suite-end-utc.txt"
echo "$rc" > "$EV/suite-exit.txt"
echo "wall_seconds: $(( $(date +%s) - t0 ))" >> "$EV/suite-start.txt"
echo "tracked dirty after: $(git -C "$CLONE" status --porcelain | wc -l)" >> "$EV/suite-start.txt"
cp "$SU/suite-summary.txt" "$EV/suite-summary.txt" 2>/dev/null
echo "SUITE755 rc=$rc logs=$(ls -1 "$SU"/*.log 2>/dev/null | wc -l)"
cat "$EV/suite-summary.txt" 2>/dev/null
exit "$rc"
