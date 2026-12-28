#!/bin/bash
# 651 build: guarded export of the gated tree (clone build/starlight-build-11.116
# at the VERSION bump commit e0e6202, godot-alpha.11.116, gate folder
# build/qa/651-gate in the clone). No stamp commit is needed: the gate ran on
# the bumped tree itself, so gate head == export head. build.ps1 Assert-Gate
# must print GATE OK and the pack must print PACK OK.
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.116
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
EV="$MAIN/docs/qa/651/logs"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV"
cd "$CLONE" || exit 1
GATE_HEAD=$(tr -d '\r\n' < "$MAIN/docs/qa/651/logs/gate-head.txt")
NOW_HEAD=$(git rev-parse HEAD)
{
  echo "gate head: $GATE_HEAD"
  echo "clone head: $NOW_HEAD branch=$(git branch --show-current)"
  echo "version: $(tr -d '\r\n' < godot/VERSION)"
  echo "status before export:"
  git status --short | head -5
} > "$EV/export-console.txt" 2>&1
if [ "$GATE_HEAD" != "$NOW_HEAD" ]; then
  echo "REFUSED by runner: clone head is not the gate head" >> "$EV/export-console.txt"
  exit 2
fi
if [ -e godot/build/windows-11.116-final ]; then
  echo "REFUSED by runner: output folder already exists (never overwrite)" >> "$EV/export-console.txt"
  exit 2
fi
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/export-start.txt"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/build.ps1 \
  -Godot "$GODOT" -Gate build/qa/651-gate -Out build/windows-11.116-final \
  -Transcript "$(cygpath -w "$EV/export.log")" > "$EV/export-console.log" 2>&1
echo "$?" > "$EV/export-exit.txt"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/export-end.txt"
sha256sum godot/build/windows-11.116-final/StarlightHollow.exe | awk '{print $1"  StarlightHollow.exe"}' > "$EV/exe-sha.txt"
stat -c '%s bytes %n' godot/build/windows-11.116-final/StarlightHollow.exe >> "$EV/exe-sha.txt"
grep -a "GATE OK\|PACK OK\|Built\|REFUSED" "$EV/export-console.log" | head -10
echo "export exit=$(cat "$EV/export-exit.txt")"
