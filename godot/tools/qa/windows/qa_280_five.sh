#!/usr/bin/env bash
# 280: five route runs, strictly one at a time, with the asked-for offsets.
set -u
cd "$(dirname "$0")/../../.." || exit 1
mkdir -p build/qa/280
for spec in 1:0 2:20 3:45 4:0 5:30; do
  n="${spec%%:*}"; d="${spec##*:}"
  # nothing else of ours may be running before a run starts
  taskkill //F //IM Godot_v4.7.2-stable_win64_console.exe > /dev/null 2>&1
  while [ "$(tasklist | grep -c 'Godot_v4.7')" -gt 0 ]; do sleep 2; done
  [ "$d" -gt 0 ] && sleep "$d"
  echo "=== run $n offset ${d}s start $(date +%H:%M:%S)"
  powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_257_route.ps1 \
    -Out "build/qa/280/r$n" -Runs 1 -Size 1920x1080 -Tag "r$n" -Extra "--qa-trace" \
    > "build/qa/280/r$n.out" 2>&1
  echo "=== run $n exit $?"
  sleep 5
done
echo "ALLDONE"
