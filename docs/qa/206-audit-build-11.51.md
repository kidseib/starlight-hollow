# 206 — audit of build 11.51

12 December 2026. Piece 206. Check only: no game file changed, no export, no suite
run. Start state: `HEAD = origin = c9fa44ac…109b8`, branch `godot-development`,
tree clean.

## Verdict

**FAIL.** One shipped file in the pack is the wrong document.

The pack's `ASSET_CREDITS.md` is `docs/ASSET_CREDITS.md` (13,315 B), the
development-skills record. It is not `godot/ASSET_CREDITS.md` (16,246 B), the
runtime asset credits. The market bell row is not in the pack. `SHA256SUMS` covers
the wrong file, so `sha256sum -c` still says 17 of 17 OK and cannot catch this.

11.49 and 11.50 shipped the right file (`821e95d1…bfa72`). 11.51 regressed to the
file dated 9 December.

Everything else the cutting chat said is true. Four sentences in the notes were
false. I corrected all four: three in `docs/`, and the fourth in the pack's
`BUILD.txt`. No payload file, no EXE, no zip and no older pack was touched.

## The pack, measured

| Claim | Measured | Mark |
|---|---|---|
| EXE 208,418,504 B, sha256 `5d6977a6…4014af` | 208,418,504 B; hash identical | PROVEN |
| one `alpha.11.51`, zero `alpha.11.50` in the EXE | `alpha\.11\.51` = 1; `alpha\.11\.50` = 0 | PROVEN |
| `SHA256SUMS` 1,540 B, 17 files, 17 OK, sha256 `4af9c8a1…33f7` | 1,540 B, 17 lines, 17 OK, 0 FAILED; hash identical | PROVEN |
| folder holds 19 files | 19: 17 summed, `SHA256SUMS`, `BUILD.txt` | PROVEN |
| zip 142,412,590 B, sha256 `d785be9f…e7f5`, 18 entries | 142,412,590 B; hash identical; 18 entries | PROVEN |
| unzipped 17 of 17 OK | 18 files extracted; 17 OK, 0 FAILED | PROVEN |
| every unzipped file matches the folder | all 18 byte-identical (`cmp`) | PROVEN |
| older zips unchanged | 11.47 `f9bd4a15…`, 11.48 `fa4a5e1e…`, 11.49 `409aa77f…`, 11.50 `e6d51c7e…` all match their records | PROVEN |
| 11.50 folder untouched | its 17 summed files are unchanged (`17 OK`), but **nine `*.png.import` files appeared in it at 21:25 on 11 Dec**, so it now holds 28 files, not the 19 the 202 audit measured | FALSE |
| 11.50 zip untouched | hash and size match the 202 audit | PROVEN |

`BUILD.txt` is not in `SHA256SUMS`, so editing it breaks no hash.

## The two boots, read from the logs

| Claim | In its own log | Mark |
|---|---|---|
| headless `ok=true checks=37 failures=0`, Falls 733 ms | `ok=true checks=37 failures=0`, `falls_build_ms=733`, `version=godot-alpha.11.51` | PROVEN |
| window `ok=true checks=38 failures=0`, Falls 772 ms | `ok=true checks=38 failures=0`, `falls_build_ms=772` | PROVEN |
| window 1920x1050, adapter AMD Radeon Graphics | `window=(1920, 1050)`, `adapter=AMD Radeon Graphics` | PROVEN |
| nine stills in the window run | nine `BUILD170_STILL name=… size=1920x1050 bytes=…` lines, matching the nine files | PROVEN |
| neither log writes an exit code, so none is quoted | `window.log` holds no `exit`; `headless.log` holds one, in the leak warning at line 88. No run log carries an exit code, and `BUILD.txt` quotes none | PROVEN |

Both runs used a temp data root (`…/Temp/data205`, `…/Temp/data205w`), so nothing
was written beside the EXE.

## The stills

