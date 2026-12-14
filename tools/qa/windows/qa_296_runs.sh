#!/usr/bin/env bash
# Piece 296: four first-frame runs in ABBA order, then one at the record's size.
# Machine load, process count and both shader caches are recorded per run.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow || exit 1
OUT=godot/build/qa/296
mkdir -p "$OUT"
F59=godot/build/windows-11.59-final/StarlightHollow.exe
F58=godot/build/windows-11.58-final/StarlightHollow.exe
AMD="$LOCALAPPDATA/AMD/OglCache"

stats () {
  local tag=$1
  local load procs amd_n amd_b
  load=$(powershell.exe -NoProfile -Command "(Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average" | tr -d '\r')
  procs=$(powershell.exe -NoProfile -Command "(Get-Process).Count" | tr -d '\r')
  amd_n=$(find "$AMD" -type f 2>/dev/null | wc -l | tr -d ' ')
  amd_b=$(find "$AMD" -type f -printf '%s\n' 2>/dev/null | awk '{s+=$1} END {print s+0}')
  echo "STATE $tag load_pct=$load procs=$procs amd_files=$amd_n amd_bytes=$amd_b"
}

run () {
  local tag=$1 exe=$2 res=$3
  local dir="$OUT/$tag"
  local data="$TEMP/296data-$tag"
  rm -rf "$dir" "$data"; mkdir -p "$data"
  stats "$tag/before"
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_296_firstframe.ps1 \
      -Exe "$exe" -Out "$dir" -Ms 40000 -Interval 60 \
      -GameArgs "--resolution $res" -DataRoot "$data" 2>&1 | tr -d '\r'
  stats "$tag/after"
  local sh
  sh=$(find "$data" -path '*shader_cache*' -type f 2>/dev/null | wc -l | tr -d ' ')
  echo "CACHE $tag shader_cache_files=$sh"
  grep -a 'PERF warmup' "$dir/run.log" 2>/dev/null | tail -1
}

run r1-1159 "$F59" "1280x720"
run r2-1158 "$F58" "1280x720"
run r3-1158 "$F58" "1280x720"
run r4-1159 "$F59" "1280x720"
run r5-1159-1920 "$F59" "1920x1080"
echo DONE
