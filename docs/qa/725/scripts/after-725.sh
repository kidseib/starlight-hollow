#!/usr/bin/env bash
# Piece 725: after-change focused set, smoke set (windowed runs alone on the
# GPU) and the three seat frame-time runs, all on the final working tree.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
LOG=docs/qa/725/logs
bash docs/qa/725/scripts/focused-725.sh after
echo "focused=$?" > "$LOG/after-725-status.txt"
bash docs/qa/725/scripts/smoke-725.sh after all
echo "smoke=$?" >> "$LOG/after-725-status.txt"
bash docs/qa/725/scripts/cost-725.sh > "$LOG/cost-725-console.txt" 2>&1
echo "cost=$?" >> "$LOG/after-725-status.txt"
echo "done" >> "$LOG/after-725-status.txt"
