#!/usr/bin/env bash
# Piece 359 audit: paired perf run, pre-registered in DESIGN.txt.
# Usage: PAIR=P1 run_pair.sh   (P1: A=after358, B=before f2750c8)
#        PAIR=P2 run_pair.sh   (P2: A=after358, B=after356 aa4f0a9)
set -u
PAIR="${PAIR:-P1}"
STRICT="${STRICT:-0}"
RUN_TAG="${RUN_TAG:-$PAIR}"
GODOT='/c/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe'
T='/c/Users/error/AppData/Local/Temp/359'
OUTF="C:/Users/error/AppData/Local/Temp/359/perf/$RUN_TAG"
D="$T/perf/$RUN_TAG"
if [ "$PAIR" = "P2" ]; then
  TREE_A="after358"; TREE_B="after356"
else
  TREE_A="after358"; TREE_B="before"
fi
mkdir -p "$D"
: > "$D/progress.txt"
: > "$D/blocks.txt"
: > "$D/cache.txt"

run_one() {
  local tag="$1" tree="$2"
  local t0 t1 rc
  t0=$(date +%s)
  mkdir -p "$OUTF/$tag-out"
  STARLIGHT_QA_GRABBER=0 "$GODOT" --path "$T/$tree/godot" --audio-driver Dummy \
    --resolution 1280x720 --qa-no-focus-pause \
    --script res://tools/qa/qa_356_cove_perf.gd -- "$OUTF/$tag-out" \
    > "$D/$tag.log" 2>&1
  rc=$?
  t1=$(date +%s)
  echo "$tag tree=$tree exit=$rc secs=$((t1 - t0)) $(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$D/progress.txt"
}

# 0 valid, 1 invalid. Logs reason in blocks.txt when invalid.
valid_run() {
  local tag="$1" log="$D/$1.log"
  if [ ! -f "$log" ]; then echo "$tag MISSING_FILE" >> "$D/blocks.txt"; return 1; fi
  if ! grep -q "QA qa_356_cove_perf: 3 check(s), 0 failure(s)" "$log"; then echo "$tag BAD_CHECKS" >> "$D/blocks.txt"; return 1; fi
  if grep -q "^SCRIPT ERROR" "$log"; then echo "$tag SCRIPT_ERROR" >> "$D/blocks.txt"; return 1; fi
  if grep -q "QA356_VSYNC.*vsync=1" "$log"; then echo "$tag VSYNC_ENABLED" >> "$D/blocks.txt"; return 1; fi
  if grep -q "QA356_VSYNC.*max_fps=[1-9]" "$log"; then echo "$tag MAX_FPS_CAP" >> "$D/blocks.txt"; return 1; fi
  local bad
  bad=$(awk '
    /^QA356_PERF (arrival|shore) / {
      fps=""; ms=""; mx="";
      for (i=1;i<=NF;i++) {
        if ($i ~ /^fps_mean=/) { split($i,a,"="); fps=a[2] }
        if ($i ~ /^ms_mean=/) { split($i,a,"="); ms=a[2] }
        if ($i ~ /^ms_max=/) { split($i,a,"="); mx=a[2] }
      }
      if (fps+0 >= 60.0 && fps+0 <= 61.0 && ms+0 >= 16.20 && ms+0 <= 17.00 && mx+0 <= 18.0) {
        printf "%s:fps=%.1f,ms=%.2f,max=%.2f ", $2, fps, ms, mx
        hit=1
      }
    }
    END { if (hit) exit 1 }
  ' "$log")
  if [ $? -ne 0 ]; then echo "$tag CAPPED $bad" >> "$D/blocks.txt"; return 1; fi
  if [ "$STRICT" = "1" ]; then
    local bad2=""
    local line st fps mx ov
    while IFS= read -r line; do
      st=$(echo "$line" | awk '{print $2}')
      fps=$(echo "$line" | sed -n 's/.* fps_mean=\([0-9.]*\).*/\1/p')
      mx=$(echo "$line" | sed -n 's/.* ms_max=\([0-9.]*\).*/\1/p')
      ov=$(echo "$line" | sed -n 's/.* over22=\([0-9]*\).*/\1/p')
      if [ -z "$fps" ] || [ -z "$mx" ] || [ -z "$ov" ]; then
        bad2="$bad2 $st:PARSE"
      elif awk "BEGIN{exit !($fps < 80.0 || $ov > 5 || $mx > 22.0)}"; then
        bad2="$bad2 $st:fps=$fps,ov=$ov,max=$mx"
      fi
    done < <(grep -E '^QA356_PERF (arrival|shore) ' "$log")
    if [ -n "$bad2" ]; then echo "$tag OUTLIER$bad2" >> "$D/blocks.txt"; return 1; fi
  fi
  grep -m1 '^QA356_CACHE ' "$log" >> "$D/cache.txt"
  return 0
}

cache_of() {
  grep -m1 '^QA356_CACHE ' "$D/$1.log" 2>/dev/null | sed 's/ user_dir=.*//'
}

# Four discarded warm-ups in order A,B,B,A.
for step in 1A 2B 3B 4A; do
  tag="wu$step"
  if [ "${step: -1}" = "A" ]; then tree="$TREE_A"; else tree="$TREE_B"; fi
  run_one "$tag" "$tree"
done

# Six paired slots; odd AB, even BA (each build first in 3).
for slot in 1 2 3 4 5 6; do
  if [ $((slot % 2)) -eq 1 ]; then order="A B"; else order="B A"; fi
  got=0
  for attempt in 1 2 3 4 5 6 7 8 9 10; do
    tagbase=$(printf "s%02d-%d" "$slot" "$attempt")
    first=$(echo $order | cut -d' ' -f1)
    second=$(echo $order | cut -d' ' -f2)
    if [ "$first" = "A" ]; then t1="$TREE_A"; else t1="$TREE_B"; fi
    if [ "$second" = "A" ]; then t2="$TREE_A"; else t2="$TREE_B"; fi
    run_one "${tagbase}${first}" "$t1"
    run_one "${tagbase}${second}" "$t2"
    v1=0; v2=0
    valid_run "${tagbase}${first}" || v1=1
    valid_run "${tagbase}${second}" || v2=1
    c1=$(cache_of "${tagbase}${first}")
    c2=$(cache_of "${tagbase}${second}")
    cache_ok=1
    if [ -n "$c1" ] && [ "$c1" != "$c2" ]; then cache_ok=0; fi
    if [ $v1 -eq 0 ] && [ $v2 -eq 0 ] && [ $cache_ok -eq 1 ]; then
      echo "SLOT $slot attempt $attempt order $order VALID ${tagbase}${first} ${tagbase}${second} cache_ok=$cache_ok" >> "$D/blocks.txt"
      got=1
      break
    fi
    echo "SLOT $slot attempt $attempt order $order INVALID ${tagbase}${first} ${tagbase}${second} v1=$v1 v2=$v2 cache_ok=$cache_ok" >> "$D/blocks.txt"
  done
  if [ "$got" -ne 1 ]; then echo "SLOT $slot FAILED_NO_VALID_BLOCK" >> "$D/blocks.txt"; fi
done
echo DONE >> "$D/blocks.txt"
