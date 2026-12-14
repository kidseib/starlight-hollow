#!/usr/bin/env bash
# Piece 296, block 2: four more first-frame runs (ABBA reversed) and the two
# packed-EXE boot runs, all with nothing else touching the machine.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow || exit 1
OUT=godot/build/qa/296
SEAL=godot/build/windows-11.59-final
F59=$SEAL/StarlightHollow.exe
F58=godot/build/windows-11.58-final/StarlightHollow.exe
AMD="$LOCALAPPDATA/AMD/OglCache"
BOOT="$TEMP/296boot"
rm -rf "$BOOT"; mkdir -p "$BOOT"

stats () {
  local tag=$1 load procs amd_n amd_b
  load=$(powershell.exe -NoProfile -Command "(Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average" | tr -d '\r')
  procs=$(powershell.exe -NoProfile -Command "(Get-Process).Count" | tr -d '\r')
  amd_n=$(find "$AMD" -type f 2>/dev/null | wc -l | tr -d ' ')
  amd_b=$(find "$AMD" -type f -printf '%s\n' 2>/dev/null | awk '{s+=$1} END {print s+0}')
  echo "STATE $tag load_pct=$load procs=$procs amd_files=$amd_n amd_bytes=$amd_b"
}

run () {
  local tag=$1 exe=$2 res=$3
  local dir="$OUT/$tag" data="$TEMP/296data-$tag"
  rm -rf "$dir" "$data"; mkdir -p "$data"
  stats "$tag/before"
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_296_firstframe.ps1 \
      -Exe "$exe" -Out "$dir" -Ms 40000 -Interval 60 \
      -GameArgs "--resolution $res" -DataRoot "$data" 2>&1 | tr -d '\r'
  stats "$tag/after"
}

run r6-1158 "$F58" "1280x720"
run r7-1159 "$F59" "1280x720"
run r8-1159 "$F59" "1280x720"
run r9-1158 "$F58" "1280x720"

# The two boot runs: outputs in temp, never in the seal.
cd "$SEAL" || exit 1
echo "== headless boot =="
./StarlightHollow.exe --headless --qa-build-170 --qa-out="$BOOT/head" --data-root="$BOOT" \
    --qa-no-focus-pause --audio-driver Dummy > "$BOOT/headless.log" 2>&1
echo "headless_exit=$?"
echo "== windowed boot =="
./StarlightHollow.exe --qa-build-170 --qa-out="$BOOT/win" --data-root="$BOOT" \
    --qa-no-focus-pause --resolution 1920x1080 --audio-driver Dummy > "$BOOT/window.log" 2>&1
echo "window_exit=$?"
for r in headless window; do
  echo "BOOT $r PASS=$(grep -c '^PASS ' "$BOOT/$r.log") FAIL=$(grep -c '^FAIL ' "$BOOT/$r.log") ERROR=$(grep -c '^ERROR' "$BOOT/$r.log") SCRIPTERR=$(grep -c 'SCRIPT ERROR' "$BOOT/$r.log") STILLS=$(grep -c 'BUILD170_STILL' "$BOOT/$r.log")"
done
grep -E 'START_WINDOW|BUILD170_EXPORT' "$BOOT/window.log"
grep -a 'PERF warmup\|falls_build_ms' "$BOOT/window.log" | tail -3
grep -a 'PERF warmup\|falls_build_ms' "$BOOT/headless.log" | tail -3
echo DONE2
