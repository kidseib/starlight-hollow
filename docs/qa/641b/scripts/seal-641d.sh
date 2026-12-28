#!/bin/bash
# 641b run 2: finish the 11.112 seal folder (stamp folder in the clone). Copies
# the gate-d logs (build.log = the guarded build.ps1 transcript, headless,
# window, gl-fallback, suite-summary), the two GL title stills, the release
# readmes and BUILD-NOTES.md, then writes SHA256SUMS over every file except
# itself and checks it. prints the file count, bytes and the seal_check result.
set -u
STAMP=/c/Users/error/freebuff/build/starlight-build-11.112/godot/build/windows-11.112-final
CLONE_GODOT=/c/Users/error/freebuff/build/starlight-build-11.112/godot
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/641b/logs/export-d
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
S=/c/Users/error/freebuff/build/641b-export-scratch
mkdir -p "$STAMP/logs"
cp "$EV/export.log" "$STAMP/logs/build.log"
cp "$EV/headless.log" "$STAMP/logs/headless.log"
cp "$EV/window.log" "$STAMP/logs/window.log"
cp "$EV/gl-fallback.log" "$STAMP/logs/gl-fallback.log"
cp "$MAIN/docs/qa/641b/gate-d/suite-summary.txt" "$STAMP/logs/suite-summary.txt"
cp "$S/gl-stills/start-picture.png" "$S/gl-stills/control.png" "$STAMP/stills/"
cp "$CLONE_GODOT/releases/START-HERE.txt" "$CLONE_GODOT/releases/DEVELOPER-CONSOLE.md" "$CLONE_GODOT/releases/PORTABLE-SAVES.md" "$STAMP/"
cp "$MAIN/docs/qa/641b/BUILD-NOTES.md" "$STAMP/BUILD-NOTES.md"
cd "$STAMP" || exit 1
rm -f SHA256SUMS
find . -type f ! -name SHA256SUMS | sed 's|^\./||' | LC_ALL=C sort | while read -r rel; do
  printf '%s *%s\n' "$(sha256sum "$rel" | awk '{print $1}')" "$rel"
done > SHA256SUMS
sha256sum -c SHA256SUMS > "$EV/sha-check-stamp.log" 2>&1
echo "sha check exit=$? $(grep -c ': OK$' "$EV/sha-check-stamp.log") OK"
echo "files=$(find . -type f | wc -l) bytes=$(find . -type f -printf '%s\n' | awk '{s+=$1} END {print s}') sums=$(grep -c '' SHA256SUMS)"
cp SHA256SUMS "$EV/SHA256SUMS.txt"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$CLONE_GODOT/tools/qa/windows/seal_check.ps1")" -Seal "$(cygpath -w "$STAMP")" > "$EV/seal-console.log" 2>&1
echo "seal_check exit=$?"
cat "$EV/seal-console.log"
