#!/bin/bash
# 746: seal the 11.130 stamp folder (build/StarlightHollow-11.130-2027-01-01):
# copy the build/boot/pack/stills logs, the release docs, BUILD-NOTES, CREDITS,
# the stills and the record into it, write and verify SHA256SUMS, run
# seal_check, copy the folder to the Desktop, verify the Desktop copy (sums,
# diff -rq, seal exit 0), move the 11.129 Desktop folder into build/old-builds,
# write the ally zip in build/old-builds, test it and check its manifest.
# Never overwrites the stamp; refuses if the Desktop copy already exists.
set -u
CLONE=/c/Users/error/freebuff/build/starlight-build-11.130
CLONE_GODOT="$CLONE/godot"
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.130-2027-01-01
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/746/logs
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
DESK=/c/Users/error/Desktop
OLD=/c/Users/error/freebuff/build/old-builds
NAME="StarlightHollow-11.130-2027-01-01"
ZIP="$OLD/StarlightHollow-ally-11.130.zip"
[ -f "$STAMP/StarlightHollow.exe" ] || { echo "seal-746.sh: no EXE in stamp" >&2; exit 2; }
[ -f "$MAIN/docs/qa/746-build-11.130.md" ] || { echo "seal-746.sh: no record yet" >&2; exit 2; }
mkdir -p "$STAMP/logs" "$STAMP/stills" "$OLD"
cp "$EV/export.log" "$STAMP/logs/build.log"
cp "$EV/headless.log" "$STAMP/logs/headless.log"
cp "$EV/window.log" "$STAMP/logs/window.log"
cp "$EV/gl-fallback.log" "$STAMP/logs/gl-fallback.log"
cp "$EV/gate-summary.txt" "$STAMP/logs/suite-summary.txt"
cp "$EV/boot-console.txt" "$STAMP/logs/packed-checks.txt"
[ -f "$EV/roll_stand-gate.log" ] && cp "$EV/roll_stand-gate.log" "$STAMP/logs/roll_stand-gate.log"
cp "$EV/pack-probe-summary.txt" "$STAMP/logs/pack-probe-summary.txt" 2>/dev/null || true
cp "$EV/pack-probe-headless.log" "$STAMP/logs/pack-probe-headless.log" 2>/dev/null || true
cp "$EV/pack-probe-windowed.log" "$STAMP/logs/pack-probe-windowed.log" 2>/dev/null || true
cp "$EV/pack-world-746.log" "$STAMP/logs/pack-world-746.log" 2>/dev/null || true
cp "$EV/stills-summary.txt" "$STAMP/logs/stills-summary.txt" 2>/dev/null || true
cp "$EV/stills.log" "$STAMP/logs/stills.log" 2>/dev/null || true
cp "$MAIN"/docs/qa/746-build/746-*.png "$STAMP/stills/" 2>/dev/null || true
cp "$CLONE_GODOT/releases/START-HERE.txt" "$CLONE_GODOT/releases/DEVELOPER-CONSOLE.md" "$CLONE_GODOT/releases/PORTABLE-SAVES.md" "$STAMP/"
cp "$MAIN/docs/qa/746/BUILD-NOTES.md" "$STAMP/BUILD-NOTES.md"
cp "$MAIN/docs/qa/746/CREDITS.md" "$STAMP/CREDITS.md"
cp "$MAIN/docs/qa/746-build-11.130.md" "$STAMP/logs/build-11.130-record.md"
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
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$CLONE_GODOT/tools/qa/windows/seal_check.ps1")" -Seal "$(cygpath -w "$DESK/$NAME")" >> "$EV/seal-console.log" 2>&1
echo "desktop seal_check exit=$?" >> "$EV/seal-console.log"
DESK_BYTES=$(find "$DESK/$NAME" -type f -printf '%s\n' | awk '{s+=$1} END {print s}')
echo "desktop files=$(find "$DESK/$NAME" -type f | wc -l) bytes=$DESK_BYTES" >> "$EV/seal-console.log"
# Housekeeping: move the 11.129 Desktop folder into build/old-builds.
SRC="$DESK/StarlightHollow-11.129-2027-01-01"
if [ -e "$SRC" ]; then
  base=$(basename "$SRC")
  if [ -e "$OLD/$base" ]; then
    echo "REFUSED: old-builds already holds $base; $SRC left in place" >> "$EV/seal-console.log"
  else
    mv "$SRC" "$OLD/$base" && echo "moved $SRC to $OLD/$base" >> "$EV/seal-console.log"
  fi
fi
rm -f "$ZIP"
( cd "$DESK/$NAME" && "/c/Program Files/7-Zip/7z.exe" a -tzip -mx=9 -bso0 -bsp0 "$(cygpath -w "$ZIP")" * )
SIZE=$(stat -c %s "$ZIP")
COUNT=$(unzip -l "$ZIP" | tail -1 | awk '{print $2}')
SHA=$(sha256sum "$ZIP" | awk '{print $1}')
echo "ZIP $(cygpath -w "$ZIP") entries=$COUNT bytes=$SIZE" > "$EV/zip-console.log"
echo "sha256=$SHA" > "$EV/zip-sha.txt"
unzip -t "$ZIP" > "$EV/unzip-test.txt" 2>&1
echo "unzip -t exit=$?" >> "$EV/unzip-test.txt"
# Manifest check of the ally zip: extract, verify SHA256SUMS and the EXE hash.
ZC=/c/Users/error/freebuff/build/746-zipcheck
rm -rf "$ZC"; mkdir -p "$ZC"
unzip -q "$ZIP" -d "$ZC"
( cd "$ZC" && sha256sum -c SHA256SUMS > "$EV/zip-manifest-check.log" 2>&1; echo "zip manifest exit=$? $(grep -c ': OK$' "$EV/zip-manifest-check.log") OK lines=$(wc -l < SHA256SUMS)" >> "$EV/zip-manifest-check.log" )
echo "zip files=$(find "$ZC" -type f | wc -l) dirs=$(find "$ZC" -type d | wc -l) exe_bytes=$(stat -c '%s' "$ZC/StarlightHollow.exe") exe_sha=$(sha256sum "$ZC/StarlightHollow.exe" | awk '{print $1}')" >> "$EV/zip-manifest-check.log"
rm -rf "$ZC"
echo "desktop: $(ls -d "$DESK"/StarlightHollow-* 2>/dev/null | xargs -n1 basename | tr '\n' ' ')" >> "$EV/seal-console.log"
cat "$EV/seal-console.log"
cat "$EV/zip-console.log"
cat "$EV/zip-sha.txt"
