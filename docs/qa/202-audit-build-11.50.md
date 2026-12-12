# Build 11.50 — an independent audit

I checked build 11.50 against the files and logs themselves, not against the
cutting chat's record. This is a check, not a fix pass. I changed no game file,
re-exported nothing and ran no suite.

Tree at the start and at the end: `HEAD = origin = a2ae130`, `git status --short`
empty. `git log --oneline -3` = `a2ae130`, `be271c7`, `4d91df0`.

The pack is `godot/build/windows-11.50-turn/`. The ally zip is
`godot/build/StarlightHollow-ally-11.50.zip`, **one level above** that folder; the
brief placed it inside the folder, and `BUILD.txt` places it correctly.

## What I opened

`BUILD.txt`, `SHA256SUMS`, both logs, `logs/suite-summary.txt`, `ASSET_CREDITS.md`,
the three font licence texts, all nine stills (sizes and PNG headers), the ally zip,
and the runner's own `godot/build/qa/201-suite2/suite-summary.txt` and
`godot/build/qa/201-suite/suite-summary.txt`. I also read
`godot/tools/qa/run_suite.sh`, the two build notes and `MISSION_STATE.md`.

## The claims

| Claim | What I measured | Verdict |
|---|---|---|
| `godot-alpha.11.50` everywhere, `alpha.11.49` not in the shipped EXE | `grep -c -a` on the EXE: `godot-alpha.11.50` **1** hit, `11.50` **1**, `11.49` **0**, `alpha.11.49` **0**; `godot/VERSION` and `project.godot` both read `godot-alpha.11.50` | **true** |
| EXE **208,418,504 B**, sha256 `72189705…cce2ec8` | `stat` 208,418,504; `sha256sum` = `7218970544f3c61c9fac3910aa26602dcae1136ce4b620c177ef54b08cce2ec8` | **true** |
| `SHA256SUMS` 1,540 B, **17 of 17 OK** | 1,540 B, 17 lines, own sha256 `9225f1d2…195d3`; `sha256sum -c` in the folder = 17 `: OK`, 0 `FAILED` | **true** |
| Headless boot: exit 0, 37 checks, Falls 773 ms | `logs/headless.log` last line `ok=true checks=37 failures=0`, and `BUILD170_EXPORT falls_build_ms=773` | **true for the numbers**; the log does not write the exit code |
| Window 1920x1050: exit 0, 38 checks, Falls 826 ms | `logs/window.log`: `version=godot-alpha.11.50 renderer=gl_compatibility adapter=AMD Radeon Graphics window=(1920, 1050)`, `ok=true checks=38 failures=0`, `falls_build_ms=826` | **true for the numbers**; the log does not write the exit code |
| Suite `201-suite2`: tree=clean, 68 entries, 3,093 pass-lines, 0 fail, exit 0, SUITE PASSED | see the suite section below; the pack's copy is byte-identical to the runner's file | **true** |
| Zip **142,414,686 B**, sha256 `e6d51c7e…521835c3`, 18 entries, 17 of 17 OK unzipped | 142,414,686 B; hash = `e6d51c7e5626b767da07f3ed019a9e178796b7d8c8f31c851c8147ab521835c3`; `unzip -l` = 18 files; unzipped to a temp folder, `sha256sum -c SHA256SUMS` = 17 `: OK`, 0 `FAILED`, 18 files on disk | **true** |
| Font licences and `ASSET_CREDITS.md` beside the EXE, bell row present | three licence texts and the credits sit in the folder **and** in the zip; all four hashes equal the copies in `godot/`; the bell row is at `ASSET_CREDITS.md:272` (`bell_market.wav` — project-generated, `godot/tools/audio/make_bell.py`) | **true** |
| 11.47, 11.48 and 11.49 packs untouched | zip hashes `f9bd4a15…4411b`, `fa4a5e1e…3da90`, `409aa77f…9a58f` equal the values in `docs/qa/182-build.md`, `190-build.md` and `194-build.md`; folder sums still 7, 14 and 16 OK with no failure | **true** |
| Window title matches | the EXE holds the text `Starlight Hollow` **3 times** and its version resource reads `ProductName: Starlight Hollow`; `project.godot` has `config/name="Starlight Hollow"` | **true by reading**; no log records the title bar, and I did not open a window |
| Nine stills, each 1920x1050 | all nine PNG headers read 1920x1050; every byte count in `window.log` equals the file on disk (e.g. `170-01` 959,295 B) | **true** |
| The zip sits in the pack folder | it does not: 19 files in the folder, no zip among them; the zip is at `godot/build/` | **false (brief wording, not the build)** |

## The suite file is the runner's own

`godot/build/qa/201-suite2/suite-summary.txt` and the pack's
`logs/suite-summary.txt` have the same sha256, `f9dc5053…37edd`. That file carries
the `SHA256SUMS` entry for `logs/suite-summary.txt`, so the copy travels unedited.

`run_suite.sh` writes those fields itself: `entries=$ran` counts the loop, not the
files; `pass-lines` is the sum of `grep -c '^PASS'` over every log; `fail-lines`
the sum of `^FAIL`; `tree=dirty` is set when `git status --porcelain` prints
anything.

Counted by hand: 69 files in `201-suite2` = 68 logs + the summary; 3,093 `^PASS`
lines; 0 `^FAIL` lines; 0 logs with a failure marker. The 68 log names are the same
set as `200-suite` and `201-suite`, so no entry was added, removed or skipped.

