#!/bin/bash
# 647b: one full 125-entry suite run (no -Fast) on godot-development at the
# unchanged code of a9e35ca (HEAD 5610474 is docs only), in the main tree.
# Gate folder: godot/build/qa/647b-gate; logs copied to docs/qa/647b/logs/gate-*.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
EV="$MAIN/docs/qa/647b/logs"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV"
cd "$MAIN" || exit 1
git rev-parse HEAD > "$EV/gate-head.txt"
git status --short | grep -v "\.uid$" | head -10 > "$EV/gate-status-before.txt"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-start-utc.txt"
rm -rf godot/build/qa/647b-gate
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Godot "$GODOT" -Out build/qa/647b-gate > "$EV/gate-console.log" 2>&1
rc=$?
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-end-utc.txt"
echo "$rc" > "$EV/gate-exit.txt"
cp godot/build/qa/647b-gate/suite-summary.txt "$EV/gate-summary.txt" 2>/dev/null
git status --short | grep -v "\.uid$" | head -10 > "$EV/gate-status-after.txt"
echo "GATE647B rc=$rc"
cat "$EV/gate-summary.txt" 2>/dev/null
