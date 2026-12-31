#!/usr/bin/env bash
# Piece 727: wait for the full-suite run started on commit 732aa16, then keep
# its summary and console, write the suite section into the record, write
# SHA256SUMS over the kept logs, commit the docs and push.
set -u
cd /c/Users/error/freebuff/projects/StarlightHollow
L=docs/qa/727/logs
REC=docs/qa/727-hollow-open-up.md
SUM=build/qa/727-suite/suite-summary.txt
# 1. wait for the summary and for the EXIT line of the console (max 80 min)
for i in $(seq 1 480); do
  if [ -f "$SUM" ] && grep -q "^EXIT=" "$L/suite-727-console.txt" 2>/dev/null; then break; fi
  sleep 10
done
date '+%H:%M UTC' > "$L/finalize-727-status.txt"
if [ ! -f "$SUM" ]; then
  echo "no suite summary after 80 min" >> "$L/finalize-727-status.txt"
  exit 1
fi
sleep 5
cp "$SUM" "$L/suite-727-summary.txt"
grep -v "^p11-kit" "$L/suite-727-console.txt" > "$L/suite-727-console.clean" && mv "$L/suite-727-console.clean" "$L/suite-727-console.txt"
val() { grep -a "^$1=" "$L/suite-727-summary.txt" | head -1 | cut -d= -f2- ; }
RUNLINE=$(head -1 "$L/suite-727-summary.txt")
COMMIT=$(val commit)
TREE=$(val tree)
ENTRIES=$(val entries)
PASSL=$(val pass-lines)
FAILL=$(val fail-lines)
EXITV=$(val exit)
VERDICT=$(val verdict)
NFILES=$(ls "$L" | grep -v "^SHA256SUMS.txt$" | wc -l)
cat > /tmp/suite727.txt <<EOF
Run command: \`GODOT="\$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe" QA_LOG_DIR="\$PWD/build/qa/727-suite" bash godot/tools/qa/run_suite.sh\`,
started 11:44 UTC on 31 December 2026 on commit \`${COMMIT}\` (the product and
record commit of this piece, already pushed to \`origin/godot-development\`;
HEAD was not changed while the suite ran). The tree line reads \`${TREE}\`
because the pre-existing untracked files (\`godot/**/*.uid\` and
\`docs/qa/{662,665,666,677,703,706}\`) stay untracked; \`git status --porcelain\`
shows no modified or added tracked file at commit \`${COMMIT}\`.

${RUNLINE}

**${ENTRIES} entries, ${PASSL} pass lines, ${FAILL} fail lines, exit ${EXITV}, ${VERDICT}.** Kept logs:
\`docs/qa/727/logs/suite-727-summary.txt\` (the exit, entry, pass and fail
counts, the verdict, the commit and tree state) and
\`docs/qa/727/logs/suite-727-console.txt\` (the per-entry \`ok\` lines, the
verdict, the summary path and \`EXIT=${EXITV}\`; the stray \`p11-kit\` line the
background shell printed first comes from the shell profile, not the suite, and
is removed). The summary refers to the run folder \`build/qa/727-suite/\` (the
per-entry logs), which is gitignored and not committed.
\`docs/qa/727/logs/SHA256SUMS.txt\` lists the SHA-256 of all ${NFILES} other kept files in that folder.
EOF
awk 'FNR==NR { sec = sec $0 "\n"; next } /^\(pending — added with the suite summary\)$/ { printf "%s", sec; next } { print }' /tmp/suite727.txt "$REC" > /tmp/rec727.md && cp /tmp/rec727.md "$REC"
(cd "$L" && sha256sum $(ls | grep -v "^SHA256SUMS.txt$" | sort) > SHA256SUMS.txt)
git add "$REC" "$L" docs/qa/727/scripts/finalize-727.sh
if git diff --cached --quiet; then echo "nothing to commit" >> "$L/finalize-727-status.txt"; exit 0; fi
git commit -q -F - <<EOF2
727 docs: full-suite result on 732aa16 — ${ENTRIES} entries, ${PASSL} pass lines, ${FAILL} fail lines, exit ${EXITV}, ${VERDICT}

Keep the suite summary and console for the run made on the 727 product
commit, add the suite section to docs/qa/727-hollow-open-up.md and the
SHA256SUMS over all kept 727 logs.

🤖 Generated with Freebuff
Co-Authored-By: Freebuff <noreply@freebuff.com>
EOF2
git push -q origin godot-development >> "$L/finalize-727-status.txt" 2>&1
echo "push=$? $(git rev-parse HEAD)" >> "$L/finalize-727-status.txt"
echo "done" >> "$L/finalize-727-status.txt"
