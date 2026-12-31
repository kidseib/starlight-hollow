#!/bin/bash
# 711: re-seal after the record is written: copy the final BUILD-NOTES.md,
# CREDITS.md and the record docs/qa/711-build-11.124.md into the stamp folder
# and the Desktop copy, remake SHA256SUMS in both from the files actually there,
# verify, diff, seal check, and rebuild the ally zip in build/old-builds.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.124
CLONE_GODOT="$CLONE/godot"
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.124-2026-12-30
DESK=/c/Users/error/Desktop
OLD=/c/Users/error/freebuff/build/old-builds
NAME="StarlightHollow-11.124-2026-12-30"
ZIP="$OLD/StarlightHollow-ally-11.124.zip"
EV="$MAIN/docs/qa/711/logs"
[ -f "$STAMP/StarlightHollow.exe" ] || { echo "reseal-711.sh: no stamp" >&2; exit 2; }
for D in "$STAMP" "$DESK/$NAME"; do
  cp "$MAIN/docs/qa/711/BUILD-NOTES.md" "$D/BUILD-NOTES.md"
  cp "$MAIN/docs/qa/711/CREDITS.md" "$D/CREDITS.md"
  cp "$MAIN/docs/qa/711-build-11.124.md" "$D/logs/build-11.124-record.md"
  ( cd "$D" || exit 1
    rm -f SHA256SUMS
    find . -type f ! -name SHA256SUMS | sed 's|^\./||' | LC_ALL=C sort | while read -r rel; do
      printf '%s *%s\n' "$(sha256sum "$rel" | awk '{print $1}')" "$rel"
    done > SHA256SUMS )
done
( cd "$STAMP" && sha256sum -c SHA256SUMS > "$EV/reseal-sha-stamp.log" 2>&1; echo "stamp sha exit=$? $(grep -c ': OK$' "$EV/reseal-sha-stamp.log") OK" )
( cd "$DESK/$NAME" && sha256sum -c SHA256SUMS > "$EV/reseal-sha-desktop.log" 2>&1; echo "desktop sha exit=$? $(grep -c ': OK$' "$EV/reseal-sha-desktop.log") OK" )
diff -rq "$STAMP" "$DESK/$NAME" > "$EV/reseal-diff.txt" 2>&1
echo "diff exit=$? lines=$(grep -c '' "$EV/reseal-diff.txt")"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$CLONE_GODOT/tools/qa/windows/seal_check.ps1")" -Seal "$(cygpath -w "$STAMP")" > "$EV/reseal-seal-check.log" 2>&1
echo "seal_check exit=$?"
rm -f "$ZIP"
( cd "$DESK/$NAME" && "/c/Program Files/7-Zip/7z.exe" a -tzip -mx=9 -bso0 -bsp0 "$(cygpath -w "$ZIP")" * )
SIZE=$(stat -c %s "$ZIP")
COUNT=$(unzip -l "$ZIP" | tail -1 | awk '{print $2}')
SHA=$(sha256sum "$ZIP" | awk '{print $1}')
echo "ZIP $(cygpath -w "$ZIP") entries=$COUNT bytes=$SIZE" | tee "$EV/zip-console.txt"
echo "sha256=$SHA" | tee "$EV/zip-sha.txt"
unzip -t "$ZIP" > "$EV/unzip-test.txt" 2>&1
echo "unzip -t exit=$?" | tee -a "$EV/unzip-test.txt"
echo "files stamp=$(find "$STAMP" -type f | wc -l) desktop=$(find "$DESK/$NAME" -type f | wc -l) sums=$(grep -c '' "$STAMP/SHA256SUMS")"
echo "exe $(sha256sum "$STAMP/StarlightHollow.exe" | awk '{print $1}') $(stat -c %s "$STAMP/StarlightHollow.exe") bytes"
echo "desktop: $(ls -d "$DESK"/StarlightHollow-* | xargs -n1 basename | tr '\n' ' ')"
