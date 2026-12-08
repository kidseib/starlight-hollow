#!/usr/bin/env bash
# Cold/warm cache matrix for the 11.22 hand-off measurement.
#   tools/qa/cache_matrix.sh <tag>
# Four runs: cold, warm, cold, warm. "cold" clears BOTH the Godot shader cache
# and the AMD pipeline cache before spawning; "warm" clears nothing. Each run
# records the cache state it found and left in first_five.json.
set -u
cd "$(dirname "$0")/../.." || exit 1
TAG="${1:-matrix}"
GODOT_CACHE="$APPDATA/Godot/app_userdata/Starlight Hollow/shader_cache"
AMD_CACHE="$LOCALAPPDATA/AMD/OglCache"

run_one() {
	local name="$1" mode="$2"
	if [ "$mode" = cold ]; then
		rm -rf "$GODOT_CACHE" 2>/dev/null
		rm -rf "$AMD_CACHE" 2>/dev/null
	fi
	local data out
	data=$(mktemp -d)
	out="build/qa/${TAG}-${name}"
	rm -rf "$out"; mkdir -p "$out"
	./build/windows/StarlightHollow.exe --qa-first-five "--qa-${mode}" \
		--qa-out="$data" --qa-first-five-budget=240 --data-root="$data" \
		--resolution 1280x720 --qa-first-five-no-prewarm > "$out/run.log" 2>&1
	cp "$data/first_five.json" "$out/" 2>/dev/null
	grep -h "QA_CACHE" "$out/run.log" > "$out/cache.log" 2>/dev/null
	echo "done $name"
}

run_one cold1 cold
run_one warm1 warm
run_one cold2 cold
run_one warm2 warm
echo "MATRIX_DONE"
