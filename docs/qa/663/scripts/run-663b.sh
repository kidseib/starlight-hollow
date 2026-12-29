#!/bin/bash
# 663b: strand probe twice (after1, after2), then the 663 smoke set.
set -u
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
L="$ROOT/docs/qa/663/logs"
for n in after1 after2; do
  S=/c/Users/error/freebuff/build/663b-$n
  rm -rf "$S"; mkdir -p "$S/out" "$S/data"
  t0=$(date +%s)
  STARLIGHT_QA_GRABBER=0 timeout 420 "$G" --headless --path "$ROOT/godot" --audio-driver Dummy --qa-no-focus-pause \
    --data-root="$(cygpath -w "$S/data")" --script "$ROOT/docs/qa/663/scripts/probe_663b_strand.gd" -- "$(cygpath -w "$S/out")" \
    > "$L/$n-strand.log" 2> "$L/$n-strand-stderr.log"
  rc=$?; t1=$(date +%s)
  echo "PROBE663B_RUN $n exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$L/$n-strand-stderr.log") $(grep -aE 'QA probe_663b' "$L/$n-strand.log" | tail -1 | tr -d '\r')" >> "$L/run-663b-console.txt"
done
bash "$ROOT/docs/qa/663/scripts/smoke-663.sh"
echo ALL_DONE_663B >> "$L/run-663b-console.txt"
