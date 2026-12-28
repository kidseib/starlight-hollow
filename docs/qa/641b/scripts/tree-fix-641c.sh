#!/bin/bash
# 641b: quick tree run of the five changed probes from the kept clone BEFORE the
# gate: the 7 changed files + the new arrival still probe are copied from the
# main repo into the clone, then each probe runs from source (the way
# run_suite.sh runs them) against the clone's imported godot/ tree.
set -u
MAIN="/c/Users/error/freebuff/projects/StarlightHollow"
CLONE="/c/Users/error/freebuff/build/starlight-build-11.112"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
OUT="/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/641b/logs/tree-fix"
mkdir -p "$OUT"
for f in godot/tools/qa/qa_553_d29_star_seed.gd godot/tools/qa/qa_opening_loop.gd \
         godot/tools/qa/qa_first_fifteen.gd godot/tools/qa/qa_331_perf.gd \
         godot/tools/qa/qa_372_market_check.gd godot/tools/qa/qa_641_arrival_still.gd \
         godot/world/fun_pass.gd godot/tools/qa/windows/build.ps1; do
  cp "$MAIN/$f" "$CLONE/$f"
done
run_probe() {
  local mode="$1" name="$2" script="$3"
  local log="$OUT/$name.log"
  local t0=$(date +%s)
  if [ "$mode" = window ]; then
    timeout 300 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
      --path "$(cygpath -w "$CLONE/godot")" --script "res://$script" > "$log" 2>&1
  else
    timeout 200 "$G" --headless --audio-driver Dummy \
      --path "$(cygpath -w "$CLONE/godot")" --script "res://$script" > "$log" 2>&1
  fi
  local rc=$?
  local t1=$(date +%s)
  echo "$mode $name exit=$rc sec=$((t1-t0)) :: $(grep -aE 'check\(s\), [0-9]+ failure\(s\)|failure\(s\)' "$log" | tail -1 | tr -d '\r')" >> "$OUT/summary.txt"
}
: > "$OUT/summary.txt"
run_probe headless qa_553_d29_star_seed tools/qa/qa_553_d29_star_seed.gd
run_probe window qa_331_perf tools/qa/qa_331_perf.gd
run_probe window qa_372_market_check tools/qa/qa_372_market_check.gd
run_probe window qa_opening_loop tools/qa/qa_opening_loop.gd
run_probe window qa_first_fifteen tools/qa/qa_first_fifteen.gd
echo DONE >> "$OUT/summary.txt"
