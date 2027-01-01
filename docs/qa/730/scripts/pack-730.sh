#!/usr/bin/env bash
# 730 audit: pack gate check on the shipped EXE, pack probe (headless and
# windowed, both load orders), and packed boots on a fresh temp copy of the
# shipped EXE (headless + windowed D3D12). Read-only on the shipped folders.
# Usage: pack-730.sh <step>   step = pack | probe-headless | probe-windowed | boot-headless | boot-windowed
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
DESK=/c/Users/error/Desktop/StarlightHollow-11.127-2026-12-31
EXE="$DESK/StarlightHollow.exe"
ALLOW="$MAIN/godot/tools/qa/windows/pack_allowlist.txt"
G="C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe"
EV="$MAIN/docs/qa/730/logs"
S=/c/Users/error/AppData/Local/Temp/730audit/pack
WS=C:/Users/error/AppData/Local/Temp/730audit/pack
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
mkdir -p "$S" "$EV"
step="${1:-}"
case "$step" in
  pack)
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$MAIN/godot/tools/qa/windows/check_pack.ps1")" \
      -Exe "$(cygpath -w "$EXE")" -AllowList "$(cygpath -w "$ALLOW")" > "$EV/pack-check.log" 2>&1
    echo "pack check exit=$?" >> "$EV/pack-check.log"
    cat "$EV/pack-check.log"
    ;;
  probe-headless|probe-windowed)
    cp "$MAIN/docs/qa/730/scripts/probe_730_pack.gd" "$S/probe_730_pack.gd"
    cp "$MAIN/godot/tools/qa/qa_base.gd" "$S/qa_base.gd"
    sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$S/probe_730_pack.gd"
    export STARLIGHT_QA_GRABBER=0
    if [ "$step" = "probe-headless" ]; then
      for order in hollow_first cove_first; do
        rm -rf "$S/data-hl-$order"; mkdir -p "$S/data-hl-$order" "$S/out"
        echo "PROBE_BIN step=$step order=$order mode=main-pack pack=$EXE pack_sha256=$EXE_SHA" > "$EV/probe-headless-$order.log"
        ( cd "$S" && STARLIGHT_QA_730_ORDER="$order" STARLIGHT_QA_730_NOSTILLS=1 timeout 600 "$G" --main-pack "$(cygpath -w "$EXE")" --headless --audio-driver Dummy \
            --qa-no-focus-pause --data-root="$WS/data-hl-$order" \
            --script "$WS/probe_730_pack.gd" -- "$WS/out" ) >> "$EV/probe-headless-$order.log" 2>&1
        echo "PROBE_HEADLESS order=$order exit=$? PASS=$(grep -ac '^PASS' "$EV/probe-headless-$order.log") FAIL=$(grep -ac 'ERROR: FAIL' "$EV/probe-headless-$order.log")"
      done
    else
      for order in hollow_first cove_first; do
        rm -rf "$S/data-win-$order" "$S/stills-$order"; mkdir -p "$S/data-win-$order" "$S/stills-$order"
        extra=""; [ "$order" = "cove_first" ] && extra="STARLIGHT_QA_730_NOSTILLS=1"; [ "$order" = "hollow_first" ] && extra="STARLIGHT_QA_729_STILLS=$S/stills-$order"
        echo "PROBE_BIN step=$step order=$order mode=main-pack pack=$EXE pack_sha256=$EXE_SHA" > "$EV/probe-windowed-$order.log"
        ( cd "$S" && env STARLIGHT_730_DUMMY=1 STARLIGHT_QA_730_ORDER="$order" $extra timeout 700 "$G" --main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy \
            --qa-no-focus-pause --data-root="$WS/data-win-$order" --windowed --rendering-driver d3d12 \
            --resolution 1280x720 --position 0,0 \
            --script "$WS/probe_730_pack.gd" -- "$WS/out" ) >> "$EV/probe-windowed-$order.log" 2>&1
        echo "PROBE_WINDOWED order=$order exit=$? PASS=$(grep -ac '^PASS' "$EV/probe-windowed-$order.log") FAIL=$(grep -ac 'ERROR: FAIL' "$EV/probe-windowed-$order.log") stills=$(ls "$S/stills-$order" | wc -l)"
      done
    fi
    ;;
  boot-headless|boot-windowed)
    d="$S/boot/$step"; rm -rf "$d"; mkdir -p "$d" "$d/stills"
    cp -r "$DESK" "$d/app"
    if [ "$step" = "boot-headless" ]; then
      ( cd "$d/app" && timeout 600 ./StarlightHollow.exe --headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy \
          --qa-out="$(cygpath -w "$d/stills")" --data-root="$(cygpath -w "$d/data")" ) > "$EV/$step.log" 2> "$EV/$step-stderr.log"
    else
      ( cd "$d/app" && timeout 600 ./StarlightHollow.exe --qa-build-170 --qa-no-focus-pause --resolution 1200x690 --windowed \
          --rendering-driver d3d12 --audio-driver Dummy --qa-out="$(cygpath -w "$d/stills")" --data-root="$(cygpath -w "$d/data")" ) > "$EV/$step.log" 2> "$EV/$step-stderr.log"
    fi
    rc=$?
    echo "BOOT step=$step exit=$rc stderr_bytes=$(stat -c %s "$EV/$step-stderr.log") pack_sha256=$EXE_SHA"
    grep -aE "version=godot-alpha|BUILD170_EXPORT ok=|adapter|ADAPTER" "$EV/$step.log" | tail -4
    ;;
  *)
    echo "usage: pack-730.sh pack|probe-headless|probe-windowed|boot-headless|boot-windowed" >&2; exit 2;;
esac
