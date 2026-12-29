#!/bin/bash
# Print the 98-row per-still verdict table for docs/qa/677-look-hours.md.
# Order: island (meadow, grove, falls, peaks, words, cove, hollow), hour in
# HourRules.ORDER, arrival then walk. Verdicts are the author's viewing lines.
ZONES="meadow grove falls peaks words cove hollow"
HOURS="dawn green-noon mist golden dusk low-tide night"
echo "| still | ground | path ahead | sign / station text | HUD bars + reticle | magenta / pink | child vs ground |"
echo "|---|---|---|---|---|---|---|"
for z in $ZONES; do
  for h in $HOURS; do
    for v in arrival walk; do
      sign="PASS"
      child="PASS"
      case "$z" in
        meadow)
          if [ "$v" = arrival ]; then sign="DEFECT D2: 'Lantern Hollow' plate behind the stall umbrella (other five names readable)"; fi
          if [ "$v" = walk ]; then sign="PASS (name list at right edge, readable)"; fi ;;
        grove) sign="PASS (no written board in view; board glyphs and card text readable)" ;;
        falls) sign="PASS ('ALMOST' board readable)" ;;
        peaks) sign="PASS (glyph boards and stone plaques readable)" ;;
        words) sign="PASS (icon board and card text readable)" ;;
        cove) sign="PASS (no station board in frame; card text readable)" ;;
        hollow)
          if [ "$v" = arrival ]; then sign="DEFECT D1: arch plate reads 'Sunbeam / Mead' (tree crown covers 'ow')"; fi
          if [ "$v" = walk ]; then sign="DEFECT D1: arch plate reads 'Sunbeam / Mead' (lantern post covers 'ow')"; fi ;;
      esac
      printf "| %s-%s-%s.png | PASS | PASS | %s | PASS | PASS%s | %s |\n" "$z" "$h" "$v" "$sign" "$( [ "$z" = peaks ] && echo ' (pink crystals are authored, not a fallback)' )" "$child"
    done
  done
done
