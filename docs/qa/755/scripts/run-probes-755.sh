#!/bin/bash
# 755 audit: all probe runs on the before (9f4a322) and after (5543fb3) trees.
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
TMP=/c/Users/error/freebuff/build/audit755
PB="$MAIN/docs/qa/755/scripts/probe-755.sh"
TREE_ROOT="$TMP/before" bash "$PB" before scan "$TMP/logs/before-scan.log" 7
TREE_ROOT="$TMP/before" bash "$PB" before hoop "$TMP/logs/before-hoop.log" 7
TREE_ROOT="$TMP/after" bash "$PB" after scan "$TMP/logs/after-scan-1.log" 7
TREE_ROOT="$TMP/after" bash "$PB" after scan "$TMP/logs/after-scan-2.log" 7
TREE_ROOT="$TMP/after" bash "$PB" after walk "$TMP/logs/after-walk-7.log" 7
TREE_ROOT="$TMP/after" bash "$PB" after hoop "$TMP/logs/after-hoop.log" 7
echo ALL_PROBES_DONE
