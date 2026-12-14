#!/usr/bin/env bash
# 281: for each run, the two stall frames and the clock events beside them.
set -u
cd "$(dirname "$0")/../../.." || exit 1
for n in 1 2 3 4 5; do
  f=$(ls build/qa/281/r$n/*.log 2>/dev/null | head -1)
  [ -z "$f" ] && { echo "r$n: no log"; continue; }
  echo "== r$n"
  grep -h "WIDE" "$f" | awk -F'at=| ms=' '{split($2,a," "); split($3,b," "); t=a[1]+0; ms=b[1]+0; if (ms>500) printf "STALL at=%.2f ms=%.1f\n", t, ms}' | head -4
  # the events nearest each stall
  grep -h "WIDE" "$f" | awk -F'at=| ms=' '{split($2,a," "); split($3,b," "); t=a[1]+0; ms=b[1]+0; if (ms>500) print t}' | head -4 > /tmp/stalls_$n.txt
  grep -h "CLOCK281 say\|CLOCK281 opening\|CLOCK281 node_added" "$f" | awk -F'at=|Class=|name=' '{print}' > /tmp/ev_$n.txt
  while read -r st; do
    awk -v st="$st" -F'at=' '{t=$NF+0; d=t-st; if (d<0) d=-d; if (d<best || best=="") {best=d; line=$0}} END {printf "NEAREST stall=%.2f d=%.2f %s\n", st, best, line}' /tmp/ev_$n.txt
  done < /tmp/stalls_$n.txt
  grep -h "veil=" build/qa/281/r$n/*-summary.txt 2>/dev/null | cut -c1-118
done
