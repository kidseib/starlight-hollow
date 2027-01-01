#!/usr/bin/env bash
# 738 audit: windowed and headless probes on the clean audit clones:
# after = build/738-audit/repo (6070a9f), before = build/738-audit/before (5ca9952).
# Run after the suite and seat runs, alone on the GPU for windowed modes.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
D="$MAIN/docs/qa/738/scripts/run-738-probe.sh"
EV="$MAIN/docs/qa/738/logs"
ST="$MAIN/docs/qa/738/stills"
AFTER=/c/Users/error/freebuff/build/738-audit/repo
BEFORE=/c/Users/error/freebuff/build/738-audit/before
mkdir -p "$EV" "$ST"
S="$EV/probes-summary.txt"
echo "PROBES738 start $(date -u '+%Y-%m-%d %H:%M:%S UTC')" > "$S"
run() {
  local tree="$1"; shift
  TREE_ROOT="$tree" bash "$D" "$@"
  echo "rc=$? args=$* tree=$(basename "$tree")" >> "$S"
}
# Windowed (merge on, renderer on): world stats/draws, dress batches, stills.
run "$AFTER"  731 after  world  "$EV/probe-731-world-after-1.log" window
run "$AFTER"  731 after  world  "$EV/probe-731-world-after-2.log" window
run "$BEFORE" 731 before world  "$EV/probe-731-world-before.log"   window
run "$AFTER"  738 after  batches "$EV/probe-738-batches-after.log" window
run "$AFTER"  738 after  stills  "$EV/probe-738-stills-after.log"  window "" "$ST"
run "$BEFORE" 738 before stills  "$EV/probe-738-stills-before.log" window "" "$ST"
# Headless probes.
run "$AFTER"  738 after  aim     "$EV/probe-738-aim-after.log"
run "$BEFORE" 738 before aim     "$EV/probe-738-aim-before.log"
run "$AFTER"  738 after  edge    "$EV/probe-738-edge-after.log"
run "$BEFORE" 738 before edge    "$EV/probe-738-edge-before.log"
run "$AFTER"  738 after  camscan "$EV/probe-738-camscan-after.log"
run "$BEFORE" 738 before camscan "$EV/probe-738-camscan-before.log"
run "$AFTER"  738 after  camera  "$EV/probe-738-camera-after.log"
run "$BEFORE" 738 before camera  "$EV/probe-738-camera-before.log"
run "$AFTER"  738 after  stones  "$EV/probe-738-stones-after.log"
run "$BEFORE" 738 before stones  "$EV/probe-738-stones-before.log"
run "$AFTER"  738 after  geom    "$EV/probe-738-geom-after-nomerge.log" "" nomerge
run "$AFTER"  731 after  aim     "$EV/probe-731-aim-after.log"
run "$BEFORE" 731 before aim     "$EV/probe-731-aim-before.log"
run "$AFTER"  731 after  walks   "$EV/probe-731-walks-after.log"
run "$BEFORE" 731 before walks   "$EV/probe-731-walks-before.log"
echo "PROBES738 done $(date -u '+%Y-%m-%d %H:%M:%S UTC')" >> "$S"
cat "$S"
