#!/usr/bin/env bash
# 281: five route runs with the clock probe on, strictly one at a time.
set -u
cd "$(dirname "$0")/../../.." || exit 1
mkdir -p build/qa/281
for n in 1 2 3 4 5; do
  taskkill //F //IM Godot_v4.7.2-stable_win64_console.exe > /dev/null 2>&1
  while [ "$(tasklist | grep -c 'Godot_v4.7')" -gt 0 ]; do sleep 2; done
  sleep 3
  echo "=== run $n start $(date +%H:%M:%S)"
  STARLIGHT_QA_CLOCK=1 powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_257_route.ps1 -Out "build/qa/281/r$n" -Runs 1 -Size 1920x1080 -Tag "r$n" -Extra "--qa-trace" > "build/qa/281/r$n.out" 2>&1
  echo "=== run $n exit $?"
  sleep 4
done
echo "ALLDONE"
