#!/usr/bin/env bash
# 736 audit: windowed probes on the clean audit clone (a1f0729), alone on the GPU:
# 731 world x2 (merge on), 736 batches (merge on), 735 stills (after) into
# docs/qa/736/stills.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
D="$MAIN/docs/qa/736/scripts/run-736-probe.sh"
EV="$MAIN/docs/qa/736/logs"
ST="$MAIN/docs/qa/736/stills"
mkdir -p "$EV" "$ST"
echo "WINDOWED736 start $(date -u '+%Y-%m-%d %H:%M:%S UTC')" > "$EV/windowed-summary.txt"
bash "$D" 731 after world  "$EV/probe-731-world-1.log" window; echo "731 world1 rc=$?" >> "$EV/windowed-summary.txt"
bash "$D" 731 after world  "$EV/probe-731-world-2.log" window; echo "731 world2 rc=$?" >> "$EV/windowed-summary.txt"
bash "$D" 736 after batches "$EV/probe-736-batches.log" window; echo "736 batches rc=$?" >> "$EV/windowed-summary.txt"
bash "$D" 735 after stills "$EV/probe-735-stills.log" window "" "$ST"; echo "735 stills rc=$?" >> "$EV/windowed-summary.txt"
echo "WINDOWED736 done $(date -u '+%Y-%m-%d %H:%M:%S UTC')" >> "$EV/windowed-summary.txt"
cat "$EV/windowed-summary.txt"
