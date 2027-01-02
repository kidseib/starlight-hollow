#!/bin/bash
# 748: reseal 11.130 after audit 123cdd5. Docs and reseal only: no product
# line changed, the EXE is not rebuilt. Copies the corrected record and
# BUILD-NOTES into the stamp and the Desktop folder, fills the folder byte
# total in the record (same-width number), regenerates and verifies
# SHA256SUMS in both, runs seal_check on both, diffs the two folders, deletes
# the old 11.130 ally zip and rebuilds it from the corrected Desktop folder,
# checks unzip -t and the extracted manifest. Aborts if the EXE hash or size
# is not the 11.130 value.
set -u
CLONE_GODOT=/c/Users/error/freebuff/build/starlight-build-11.130/godot
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.130-2027-01-01
DESK=/c/Users/error/Desktop
NAME="StarlightHollow-11.130-2027-01-01"
DFOLDER="$DESK/$NAME"
OLD=/c/Users/error/freebuff/build/old-builds
ZIP="$OLD/StarlightHollow-ally-11.130.zip"
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/746/logs
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
REC="$MAIN/docs/qa/746-build-11.130.md"
NOTES="$MAIN/docs/qa/746/BUILD-NOTES.md"
EXPECT_SHA=eb84dde42a4669c46a5643e17e9e7f4452389ae66690cbefc81fdae6ed891a61
EXPECT_BYTES=208711088
LOG="$EV/reseal-748-console.log"
: > "$LOG"
echo "reseal-748 start $(date -u '+%Y-%m-%d %H:%M:%S UTC')" >> "$LOG"
# 1. Guard: the EXE must be the same 11.130 file in stamp and Desktop.
for D in "$STAMP" "$DFOLDER"; do
  [ -f "$D/StarlightHollow.exe" ] || { echo "RESEAL 748 STOP: no EXE in $D" | tee -a "$LOG"; exit 3; }
  H=$(sha256sum "$D/StarlightHollow.exe" | awk '{print $1}')
  B=$(stat -c %s "$D/StarlightHollow.exe")
  echo "exe $D bytes=$B sha256=$H" >> "$LOG"
  if [ "$H" != "$EXPECT_SHA" ] || [ "$B" != "$EXPECT_BYTES" ]; then
    echo "RESEAL 748 STOP: EXE hash or size differs in $D (want $EXPECT_BYTES $EXPECT_SHA)" | tee -a "$LOG"; exit 3
  fi