Nine files, each a real PNG (magic `PNG`, IHDR `07 80` x `04 1a` = 1920 x 1050),
and each byte count matches its `BUILD170_STILL` line. The three committed beside
`docs/qa/205-build.md` are byte-identical to the pack's copies.

The game draws no version text on screen: `godot-alpha` and `config/version` appear
nowhere under `godot/scripts`, `godot/scenes` or `godot/tools/qa`. So the pictures
cannot show `godot-alpha.11.51` in their pixels. What is proven is that they came
from a run whose log says `version=godot-alpha.11.51` and that names those nine
paths. `BUILD.txt` does not claim the version is visible in a still, and that is
correct.

## The suite

| Run | Summary, read from the file | Mark |
|---|---|---|
| `205-suite`, 05:59 UTC | `commit=79b3273…`, `tree=dirty`, 68 entries, 3094 pass-lines, 0 fail-lines, `exit=0`, `SUITE PASSED` | PROVEN |
| `205-suite2`, 06:13 UTC | `commit=79b3273…`, `tree=clean`, 68 entries, 3094 pass-lines, 0 fail-lines, `exit=0`, `SUITE PASSED` | PROVEN |

I recounted `205-suite2` myself: 68 logs plus the summary = 69 files, 3,094 `^PASS`
lines, 0 `^FAIL`, no log with `FAILED` or `SCRIPT ERROR`, and the entry-name set is
identical to `205-suite`. The pack's `logs/suite-summary.txt` is byte-identical to
`205-suite2/suite-summary.txt` (both `f6fd799d…67d6b`).

The notes say the first run was dirty and that its `tree=dirty` is not the evidence
the checklist asks for. That is truthful: both notes say it, and the file says it.
The stated cause — "this piece's own scratch script left in the project root" — is
**CLAIMED**: no file in the tree records what the dirt was, and `205-suite` logs
nothing beyond `tree=dirty`.

## The tree, 11.50 to 11.51

`git diff --name-status a2ae130..HEAD` touches only: `CHANGELOG.md`, `HANDOFF.md`,
`MISSION_STATE.md`, four docs, `godot/VERSION`, `godot/project.godot`,
`godot/tools/qa/qa_base.gd` and `godot/tools/qa/qa_ledge_beat.gd`.

- "Only the version string changed" — PROVEN for the product. The two probes are
  `M` (modified), not new, and `BUILD.txt` calls them "test probe files that went
  in"; they do not ship.
- "no player-facing behaviour changed" — PROVEN by the diff: no scene, script,
  sound, control or save file changed. `project.godot` differs on the version line
  only.

## What is proven

| Claim | Mark |
|---|---|
| EXE size, hash, one `alpha.11.51`, zero `alpha.11.50` | PROVEN |
| `SHA256SUMS` 1,540 B, 17 files, 17 OK, hash `4af9c8a1…e95433f7` | PROVEN |
| folder 19 files; zip 142,412,590 B, `d785be9f…e7f5`, 18 entries, 17 OK, byte-identical to the folder | PROVEN |
| headless 37 checks / 0 failures / 733 ms | PROVEN |
| window 38 checks / 0 failures / 772 ms / 1920x1050 / AMD Radeon Graphics | PROVEN |
| nine stills, all PNG at 1920x1050, from the window run | PROVEN |
| suite2 `tree=clean`, 68 entries, 3,094 pass-lines, 0 fail, exit 0, `SUITE PASSED`, byte-identical summary in the pack | PROVEN |
| earlier run `tree=dirty`, same counts, no failure, and the notes say so | PROVEN |
| 11.50 zip and the 11.47–11.50 zips unchanged | PROVEN |
| only the version string changed in the product | PROVEN |
| `VERSION` and `project.godot` read `godot-alpha.11.51` | PROVEN |
| three fonts' licence texts match the source byte for byte | PROVEN |
| bell row still present in `godot/ASSET_CREDITS.md` (line 272, "The market bell (193)") | PROVEN |

## What is only claimed

