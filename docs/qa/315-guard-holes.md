# 315 — the three guard holes the 314 audit found are closed

**What this is.** The 314 audit found that `build.ps1`'s `Assert-Gate` weighed
text and never weighed the folder or the tree. This piece adds three checks and
proves each one refuses. No game file, no scene, no look value, no version bump,
no export and no seal was touched; `build/windows-11.61-final/` and the zip were
not opened.

**Where.** `godot/tools/qa/windows/build.ps1`, inside `Assert-Gate`, all three
before the version and commit rules so each prints its own `REFUSED:` line. The
guard commit is **`8610b8b`**. Nothing else in the pipeline moved.

**Status at piece 400 (18 December 2026).** This note is a history record of
piece 315; the guard was not replaced, it was extended. Commit **`984c9f7`**
(piece 332) made the log check read the logs: `pass-lines=` in
`suite-summary.txt` must now equal the real count of `^PASS` lines summed across
the gate folder's `*.log` files and must be above zero. The version rule still
requires `version_stamp.log` with 0 `^FAIL` lines and the last
`Version stamp smoke: N failure(s)` line reading 0 failure(s). The table and the
refusals below are kept as 315 measured them; the two bullets in "What is still
not stopped" that became stale in 332 are corrected in place.

## The three checks

| # | what it reads | must be | the line if it is not |
|---|---|---|---|
| 1 | `entries=` in `suite-summary.txt` against the `*.log` files in the gate folder | equal | `REFUSED: the gate summary says entries=73 but the folder holds 0 *.log file(s)…` |
| 2 | `version_stamp.log` in the gate folder | present, **0 `FAIL`**, summary line `Version stamp smoke: 0 failure(s)` | `REFUSED: no version_stamp.log in <folder>…` |
| 3 | `git status --porcelain -- godot/` at export time | empty | `REFUSED: godot/ has 1 uncommitted change(s) no gate saw ( M godot/world/face_camera.gd)…` |

Why each one matters:

1. The 314 audit typed a summary naming HEAD with `entries=0` and no logs beside
   it and the guard printed **`GATE OK`**. The runner writes one `*.log` per entry,
   so the count is a fact the folder holds, not a string the summary claims.
2. A gate that never ran `version_stamp` still passed, so a build could ship with
   no test reading its version — the gap 312 created the test to close.
3. `tree=clean` is a string the runner wrote **at gate time**. The working tree was
   never re-read, so an uncommitted edit made after the gate, in any file but
   `godot/VERSION`, would still have been packed. This is the 309 mistake one step
   further along: the gate saw one tree and the export packed another.

## The refusals, each run by me at HEAD `8610b8b`, tree clean

Every run passed `-Godot C:/nope/godot.exe` and `-Out` in `%TEMP%\315`, so if any
check had let a run through, the dead editor path would stop it **before a folder
is written**. `folder=` says whether the output folder appeared.

| # | what I gave it | the line it printed | exit | folder |
|---|---|---|---|---|
| 1 | no `-Gate` | `REFUSED: no -Gate folder given. Name the gate run that covers this commit…` | **2** | none |
| 2 | a summary I typed: names HEAD, `entries=0`, `pass-lines=0`, no logs | `REFUSED: no version_stamp.log in …\315\t0. The gate must have run the version test…` | **2** | none |
| 3 | a summary I typed: names HEAD, `entries=73`, no logs | `REFUSED: the gate summary says entries=73 but the folder holds 0 *.log file(s)…` | **2** | none |
| 4 | a real gate folder from another commit, `build/qa/312b-suite` (`afd1bd5`, 11.60) | `REFUSED: godot/VERSION differs between the gate's commit afd1bd5… and HEAD 8610b8b…` | **2** | none |
| 5 | a copy of the 313 gate naming `f78697c` (same version as HEAD) | `REFUSED: the gate ran on f78697c… but HEAD is 8610b8b…` | **2** | none |
| 6 | a copy naming `a2f4b25` (11.60) | `REFUSED: godot/VERSION differs between the gate's commit a2f4b25… and HEAD 8610b8b…` | **2** | none |
| 7 | the 313 gate with `version_stamp.log` **removed** (`entries=73`, 72 logs) | `REFUSED: the gate summary says entries=73 but the folder holds 72 *.log file(s)…` | **2** | none |
| 8 | same, with `entries=72` so the count matches | `REFUSED: no version_stamp.log in …\315\nv_iso. The gate must have run the version test…` | **2** | none |
| 9 | a **green** copy naming HEAD, plus one uncommitted comment line in `godot/world/face_camera.gd` (400 B) | `REFUSED: godot/ has 1 uncommitted change(s) no gate saw ( M godot/world/face_camera.gd)…` | **2** | none |

