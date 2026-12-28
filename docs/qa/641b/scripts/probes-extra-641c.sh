#!/bin/bash
# 641b: the two sealed-EXE probes that scripts/probes.sh does not run as written:
# qa_third_person (a gate entry, headless, the lead expects it against the EXE)
# and tests/island_hours_smoke.gd (lives in godot/tests, so the probes.sh copy
# from tools/qa found no file). Same runner line format as probes.sh.
set -u
EXE="$1"
G="$2"
CLONE_GODOT="$3"
S="$4"
EV="$5"
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
G_ENG="$G"
case "$G" in *_console.exe) [ -f "${G%_console.exe}.exe" ] && G_ENG="${G%_console.exe}.exe" ;; esac
G_SHA=$(sha256sum "$G_ENG" | awk '{print $1}')
G_CON_SHA=$(sha256sum "$G" | awk '{print $1}')
BIN_LINE="mode=main-pack engine=$G_ENG engine_sha256=$G_SHA engine_console=$G engine_console_sha256=$G_CON_SHA pack=$EXE pack_sha256=$EXE_SHA"
run_one() {
  local name="$1" src="$2" with_base="$3"
  local dir="$S/probes/$name-headless"
  rm -rf "$dir"
  mkdir -p "$dir/out" "$dir/data"
  cp "$src" "$dir/$name.gd"
  if [ "$with_base" = yes ]; then
    cp "$CLONE_GODOT/tools/qa/qa_base.gd" "$dir/qa_base.gd"
    sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$dir/$name.gd"
  fi
  local log="$EV/$name.log"
  local err="$EV/$name-stderr.log"
  local t0=$(date +%s)
  echo "PROBE_BIN_RUNNER $BIN_LINE" > "$log"
  ( cd "$dir" && STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy --qa-no-focus-pause --headless --data-root="$(cygpath -w "$dir/data")" --script "$(cygpath -w "$dir/$name.gd")" -- "$(cygpath -w "$dir/out")" >> "$log" 2> "$err" )
  local rc=$?
  local t1=$(date +%s)
  local errb=$(stat -c %s "$err")
  local tail_line=$(grep -aE "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|DONE|Hub clarity guard" "$log" | tail -1 | tr -d '\r')
  echo "headless $name exit=$rc sec=$((t1-t0)) stderr=$errb pack_sha256=$EXE_SHA engine_sha256=$G_SHA :: $tail_line" >> "$EV/probe-runs.txt"
}
run_one qa_third_person "$CLONE_GODOT/tools/qa/qa_third_person.gd" yes
run_one island_hours_smoke "$CLONE_GODOT/tests/island_hours_smoke.gd" no
cp "$EV/probe-runs.txt" "$EV/probe-runs.txt.tmp" && mv "$EV/probe-runs.txt.tmp" "$EV/probe-runs.txt"
