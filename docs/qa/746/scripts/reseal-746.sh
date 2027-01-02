#!/bin/bash
# 746 follow-up to seal-746.sh: the seal copied the record with its @@SEAL@@
# placeholder. Put the written record (seal-time copy, no archive hash) into the
# stamp and the Desktop copy, rebuild and verify SHA256SUMS on both, diff the
# two copies, run seal_check on both, rebuild the ally zip from the Desktop
# copy, test it and check its manifest. Never touches the EXE or the logs.
set -u
CLONE_GODOT=/c/Users/error/freebuff/build/starlight-build-11.130/godot
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.130-2027-01-01
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/746/logs
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
DESK=/c/Users/error/Desktop
OLD=/c/Users/error/freebuff/build/old-builds
NAME="StarlightHollow-11.130-2027-01-01"
ZIP="$OLD/StarlightHollow-ally-11.130.zip"
REC="$MAIN/docs/qa/746-build-11.130.md"
[ -f "$STAMP/StarlightHollow.exe" ] || { echo "reseal-746.sh: no EXE in stamp" >&2; exit 2; }
[ -d "$DESK/$NAME" ] || { echo "reseal-746.sh: no Desktop copy" >&2; exit 2; }
if grep -q '@@SEAL@@' "$REC"; then echo "reseal-746.sh: record still has the placeholder" >&2; exit 2; fi
cp "$REC" "$STAMP/logs/build-11.130-record.md"
cp "$REC" "$DESK/$NAME/logs/build-11.130-record.md"
LOG="$EV/reseal-console.log"
: > "$LOG"
for D in "$STAMP" "$DESK/$NAME"; do
  cd "$D" || exit 1
  find . -type f ! -name SHA256SUMS | sed 's|^\./||' | LC_ALL=C sort | while read -r rel; do
    printf '%s *%s\n' "$(sha256sum "$rel" | awk '{print $1}')" "$rel"
  done > SHA256SUMS
  echo "dir=$D files=$(find . -type f | wc -l) bytes=$(find . -type f -printf '%s\n' | awk '{s+=$1} END {print s}') sums=$(grep -c '' SHA256SUMS)" >> "$LOG"
done
cd "$STAMP" && sha256sum -c SHA256SUMS > "$EV/sha-check-stamp.log" 2>&1
echo "sha check exit=$? $(grep -c ': OK$' "$EV/sha-check-stamp.log") OK" >> "$LOG"
cp "$STAMP/SHA256SUMS" "$EV/SHA256SUMS.txt"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$CLONE_GODOT/tools/qa/windows/seal_check.ps1")" -Seal "$(cygpath -w "$STAMP")" >> "$LOG" 2>&1
echo "seal_check exit=$?" >> "$LOG"
cd "$DESK/$NAME" && sha256sum -c SHA256SUMS > "$EV/sha-check-desktop.log" 2>&1
echo "desktop sha exit=$? $(grep -c ': OK$' "$EV/sha-check-desktop.log") OK" >> "$LOG"
diff -rq "$STAMP" "$DESK/$NAME" > "$EV/diff-stamp-desktop.txt" 2>&1
echo "diff stamp vs desktop exit=$? lines=$(grep -c '' "$EV/diff-stamp-desktop.txt")" >> "$LOG"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$CLONE_GODOT/tools/qa/windows/seal_check.ps1")" -Seal "$(cygpath -w "$DESK/$NAME")" >> "$LOG" 2>&1
echo "desktop seal_check exit=$?" >> "$LOG"
rm -f "$ZIP"
( cd "$DESK/$NAME" && "/c/Program Files/7-Zip/7z.exe" a -tzip -mx=9 -bso0 -bsp0 "$(cygpath -w "$ZIP")" * )
SIZE=$(stat -c %s "$ZIP")
COUNT=$(unzip -l "$ZIP" | tail -1 | awk '{print $2}')
SHA=$(sha256sum "$ZIP" | awk '{print $1}')
echo "ZIP $(cygpath -w "$ZIP") entries=$COUNT bytes=$SIZE" > "$EV/zip-console.log"
echo "sha256=$SHA" > "$EV/zip-sha.txt"
unzip -t "$ZIP" > "$EV/unzip-test.txt" 2>&1
echo "unzip -t exit=$?" >> "$EV/unzip-test.txt"
ZC=/c/Users/error/freebuff/build/746-zipcheck
rm -rf "$ZC"; mkdir -p "$ZC"
unzip -q "$ZIP" -d "$ZC"
( cd "$ZC" && sha256sum -c SHA256SUMS > "$EV/zip-manifest-check.log" 2>&1; echo "zip manifest exit=$? $(grep -c ': OK$' "$EV/zip-manifest-check.log") OK lines=$(wc -l < SHA256SUMS)" >> "$EV/zip-manifest-check.log" )
echo "zip files=$(find "$ZC" -type f | wc -l) dirs=$(find "$ZC" -type d | wc -l) exe_bytes=$(stat -c '%s' "$ZC/StarlightHollow.exe") exe_sha=$(sha256sum "$ZC/StarlightHollow.exe" | awk '{print $1}')" >> "$EV/zip-manifest-check.log"
cmp -s "$REC" "$ZC/logs/build-11.130-record.md" && echo "zip record == repo record" >> "$EV/zip-manifest-check.log" || echo "zip record differs from repo record (expected only if the repo copy adds the archive hash)" >> "$EV/zip-manifest-check.log"
rm -rf "$ZC"
echo "desktop: $(ls -d "$DESK"/StarlightHollow-* 2>/dev/null | xargs -n1 basename | tr '\n' ' ')" >> "$LOG"
cat "$LOG"
cat "$EV/zip-console.log"
cat "$EV/zip-sha.txt"
tail -3 "$EV/unzip-test.txt"
tail -3 "$EV/zip-manifest-check.log"
