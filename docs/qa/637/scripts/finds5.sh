#!/bin/bash
# 637: run the finds entry (qa_238_secrets.gd) five times in a row, windowed
# D3D12 1280x720, the same engine arguments the gate uses for a `window` entry
# (qa.ps1), a fresh data root per run, one at a time.
set -u
R=/c/Users/error/freebuff/projects/StarlightHollow
G=$R/.toolchain/Godot_v4.7.2-stable_win64_console.exe
EV=$R/docs/qa/637/finds5
S=/c/Users/error/freebuff/build/qa/637/finds5
mkdir -p "$S" "$EV"
: > "$EV/runs.txt"
for i in 1 2 3 4 5; do
  d="$S/run$i"; rm -rf "$d"; mkdir -p "$d/data"
  t0=$(date +%s)
  ( cd "$R/godot" && "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
      --path "$R/godot" --data-root="$(cygpath -w "$d/data")" \
      --script res://tools/qa/qa_238_secrets.gd > "$EV/finds-$i.log" 2> "$EV/finds-$i-stderr.log" )
  rc=$?
  t1=$(date +%s)
  line=$(tr -d '\r' < "$EV/finds-$i.log" | grep -E "QA qa_238_secrets" | tail -1)
  hold=$(tr -d '\r' < "$EV/finds-$i.log" | grep "S238_HOLD" | tr '\n' '|' | tail -c 400)
  fo=$(tr -d '\r' < "$EV/finds-$i.log" | grep -c "focus-out ignored")
  echo "run $i exit=$rc sec=$((t1-t0)) stderr=$(stat -c %s "$EV/finds-$i-stderr.log") focus_out=$fo :: $line :: $hold" >> "$EV/runs.txt"
done
cat "$EV/runs.txt"
