#!/usr/bin/env bash
# Two meadow baselines in one session: with the rock fix, then with the fix held
# back to the previous commit, then the tree is put back.
set -u
cd "C:/Users/error/freebuff/projects/StarlightHollow" || exit 1
G="C:/Users/error/Documents/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
FILES="godot/world/scenery.gd godot/world/meadow_world.gd godot/world/adventure/island_runtime.gd"

run() {
	local out="build/qa/$1"
	powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Godot "$G" \
		-Out "$out" -Scenario tools/qa/qa_meadow_perf.gd >"$out.out" 2>&1
	echo "== $1 =="
	grep -h "MEADOW_PERF frames=" "godot/$out/qa_meadow_perf.log" 2>/dev/null | tail -1
	grep -h "QA qa_meadow_perf" "godot/$out/qa_meadow_perf.log" 2>/dev/null | tail -1
	powershell -NoProfile -Command 'Get-Process | Sort-Object CPU -Descending | Select-Object -First 6 Name,Id | Format-Table -AutoSize' 2>/dev/null
}

echo "START $(date +%H:%M:%S)"
run 158-baseline-after
git checkout HEAD~1 -- $FILES
echo "FIX HELD BACK"
run 158-baseline-before
git checkout HEAD -- $FILES
echo "TREE RESTORED dirty=$(git status --porcelain | wc -l)"
echo "END $(date +%H:%M:%S)"
