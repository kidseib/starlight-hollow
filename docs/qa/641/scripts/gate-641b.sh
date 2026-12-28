#!/bin/bash
# 641b gate: full 124-entry suite on the kept clone (C:/Users/error/freebuff/build/starlight-build-11.112)
# reset to the 641-star-tree-placement HEAD.
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.112
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/641b/logs
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
cd "$CLONE" || exit 1
{
  echo "before: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  git status --short | head -5
  git -c core.autocrlf=false -c core.eol=lf fetch origin 641-star-tree-placement:refs/remotes/origin/641-star-tree-placement 2>&1 | tail -2
  git checkout -f -B 641-star-tree-placement FETCH_HEAD 2>&1 | tail -2
  echo "after: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  git status --short | head -5
} > "$EV/clone-641b.txt" 2>&1
git rev-parse HEAD > "$EV/gate-head.txt"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-start-utc.txt"
"$GODOT" --headless --path "$CLONE/godot" --import > "$EV/gate-import.log" 2>&1
git status --short | head -30 > "$EV/gate-untracked-after-import.txt"
git ls-files --others --exclude-standard | grep "\.uid$" | xargs -r rm -f
grep -q "\*\.uid" .git/info/exclude 2>/dev/null || echo "*.uid" >> .git/info/exclude
git status --short | head -10 > "$EV/gate-status-before.txt"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Godot "$GODOT" -Out build/qa/641b-gate > "$EV/gate-console.log" 2>&1
rc=$?
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-end-utc.txt"
echo "$rc" > "$EV/gate-exit.txt"
git status --short | head -10 > "$EV/gate-status-after.txt"
exit "$rc"
