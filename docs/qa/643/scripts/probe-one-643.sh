#!/bin/bash
# 643 audit: one windowed sealed probe with the same run_probe body and
# arguments as scripts/probes.sh (windowed: --resolution 1200x690, position 0,0,
# STARLIGHT_QA_GRABBER=0). Proves the sealed-EXE window on the 11.112 EXE
# (pack sha256 ed7ee48d...) without running the whole probe list.
# usage: probe-one-643.sh <sealed-exe> <engine-console-exe> <tools-qa-dir> <scratch-dir> <log-dir> <probe-name>
set -u
EXE="$1"
G="$2"
TOOLS="$3"
S="$4"
EV="$5"
NAME="${6:-qa_bridge_cross}"
if [ ! -f "$EXE" ] || [ ! -f "$G" ]; then
  echo "probe-one-643.sh: sealed EXE or engine binary not found" >&2
  exit 2
fi
EXE_SHA=$(sha256sum "$EXE" | awk '{print $1}')
G_ENG="$G"
case "$G" in *_console.exe) [ -f "${G%_console.exe}.exe" ] && G_ENG="${G%_console.exe}.exe" ;; esac
G_SHA=$(sha256sum "$G_ENG" | awk '{print $1}')
G_CON_SHA=$(sha256sum "$G" | awk '{print $1}')
BIN_LINE="mode=main-pack engine=$G_ENG engine_sha256=$G_SHA engine_console=$G engine_console_sha256=$G_CON_SHA pack=$EXE pack_sha256=$EXE_SHA"
mkdir -p "$S/probes" "$EV"
dir="$S/probes/$NAME-windowed"
rm -rf "$dir"
mkdir -p "$dir/out" "$dir/data"
cp "$TOOLS/$NAME.gd" "$dir/$NAME.gd"
cp "$TOOLS/qa_base.gd" "$dir/qa_base.gd"
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$dir/$NAME.gd"
args=(--main-pack "$(cygpath -w "$EXE")" --audio-driver Dummy --qa-no-focus-pause
  --data-root="$(cygpath -w "$dir/data")")
args+=(--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0)
log="$EV/$NAME-windowed.log"
err="$EV/$NAME-windowed-stderr.log"
t0=$(date +%s)
echo "PROBE_BIN_RUNNER $BIN_LINE" > "$log"
( cd "$dir" && STARLIGHT_QA_GRABBER=0 STARLIGHT_PROBE_PACK="$(cygpath -w "$EXE")" "$G" "${args[@]}" --script "$(cygpath -w "$dir/$NAME.gd")" -- "$(cygpath -w "$dir/out")" >> "$log" 2> "$err" )
rc=$?
t1=$(date +%s)
errb=$(stat -c %s "$err")
tail_line=$(grep -E "check\(s\), [0-9]+ failure\(s\)|failure\(s\)|DONE|Hub clarity guard" "$log" | tail -1 | tr -d '\r')
echo "windowed $NAME exit=$rc sec=$((t1-t0)) stderr=$errb pack_sha256=$EXE_SHA engine_sha256=$G_SHA :: $tail_line"
grep -E "^START_WINDOW|^PROBE_BIN " "$log" | head -4