| Claim | Why it is not proven |
|---|---|
| the dirt in `205-suite` was this piece's scratch script | no log or tree record names it; `/tmp/shrink205.ps1` is outside the tree |
| the export was cut from `79b3273` with the tree clean | no log records the tree at export time; only the suite run records `commit` and `tree` |
| 11.40–11.46 zips unchanged | no recorded hash exists in the tree to compare against |
| the EXE's window title reads "Starlight Hollow" | not observed on screen; `project.godot` sets `config/name` and the EXE holds the string, but no window was opened |

## Anything false

1. `godot/build/windows-11.51-turn/BUILD.txt`: "credits: ASSET_CREDITS.md travels
   beside the EXE and carries the market bell row (project-generated,
   `godot/tools/audio/make_bell.py`)." The pack's file has no bell row and no bell
   section. **Corrected** in `BUILD.txt`.
2. `docs/iterations/205-build.md`, step 3: "`docs/ASSET_CREDITS.md` (which carries
   the market bell row, project-generated)". The named file does not carry it.
   **Corrected.**
3. `docs/qa/205-build.md`, line 12: "Nothing in `godot/build/windows-11.50-turn/`
   … was touched". Nine `*.png.import` files were added to it at 21:25.
   **Corrected.**
4. `docs/iterations/205-build.md`, step 2: "`godot/build/windows-11.50-turn/` and
   every older pack were not touched." Same fact. **Corrected.**

All four are in notes. None is in a payload file. The false credits sentence sits
on top of a payload defect, which is why the verdict is FAIL and not PASS.

## What must change

1. Replace `godot/build/windows-11.51-turn/ASSET_CREDITS.md` with
   `godot/ASSET_CREDITS.md` (sha256 `821e95d1…bfa72`). Then rebuild what depends on
   it: `SHA256SUMS` (its own hash leaves `4af9c8a1…e95433f7`),
   `StarlightHollow-ally-11.51.zip` (its size and hash leave 142,412,590 B and
   `d785be9f…e7f5`), and restamp `BUILD.txt`. That is a re-cut of the pack, so it
   is not done in this check.
2. Either delete the nine `*.png.import` files from the 11.50 folder, or accept
   them. The 11.50 sums still check 17 of 17, so this is housekeeping, not a
   payload error. The notes now say what happened.
3. No other file needs a change.

## What I did not check

- I did not boot the EXE, open a window, or run the suite. All boot numbers come
  from the two logs in the pack, which are themselves covered by `SHA256SUMS`.
- I did not read the nine stills as pictures. `cloud_read_image` rejects files over
  768 KB; all nine are 641 KB to 1.4 MB. I checked the PNG magic, the IHDR size and
  the byte counts only.
- I did not compare still pixels with 11.50's.
- I did not verify that any human played this build. Nobody has.

## Fixed

**The one fault this audit found is fixed.** Commit `fd58742` records the fix; the
pack itself is not in git (it is under `godot/build/`, which is ignored). The pack's
`ASSET_CREDITS.md` is now `godot/ASSET_CREDITS.md` whole: 16,246 B, sha256
`821e95d181a1729ffc10c272f7bed66842e63559b04ec56fef97736db20bfa72`, bell row at
line 270, `cmp` against the source identical. `SHA256SUMS` was recomputed over the
same 17 files (1,540 B, sha256 `c41c1d343388d5bf3999183230d5ce5c4532501b1360dc9fe2ad04fc870051dd`,
`sha256sum -c` 17 of 17 OK). The zip was deleted and rebuilt: 142,415,364 B, sha256
`958998ed3f80a7a3fcb632409920990022411172b12416e723280fb81d6adda5`, 18 entries,
unzipped to a temp folder where all 18 files are byte-identical to the folder and
`sha256sum -c` reads 17 of 17 OK. The three font licence texts were re-checked and
are unchanged. No game file, EXE, log, still, older pack or the 11.50 pack changed;
the EXE was not re-exported and not booted again, and the suite was not re-run.
