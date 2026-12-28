#!/bin/bash
# 648: headless probes on the sealed 11.115 EXE (mode=main-pack): the hit/miss
# sound guard, island_hours (the reworked sleepy ending check) and
# qa_third_person (the 54/0 headless figure). Fresh scratch dir and data root.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.115
EXE="$CLONE/godot/build/windows-11.115-final/StarlightHollow.exe"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
S=/c/Users/error/freebuff/build/648-probes-headless
EV="$MAIN/docs/qa/648/logs/probes-headless"
[ -f "$EXE" ] || { echo "packed-headless-648.sh: sealed EXE not found" >&2; exit 2; }
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
mkdir -p "$S" "$EV"
: > "$EV/probe-runs.txt"
echo "PROBES_BIN mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" >> "$EV/probe-runs.txt"
run_one() {
  local name="$1" src="$2"
  local dir="$S/$name"
  rm -rf "$dir"; mkdir -p "$dir/data"
  cp "$CLONE/godot/$src" "$dir/$name.gd"
  if grep -q '^extends "res://tools/qa/qa_base.gd"' "$dir/$name.gd"; then
    cp "$CLONE/godot/tools/qa/qa_base.gd" "$dir/qa_base.gd"
    sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$dir/$name.gd"
  fi
  local log="$EV/$name.log" err="$EV/$name-stderr.log"
  local t0=$(date +%s)
  echo "PROBE_BIN_RUNNER mode=main-pack engine=$G pack=$EXE pack_sha256=$EXE_SHA" > "$log"
  ( cd "$dir" && STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$G" --main-pack "$(cygpath -w "$EXE")" --headless \
      --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$dir/data")" \
      --script "$(cygpath -w "$dir/$name.gd")" >> "$log" 2> "$err" )
  local rc=$? t1=$(date +%s)
  local p=$(grep -a -c '^PASS:' "$log"); local f=$(grep -a -c '^FAIL' "$log")
  local tail_line=$(grep -aE "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|guard:" "$log" | tail -1 | tr -d '\r')
  echo "headless $name exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$err") pack_sha256=$EXE_SHA pass_lines=$p fail_lines=$f :: $tail_line" >> "$EV/probe-runs.txt"
  echo "== $name exit=$rc sec=$((t1-t0)) pass=$p fail=$f :: $tail_line"
}
run_one qa_492_hit_miss_guard tools/qa/qa_492_hit_miss_guard.gd
run_one island_hours_smoke tests/island_hours_smoke.gd
run_one qa_third_person tools/qa/qa_third_person.gd
cat "$EV/probe-runs.txt"
