#!/bin/bash
# 734 audit: PACK count of the sealed 11.128 EXE with the repo allowlist.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.128-2027-01-01
EV="$MAIN/docs/qa/734/logs"
mkdir -p "$EV"
sha256sum "$STAMP/StarlightHollow.exe" > "$EV/exe-sha.txt"
stat -c '%s bytes %n' "$STAMP/StarlightHollow.exe" >> "$EV/exe-sha.txt"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$MAIN/godot/tools/qa/windows/check_pack.ps1")" \
  -Exe "$(cygpath -w "$STAMP/StarlightHollow.exe")" \
  -AllowList "$(cygpath -w "$MAIN/godot/tools/qa/windows/pack_allowlist.txt")" > "$EV/pack-check.log" 2>&1
echo "pack check exit=$?" >> "$EV/pack-check.log"
cat "$EV/exe-sha.txt" "$EV/pack-check.log"
