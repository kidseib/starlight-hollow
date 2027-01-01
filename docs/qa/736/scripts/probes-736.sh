#!/usr/bin/env bash
# 736 audit: headless probes on the clean audit clone (a1f0729 -> logs/probe-*).
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
D="$MAIN/docs/qa/736/scripts/run-736-probe.sh"
EV="$MAIN/docs/qa/736/logs"
mkdir -p "$EV"
echo "PROBES736 start $(date -u '+%Y-%m-%d %H:%M:%S UTC')" > "$EV/probes-summary.txt"
bash "$D" 736 after fixes   "$EV/probe-736-fixes.log"   "" nomerge; echo "736 fixes rc=$?" >> "$EV/probes-summary.txt"
bash "$D" 736 after camscan "$EV/probe-736-camscan.log" "" nomerge; echo "736 camscan rc=$?" >> "$EV/probes-summary.txt"
bash "$D" 736 after moonface "$EV/probe-736-moonface.log" "" nomerge; echo "736 moonface rc=$?" >> "$EV/probes-summary.txt"
bash "$D" 735 after aim     "$EV/probe-735-aim.log"     "" nomerge; echo "735 aim rc=$?" >> "$EV/probes-summary.txt"
bash "$D" 735 after camera  "$EV/probe-735-camera.log"  "" nomerge; echo "735 camera rc=$?" >> "$EV/probes-summary.txt"
bash "$D" 735 after query   "$EV/probe-735-query.log"   "" nomerge; echo "735 query rc=$?" >> "$EV/probes-summary.txt"
bash "$D" 731 after aim     "$EV/probe-731-aim.log"     "" nomerge; echo "731 aim rc=$?" >> "$EV/probes-summary.txt"
bash "$D" 731 after walks   "$EV/probe-731-walks.log"   "" nomerge; echo "731 walks rc=$?" >> "$EV/probes-summary.txt"
echo "PROBES736 done $(date -u '+%Y-%m-%d %H:%M:%S UTC')" >> "$EV/probes-summary.txt"
cat "$EV/probes-summary.txt"
