#!/bin/bash
# 665: seal the 11.118 stamp folder (build/StarlightHollow-11.118-2026-12-28),
# copy it to the Desktop, move 11.117 (Desktop copy and build stamp) into
# build/old-builds and write the ally zip. Never overwrites the stamp; refuses
# if the Desktop copy already exists.
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.118
CLONE_GODOT="$CLONE/godot"
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.118-2026-12-28
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/665/logs
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
DESK=/c/Users/error/Desktop
OLD=/c/Users/error/freebuff/build/old-builds
NAME="StarlightHollow-11.118-2026-12-28"
ZIP="$DESK/StarlightHollow-ally-11.118.zip"
[ -f "$STAMP/StarlightHollow.exe" ] || { echo "seal-665.sh: no EXE in stamp" >&2; exit 2; }
mkdir -p "$STAMP/logs"
cp "$EV/export.log" "$STAMP/logs/build.log"
cp "$EV/headless.log" "$STAMP/logs/headless.log"
cp "$EV/window.log" "$STAMP/logs/window.log"
cp "$EV/gl-fallback.log" "$STAMP/logs/gl-fallback.log"
cp "$EV/gate-summary.txt" "$STAMP/logs/suite-summary.txt"
cp "$EV/packed-console.txt" "$STAMP/logs/packed-checks.txt"
for f in "$EV"/words-1200x690-run1.log "$EV"/words-1200x690-run2.log \
         "$EV"/arrival-1200x690.log "$EV"/payoff-on1.log "$EV"/payoff-noring1.log \
         "$EV"/payoff-on2.log "$EV"/payoff-noring2.log "$EV"/ending-1200x690.log \
         "$EV"/hold659-exe.log "$EV"/jetty-exe.log "$EV"/plinth-1200x690.log; do
  [ -f "$f" ] && cp "$f" "$STAMP/logs/$(basename "$f")"
done
cp "$CLONE_GODOT/releases/START-HERE.txt" "$CLONE_GODOT/releases/DEVELOPER-CONSOLE.md" "$CLONE_GODOT/releases/PORTABLE-SAVES.md" "$STAMP/"
cp "$MAIN/docs/qa/665/BUILD-NOTES.md" "$STAMP/BUILD-NOTES.md"
cp "$MAIN/docs/qa/665/CREDITS.md" "$STAMP/CREDITS.md"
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
diff -rq "$STAMP" "$DESK/$NAME" > "$EV/diff-stamp-desktop.txt" 2>&1
echo "diff stamp vs desktop exit=$? lines=$(grep -c '' "$EV/diff-stamp-desktop.txt")" >> "$EV/seal-console.log"
DESK_BYTES=$(find "$DESK/$NAME" -type f -printf '%s\n' | awk '{s+=$1} END {print s}')
echo "desktop files=$(find "$DESK/$NAME" -type f | wc -l) bytes=$DESK_BYTES" >> "$EV/seal-console.log"
# Housekeeping: move 11.117's Desktop copy and build stamp to build/old-builds.
mkdir -p "$OLD"
for src in "$DESK/StarlightHollow-11.117-2026-12-28" "/c/Users/error/freebuff/build/StarlightHollow-11.117-2026-12-28"; do
  if [ -d "$src" ]; then
    base=$(basename "$src")
    [ -e "$OLD/$base" ] && base="$base-build-stamp"
    if [ -e "$OLD/$base" ]; then
      echo "REFUSED: old-builds already holds $base; $src left in place" >> "$EV/seal-console.log"
    else
      mv "$src" "$OLD/$base" && echo "moved $src to $OLD/$base" >> "$EV/seal-console.log"
    fi
  fi
done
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
