#!/usr/bin/env bash
# Runs a graphical QA scenario on a private Xvfb display with an external screen
# grabber. Godot's own window texture can trail the live scene under llvmpipe, so
# screenshots are taken from the X display instead.
#
# usage: tools/qa/qa_run.sh <scenario.gd> [output dir] [-- extra godot args]
set -u

GODOT=${GODOT:-/workspace/tools/Godot_v4.7.2-stable_linux.x86_64}
SCENARIO=${1:?scenario script required}
OUT=${2:-$PWD/build/qa/shots}
shift 2 2>/dev/null || shift 1
DISPLAY_NUM=${DISPLAY_NUM:-97}
SIZE=${SIZE:-1280x720}

mkdir -p "$OUT"
rm -f "$OUT"/*.req

# A fresh checkout has no imported resources, and every Godot script call
# fails with parse errors until they exist.
if [ -z "$(ls -A .godot/imported 2>/dev/null | head -5)" ]; then
	echo "importing resources..." >&2
	"$GODOT" --headless --path . --import >/tmp/qa-import.log 2>&1 || true
fi

Xvfb ":$DISPLAY_NUM" -screen 0 "${SIZE}x24" >/tmp/qa-xvfb.log 2>&1 &
XVFB_PID=$!
trap 'kill $XVFB_PID $SHOOT_PID 2>/dev/null' EXIT
sleep 1.5

(
	while kill -0 $XVFB_PID 2>/dev/null; do
		for req in "$OUT"/*.req; do
			[ -e "$req" ] || continue
			name=$(basename "$req" .req)
			DISPLAY=":$DISPLAY_NUM" import -window root "$OUT/$name.png" 2>/dev/null && rm -f "$req"
		done
		sleep 0.2
	done
) &
SHOOT_PID=$!

DISPLAY=":$DISPLAY_NUM" timeout "${QA_TIMEOUT:-600}" "$GODOT" --path . --audio-driver Dummy \
	--resolution "$SIZE" --script "$SCENARIO" -- "$OUT" "$@"
status=$?
kill $SHOOT_PID 2>/dev/null
exit $status
