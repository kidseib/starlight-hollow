#!/bin/bash
# 659 proof sequence: one idle run, three busy runs (8 yes), one busy pause-hold
# run, then the smoke set. Runs one heavy job at a time.
set -u
S=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/659/scripts
L=/c/Users/error/freebuff/projects/StarlightHollow/docs/qa/659/logs
{
  echo "=== idle1 $(date -u +%H:%M:%S)"; bash "$S/run-659.sh" idle1 0
  echo "=== busy1 $(date -u +%H:%M:%S)"; bash "$S/run-659.sh" busy1 8
  echo "=== busy2 $(date -u +%H:%M:%S)"; bash "$S/run-659.sh" busy2 8
  echo "=== busy3 $(date -u +%H:%M:%S)"; bash "$S/run-659.sh" busy3 8
  echo "=== pause1 $(date -u +%H:%M:%S)"; bash "$S/run-659.sh" pause1 8 res://tools/qa/qa_659_pause_hold.gd
  echo "=== smoke $(date -u +%H:%M:%S)"; bash "$S/smoke-659.sh"
  echo "=== ALL_DONE $(date -u +%H:%M:%S)"
} > "$L/all-console.txt" 2>&1
