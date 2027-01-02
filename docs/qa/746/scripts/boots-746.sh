#!/bin/bash
# 746 build: packed-EXE boots on the sealed 11.130 EXE (fresh copy and fresh
# data root per run, Dummy audio, 1200x690 D3D12 unless noted). Writes the
# three boot logs (headless, window, gl-fallback) and boot-console.txt.
set -u
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.130-2027-01-01
EXE="$STAMP/StarlightHollow.exe"
EV=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/746/logs
S=/c/Users/error/freebuff/build/746-run
[ -f "$EXE" ] || { echo "boots-746.sh: sealed EXE not found" >&2; exit 2; }
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
mkdir -p "$S" "$EV"

run_boot() {
  local mode="$1"; shift
  local dir="$S/boot/$mode"
  rm -rf "$dir"
  mkdir -p "$dir" "$S/boot/${mode}-stills" 2>/dev/null || true
  cp -r "$STAMP" "$dir/app"
  local data="$dir/data"
  local t0=$(date +%s)
  ( cd "$dir/app" && timeout 400 ./StarlightHollow.exe "$@" --data-root="$(cygpath -w "$data")" \
      > "$EV/$mode.log" 2> "$EV/$mode-stderr.log" )
  local rc=$?
  local t1=$(date +%s)
  local errb=$(stat -c %s "$EV/$mode-stderr.log" 2>/dev/null || echo 0)
  echo "$mode exit=$rc sec=$((t1-t0)) stderr_bytes=$errb pack_sha256=$EXE_SHA version=$(grep -m1 -ao 'version=godot-alpha[^ ]*' "$EV/$mode.log") :: $(grep -aE 'BUILD170_EXPORT ok=|START294 summary' "$EV/$mode.log" | tail -1 | cut -c1-160)" >> "$EV/boot-console.txt"
}

: > "$EV/boot-console.txt"
rm -rf "$S/boot"; mkdir -p "$S/boot/headless/stills" "$S/boot/window-stills" "$S/gl-stills"
run_boot headless --headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy --qa-out="$(cygpath -w "$S/boot/headless/stills")"
run_boot window --qa-build-170 --qa-no-focus-pause --resolution 1200x690 --windowed --rendering-driver d3d12 --audio-driver Dummy --qa-out="$(cygpath -w "$S/boot/window-stills")"
run_boot gl-fallback --qa-start294 --qa-tag=gl --qa-no-focus-pause --resolution 1200x690 --windowed --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 --qa-out="$(cygpath -w "$S/gl-stills")"
cat "$EV/boot-console.txt"
