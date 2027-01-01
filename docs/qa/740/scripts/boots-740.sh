#!/usr/bin/env bash
# 740 audit: extract the ally zip into a scratch folder, check its manifest, and
# boot the extracted EXE headless and windowed (fresh data root per boot, Dummy
# audio). Writes docs/qa/740/logs/{zip-boot-headless,zip-boot-window}.log and
# zip-boot-console.txt.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
Z=/c/Users/error/freebuff/build/old-builds/StarlightHollow-ally-11.129.zip
EV="$MAIN/docs/qa/740/logs"
S=/c/Users/error/freebuff/build/740-audit/zipcheck
mkdir -p "$S" "$EV"
rm -rf "$S"; mkdir -p "$S"
unzip -q "$Z" -d "$S"; echo "unzip rc=$?"
EXE="$S/StarlightHollow.exe"
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
echo "zip_check files=$(find "$S" -type f | wc -l) dirs=$(find "$S" -type d | wc -l) exe_bytes=$(stat -c '%s' "$EXE") exe_sha=$EXE_SHA" > "$EV/zip-boot-console.txt"
( cd "$S" && sha256sum -c SHA256SUMS > "$EV/zip-manifest.txt" 2>&1; echo "manifest rc=$? ok=$(grep -c ': OK$' "$EV/zip-manifest.txt") lines=$(wc -l < SHA256SUMS)" >> "$EV/zip-boot-console.txt" )
run_boot() {
  local mode="$1"; shift
  local dir=/c/Users/error/freebuff/build/740-audit/zipboot-$mode
  rm -rf "$dir"; mkdir -p "$dir/data" "$dir/stills"
  local t0=$(date +%s)
  ( cd "$S" && timeout 400 ./StarlightHollow.exe "$@" --data-root="$(cygpath -w "$dir/data")" \
      --qa-out="$(cygpath -w "$dir/stills")" > "$EV/zip-boot-$mode.log" 2> "$EV/zip-boot-$mode-stderr.log" )
  local rc=$?
  local t1=$(date +%s)
  local errb=$(stat -c %s "$EV/zip-boot-$mode-stderr.log" 2>/dev/null || echo 0)
  echo "$mode exit=$rc sec=$((t1-t0)) stderr_bytes=$errb pack_sha256=$EXE_SHA version=$(grep -m1 -ao 'version=godot-alpha[^ ]*' "$EV/zip-boot-$mode.log") :: $(grep -aE 'BUILD170_EXPORT ok=' "$EV/zip-boot-$mode.log" | tail -1 | cut -c1-160)" >> "$EV/zip-boot-console.txt"
}
run_boot headless --headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy
run_boot window --qa-build-170 --qa-no-focus-pause --resolution 1200x690 --windowed --rendering-driver d3d12 --audio-driver Dummy
cat "$EV/zip-boot-console.txt"
