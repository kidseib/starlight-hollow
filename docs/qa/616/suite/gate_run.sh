#!/usr/bin/env bash
# Piece 616 block four: resumable full 124-entry gate runner.
#
# Runs the exact entry list of godot/tools/qa/run_suite.sh with the same
# command lines and the same pass rules as godot/tools/qa/windows/qa.ps1
# (headless unless the flags carry `window`, same arguments, same PASS/FAIL
# rules, guard_fixture expected loud crash, close_clean ERROR check).
# No test, tolerance or threshold is changed; no entry is skipped.
#
# Usage: gate_run.sh <clone godot dir> <suite dir> <godot exe> [max_seconds]
#   clone godot dir : path to <clone>/godot  (clean checkout, never touched)
#   suite dir       : repo folder docs/qa/616/suite (done.tsv, left.txt, logs/)
#   max_seconds     : 0 = run to the end; else stop between entries after N s
#
# State: <suite>/done.tsv gains one line per finished entry; <suite>/left.txt
# lists the entries not yet run. To resume, run the same command again.
set -uo pipefail

CLONE_GODOT="$1"
SUITE="$2"
ENGINE="$3"
MAX="${4:-0}"

SUITE_LIST="$CLONE_GODOT/tools/qa/run_suite.sh"
LOG_DIR="$SUITE/logs"
DONE="$SUITE/done.tsv"
LEFT="$SUITE/left.txt"
mkdir -p "$LOG_DIR"
[ -f "$DONE" ] || printf 'name\tverdict\texit\tfailures\tpass_lines\tfail_lines\terror_lines\tseconds\tfinished_utc\n' > "$DONE"
touch "$DONE"

export STARLIGHT_QA_GRABBER=0

# Read the entries the same way qa.ps1 does: every line of the form
#   "name|flags|script"
if [ ! -d "$CLONE_GODOT/.godot" ]; then
  "$ENGINE" --headless --path "$CLONE_GODOT" --import > "$SUITE/import.log" 2>&1
fi

mapfile -t RAW < <(sed -n 's/^[[:space:]]*"\([^"|]*\)|\([^|]*\)|\([^"]*\)".*/\1|\2|\3/p' "$SUITE_LIST")
TOTAL=${#RAW[@]}
start_ts=$(date +%s)
echo "gate_run entries=$TOTAL clone=$(git -C "$CLONE_GODOT/.." rev-parse --short HEAD 2>/dev/null) tree_dirty=$(git -C "$CLONE_GODOT/.." status --porcelain 2>/dev/null | wc -l) max=${MAX}s"

write_left() {
  : > "$LEFT.tmp"
  local e n
  for e in "${RAW[@]}"; do
    n="${e%%|*}"
    grep -q "^$n	" "$DONE" || echo "$n" >> "$LEFT.tmp"
  done
  # keep the entry order of the suite list
  mv "$LEFT.tmp" "$LEFT"
}

ran=0
while IFS= read -r entry; do
  name="${entry%%|*}"
  rest="${entry#*|}"
  flags="${rest%%|*}"
  script="${rest#*|}"
  if grep -q "^$name	" "$DONE"; then continue; fi
  now=$(date +%s)
  if [ "$MAX" -gt 0 ] && [ $((now - start_ts)) -ge "$MAX" ]; then
    echo "gate_run STOP time budget reached ($((now - start_ts))s); stopping cleanly before next entry"
    break
  fi
  log="$LOG_DIR/$name.log"
  err="$log.err"
  windowed=0
  if [[ " $flags " == *" window "* ]]; then
    windowed=1
    flags="${flags//window/}"
  fi
  args=()
  if [ "$windowed" -eq 1 ]; then
    args+=(--audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause)
    to=1100
  else
    args+=(--headless --audio-driver Dummy --qa-no-focus-pause)
    to=1000
  fi
  for f in $flags; do args+=("$f"); done
  args+=(--path "$CLONE_GODOT" --script "res://$script")
  t0=$(date +%s)
  timeout "$to" "$ENGINE" "${args[@]}" > "$log" 2> "$err"
  code=$?
  [ -f "$err" ] && cat "$err" >> "$log" && rm -f "$err"
  t1=$(date +%s)
  pass_lines=$(grep -c '^PASS' "$log" || true)
  fail_lines=$(grep -c '^FAIL' "$log" || true)
  failures=$(grep -oE '[0-9]+ failure\(s\)' "$log" | tail -1 | grep -oE '^[0-9]+' || true)
  error_lines=0
  if [ "$name" = "close_clean" ]; then error_lines=$(grep -c '^ERROR' "$log" || true); fi
  verdict="ok"
  if [ "$name" = "guard_fixture" ]; then
    if [ "$code" -ne 0 ] && [ -n "$failures" ] && [ "$failures" -ge 1 ] && grep -q "FAIL: the probe reached its own end" "$log"; then
      verdict="ok"
    else
      verdict="FAIL"
    fi
  else
    if [ "$code" -ne 0 ] || { [ -n "$failures" ] && [ "$failures" -ne 0 ]; } || [ "$error_lines" -ne 0 ]; then
      verdict="FAIL"
    fi
  fi
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$name" "$verdict" "$code" "${failures:-NA}" "$pass_lines" "$fail_lines" "$error_lines" "$((t1 - t0))" "$(date -u '+%Y-%m-%d %H:%M:%S')" >> "$DONE"
  ran=$((ran + 1))
  echo "$(date '+%H:%M:%S') [$ran] $verdict $name exit=$code failures=${failures:-NA} pass=$pass_lines fail=$fail_lines ${t1}-${t0}=$((t1 - t0))s"
done < <(printf '%s\n' "${RAW[@]}")

write_left
done_count=$(($(wc -l < "$DONE") - 1))
left_count=$(wc -l < "$LEFT")
echo "gate_run END ran_this_call=$ran done=$done_count/$TOTAL left=$left_count elapsed=$(( $(date +%s) - start_ts ))s"
