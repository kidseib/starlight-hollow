# 312 — the three honesty gaps in the 11.60 gate are closed

The audit of build 11.60 (`docs/qa/310-audit-11.60.md`) found three things that
let a build be sealed over evidence that does not cover it. This piece closes all
three. **No game behaviour, no scene, no look value and no perf value changed.**

Start state: branch `godot-development`, HEAD `2dd58a6`, tree clean,
`godot/VERSION` = `godot-alpha.11.60`.

| gap (310's finding) | what closes it here |
|---|---|
| the gate ran one commit **before** the cut (§8) | `docs/BUILD-CHECKLIST.md` states the order and names the 309 mistake |
| **no test read a version at all** (§8) | `godot/tests/version_stamp_smoke.gd`, registered as suite entry `version_stamp` |
| the 11.60 seal **had no headless boot log** (§10.3) | the checklist requires three logs; `godot/tools/qa/windows/seal_check.ps1` prints which are present and fails if one is missing |

## 1. The version test

`godot/tests/version_stamp_smoke.gd` — a `SceneTree` smoke in the same shape as
`tests/art_style_smoke.gd`: `_initialize` defers `_run`, `_check` prints `PASS:` or
`FAIL:`, the last line is `Version stamp smoke: <n> failure(s)`, `quit(1)` on any
failure. `qa.ps1` picks it up because it reads the entry list from
`tools/qa/run_suite.sh`, where it is now registered:

```text
  "version_stamp||tests/version_stamp_smoke.gd"
```

It reads the version by **three different roads** and fails if any two disagree,
or if the string is not the `godot-alpha.<n>.<n>` form that `AGENTS.md` §13
accepts:

| # | source | how it is read |
|---|---|---|
| 1 | `godot/VERSION` | `FileAccess` on `res://VERSION`, trimmed |
| 2 | `project.godot` | the file's own `config/version="…"` line, parsed from the **text**, so the disk is checked and not only what the engine loaded |
| 3 | the running engine | `ProjectSettings.get_setting("application/config/version")` — the value the boot line prints as `version=…` and `project.binary` carries in a pack |

Nine checks, always the same nine: three "reads at all", three "is the
`godot-alpha.<n>.<n>` form", three "the pairs agree". So the suite's pass count
moves by a known number, and the test reads no game value and writes nothing.

**Why three roads and not one:** a stamp can drift between the file the export
script writes `BUILD.txt` from (1), the text the editor and the export read (2),
and the value the built engine actually holds (3). Any two of those disagreeing is
a build whose record and whose binary tell different stories — which is the
11.60 situation, minus a test that could see it.

**Follows the existing shape.** The suite counts `^PASS` and `^FAIL` lines and
reads the last `(\d+) failure\(s\)` line, as it does for `art_style`; nothing in
the runner changed.

### Proof that it fails when it should

Run on the clean tree, then twice on a deliberately broken `godot/VERSION`, then
restored. The exact same headless command each time:

```text
$ /.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot \
    --audio-driver Dummy --qa-no-focus-pause --script res://tests/version_stamp_smoke.gd
```

| # | `godot/VERSION` | result | exit |
|---|---|---|---|
| 1 | `godot-alpha.11.60` (as found) | **9 PASS, 0 FAIL**, `Version stamp smoke: 0 failure(s)` | **0** |
| 2 | `alpha-11.60` — right number, **wrong form** | **3 FAIL**: `VERSION is the godot-alpha.<n>.<n> form (alpha-11.60)`, `VERSION and project.godot agree (alpha-11.60 vs godot-alpha.11.60)`, `VERSION and the running engine agree (…)` | **1** |
| 3 | `godot-alpha.11.61` — **right form, wrong number** | **2 FAIL**: `VERSION and project.godot agree (godot-alpha.11.61 vs godot-alpha.11.60)`, `VERSION and the running engine agree (…)` | **1** |
| 4 | restored to `godot-alpha.11.60` | **9 PASS, 0 FAIL**, `0 failure(s)`; `git status --porcelain godot/VERSION` empty | **0** |

So the check catches **both** kinds of drift: a string that is not the accepted
form, and a number that disagrees between the two files and the live engine. The
break was made in the working tree only, on the one file, and it was restored from
a copy taken before the first break; `git status` was clean afterwards and before
the suite ran. The four logs are in `docs/qa/312/` as `version-clean.log`,
`version-broken-form.log`, `version-broken-value.log` and `version-restored.log`.

**What it does not catch:** a version that is wrong in **all three** places at
once (that is a bump the coder meant to make, and only a human or the release tag
can judge it), and a stray older stamp left in some other file, since it reads the
three sources that are read at boot and at export and no others.

## 2. The build order, written where the next cut will read it

`docs/BUILD-CHECKLIST.md` — new and short. It is named in the 312 checkpoint of
`MISSION_STATE.md` (the file `AGENTS.md` tells every agent to read first) and at
the top of `HANDOFF.md`, so a cutting chat meets it before it cuts.

It states the order **bump first, commit it, gate that same commit, export from
that same commit**, and it names the 309 mistake in its second section, with the
commit ids:

> In 309 the **full gate ran on `e3999dd`** and **the build was exported from
> `a2f4b25`**, the version-bump commit, **one commit later**. So **no suite ever
> ran on the tree that was packed**.

and the two things that made it worse: no test read a version (closed in §1), and
the 11.60 seal had no headless boot log (closed in §3).

It also carries the rule that makes the mistake impossible to repeat quietly: if
anything under `godot/` changes after the gate, **stop, bump again, go back to the
gate** — an export from a tree the gate did not see is the 309 mistake.

## 3. A check that the seal carries the three logs

No seal script exists in this repository — each cut assembles the seal by hand and
packs it with a copy of the zip script. So the cheap end is a small reader, not a
change to the pipeline:

`godot/tools/qa/windows/seal_check.ps1 -Seal <seal folder>` prints `present` or
`MISSING` and the byte size for each of `logs/headless.log`, `logs/window.log` and
`logs/gl-fallback.log`, prints the `headless.log` `ERROR` and `SCRIPT ERROR`
counts, prints `logs/suite-summary.txt`'s `exit=` line, and **exits 1 if any of
the four is missing or if the headless log holds an `ERROR`**. It writes nothing.

Run against the **11.60 seal**, it finds the audit's gap by itself:

```text
seal  …/godot/build/windows-11.60-final
MISSING  logs/headless.log      the packed EXE's headless boot
present  logs/window.log           13,208 bytes  the packed EXE's windowed boot
present  logs/gl-fallback.log       3,173 bytes  the packed EXE's gl_compatibility boot
present  logs/suite-summary.txt  exit=0
SEAL INCOMPLETE: 1 of 4 required records missing or bad. See docs/BUILD-CHECKLIST.md step 4.
```

**exit 1.** Log: `docs/qa/312/seal-check-11.60.log`. The 11.60 seal and zip were
read only.

## 4. The full suite with the new entry

Exact command, from the repo root:

```text
$ powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/312-suite
```

`godot/build/qa/312-suite/suite-summary.txt`, quoted whole:

```text
suite run 2026-12-14 23:38:26 UTC
commit=8dbc7d347e5d4f02784f1f158daa2ccb64c83fb6
tree=dirty
entries=73
pass-lines=3288
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**73 entries, 3,288 PASS lines, 0 FAIL lines, exit 0, SUITE PASSED.** Recounted
from the logs themselves, not from the summary: 73 `*.log` files plus
`suite-summary.txt` in the folder, `cat *.log | grep -c '^PASS'` → **3,288**,
`grep -c '^FAIL'` → **0**, the runner printed **0** lines starting `FAIL`, and the
PowerShell process exit was **0**.

**3,288 = 3,279 + 9**: the old 72 logs are untouched and the one new entry,
`version_stamp`, adds its nine checks. Nothing was loosened, skipped or deleted.
The new log reads nine `PASS` lines and `Version stamp smoke: 0 failure(s)`.

### `tree=dirty`, and what it actually was

The summary says `tree=dirty`. That is **not** a changed game file, and the note
would be dishonest without saying which three paths made it:

```text
$ git status --porcelain          # right after the suite
?? docs/qa/312-gate-honesty.md    # this note, written while the suite ran
?? docs/qa/312/                   # the four version logs and the seal-check log
?? godot/tests/version_stamp_smoke.gd.uid   # written by the runner's own --import
$ git diff --stat                 # nothing: no tracked file differs
```

So: the only path under `godot/` that was not committed is the `.uid` sidecar the
runner's `--import` generates for the committed script, and no tracked file under
`godot/` differs from `8dbc7d3` (`git diff --stat` empty). The tree the suite read
is the commit it names, plus two documentation paths and one editor sidecar.

Even so, a `tree=clean` reading is stronger, so the gate was run a second time on
the committed tree:

`-Out build/qa/312b-suite`, same command otherwise, with `docs/BUILD-CHECKLIST.md`,
the note, the evidence folder and the test's `.uid` all committed first:

```text
suite run 2026-12-14 23:58:48 UTC
commit=afd1bd5c27fca3bca628221c3a09f1a7a3c87801
tree=clean
entries=73
pass-lines=3288
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**`tree=clean`, the same 73 entries, the same 3,288 PASS lines, 0 FAIL, exit 0.**
`git status --porcelain` was empty before it started and empty after it finished,
and the recount from the logs is the same 3,288 / 0. This is the gate result this
piece reports: the suite ran on the tree it names, which is the whole point of the
checklist in §2.

### What the two runs agree on

| reading | run 1 | run 2 |
|---|---|---|
| commit | `8dbc7d3` | `afd1bd5` |
| tree | `dirty` (3 untracked paths) | **`clean`** |
| entries | **73** | **73** |
| pass-lines | **3,288** | **3,288** |
| fail-lines | **0** | **0** |
| exit | **0** | **0** |
| verdict | SUITE PASSED | SUITE PASSED |

The two commits differ only in documentation and in the `.uid` sidecar, so the
identical totals are the expected result, not a coincidence: no game file changed
between them (`git diff --stat 8dbc7d3..afd1bd5 -- godot/` is the `.uid` alone).

## 5. What is not proven

- **No playtest, no hardware frame rate, no spoken line, no pad, no touch, no
  Android.** Nothing here is child validation, and no build was cut or sealed, so
  there is no packed EXE to boot.
- **The version test proves agreement, not correctness.** Three sources that all
  carry the same *wrong* number pass it. Only the release tag and a human can
  judge whether a number is the intended one.
- **It reads three sources and no others.** A stray older stamp in some other
  file under `godot/` — a comment, a tool, a doc — is not caught.
- **The checklist is a document, not a gate.** Nothing fails mechanically when
  someone exports from a commit the suite did not see. The cheap enforcement would
  be a check that refuses an export when `godot/VERSION` changed after the commit
  in `suite-summary.txt`; that was not built, and it is the next step if this
  ever slips again.
- **`seal_check.ps1` only reads.** It cannot put the missing headless log into
  11.60; that seal stays exactly as it was sealed, and 11.60 stays a build with
  windowed and fallback proof but no headless proof.
- **The seal pipeline was not rewritten**, by instruction — the checker is a
  reader beside it, not a stage inside it.
- **The suite's own known limits are unchanged**: the two ~1,000 ms stalls at
  ~35 s and ~40 s, and the windowed slice smoke and `qa_first_five` are still not
  in `run_suite.sh`.

## 6. Files

- `godot/tests/version_stamp_smoke.gd` (+ `.uid`) — the new test, 9 checks.
- `godot/tools/qa/run_suite.sh` — one new entry, `"version_stamp||tests/version_stamp_smoke.gd"`.
- `docs/BUILD-CHECKLIST.md` — new: the order, the 309 mistake, the three seal logs.
- `godot/tools/qa/windows/seal_check.ps1` — new: prints which of the four seal
  records are present, exits 1 on a gap.
- `docs/qa/312/` — `version-clean.log`, `version-broken-form.log`,
  `version-broken-value.log`, `version-restored.log`, `seal-check-11.60.log`.
- Suite logs: `godot/build/qa/312-suite/` and `godot/build/qa/312b-suite/`
  (gitignored, 73 logs plus `suite-summary.txt` each).
- Commits: `8dbc7d3` (test, checklist, seal check, suite entry) and `afd1bd5`
  (this note, `MISSION_STATE.md`, `HANDOFF.md`, the evidence, the `.uid`).
