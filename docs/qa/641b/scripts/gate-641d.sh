#!/bin/bash
# 641b run 2 (gate d): full 124-entry suite on the kept clone
# (C:/Users/error/freebuff/build/starlight-build-11.112) at the pushed
# godot-development HEAD that carries the 641b corrections: the probe re-pins
# (qa_553_d29, qa_opening_loop, qa_first_fifteen), the qa_331_perf real-key
# hold, the qa_372 re-measure and pad2 move (fun_pass.gd), the build.ps1 stamp
# rule. Logs: docs/qa/641b/logs/gate-d-*.txt; gate folder: build/qa/641d-gate
# in the clone.
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.112
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/641b/logs
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
cd "$CLONE" || exit 1
{
  echo "before: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  git status --short | head -5
  git -c core.autocrlf=false -c core.eol=lf fetch origin godot-development 2>&1 | tail -2
  git checkout -f -B godot-development FETCH_HEAD 2>&1 | tail -2
  rm -f godot/tools/qa/windows/build-nogate.ps1
  echo "after: $(git rev-parse HEAD) branch=$(git branch --show-current)"
  git status --short | head -5
} > "$EV/gate-d-clone.txt" 2>&1
git rev-parse HEAD > "$EV/gate-d-head.txt"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-d-start-utc.txt"
"$GODOT" --headless --path "$CLONE/godot" --import > "$EV/gate-d-import.log" 2>&1
git ls-files --others --exclude-standard | grep "\.uid$" | xargs -r rm -f
grep -q "\*\.uid" .git/info/exclude 2>/dev/null || echo "*.uid" >> .git/info/exclude
git status --short | head -10 > "$EV/gate-d-status-before.txt"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Godot "$GODOT" -Out build/qa/641d-gate > "$EV/gate-d-console.log" 2>&1
rc=$?
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-d-end-utc.txt"
echo "$rc" > "$EV/gate-d-exit.txt"
git status --short | head -10 > "$EV/gate-d-status-after.txt"
exit "$rc"
