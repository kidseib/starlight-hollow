#!/bin/bash
# 648: boots of the sealed EXE (stamp folder godot/build/windows-11.115-final):
# headless, windowed D3D12 1200x690, GL fallback title boot (seal_check needs
# all three logs). Fresh copy and fresh data root per run.
# usage: boots-648.sh <stamp-dir> <scratch-dir> <evidence-logs-dir>
set -u
STAMP="$1"
S="$2"
EV="$3"
mkdir -p "$S/boot" "$EV" "$STAMP/stills"
: > "$EV/boots-console.log"
run_boot() {
  local mode="$1"; shift
  local dir="$S/boot/$mode"
  rm -rf "$dir"
  mkdir -p "$dir"
  cp -r "$STAMP" "$dir/app"
  local data="$dir/data"
  local t0=$(date +%s)
  ( cd "$dir/app" && ./StarlightHollow.exe "$@" --data-root="$(cygpath -w "$data")" \
      > "$EV/$mode.log" 2> "$EV/$mode-stderr.log" )
  local rc=$?
  local t1=$(date +%s)
  local errb=$(stat -c %s "$EV/$mode-stderr.log")
  echo "$mode exit=$rc sec=$((t1-t0)) stderr_bytes=$errb" >> "$EV/boots-console.log"
}
run_boot headless --headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy \
  --qa-out="$(cygpath -w "$S/boot/headless/stills")"
run_boot window --qa-build-170 --qa-no-focus-pause --resolution 1200x690 --windowed --rendering-driver d3d12 --audio-driver Dummy \
  --qa-out="$(cygpath -w "$STAMP/stills")"
mkdir -p "$S/gl-stills"
run_boot gl-fallback --qa-start294 --qa-tag=gl --qa-no-focus-pause --resolution 1200x690 --windowed \
  --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 \
  --qa-out="$(cygpath -w "$S/gl-stills")"
grep -a "BUILD170_EXPORT\|START294 summary\|version=" "$EV/headless.log" "$EV/window.log" | tail -6 >> "$EV/boots-console.log"
cat "$EV/boots-console.log"
