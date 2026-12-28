#!/bin/bash
# 646 build: full 125-entry gate suite on a fresh clone of godot-development at
# the pushed fix commit. Gate folder: build/qa/646-gate in the clone (the
# runner's own -Out folder; one <entry>.log per run_suite.sh entry, no -Fast).
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.114
EV="$MAIN/docs/qa/646/logs"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV"
if [ ! -d "$CLONE/.git" ]; then
  git clone -q -b godot-development --no-hardlinks "$MAIN" "$CLONE" > "$EV/clone.log" 2>&1
fi
cd "$CLONE" || exit 1
# The 11.112 clone ran with core.autocrlf=false; a fresh clone inherits true
# from the global config, checks the LF .import blobs out as CRLF, and the
# editor --import rewrites them, so the tree reads dirty. Keep the clone LF.
git config core.autocrlf false
{
  echo "before: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  git fetch -q origin godot-development 2>&1 | tail -2
  git checkout -f -B godot-development FETCH_HEAD 2>&1 | tail -2
  echo "after: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  git status --short | head -5
} > "$EV/gate-clone.txt" 2>&1
git rev-parse HEAD > "$EV/gate-head.txt"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-start-utc.txt"
"$GODOT" --headless --path "$CLONE/godot" --import > "$EV/gate-import.log" 2>&1
git checkout -f -q -- .
git ls-files --others --exclude-standard | grep "\.uid$" | xargs -r rm -f
grep -q "\*\.uid" .git/info/exclude 2>/dev/null || echo "*.uid" >> .git/info/exclude
git status --short | head -10 > "$EV/gate-status-before.txt"
rm -rf godot/build/qa/646-gate
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Godot "$GODOT" -Out build/qa/646-gate > "$EV/gate-console.log" 2>&1
rc=$?
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-end-utc.txt"
echo "$rc" > "$EV/gate-exit.txt"
git status --short | head -10 > "$EV/gate-status-after.txt"
cp godot/build/qa/646-gate/suite-summary.txt "$EV/gate-summary.txt" 2>/dev/null
cp godot/build/qa/646-gate/ending643.log "$EV/gate-ending643.log" 2>/dev/null
exit "$rc"