The suite ran on `be271c7` at 04:53:09 UTC; `git diff 4d91df0..HEAD -- godot/`
holds one file only, `godot/tools/qa/qa_201_stills.gd.uid`. No game code differs
between the exported commit and the suite's commit.

## Fault 1 — `ledge_grip` flaps

Only two suite logs exist. There is no log of the three standalone runs.

| Run | Walk in | Peak | Stone paid | Checks |
|---|---|---|---|---|
| `201-suite/ledge_grip.log` (commit `4d91df0`) | `end=(4.0, 2.0, 25.0) left=0.06 ms=10476` | 4.96 | **true** | 15, **3 failures** |
| `201-suite2/ledge_grip.log` (commit `be271c7`) | `end=(4.0, 0.0, 26.0) left=0.57 ms=8837` | 2.10 | false | 15, 0 failures |

The red run is a real fault: the walk-in ended 2 m above the ground, the jump it
then timed started 2 m high, the peak passed the 3.19 m top, and the stone paid
while the verb was disabled. Its caption check failed too.

But the "**57.4 s**" in `docs/iterations/201-build.md:39`, `MISSION_STATE.md` and the
pack's `BUILD.txt` is not in any log. The red suite log says `ms=10476`, which is
10.5 s. No file in the tree holds `57403` or `57497`. So that sentence, written as
a statement about "its own log", is wrong.

The three standalone runs (2 red, 1 green, 8 failures each) and "3 red of 5
attempts today" have no log in the tree. I cannot confirm them.

What it means for a player: one Falls beat can pay itself when the walk-in climbs.
That is a real defect in the beat, but it is **not new in 11.50** — 11.50 changes no
game code, and `199-suite` was also red (4 fail-lines, 3 scripts). It makes the
ledge beat unproven, not the pack. A green suite does not clear it.

## Fault 2 — `tree=dirty` on the first run

`201-suite/suite-summary.txt` reads `commit=4d91df0`, `tree=dirty`, `entries=68`,
`pass-lines=3090`, `fail-lines=0`, `exit=1`, `SUITE FAILED: 1 script(s)`. The
runner marks a tree dirty for **any** `git status --porcelain` line, so an untracked
file counts. `be271c7` adds exactly one file, `qa_201_stills.gd.uid`; the next run
reads `tree=clean`.

What it means for a player: nothing. The EXE is unaffected; it is a bookkeeping
fault, already fixed in the tree.

## Verdict

**PASS**

The pack, the zip, the version, the licences, the credits, the two boots' numbers,
the suite and the older packs all match what was claimed. I re-hashed and re-counted
everything. The two faults are declared, pre-existing and named. No claim about a
shipped file is false.

### Proven

- EXE size and sha256; `SHA256SUMS` 1,540 B, 17 lines, 17 of 17 OK in the folder.
- Zip size, sha256, 18 entries, 17 of 17 OK in the unzipped copy, and its files are
  byte-identical to the folder's.
- Version `godot-alpha.11.50` inside the shipped EXE (1 hit) and zero `11.49`.
- Headless log: `ok=true checks=37 failures=0`, `falls_build_ms=773`; window log:
  `checks=38 failures=0`, `window=(1920, 1050)`, `falls_build_ms=826`.
- Suite summary is the runner's own file, byte-identical; 68 logs, 3,093 pass-lines,
  0 fail-lines, exit 0, tree=clean, SUITE PASSED; same entry set as `200-suite`.
- Three licence texts and `ASSET_CREDITS.md` in folder and zip, hashes equal to the
  repo copies, bell row present.
- 11.47, 11.48, 11.49 zips and folders unchanged against their own records.
- Nine stills, 1920x1050, byte counts as logged.
- First run was red on `ledge_grip` with `end=(4.0, 2.0, 25.0)`, peak 4.96,
  `paid=true`, and said `tree=dirty` from an untracked `.uid` file.

### Claimed but not proven

- The three standalone `ledge_grip` runs (2 red, 1 green, 8 failures each) and
  "3 red of 5 attempts today" — no such log is in the tree.
- Exit code **0** for the two EXE boots — neither log writes an exit code; the logs
  prove `ok=true` and `failures=0` only.
- The window title as seen on screen — read from the EXE's strings and version
  resource, not from a title bar.
- The stills probe's own result (14 checks, 0 failures, exit 0) — no log kept.
- That anyone has played this build: no record, and none is possible here.

### False

1. `docs/iterations/201-build.md:39`, `MISSION_STATE.md` and the pack's `BUILD.txt`
   say the red suite log shows the walk-in ending "after 57.4 s" (BUILD.txt: "57 s").
   The log says `ms=10476`.
   Cheapest fix: write **10.5 s (`ms=10476`)** in all three places; if 57.4 s came
   from a standalone run, name that run and keep its log.
2. The brief's path for the zip, `godot/build/windows-11.50-turn/…zip`, is wrong.
   Cheapest fix: use `godot/build/StarlightHollow-ally-11.50.zip`.

Nothing on this list changes a file in the pack. No game change and no re-export is
needed.

## What I did not check

- I did not run the suite, boot the EXE or export anything.
- I did not open a window, so I did not read the title bar or see the game run.
- I did not compare the nine stills' pixels against the game; I read their headers,
  sizes and the byte counts in `window.log`.
- The zip entry names use backslashes, so `unzip` prints a warning and exits 1 while
  extracting all 18 files correctly. A person on Linux or macOS should use a tool
  that maps those names to folders; on Windows it unpacks normally.
- No frame timing was measured on the EXE by me.
