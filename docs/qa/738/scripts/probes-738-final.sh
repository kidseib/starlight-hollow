#!/usr/bin/env bash
# 738 audit: final probe pass (after the rerun finishes): camscan classification
# on both trees (merge off) and the after merge-on world, then edge on both.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
D="$MAIN/docs/qa/738/scripts/run-738-probe.sh"
EV="$MAIN/docs/qa/738/logs"
AFTER=/c/Users/error/freebuff/build/738-audit/repo
BEFORE=/c/Users/error/freebuff/build/738-audit/before
S="$EV/probes-final-summary.txt"
for i in $(seq 1 60); do
  if grep -q "PROBES738-RERUN done" "$EV/probes-summary.txt" 2>/dev/null; then break; fi
  sleep 10
done
echo "PROBES738-FINAL start $(date -u '+%Y-%m-%d %H:%M:%S UTC')" > "$S"
run() {
  local tree="$1"; shift
  TREE_ROOT="$tree" bash "$D" "$@"
  echo "rc=$? args=$* tree=$(basename "$tree")" >> "$S"
}
run "$AFTER"  738 after  camscan "$EV/probe-738-camscan-after.log" "" nomerge
run "$AFTER"  738 after  camscan "$EV/probe-738-camscan-after-mergeon.log" ""
run "$BEFORE" 738 before camscan "$EV/probe-738-camscan-before.log" "" nomerge
run "$AFTER"  738 after  edge    "$EV/probe-738-edge-after.log"
run "$BEFORE" 738 before edge    "$EV/probe-738-edge-before.log"
echo "PROBES738-FINAL done $(date -u '+%Y-%m-%d %H:%M:%S UTC')" >> "$S"
cat "$S"