done
[ -f "$REC" ] || { echo "RESEAL 748 STOP: no record $REC" | tee -a "$LOG"; exit 2; }
[ -f "$NOTES" ] || { echo "RESEAL 748 STOP: no notes $NOTES" | tee -a "$LOG"; exit 2; }
if grep -q '@@' "$REC" || grep -q '@@' "$NOTES"; then echo "RESEAL 748 STOP: placeholder left in the docs" | tee -a "$LOG"; exit 2; fi
grep -q '000,000,000' "$REC" || { echo "RESEAL 748 STOP: folder-byte placeholder not in the record" | tee -a "$LOG"; exit 2; }
# 2. Corrected BUILD-NOTES and record into both folders.
cp "$NOTES" "$STAMP/BUILD-NOTES.md"
cp "$NOTES" "$DFOLDER/BUILD-NOTES.md"
cp "$REC" "$STAMP/logs/build-11.130-record.md"
cp "$REC" "$DFOLDER/logs/build-11.130-record.md"
# 3. Folder byte total with the placeholder (same width as the real number), then fill it.
B0=$(find "$STAMP" -type f -printf '%s\n' | awk '{s+=$1} END {print s}')
FMT=$(printf '%d' "$B0" | sed ':a;s/\B[0-9]\{3\}\>/,&/;ta')
if [ ${#FMT} -ne 11 ]; then echo "RESEAL 748 STOP: byte total $B0 does not fit an 11-char slot" | tee -a "$LOG"; exit 2; fi
for F in "$STAMP/logs/build-11.130-record.md" "$DFOLDER/logs/build-11.130-record.md"; do
  sed -i "s/000,000,000/$FMT/" "$F"
done
B0=$(find "$STAMP" -type f -printf '%s\n' | awk '{s+=$1} END {print s}')
B1=$(find "$DFOLDER" -type f -printf '%s\n' | awk '{s+=$1} END {print s}')
echo "record filled with folder bytes $FMT; recomputed stamp=$B0 desktop=$B1" >> "$LOG"
if [ "$B0" != "$B1" ] || [ "$B0" != "$(echo "$FMT" | tr -d ',')" ]; then
  echo "RESEAL 748 STOP: byte total unstable after fill (stamp=$B0 desktop=$B1 want=$FMT)" | tee -a "$LOG"; exit 2
fi
# 4. SHA256SUMS in both folders from the real files, verify both, seal_check both, diff.
for D in "$STAMP" "$DFOLDER"; do
  cd "$D" || exit 1
  rm -f SHA256SUMS
  find . -type f ! -name SHA256SUMS | sed 's|^\./||' | LC_ALL=C sort | while read -r rel; do
    printf '%s *%s\n' "$(sha256sum "$rel" | awk '{print $1}')" "$rel"
  done > SHA256SUMS
  echo "sums $D files=$(find . -type f | wc -l) bytes=$(find . -type f -printf '%s\n' | awk '{s+=$1} END {print s}') sums=$(grep -c '' SHA256SUMS)" >> "$LOG"
done
cd "$STAMP" && sha256sum -c SHA256SUMS > "$EV/sha-check-stamp.log" 2>&1
echo "stamp sha check exit=$? $(grep -c ': OK$' "$EV/sha-check-stamp.log") OK" >> "$LOG"
cp "$STAMP/SHA256SUMS" "$EV/SHA256SUMS.txt"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$CLONE_GODOT/tools/qa/windows/seal_check.ps1")" -Seal "$(cygpath -w "$STAMP")" >> "$LOG" 2>&1
echo "stamp seal_check exit=$?" >> "$LOG"
cd "$DFOLDER" && sha256sum -c SHA256SUMS > "$EV/sha-check-desktop.log" 2>&1
echo "desktop sha check exit=$? $(grep -c ': OK$' "$EV/sha-check-desktop.log") OK" >> "$LOG"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$CLONE_GODOT/tools/qa/windows/seal_check.ps1")" -Seal "$(cygpath -w "$DFOLDER")" >> "$LOG" 2>&1
echo "desktop seal_check exit=$?" >> "$LOG"
diff -rq "$STAMP" "$DFOLDER" > "$EV/diff-stamp-desktop.txt" 2>&1
echo "diff stamp vs desktop exit=$? lines=$(grep -c '' "$EV/diff-stamp-desktop.txt")" >> "$LOG"
# 5. Ally zip: delete every 11.130 ally zip first, rebuild from the corrected Desktop folder.
NOLD=$(ls "$OLD"/StarlightHollow-ally-11.130.zip* 2>/dev/null | wc -l)
rm -f "$OLD"/StarlightHollow-ally-11.130.zip "$OLD"/StarlightHollow-ally-11.130.zip.*
echo "old 11.130 ally zips removed: $NOLD" >> "$LOG"
( cd "$DFOLDER" && "/c/Program Files/7-Zip/7z.exe" a -tzip -mx=9 -bso0 -bsp0 "$(cygpath -w "$ZIP")" * )
SIZE=$(stat -c %s "$ZIP")
COUNT=$(unzip -l "$ZIP" | tail -1 | awk '{print $2}')
SHA=$(sha256sum "$ZIP" | awk '{print $1}')
echo "ZIP $(cygpath -w "$ZIP") entries=$COUNT bytes=$SIZE" > "$EV/zip-console.log"
echo "sha256=$SHA" > "$EV/zip-sha.txt"
unzip -t "$ZIP" > "$EV/unzip-test.txt" 2>&1
echo "unzip -t exit=$?" >> "$EV/unzip-test.txt"
ZC=/c/Users/error/freebuff/build/748-zipcheck
rm -rf "$ZC"; mkdir -p "$ZC"
unzip -q "$ZIP" -d "$ZC"
( cd "$ZC" && sha256sum -c SHA256SUMS > "$EV/zip-manifest-check.log" 2>&1; echo "zip manifest exit=$? $(grep -c ': OK$' "$EV/zip-manifest-check.log") OK lines=$(wc -l < SHA256SUMS)" >> "$EV/zip-manifest-check.log" )
echo "zip files=$(find "$ZC" -type f | wc -l) dirs=$(find "$ZC" -type d | wc -l) exe_bytes=$(stat -c '%s' "$ZC/StarlightHollow.exe") exe_sha=$(sha256sum "$ZC/StarlightHollow.exe" | awk '{print $1}')" >> "$EV/zip-manifest-check.log"
if cmp -s "$DFOLDER/logs/build-11.130-record.md" "$ZC/logs/build-11.130-record.md"; then echo "zip record == folder record (declared: repo record adds the archive size and hash)" >> "$EV/zip-manifest-check.log"; else echo "UNEXPECTED: zip record differs from folder record" >> "$EV/zip-manifest-check.log"; fi
if cmp -s "$NOTES" "$ZC/BUILD-NOTES.md" && cmp -s "$NOTES" "$STAMP/BUILD-NOTES.md"; then echo "BUILD-NOTES zip == stamp == repo (corrected lines present)" >> "$EV/zip-manifest-check.log"; else echo "UNEXPECTED: BUILD-NOTES differ" >> "$EV/zip-manifest-check.log"; fi
grep -c 'corrected after audit `123cdd5`' "$ZC/logs/build-11.130-record.md" | sed 's/^/zip record lines with 123cdd5: /' >> "$EV/zip-manifest-check.log"
grep -c 'corrected after audit `123cdd5`' "$ZC/BUILD-NOTES.md" | sed 's/^/zip notes lines with 123cdd5: /' >> "$EV/zip-manifest-check.log"
rm -rf "$ZC"
echo "desktop: $(ls -d "$DESK"/StarlightHollow-* 2>/dev/null | xargs -n1 basename | tr '\n' ' ')" >> "$LOG"
echo "desktop zip files: $(ls "$DESK"/*.zip 2>/dev/null | wc -l)" >> "$LOG"
echo "ally 11.130 zips in old-builds: $(ls "$OLD"/StarlightHollow-ally-11.130.zip 2>/dev/null | wc -l)" >> "$LOG"
echo "reseal-748 end $(date -u '+%Y-%m-%d %H:%M:%S UTC')" >> "$LOG"
cat "$LOG"
cat "$EV/zip-console.log"
cat "$EV/zip-sha.txt"
tail -4 "$EV/unzip-test.txt"
tail -6 "$EV/zip-manifest-check.log"