Rows 2 and 3 are the exact shape of the forgery that printed `GATE OK` in 314 —
row 2 is that very input, `entries=0` over an empty folder. **It refuses now.**
Note how the two new summary checks overlap: removing one log makes the count
wrong first (row 7), so row 8 sets the count straight to isolate the
`version_stamp` rule. Both readings are real.

**The four refusals already in the record, re-run at this HEAD:** rows 1, 4, 5 and
6. They print the same lines 313 recorded, with HEAD where 313 had `58c73c8`. The
rows are reproducible at the commit they were run on.

**Positive control**, so the three new checks are shown not to block an honest
gate: a green copy naming HEAD, clean tree, prints
`GATE OK  commit=8610b8b… entries=73 pass-lines=3288 fail-lines=0 exit=0 tree=clean`
and then stops on the dead `-Godot` (exit 1, no folder). The guard got all the way
to a passing gate, so the new rules are not a blanket refusal.

**One reading worth keeping:** before I committed the guard, my own uncommitted
`build.ps1` edit made rows 4–6 print the *working-tree* line instead of their own.
The guard caught its own change, which is the behaviour asked for — but it means
the rows above are only reproducible on a clean tree, which is why the guard was
committed first (`8610b8b`) and every row re-run after it.

## The shipped state

`-Gate` has no default (`build.ps1:10`), so an export with no gate folder refuses:
row 1. The tool ships refusing.

## What is still not stopped

- **A forged but full folder can still pass when its numbers match.** The guard
  compares the summary with the folder's shape and its `^PASS` total, not with
  the run that made it. Since 332 (`984c9f7`) a made-up `pass-lines=` refuses
  unless it equals the real `^PASS` count across the folder's logs. A typed
  summary naming HEAD, a real set of 73 logs and a real `version_stamp.log`
  whose `pass-lines=` equals their real `^PASS` total would still pass. It
  cannot tell a copied folder from a real one.
- **The logs' PASS lines are summed, not checked test by test.** Since 332
  (`984c9f7`) the guard reads every `*.log` and requires `pass-lines=` to equal
  the sum of `^PASS` lines and to be above zero. It still trusts `fail-lines=0`
  and `exit=0` in the summary instead of reading every log's `^FAIL` lines, exit
  code or test identity, and nothing hashes the logs or compares them with the
  runner's per-entry `ok` lines.
- **A real, stale gate folder can be reused.** Nothing compares the summary's
  `suite run <time>` with the commit's date or with the current time, so an old
  green gate on this same commit works any number of times. `tree=clean` was true
  when it ran, not when it is used.
- **Gitignored paths inside `godot/` are outside the tree check.** `git status`
  says nothing about `godot/.godot/` or `godot/build/`. If a packed resource were
  gitignored, an edit to it would not refuse.
- **`build.ps1` is not the only exporter.** The editor's export dialog and a
  hand-run `--export-release` bypass the guard completely.
- **`seal_check.ps1` still counts `ERROR` in `headless.log` only.** A windowed or
  fallback log with `ERROR` lines still prints `SEAL LOGS OK`. That was named in
  314 and was not in this piece's three.
- **The version rule still reads `godot/VERSION` only.** A committed
  `project.godot`-only version change is caught by the commit rule instead, and an
  uncommitted one is now caught by the tree check.

## Checks run

- **No game suite was run, and none was needed**: no game file changed. The only
  thing under `godot/` that changed is `tools/qa/windows/build.ps1`, and it is not
  in the suite.
- **`version_stamp` alone**, on the tree left behind
  (`./.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot
  --audio-driver Dummy --qa-no-focus-pause --script res://tests/version_stamp_smoke.gd`):
  **9 `PASS`, 0 `FAIL`, `Version stamp smoke: 0 failure(s)`, exit 0**, all three
  roads reading `godot-alpha.11.61`. Log: `%TEMP%\315\version_stamp.log`.
- The guard: 9 refusal runs plus 1 positive control (§above).

## Files

- `godot/tools/qa/windows/build.ps1` — the three checks and the comment naming them.
- `docs/BUILD-CHECKLIST.md` — the nine things the guard now requires.
- `docs/qa/315-guard-holes.md` — this note.
- Gate folders and summaries used: real `godot/build/qa/312b-suite`,
  `godot/build/qa/313-suite`; copies and typed summaries in `%TEMP%\315\`.
  `build/qa/313-fake*` from 313 are untouched.
