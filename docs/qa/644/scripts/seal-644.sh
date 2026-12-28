#!/bin/bash
# 644: seal the 11.113 stamp folder, put it on the Desktop, move 11.112 into
# build/old-builds and write the ally zip beside it.
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.113
CLONE_GODOT="$CLONE/godot"
STAMP="$CLONE_GODOT/build/windows-11.113-final"
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/644/logs
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
S=/c/Users/error/freebuff/build/644-export-scratch
DESK=/c/Users/error/Desktop
NAME="StarlightHollow-11.113-2026-12-28"
ZIP="$DESK/StarlightHollow-ally-11.113.zip"
mkdir -p "$STAMP/logs"
cp "$EV/export.log" "$STAMP/logs/build.log"
cp "$EV/headless.log" "$STAMP/logs/headless.log"
cp "$EV/window.log" "$STAMP/logs/window.log"
cp "$EV/gl-fallback.log" "$STAMP/logs/gl-fallback.log"
cp "$MAIN/docs/qa/644/logs/gate-summary.txt" "$STAMP/logs/suite-summary.txt"
cp "$S/gl-stills/start-picture.png" "$S/gl-stills/control.png" "$STAMP/stills/"
cp "$CLONE_GODOT/releases/START-HERE.txt" "$CLONE_GODOT/releases/DEVELOPER-CONSOLE.md" "$CLONE_GODOT/releases/PORTABLE-SAVES.md" "$STAMP/"
cp "$MAIN/docs/qa/644/BUILD-NOTES.md" "$STAMP/BUILD-NOTES.md"
# ending stills from the EXE into the Desktop build's stills folder
cp "$MAIN/docs/qa/644-build/stills/"644-ending-*.png "$STAMP/stills/" 2>/dev/null
cd "$STAMP" || exit 1
rm -f SHA256SUMS
find . -type f ! -name SHA256SUMS | sed 's|^\./||' | LC_ALL=C sort | while read -r rel; do
  printf '%s *%s\n' "$(sha256sum "$rel" | awk '{print $1}')" "$rel"
done > SHA256SUMS
sha256sum -c SHA256SUMS > "$EV/sha-check-stamp.log" 2>&1
echo "sha check exit=$? $(grep -c ': OK$' "$EV/sha-check-stamp.log") OK" > "$EV/seal-console.log"
echo "files=$(find . -type f | wc -l) bytes=$(find . -type f -printf '%s\n' | awk '{s+=$1} END {print s}') sums=$(grep -c '' SHA256SUMS)" >> "$EV/seal-console.log"
cp SHA256SUMS "$EV/SHA256SUMS.txt"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$CLONE_GODOT/tools/qa/windows/seal_check.ps1")" -Seal "$(cygpath -w "$STAMP")" >> "$EV/seal-console.log" 2>&1
echo "seal_check exit=$?" >> "$EV/seal-console.log"
# Desktop swap
rm -rf "$DESK/$NAME"
cp -r "$STAMP" "$DESK/$NAME"
( cd "$DESK/$NAME" && sha256sum -c SHA256SUMS > "$EV/sha-check-desktop.log" 2>&1; echo "desktop sha exit=$? $(grep -c ': OK$' "$EV/sha-check-desktop.log") OK" >> "$EV/seal-console.log" )
if [ -d "$DESK/StarlightHollow-11.112-2026-12-27" ]; then
  mkdir -p /c/Users/error/freebuff/build/old-builds
  rm -rf "/c/Users/error/freebuff/build/old-builds/StarlightHollow-11.112-2026-12-27"
  mv "$DESK/StarlightHollow-11.112-2026-12-27" /c/Users/error/freebuff/build/old-builds/
fi
# ally zip (32 files at the zip root)
rm -f "$ZIP"
# zip is not in Git Bash here; 7-Zip is (same deflate layout as 11.112: files at the zip root).
( cd "$DESK/$NAME" && "/c/Program Files/7-Zip/7z.exe" a -tzip -mx=9 -bso0 -bsp0 "$(cygpath -w "$ZIP")" * )
SIZE=$(stat -c %s "$ZIP")
COUNT=$(unzip -l "$ZIP" | tail -1 | awk '{print $2}')
SHA=$(sha256sum "$ZIP" | awk '{print $1}')
echo "ZIP $(cygpath -w "$ZIP") entries=$COUNT bytes=$SIZE" > "$EV/zip-console.log"
unzip -l "$ZIP" | awk 'NR>3 && $4 != "" {print "  "$4}' | head -40 >> "$EV/zip-console.log"
echo "sha256=$SHA" > "$EV/zip-sha.txt"
echo "desktop: $(ls -d "$DESK"/StarlightHollow-* 2>/dev/null | xargs -n1 basename | tr '\n' ' ')" >> "$EV/seal-console.log"
cat "$EV/seal-console.log"
cat "$EV/zip-console.log" | head -3
cat "$EV/zip-sha.txt"
