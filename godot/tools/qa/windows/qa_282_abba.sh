#!/usr/bin/env bash
# 282: ABBA on the handover veil. A = veil on (normal), B = veil off.
# One run at a time, nothing else; a leftover process means wait, not start.
set -u
cd "$(dirname "$0")/../../.." || exit 1
mkdir -p build/qa/282
run_one() {
  local tag="$1"; local mode="$2"
  taskkill //F //IM Godot_v4.7.2-stable_win64_console.exe > /dev/null 2>&1
  while [ "$(tasklist | grep -c 'Godot_v4.7')" -gt 0 ]; do sleep 3; done
  sleep 4
  echo "=== $tag mode=$mode start $(date +%H:%M:%S)"
  if [ "$mode" = "off" ]; then
    STARLIGHT_QA_NO_HANDOVER_VEIL=1 powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_257_route.ps1 -Out "build/qa/282/$tag" -Runs 1 -Size 1920x1080 -Tag "$tag" -Extra "--qa-trace" > "build/qa/282/$tag.out" 2>&1
  else
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_257_route.ps1 -Out "build/qa/282/$tag" -Runs 1 -Size 1920x1080 -Tag "$tag" -Extra "--qa-trace" > "build/qa/282/$tag.out" 2>&1
  fi
  echo "=== $tag exit $?"
}
run_one a1 on
run_one b1 off
run_one b2 off
run_one a2 on
echo "ALLDONE"
