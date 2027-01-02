#!/usr/bin/env bash
# 747 audit: the auditor's own runs on build 11.130 (read-only on the repo, the
# build, the stamp, the Desktop and the zip).
#   - clean clone of ab1d88c at /c/Users/error/freebuff/build/747-clone
#   - probes in the clone: qa_742_solid_props (headless), qa_roll_stand
#     (windowed), probe_731 world (windowed, pins + draws)
#   - boots of the Desktop build (fresh copy + fresh data root each):
#     headless and windowed --qa-build-170
#   - probe_731 world windowed on the packed EXE (--main-pack, stamp copy)
# Logs: /c/Users/error/freebuff/build/747-run/logs (copied to docs/qa/747/logs,
# untracked). Exit codes and wall seconds go to summary.txt.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
D=/c/Users/error/Desktop/StarlightHollow-11.130-2027-01-01
S=/c/Users/error/freebuff/build/StarlightHollow-11.130-2027-01-01
Z=/c/Users/error/freebuff/build/old-builds/StarlightHollow-ally-11.130.zip
CL=/c/Users/error/freebuff/build/747-clone
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
B=/c/Users/error/freebuff/build/747-run
L=$B/logs
mkdir -p "$L"
SUM=$L/summary.txt
: > "$SUM"

run() { # name, timeout, command...
  local name="$1"; shift
  local tmo="$1"; shift
  local t0=$(date +%s)
  timeout "$tmo" "$@"
  local rc=$?
  local t1=$(date +%s)
  echo "$name exit=$rc sec=$((t1-t0)) $(date -u '+%H:%M:%S UTC')" >> "$SUM"
}

echo "start $(date -u '+%Y-%m-%d %H:%M:%S UTC')" >> "$SUM"
echo "clone_head $(git -C "$CL" rev-parse HEAD) clone_status_before $(git -C "$CL" status --porcelain | wc -l)" >> "$SUM"

# A. qa_742_solid_props, headless, clean clone
rm -rf "$B/sp-out"; mkdir -p "$B/sp-out"
STARLIGHT_QA_742_STATE=after run solid_props742 400 "$G" --headless --audio-driver Dummy \
  --path "$CL/godot" --script res://tools/qa/qa_742_solid_props.gd -- "$(cygpath -w "$B/sp-out")" \
  > "$L/solid_props742.log" 2>&1

# B. qa_roll_stand, windowed 1280x720, clean clone, fresh data root and out dir
rm -rf "$B/rs-root" "$B/rs-out"; mkdir -p "$B/rs-root" "$B/rs-out"
STARLIGHT_QA_GRABBER=0 run roll_stand 400 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
  --data-root="$(cygpath -w "$B/rs-root")" --qa-out="$(cygpath -w "$B/rs-out")" \
  --path "$CL/godot" --script res://tools/qa/qa_roll_stand.gd -- "$(cygpath -w "$B/rs-out")" \
  > "$L/roll_stand.log" 2>&1

# C. probe_731 mode world, windowed, clean clone (pins + draws on the source tree)
rm -rf "$B/pw-clone"; mkdir -p "$B/pw-clone"
cp "$MAIN/docs/qa/731/scripts/probe_731.gd" "$B/pw-clone/probe.gd"
cp "$MAIN/godot/tools/qa/qa_base.gd" "$B/pw-clone/qa_base.gd"
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$B/pw-clone/probe.gd"
run probe731_world_clone 200 env STARLIGHT_QA_731_MODE=world STARLIGHT_QA_731_STATE=after STARLIGHT_QA_731_TAG=747 \
  "$G" --audio-driver Dummy --qa-no-focus-pause --data-root="$(cygpath -w "$B/pw-clone/data")" \
  --windowed --rendering-driver d3d12 --resolution 1280x720 --position 0,0 \
  --path "$CL/godot" --script "$(cygpath -w "$B/pw-clone/probe.gd")" -- "$(cygpath -w "$B/pw-clone")" \
  > "$L/probe731_world_clone.log" 2>&1

# D. boots of the Desktop build (copy, never run in place), fresh data root each
for mode in headless window; do
  rm -rf "$B/boot-$mode"; mkdir -p "$B/boot-$mode"
  cp -r "$D" "$B/boot-$mode/app"
  if [ "$mode" = headless ]; then
    run boot_headless 400 bash -c "cd '$B/boot-$mode/app' && ./StarlightHollow.exe --headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy --data-root=\"$(cygpath -w "$B/boot-$mode/data")\" --qa-out=\"$(cygpath -w "$B/boot-$mode/stills")\"" \
      > "$L/boot_headless.log" 2> "$L/boot_headless-stderr.log"
  else
    run boot_window 400 bash -c "cd '$B/boot-$mode/app' && ./StarlightHollow.exe --qa-build-170 --qa-no-focus-pause --resolution 1200x690 --windowed --rendering-driver d3d12 --audio-driver Dummy --data-root=\"$(cygpath -w "$B/boot-$mode/data")\" --qa-out=\"$(cygpath -w "$B/boot-$mode/stills")\"" \
      > "$L/boot_window.log" 2> "$L/boot_window-stderr.log"
  fi
  echo "$mode stderr_bytes=$(stat -c %s "$L/boot_$mode-stderr.log") exe_sha=$(sha256sum "$B/boot-$mode/app/StarlightHollow.exe" | awk '{print $1}')" >> "$SUM"
  rm -rf "$B/boot-$mode/app"
done

# E. probe_731 mode world, windowed, on the packed EXE (--main-pack, stamp copy)
rm -rf "$B/pack"; mkdir -p "$B/pack"
cp "$MAIN/docs/qa/731/scripts/probe_731.gd" "$B/pack/probe.gd"
cp "$MAIN/godot/tools/qa/qa_base.gd" "$B/pack/qa_base.gd"
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$B/pack/probe.gd"
run probe731_world_pack 300 env STARLIGHT_QA_731_MODE=world STARLIGHT_QA_731_STATE=pack STARLIGHT_QA_731_TAG=747 \
  "$G" --main-pack "$(cygpath -w "$S/StarlightHollow.exe")" --audio-driver Dummy --qa-no-focus-pause \
  --data-root="$(cygpath -w "$B/pack/data")" --windowed --rendering-driver d3d12 --resolution 1280x720 --position 0,0 \
  --script "$(cygpath -w "$B/pack/probe.gd")" -- "$(cygpath -w "$B/pack")" \
  > "$L/probe731_world_pack.log" 2>&1

echo "clone_status_after $(git -C "$CL" status --porcelain --untracked-files=no | wc -l)" >> "$SUM"
echo "end $(date -u '+%Y-%m-%d %H:%M:%S UTC')" >> "$SUM"
echo DONE747 >> "$SUM"
