#!/usr/bin/env bash
# Piece 721: run the full headless/windowed regression suite (godot/tools/qa/run_suite.sh)
# on the live fixed tree with the repo's Windows engine build.
# Logs: build/qa-721/<name>.log, summary docs/qa/721/logs/suite-after.log
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
export GODOT="/c/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
export QA_LOG_DIR="/c/Users/error/freebuff/projects/StarlightHollow/build/qa-721-full"
export STARLIGHT_QA_GRABBER=0
mkdir -p "$QA_LOG_DIR" docs/qa/721/logs
bash godot/tools/qa/run_suite.sh > docs/qa/721/logs/suite-after.log 2>&1
code=$?
echo "SUITE_EXIT=$code" >> docs/qa/721/logs/suite-after.log
exit $code
