#!/bin/bash
# 736 audit: full 127-entry suite on a fresh clone of godot-development at the
# pushed 735 docs commit a1f0729 (godot-alpha.11.128), run_suite.sh with GODOT
# and a fresh QA_LOG_DIR inside the clone. No -Fast, no threshold touched.
# Read-only audit: writes only under docs/qa/736/ in the main repo and scratch
# under build/736-* outside the tracked tree.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/736-audit/repo
EV="$MAIN/docs/qa/736/logs"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
AUDIT_COMMIT=a1f072908fbae8b0c9344c3d832a164b0da20831
mkdir -p "$EV"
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
"$GODOT" --headless --path "$CLONE/godot" --import > "$EV/gate-import.log" 2>&1
git checkout -f -q -- .
git ls-files --others --exclude-standard | grep "\.uid$" | xargs -r rm -f
grep -q "\*.uid" .git/info/exclude 2>/dev/null || echo "*.uid" >> .git/info/exclude
git status --short | head -10 > "$EV/gate-status-before.txt"
QA_DIR="$CLONE/godot/build/qa/736-gate"
rm -rf "$QA_DIR"
GODOT="$GODOT" QA_LOG_DIR="$QA_DIR" bash "$CLONE/godot/tools/qa/run_suite.sh" > "$EV/gate-console.log" 2>&1
rc=$?
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-end-utc.txt"
echo "$rc" > "$EV/gate-exit.txt"
echo "tracked dirty after: $(git status --porcelain --untracked-files=no | wc -l)" >> "$EV/gate-clone.txt"
cp "$QA_DIR/suite-summary.txt" "$EV/gate-summary.txt" 2>/dev/null
cp "$QA_DIR/roll_stand.log" "$EV/roll_stand-gate.log" 2>/dev/null
echo "QA_DIR=$QA_DIR" > "$EV/gate-logs-dir.txt"
echo "log files: $(ls -1 "$QA_DIR"/*.log 2>/dev/null | wc -l)" >> "$EV/gate-logs-dir.txt"
echo "GATE736 rc=$rc"
cat "$EV/gate-summary.txt" 2>/dev/null
exit "$rc"
