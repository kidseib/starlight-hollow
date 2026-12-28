#!/bin/bash
# 651: seal the 11.116 stamp folder (build/StarlightHollow-11.116-2026-12-28),
# copy it to the Desktop, move 11.115 into build/old-builds and write the ally
# zip. Never overwrites the stamp; refuses if the Desktop copy already exists.
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.116
CLONE_GODOT="$CLONE/godot"
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.116-2026-12-28
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/651/logs
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
S=/c/Users/error/freebuff/build/651-run
DESK=/c/Users/error/Desktop
NAME="StarlightHollow-11.116-2026-12-28"
ZIP="$DESK/StarlightHollow-ally-11.116.zip"
[ -f "$STAMP/StarlightHollow.exe" ] || { echo "seal-651.sh: no EXE in stamp" >&2; exit 2; }
mkdir -p "$STAMP/logs"
cp "$EV/export.log" "$STAMP/logs/build.log"
cp "$EV/headless.log" "$STAMP/logs/headless.log"
cp "$EV/window.log" "$STAMP/logs/window.log"
cp "$EV/gl-fallback.log" "$STAMP/logs/gl-fallback.log"
cp "$EV/gate-summary.txt" "$STAMP/logs/suite-summary.txt"
cp "$EV/ending-1200x690.log" "$STAMP/logs/ending-stills-1200x690.log"
cp "$EV/packed-console.txt" "$STAMP/logs/packed-checks.txt"
cp "$EV/extra-console.txt" "$STAMP/logs/payoff-extra-runs.txt"
for f in "$EV"/probes-1200x690-qa_opening_loop-run1.log "$EV"/probes-1200x690-qa_opening_loop-run2.log \
         "$EV"/probes-1280x720-qa_opening_loop-run1.log "$EV"/probes-1200x690-qa_third_person-run1.log \
         "$EV"/extra-116-1200-run3.log "$EV"/extra-115-1200-control.log "$EV"/extra-116-1280-run2.log \
         "$EV"/headless-qa_492_hit_miss_guard.log "$EV"/headless-island_hours_smoke.log "$EV"/headless-qa_third_person.log; do
  [ -f "$f" ] && cp "$f" "$STAMP/logs/"
done
cp "$S/gl-stills/start-picture.png" "$S/gl-stills/control.png" "$STAMP/stills/" 2>/dev/null
cp "$CLONE_GODOT/releases/START-HERE.txt" "$CLONE_GODOT/releases/DEVELOPER-CONSOLE.md" "$CLONE_GODOT/releases/PORTABLE-SAVES.md" "$STAMP/"
cp "$MAIN/docs/qa/651/BUILD-NOTES.md" "$STAMP/BUILD-NOTES.md"
cp "$MAIN/docs/qa/651/CREDITS.md" "$STAMP/CREDITS.md"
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
if [ -e "$DESK/$NAME" ]; then
  echo "REFUSED: Desktop copy $NAME already exists" >> "$EV/seal-console.log"
  exit 2
fi
cp -r "$STAMP" "$DESK/$NAME"
( cd "$DESK/$NAME" && sha256sum -c SHA256SUMS > "$EV/sha-check-desktop.log" 2>&1; echo "desktop sha exit=$? $(grep -c ': OK$' "$EV/sha-check-desktop.log") OK" >> "$EV/seal-console.log" )
DESK_BYTES=$(find "$DESK/$NAME" -type f -printf '%s\n' | awk '{s+=$1} END {print s}')
echo "desktop files=$(find "$DESK/$NAME" -type f | wc -l) bytes=$DESK_BYTES" >> "$EV/seal-console.log"
if [ -d "$DESK/StarlightHollow-11.115-2026-12-28" ]; then
  mkdir -p /c/Users/error/freebuff/build/old-builds
  if [ -d "/c/Users/error/freebuff/build/old-builds/StarlightHollow-11.115-2026-12-28" ]; then
    echo "REFUSED: old-builds already holds 11.115; Desktop 11.115 left in place" >> "$EV/seal-console.log"
  else
    mv "$DESK/StarlightHollow-11.115-2026-12-28" /c/Users/error/freebuff/build/old-builds/ && echo "moved 11.115 to build/old-builds" >> "$EV/seal-console.log"
  fi
fi
rm -f "$ZIP"
( cd "$DESK/$NAME" && "/c/Program Files/7-Zip/7z.exe" a -tzip -mx=9 -bso0 -bsp0 "$(cygpath -w "$ZIP")" * )
SIZE=$(stat -c %s "$ZIP")
COUNT=$(unzip -l "$ZIP" | tail -1 | awk '{print $2}')
SHA=$(sha256sum "$ZIP" | awk '{print $1}')
echo "ZIP $(cygpath -w "$ZIP") entries=$COUNT bytes=$SIZE" > "$EV/zip-console.log"
echo "sha256=$SHA" > "$EV/zip-sha.txt"
echo "desktop: $(ls -d "$DESK"/StarlightHollow-* 2>/dev/null | xargs -n1 basename | tr '\n' ' ')" >> "$EV/seal-console.log"
cat "$EV/seal-console.log"
cat "$EV/zip-console.log"
cat "$EV/zip-sha.txt"
