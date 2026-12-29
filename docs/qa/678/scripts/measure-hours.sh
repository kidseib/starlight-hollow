#!/bin/bash
# 678: how much the seven hours of one island differ, in stills.
# Usage: measure-hours.sh <stills dir> <zone> <arrival|walk>
# Method: for each of the 21 pairs of hours, mean absolute luma difference
# (BT.601 Y, 0..255) over the whole 1200x690 PNG frame: ffmpeg
#   blend=all_mode=difference -> format=gray -> signalstats YAVG
# (the mean luma of the difference frame). Prints every pair, the mean over the
# 21 pairs, the smallest and the largest pair.
set -u
DIR=$1; ZONE=$2; VIEW=${3:-arrival}
FF=/c/Users/error/.config/freebuff-desktop/runtimes/ffmpeg/b6.1.1/win32-x64/ffmpeg
HOURS="dawn green-noon mist golden dusk low-tide night"
sum=0; n=0; min=""; max=""; minv=999; maxv=-1
for ((i=0; i<7; i++)); do
  for ((j=i+1; j<7; j++)); do
    a=$(echo $HOURS | cut -d' ' -f$((i+1))); b=$(echo $HOURS | cut -d' ' -f$((j+1)))
    v=$("$FF" -loglevel error -i "$DIR/$ZONE-$a-$VIEW.png" -i "$DIR/$ZONE-$b-$VIEW.png" \
        -filter_complex "[0:v][1:v]blend=all_mode=difference,format=gray,signalstats,metadata=print:key=lavfi.signalstats.YAVG:file=-" \
        -f null - 2>/dev/null | grep -o "YAVG=[0-9.]*" | head -1 | cut -d= -f2)
    [ -z "$v" ] && v=0
    printf "  %s vs %s: %.2f\n" "$a" "$b" "$v"
    sum=$(awk -v s="$sum" -v v="$v" 'BEGIN{print s+v}')
    n=$((n+1))
    if awk -v v="$v" -v m="$minv" 'BEGIN{exit !(v<m)}'; then minv=$v; min="$a/$b"; fi
    if awk -v v="$v" -v m="$maxv" 'BEGIN{exit !(v>m)}'; then maxv=$v; max="$a/$b"; fi
  done
done
awk -v z="$ZONE" -v w="$VIEW" -v s="$sum" -v n="$n" -v mn="$minv" -v mx="$maxv" -v mnp="$min" -v mxp="$max" \
  'BEGIN{printf "%s %s: mean=%.2f min=%.2f (%s) max=%.2f (%s) over %d pairs\n", z, w, s/n, mn, mnp, mx, mxp, n}'
