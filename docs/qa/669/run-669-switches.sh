#!/bin/bash
# 669: one quiet first run per candidate cause on the shipped 11.118 EXE.
# Each run is a single payoff probe run (packed-665.sh on) with one switch set.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
L="$MAIN/docs/qa/665/logs"
O="$MAIN/docs/qa/669"
run() {
  local name="$1"; shift
  sleep 35
  env QA669_TRACE=1 "$@" bash "$MAIN/docs/qa/665/scripts/packed-665.sh" on > "$O/$name-console.txt" 2>&1
  cp "$L/payoff-on-solo.log" "$O/$name.log"
  cp "$L/payoff-on-solo-stderr.log" "$O/$name-stderr.log"
  echo "RUN $name done $(date -u '+%H:%M:%S UTC')" >> "$O/switches-progress.txt"
}
: > "$O/switches-progress.txt"
run dark-look QA669_DARK_LOOK=1
run prewarm-lit QA669_PREWARM_LIT=1
run no-voice STARLIGHT_QA_NO_VOICE=1
run caption-textonly STARLIGHT_QA_CAPTION_TEXT_ONLY=1
run no-turn QA669_NO_TURN=1
echo ALLDONE > "$O/switches.done"
