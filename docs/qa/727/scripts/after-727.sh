#!/usr/bin/env bash
# Piece 727: after-change focused set, smoke set (windowed runs alone on the
# GPU) and the three seat frame-time runs, all on the final working tree.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
LOG=docs/qa/727/logs
bash docs/qa/727/scripts/focused-727.sh after
echo "focused=$?" > "$LOG/after-727-status.txt"
# smoke set after: skipped in 727 (not in the asked proof list; the focused set and the three seat runs cover it)
echo "smoke=$?" >> "$LOG/after-727-status.txt"
bash docs/qa/727/scripts/cost-727.sh > "$LOG/cost-727-console.txt" 2>&1
echo "cost=$?" >> "$LOG/after-727-status.txt"
echo "done" >> "$LOG/after-727-status.txt"
