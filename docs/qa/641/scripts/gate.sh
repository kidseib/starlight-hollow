#!/bin/bash
# 641 gate: full 124-entry suite on the fresh clone at HEAD 2e585c8.
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.112
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/641/logs
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
cd "$CLONE" || exit 1
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-start-utc.txt"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Godot "$GODOT" -Out build/qa/641-gate > "$EV/gate-console.log" 2>&1
rc=$?
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/gate-end-utc.txt"
echo "$rc" > "$EV/gate-exit.txt"
exit "$rc"
