# Build checklist — the order every Windows cut follows

312 wrote this down because 309 got the order wrong, and the audit (310 §8)
could only excuse it by luck. 313 made the order **refuse**: `build.ps1` now
needs the gate's own folder and will not write a build without it. Read this
before you cut anything.

## The 309 mistake, so nobody repeats it

In 309 the **full gate ran on `e3999dd`** and **the build was exported from
`a2f4b25`**, the version-bump commit, **one commit later**. So **no suite ever ran
on the tree that was packed**. It happened to be safe: `git diff e3999dd..a2f4b25`
is two version lines in two files and nothing under `godot/` changed after it. But
that safety was luck, not process, and the record's sentence "the gate was green
on the tree it was cut from" was not true as written.

Two things made it worse:

- **No test read a version at all.** A grep of `tests/` and `tools/qa/` found no
  `godot-alpha`, and no gate log contained one. The stamp was proven only by the
  places that print it. 312 added `tests/version_stamp_smoke.gd` to close that.
- **The 11.60 seal had no headless boot log.** 11.59 shipped `logs/headless.log`
  with 37 checks / 0 failures; 11.60 shipped `logs/gl-fallback.log` in its place.
  Same file count, weaker evidence.

**313 closed the first one with a refusal, not a sentence.** The export takes the
gate folder (step 3 below) and refuses with a `REFUSED:` line and exit 2, writing
no folder, when any of these is false. **315 added the last three** (see
`docs/qa/315-guard-holes.md`): the guard now weighs the folder and the tree, not
just the text in the summary.

| # | what it reads | must be |
|---|---|---|
| 1 | the folder has a `suite-summary.txt` | present — the runner wrote it |
| 2 | `exit=` | `0` |
| 3 | `fail-lines=` | `0` |
| 4 | `tree=` | `clean` |
| 5 | `entries=` against the `*.log` files in the folder, and `pass-lines=` against the actual `^PASS` lines in those logs | **equal and greater than zero** — 315, pass lines read since 332 |
| 6 | `version_stamp.log` in the folder: its `^FAIL` lines and its last `Version stamp smoke: N failure(s)` line | **present, 0 `FAIL`, and the smoke line reads `0 failure(s)`** — 315 |
| 7 | `git status --porcelain -- godot/` at export time | **empty** — 315 |
| 8 | `git diff --quiet <gate commit>..HEAD -- godot/VERSION` | true, so a version bumped after the gate refuses |
| 9 | `commit=` | a commit id, and equal to `HEAD` |

The version rule (#8) is checked **before** the commit rule (#9) on purpose: a
version bumped after the gate always moves `HEAD`, and in the other order the
version message could never be printed. Rules 5, 6 and 7 sit before both, so a
cutter who hits one of them reads its own line rather than the commit line.

## The order

1. **Bump the version first.** Write `godot-alpha.<n>.<n>` into `godot/VERSION`
   and `config/version=` in `godot/project.godot`, and commit **those two lines
   alone**: `NNN: stamp godot-alpha.<n>.<n>`. Nothing else in that commit. Do not
   bump a second time in the same cut.
2. **Run the full gate on that same commit**, with a clean tree:

   ```text
   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/<fresh-dir>
   ```

   Read `suite-summary.txt` and copy it. It must say `tree=clean`, the commit must
   be the bump commit, `exit=0`, `fail-lines=0`. The `version_stamp` entry must be
   in it and must pass.
3. **Export from that same commit, clean tree, with no commit in between**, and
   **name the gate folder** or the export refuses:

   ```text
   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/build.ps1 -Gate build/qa/<fresh-dir> -Out build/windows-<n>-final -Transcript build/qa/<fresh-dir>-build.log
   ```

   A refusal prints one `REFUSED:` line, exits 2 and **writes no build folder**.
   If anything under `godot/` changes after the gate — a fix, a rename, a data
   file — **stop, bump again, and go back to step 2**. An export from a tree the
   gate did not see is the 309 mistake, and since 313 the tool will not make it;
   since 315 it also refuses a folder whose `entries=` does not match its logs, a
   folder with no clean `version_stamp.log`, and a tree with uncommitted changes
   under `godot/` at the moment of the export.
4. **The seal carries four logs and the gate summary.** Into `logs/`:

   | log | what it proves |
   |---|---|
   | `headless.log` | the packed EXE boots with **0 `ERROR`, 0 `SCRIPT ERROR`, exit 0** |
   | `window.log` | the packed EXE boots windowed on the real GPU (checks, window size) |
   | `gl-fallback.log` | the same EXE boots on the `gl_compatibility` fallback, 0 `ERROR`, exit 0 |
   | `build.log` | the guarded build's console transcript (`GATE OK`, export, credits, `SHA256SUMS`) — since 332 |

   Plus `suite-summary.txt` from step 2. A seal that is missing the headless log
   is a weaker seal than 11.59's, whatever its file count says.
5. **Check the seal** before you publish:

   ```text
   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/seal_check.ps1 -Seal godot/build/windows-<n>-final
   ```

   It prints `present` or `MISSING` for each of the four logs and the gate
   summary, the `ERROR` and `SCRIPT ERROR` count in the headless log, and the
   `GATE OK` and `Built` lines in the build transcript; it exits 1 if any record
   is missing or bad.
   Then the usual hash work: `SHA256SUMS` over every shipped file, checked in place
   **and** from a fresh extraction made outside `godot/build/`.
6. **Record it** in `docs/qa/<piece>-build-<version>.md`: the exact gate command
   and `suite-summary.txt` quoted whole, the bump commit, the export output, the
   three logs' readings, the hashes, and what is not proven.

## Rules that do not move

- Never loosen, skip or delete a check to make a gate green.
- Never export, publish or tag from a tree whose gate you cannot point at.
- A gate is a suite plus the three boots of the packed EXE. A green suite is not a
  playtest.
- The guard is a refusal, not a reminder. If it refuses, the answer is a new gate,
  never an edited summary.
- A gate folder that is copied, trimmed or padded is not a gate. The guard counts
  the logs, reads their `^PASS` lines against `pass-lines=` (since 332), and reads
  `version_stamp.log`'s `^FAIL` lines and `Version stamp smoke: N failure(s)` line;
  it does not read the other logs, so a full forged folder that matches those
  lines still passes (`docs/qa/315-guard-holes.md`, "what is still not stopped").
- Never run an export from `build.ps1` with an uncommitted change under `godot/`.
  Since 315 it refuses, and the refusal is right: that tree is not the tree the
  gate tested.
