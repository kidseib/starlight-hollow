#!/bin/bash
# 663: run the smoke set, then Probe E a second time (after the fix).
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/663/logs"
bash "$ROOT/docs/qa/663/scripts/smoke-663.sh"
S=/c/Users/error/freebuff/build/663-after2
rm -rf "$S"; mkdir -p "$S/out" "$S/data"
t0=$(date +%s)
STARLIGHT_QA_GRABBER=0 timeout 300 "$G" --headless --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause \
  --data-root="$(cygpath -w "$S/data")" --script "$ROOT/docs/qa/663/scripts/probe_663_ending_interrupt.gd" -- "$(cygpath -w "$S/out")" > "$L/after2-probeE.log" 2> "$L/after2-probeE-stderr.log"
rc=$?; t1=$(date +%s)
echo "after2 probe_663 exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$L/after2-probeE-stderr.log") :: $(grep -aE 'QA probe_663' "$L/after2-probeE.log" | tail -1 | tr -d '\r')" >> "$L/smoke-console.txt"
grep -a "FAIL\|SCRIPT ERROR" "$L/after2-probeE.log" "$L/after2-probeE-stderr.log" | head -5 >> "$L/smoke-console.txt"
echo ALL_DONE >> "$L/smoke-console.txt"
