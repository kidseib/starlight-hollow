#!/usr/bin/env bash
# Runs the three graphical playthrough scenarios (fresh, exploratory, stress)
# and prints a one-line summary each. Requires Xvfb and ImageMagick import,
# which qa_run.sh starts on its own private display.
set -u

OUT=${1:-$PWD/build/qa/shots}
status=0
for s in a b c; do
        log=/tmp/qa-playthrough-$s.log
        tools/qa/qa_run.sh "tools/qa/qa_playthrough_$s.gd" "$OUT/play_$s" > "$log" 2>&1 || status=1
        grep -E "QA qa_playthrough|FAIL:" "$log" || echo "playthrough $s produced no summary"
done
exit $status
