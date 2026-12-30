#!/bin/bash
# 701 build: guarded export of the gated tree (clone build/starlight-build-11.123
# at the gate head, godot-alpha.11.123, gate folder build/qa/701-gate in the
# clone). build.ps1 Assert-Gate must print GATE OK and PACK OK.
# Export folder: godot/build/windows-11.123-stand in the clone. On success it is
# moved out of the clone to the stamped path
# C:/Users/error/freebuff/build/StarlightHollow-11.123-2026-12-30 (never
# overwritten: refuses if that path already exists).
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.123
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
EV="$MAIN/docs/qa/701/logs"
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.123-2026-12-30
GODOT="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p "$EV"
cd "$CLONE" || exit 1
GATE_HEAD=$(tr -d '\r\n' < "$EV/gate-head.txt")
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
if [ -e godot/build/windows-11.123-stand ] || [ -e "$STAMP" ]; then
  echo "REFUSED by runner: output folder already exists (never overwrite)" >> "$EV/export-console.txt"
  exit 2
fi
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/export-start.txt"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/build.ps1 \
  -Godot "$GODOT" -Gate build/qa/701-gate -Out build/windows-11.123-stand \
  -Transcript "$(cygpath -w "$EV/export.log")" > "$EV/export-console.log" 2>&1
echo "$?" > "$EV/export-exit.txt"
date -u '+%Y-%m-%d %H:%M:%S UTC' > "$EV/export-end.txt"
grep -a "GATE OK\|PACK OK\|Built\|REFUSED" "$EV/export-console.log" | head -10
if [ "$(cat "$EV/export-exit.txt")" = "0" ] && [ -d godot/build/windows-11.123-stand ]; then
  ls -1 godot/build/windows-11.123-stand > "$EV/export-flat-files.txt"
  echo "flat files: $(wc -l < "$EV/export-flat-files.txt")" >> "$EV/export-console.txt"
  sha256sum godot/build/windows-11.123-stand/StarlightHollow.exe | awk '{print $1"  StarlightHollow.exe"}' > "$EV/exe-sha.txt"
  stat -c '%s bytes %n' godot/build/windows-11.123-stand/StarlightHollow.exe >> "$EV/exe-sha.txt"
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/check_pack.ps1 \
    -Exe "$(cygpath -w "$CLONE/godot/build/windows-11.123-stand/StarlightHollow.exe")" \
    -AllowList "$(cygpath -w "$CLONE/godot/tools/qa/windows/pack_allowlist.txt")" > "$EV/pack-check.log" 2>&1
  echo "pack check exit=$?" >> "$EV/pack-check.log"
  mv godot/build/windows-11.123-stand "$STAMP" && echo "moved export to $STAMP" >> "$EV/export-console.txt"
fi
echo "export exit=$(cat "$EV/export-exit.txt")"
