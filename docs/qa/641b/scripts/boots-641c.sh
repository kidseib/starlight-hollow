#!/bin/bash
# 641b export turn: boots of the sealed EXE (stamp folder godot/build/windows-11.112-final).
# Same routine as docs/qa/637/scripts/boots.sh: headless, windowed D3D12 1200x690,
# GL fallback title boot. Fresh copy of the stamp folder and a fresh data root for
# every run; the windowed boot saves its stills into the stamp's stills/ folder and
# the GL fallback title boot saves start-picture.png / control.png into scratch.
# usage: boots-641c.sh <stamp-dir> <scratch-dir> <evidence-logs-dir>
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
  local cache="$data/data/cache"
  local before="absent"
  [ -e "$cache" ] && before="present"
  local t0=$(date +%s)
  ( cd "$dir/app" && ./StarlightHollow.exe "$@" --data-root="$(cygpath -w "$data")" \
      > "$EV/$mode.log" 2> "$EV/$mode-stderr.log" )
  local rc=$?
  local t1=$(date +%s)
  local after="absent"
  [ -e "$cache" ] && after="present"
  local errb=$(stat -c %s "$EV/$mode-stderr.log")
  echo "$mode exit=$rc sec=$((t1-t0)) cache_before=$before cache_after=$after stderr_bytes=$errb" >> "$EV/boots-console.log"
}
run_boot headless --headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy \
  --qa-out="$(cygpath -w "$S/boot/headless/stills")"
run_boot window --qa-build-170 --qa-no-focus-pause --resolution 1200x690 --windowed --rendering-driver d3d12 --audio-driver Dummy \
  --qa-out="$(cygpath -w "$STAMP/stills")"
# the scratch stills dir must live outside $S/boot/gl-fallback: run_boot wipes that folder
mkdir -p "$S/gl-stills"
run_boot gl-fallback --qa-start294 --qa-tag=gl --qa-no-focus-pause --resolution 1200x690 --windowed \
  --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 \
  --qa-out="$(cygpath -w "$S/gl-stills")"
cat "$EV/boots-console.log"
