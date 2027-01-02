#!/bin/bash
# 750: full suite on this tree (same runner and full list as 737, no -Fast, no
# threshold touched), run_suite.sh with GODOT and QA_LOG_DIR under docs/qa/750/suite.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
EV="$MAIN/docs/qa/750/logs"
SU="$MAIN/docs/qa/750/suite"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV" "$SU"
{
  echo "head: $(git -C "$MAIN" rev-parse HEAD)"
  echo "version: $(tr -d '\r\n' < "$MAIN/godot/VERSION")"
  echo "branch: $(git -C "$MAIN" branch --show-current)"
  echo "tracked dirty before: $(git -C "$MAIN" status --porcelain --untracked-files=no | wc -l)"
} > "$EV/suite-start.txt"
rm -f "$SU"/*.log "$SU/suite-summary.txt"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/suite-start-utc.txt"
t0=$(date +%s)
GODOT="$GODOT" QA_LOG_DIR="$SU" bash "$MAIN/godot/tools/qa/run_suite.sh" > "$EV/suite-console.log" 2>&1
rc=$?
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/suite-end-utc.txt"
echo "$rc" > "$EV/suite-exit.txt"
echo "wall_seconds: $(( $(date +%s) - t0 ))" >> "$EV/suite-start.txt"
echo "tracked dirty after: $(git -C "$MAIN" status --porcelain --untracked-files=no | wc -l)" >> "$EV/suite-start.txt"
cp "$SU/suite-summary.txt" "$EV/suite-summary.txt" 2>/dev/null
echo "SUITE750 rc=$rc logs=$(ls -1 "$SU"/*.log 2>/dev/null | wc -l)"
cat "$EV/suite-summary.txt" 2>/dev/null
exit "$rc"
