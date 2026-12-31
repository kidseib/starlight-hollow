#!/usr/bin/env bash
# Piece 717 exploration run: dump the Meadow runtime and arrival draws.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
TAG="${1:-explore}"
G=.toolchain/Godot_v4.7.2-stable_win64_console.exe
B="/c/Users/error/freebuff/build/717-explore"
WB="C:/Users/error/freebuff/build/717-explore"
OUT="C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/717/logs"
mkdir -p "$B" "$OUT"
rm -rf "$B/data"; mkdir -p "$B/data"
export STARLIGHT_QA_717_TAG="$TAG"
export STARLIGHT_QA_GRABBER=0
timeout 280 "$G" --audio-driver Dummy --resolution 1280x720 \
  --qa-no-focus-pause --data-root="$WB/data" \
  --path godot --script "res://../docs/qa/717/scripts/explore_717.gd" -- "$OUT" > docs/qa/717/logs/explore-717-$TAG.log 2>&1
echo "exit=$?"
grep -a "X717\|QA probe\|^PASS\|ERROR: FAIL" docs/qa/717/logs/explore-717-$TAG.log | head -160
