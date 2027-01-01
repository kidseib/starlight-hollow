#!/usr/bin/env bash
# 738 audit: second probe pass with the corrected probe_738.gd, merge off
# (737's probe condition) for a direct comparison, plus one merge-on camscan.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
D="$MAIN/docs/qa/738/scripts/run-738-probe.sh"
EV="$MAIN/docs/qa/738/logs"
AFTER=/c/Users/error/freebuff/build/738-audit/repo
BEFORE=/c/Users/error/freebuff/build/738-audit/before
S="$EV/probes-summary.txt"
echo "PROBES738-RERUN start $(date -u '+%Y-%m-%d %H:%M:%S UTC')" > "$S"
run() {
  local tree="$1"; shift
  TREE_ROOT="$tree" bash "$D" "$@"
  echo "rc=$? args=$* tree=$(basename "$tree")" >> "$S"
}
run "$AFTER"  738 after  aim     "$EV/probe-738-aim-after.log"  "" nomerge
run "$BEFORE" 738 before aim     "$EV/probe-738-aim-before.log" "" nomerge
run "$AFTER"  738 after  camscan "$EV/probe-738-camscan-after.log" "" nomerge
run "$BEFORE" 738 before camscan "$EV/probe-738-camscan-before.log" "" nomerge
run "$AFTER"  738 after  camscan "$EV/probe-738-camscan-after-mergeon.log" ""
run "$AFTER"  738 after  stones  "$EV/probe-738-stones-after.log" "" nomerge
run "$BEFORE" 738 before stones  "$EV/probe-738-stones-before.log" "" nomerge
run "$AFTER"  731 after  walks   "$EV/probe-731-walks-after.log" "" nomerge
run "$BEFORE" 731 before walks   "$EV/probe-731-walks-before.log" "" nomerge
run "$AFTER"  731 after  aim     "$EV/probe-731-aim-after.log" "" nomerge
run "$BEFORE" 731 before aim     "$EV/probe-731-aim-before.log" "" nomerge
echo "PROBES738-RERUN done $(date -u '+%Y-%m-%d %H:%M:%S UTC')" >> "$S"
cat "$S"
