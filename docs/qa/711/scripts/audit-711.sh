#!/bin/bash
# 711: read-only audit of the sealed 11.124 build, Desktop copy, ally zip and logs.
set -u
MAIN=/c/Users/error/freebuff/projects/StarlightHollow
STAMP=/c/Users/error/freebuff/build/StarlightHollow-11.124-2026-12-30
DESK=/c/Users/error/Desktop/StarlightHollow-11.124-2026-12-30
EV="$MAIN/docs/qa/711/logs"
CLONE=/c/Users/error/freebuff/build/starlight-build-11.124
Q="$CLONE/godot/build/qa/711-gate"
ZIP=/c/Users/error/freebuff/build/old-builds/StarlightHollow-ally-11.124.zip
cd "$MAIN" || exit 1
{
  echo "audit time: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
  echo "stamp files=$(find "$STAMP" -type f | wc -l) desktop files=$(find "$DESK" -type f | wc -l) sums=$(grep -c '' "$STAMP/SHA256SUMS") desk_sums=$(grep -c '' "$DESK/SHA256SUMS")"
  ( cd "$STAMP" && sha256sum -c SHA256SUMS > "$EV/audit-sha-stamp.log" 2>&1; echo "stamp sha exit=$? $(grep -c ': OK$' "$EV/audit-sha-stamp.log") OK" )
  ( cd "$DESK" && sha256sum -c SHA256SUMS > "$EV/audit-sha-desktop.log" 2>&1; echo "desktop sha exit=$? $(grep -c ': OK$' "$EV/audit-sha-desktop.log") OK" )
  diff -rq "$STAMP" "$DESK" > "$EV/audit-diff.txt" 2>&1
  echo "diff stamp vs desktop exit=$? lines=$(grep -c '' "$EV/audit-diff.txt")"
  cat "$EV/audit-diff.txt"
  echo "exe stamp=$(sha256sum "$STAMP/StarlightHollow.exe" | awk '{print $1}') bytes=$(stat -c %s "$STAMP/StarlightHollow.exe")"
  echo "exe desktop=$(sha256sum "$DESK/StarlightHollow.exe" | awk '{print $1}')"
  echo "sealed contents: $(cd "$STAMP" && find . -type f ! -name SHA256SUMS | sed 's|^\./||' | LC_ALL=C sort | tr '\n' ' ')"
  echo "---sealed logs vs repo/gate---"
  cmp -s "$STAMP/logs/headless.log" "$EV/headless.log" && echo "headless.log identical to repo copy" || echo "headless.log DIFF"
  cmp -s "$STAMP/logs/window.log" "$EV/window.log" && echo "window.log identical to repo copy" || echo "window.log DIFF"
  cmp -s "$STAMP/logs/gl-fallback.log" "$EV/gl-fallback.log" && echo "gl-fallback.log identical to repo copy" || echo "gl-fallback.log DIFF"
  cmp -s "$STAMP/logs/build.log" "$EV/export.log" && echo "build.log == export.log" || echo "build.log DIFF"
  cmp -s "$STAMP/logs/suite-summary.txt" "$EV/gate-summary.txt" && echo "suite-summary == gate-summary" || echo "suite-summary DIFF"
  cmp -s "$STAMP/logs/suite-summary.txt" "$Q/suite-summary.txt" && echo "suite-summary == gate folder summary" || echo "gate folder summary DIFF"
  cmp -s "$STAMP/logs/roll_stand-gate.log" "$EV/roll_stand-gate.log" && cmp -s "$STAMP/logs/roll_stand-gate.log" "$Q/roll_stand.log" && echo "roll_stand-gate.log == repo copy == gate roll_stand.log" || echo "roll_stand DIFF"
  cmp -s "$STAMP/logs/packed-checks.txt" "$EV/boot-console.txt" && echo "packed-checks.txt == boot-console.txt" || echo "packed-checks DIFF"
  echo "gate folder logs=$(ls "$Q"/*.log | wc -l) PASS=$(grep -ah '^PASS' "$Q"/*.log | wc -l) FAIL=$(grep -ah '^FAIL' "$Q"/*.log | wc -l)"
  echo "clone head=$(git -C "$CLONE" rev-parse HEAD) status_lines=$(git -C "$CLONE" status --porcelain | wc -l)"
  echo "---zip---"
  echo "zip bytes=$(stat -c %s "$ZIP") sha=$(sha256sum "$ZIP" | awk '{print $1}') entries=$(unzip -Z1 "$ZIP" | wc -l)"
  unzip -t "$ZIP" > "$EV/audit-unzip-test.txt" 2>&1
  echo "unzip -t exit=$? $(tail -1 "$EV/audit-unzip-test.txt")"
  echo "zip names: $(unzip -Z1 "$ZIP" | tr '\n' ' ')"
  echo "desktop: $(ls -d /c/Users/error/Desktop/StarlightHollow* /c/Users/error/Desktop/*.zip 2>/dev/null | xargs -n1 basename | tr '\n' ' ')"
  echo "old-builds 11.123/11.124: $(ls /c/Users/error/freebuff/build/old-builds | grep -E '11\.12[34]' | tr '\n' ' ')"
  echo "main head=$(git rev-parse --short HEAD) tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
} > "$EV/audit-checks.txt" 2>&1
cat "$EV/audit-checks.txt"
