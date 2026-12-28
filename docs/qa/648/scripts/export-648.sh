#!/bin/bash
# 648 build: version bump (godot-alpha.11.115) + guarded export in the clone at
# the gate commit. The stamp commit carries only godot/VERSION + godot/project.godot;
# build.ps1 Assert-Gate (with the 125-log-name rule) must print GATE OK.
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.115
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
EV="$MAIN/docs/qa/648/logs"
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV"
cd "$CLONE" || exit 1
GATE_HEAD=$(tr -d '\r\n' < "$MAIN/docs/qa/648/logs/gate-head.txt")
NOW_HEAD=$(git rev-parse HEAD)
{
  echo "gate head: $GATE_HEAD"
  echo "clone head: $NOW_HEAD branch=$(git branch --show-current)"
  echo "status before stamp:"
  git status --porcelain | head -5
} > "$EV/stamp-console.txt" 2>&1
if [ "$GATE_HEAD" != "$NOW_HEAD" ]; then
  echo "REFUSED by runner: clone head is not the gate head" >> "$EV/stamp-console.txt"
  exit 2
fi
rm -rf godot/build/windows-11.115-final
sed -i 's/^godot-alpha\.11\.75$/godot-alpha.11.115/' godot/VERSION
sed -i 's/^config\/version="godot-alpha\.11\.75"$/config\/version="godot-alpha.11.115"/' godot/project.godot
git diff > "$EV/stamp.diff"
git -c user.name="josh Seibert" -c user.email="jseibert1994@gmail.com" -c core.autocrlf=false commit -q -a -m "stamp godot-alpha.11.115 for the 11.115 export (build tree only, local, not pushed)"
git rev-parse HEAD > "$EV/stamp-sha.txt"
git log --oneline -3 >> "$EV/stamp-console.txt"
echo "status after stamp:" >> "$EV/stamp-console.txt"
git status --porcelain | head -5 >> "$EV/stamp-console.txt"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/export-start.txt"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/build.ps1 \
  -Godot "$GODOT" -Gate build/qa/648-gate -Out build/windows-11.115-final \
  -Transcript "$(cygpath -w "$EV/export.log")" > "$EV/export-console.log" 2>&1
echo "$?" > "$EV/export-exit.txt"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/export-end.txt"
sha256sum godot/build/windows-11.115-final/StarlightHollow.exe | awk '{print $1"  StarlightHollow.exe"}' > "$EV/exe-sha.txt"
stat -c '%s bytes %n' godot/build/windows-11.115-final/StarlightHollow.exe >> "$EV/exe-sha.txt"
cat "$EV/export-console.log" | grep -a "GATE OK\|PACK OK\|Built\|REFUSED\|stamp " | head -10
echo "export exit=$(cat "$EV/export-exit.txt")"
