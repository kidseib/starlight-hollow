#!/bin/bash
# 681: after a green gate: qa_first_five x3 on the build commit (gate clone at
# gate head), x3 on b8a5ca3 (same clone, checked out to b8a5ca3, then back),
# then the 11.121 export. Same runner flags as piece 680 (first-five-681.sh).
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
CLONE=/c/Users/error/freebuff/build/starlight-build-11.121
EV="$MAIN/docs/qa/681/logs"
GATE_HEAD=$(tr -d '\r\n' < "$EV/gate-head.txt")
if ! grep -q "verdict=SUITE PASSED" "$EV/gate-summary.txt" 2>/dev/null; then
  echo "after-gate-681: gate is not SUITE PASSED, stopping"; exit 2
fi
rm -f "$EV/first-five-681.txt"
cd "$CLONE" || exit 1
echo "build commit for repeats: $(git rev-parse HEAD) (gate head $GATE_HEAD)" | tee -a "$EV/first-five-681.txt"
bash "$MAIN/docs/qa/681/scripts/first-five-681.sh" build "$CLONE/godot" 3
git checkout -f -q b8a5ca3
git ls-files --others --exclude-standard | grep "\.uid$" | xargs -r rm -f
echo "control commit for repeats: $(git rev-parse HEAD)" | tee -a "$EV/first-five-681.txt"
bash "$MAIN/docs/qa/681/scripts/first-five-681.sh" base "$CLONE/godot" 3
git checkout -f -q "$GATE_HEAD"
git ls-files --others --exclude-standard | grep "\.uid$" | xargs -r rm -f
echo "clone back at $(git rev-parse HEAD)" | tee -a "$EV/first-five-681.txt"
bash "$MAIN/docs/qa/681/scripts/export-681.sh" > "$EV/export-runner.log" 2>&1
tail -4 "$EV/export-runner.log"
echo "AFTER_GATE_DONE"
