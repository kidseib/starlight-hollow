# 651 audit - independent read-only check of build godot-alpha.11.116

- Scope: build godot-alpha.11.116 on `godot-development`, HEAD `9e37b1c444a362f8e7a0c1172cb8f1c0d39fe7f0`.
- Read-only: no game code, probe, script, VERSION, export or full suite was touched. Only this file was written.
- Method: read the git diffs, recounted the gate logs, recomputed the sums and hashes on disk, read the packed-EXE logs, checked the stamp and Desktop folders, read the credits and licence files.
- Verdict: **GO** for handing 11.116 to a human. No build defect found. The doc errors below are small and do not block handover.
- Priorities from the brief, in order: (a) the ending is back to its 11.115 dusk values - confirmed; (b) the 1280x720 frame number - the evidence cannot say 11.116 is worse; (c) sums and hashes - all match; (d) the ending-skip fix leaks into no other zone or hour; (e) doc errors listed at the end.

## 1. The code change (`8e1fe4d`) and the range since `8bbac23`

**Holds.**

- `git show 8e1fe4d` touches one file only: `godot/world/adventure/island_runtime.gd` (13 insertions, 8 deletions).
- Net diff `8bbac23..HEAD` on `island_runtime.gd` is one added guard at the top of `apply_zone_light()` (lines 1429-1433):
  `if id == "meadow" and checkpoint != null and checkpoint.story_ending_done():` hide `zone_key` and `return`.
- The guard is before the `hours` check, before `zone_hour_ambient`, before `zone_light_off`, before the ambient lerp and ambient energy multiply, and before `_apply_zone_air()` (fog colour, fog density, sky top/horizon/ground, sun colour/energy/angle, SkyFill). On the guarded path no ambient, fog, sky or sun value is written, and no `ZONE_AIR` or `ZONE_LIGHT` line prints.
- `8e1fe4d` also removes the earlier ambient-only candidate (`5160506`): the net tree no longer has the `ending_night` partial skip. The final code skips everything.
- `story_ending_done()` is `bool(story.get("story-ending", false))` in `adventure_save.gd:257`. The save records it before the ending's first shot, so the guard is true while the ending plays and after it. The gate log confirms it: `ending643.log` prints `STORY_NIGHT zone=meadow hour=dawn lit=7 fog=0.000306 ambient=0.759 ending=1` with no `ZONE_AIR` after it.
- Code files changed from `8bbac23` to HEAD are only `godot/VERSION`, `godot/project.godot` and `godot/world/adventure/island_runtime.gd`. `content.json` (the five palettes) did not change after `8bbac23`. Everything else in the range is docs, records, logs and QA scripts under `docs/qa/`.

## 2. Gate at `8e1fe4d` (recounted from `docs/qa/651/run-651-green/`)

**Holds.**

- 125 `.log` files. The 125 names match the 125 entries parsed from `godot/tools/qa/run_suite.sh` exactly (no name missing on either side).
- Lines that start with `PASS`: **5158** (matches `suite-summary.txt`). Lines that start with `FAIL`: **0** (matches). `exit=0`, `verdict=SUITE PASSED`.
- Note: `guard_fixture.log` holds two lines `ERROR: FAIL: ...` by design (the suite marks it `ok guard_fixture (expected loud crash: exit=1 failures=2)`). The suite counts only lines starting with `FAIL`, so its 0 is correct.
- 18 lines start with `ERROR` across the 125 logs. All belong to entries the suite passed; its own per-entry ERROR rule passed every entry. `guard_fixture.log` has 2 of them.
- Gate commit: `gate-head.txt` = `8e1fe4d884456d1dc36e4bc3d9a099808b09b2cf`. `gate-clone.txt`: reset to `8e1fe4d`, branch `godot-development`. `gate-status-before.txt` and `gate-status-after.txt`: 0 bytes (clean). `gate-exit.txt` = 0. Times: 21:40:57 - 22:31:21 UTC.
- `ending643`: `QA qa_643_ending: 69 check(s), 0 failure(s), 77 s`. `STORY_NIGHT zone=meadow hour=dawn lit=7 fog=0.000306 ambient=0.759 ending=1` at the ending and again at the reload. Both PASS lines print fog 0.000306 and ambient 0.759.
- Those equal the 11.115 values: `docs/qa/648/logs/gate-ending643.log` prints the same `fog=0.000306 ambient=0.759 ending=1` and the same PASS line.
- The gate `ending643` log has 2 `ZONE_AIR` lines only, both before the ending (lit=0 and lit=1 normal hub dawn). The first red run (`docs/qa/651/run-651/`, commit `e0e6202`) has 4: the two extra ones are at the ending with `ambient_e=0.820`, and the FAIL line reads `fog 0.000306, ambient 0.820`. The record's section 0 numbers (125 entries, 5157 pass lines, 0 FAIL lines, exit 1) match `run-651/suite-summary.txt`.
- `art_style`: `Art style smoke: 0 failure(s)`. `prompt_contrast`: `Prompt contrast smoke: 0 failure(s)`. `version_stamp`: `Version stamp smoke: 0 failure(s)`.
- `docs/qa/651/logs/gate-summary.txt` is identical to `run-651-green/suite-summary.txt`.
- Known reds of 11.115 (`qa_356_cove_check` 90/1, `qa_331_stills` 24/1, `qa_331_perf` 7/1): those names are not entries in `run_suite.sh` now (not in the 125), so nothing changed there.

## 3. Thresholds, budgets, ceilings, sample sizes and probes

**Holds - nothing changed.**

- Diff `12d9872..HEAD` (11.115 source commit from its `BUILD-NOTES.md` to HEAD) over `godot/` and `tests/`: only `godot/VERSION`, `godot/project.godot`, `godot/world/adventure/content.json` and `godot/world/adventure/island_runtime.gd`.
- `godot/tools/qa/qa_opening_loop.gd`, `godot/tools/qa/qa_base.gd`, `godot/ui/hud.gd`, `godot/world/island_hour.gd` and `tests/` have no change between 11.115 and 11.116.
- `qa_opening_loop.gd` still uses the 22.2 ms lit-frame ceiling (lines 29, 99, 106) and prints the sample count it measured. No bar, threshold, budget, timeout, ceiling, shader or exposure changed.
- 11.115 reference numbers are real and from its logs: `docs/qa/648/logs/probes-1200x690/qa_opening_loop.log` `PAYOFF_FRAME max=21.35 over_budget=0 over=[] samples=631`; `docs/qa/648/logs/probes-1280x720/qa_opening_loop.log` `PAYOFF_FRAME max=24.17 over_budget=1 over=[24.2] samples=631`.

## 4. Stamp, Desktop copy, sums, hashes, seal

**Holds - all recomputed by me.**

- `C:/Users/error/freebuff/build/StarlightHollow-11.116-2026-12-28`: 50 files, 219,689,787 bytes.
- `C:/Users/error/Desktop/StarlightHollow-11.116-2026-12-28`: 50 files, 219,689,787 bytes.
- `SHA256SUMS`: 49 lines in both, covering all 49 files except `SHA256SUMS` itself. `sha256sum -c SHA256SUMS`: exit 0 and 49 OK in the stamp and in the Desktop copy. `diff -rq` between the two copies: no output (identical).
- `StarlightHollow.exe` in both copies: 208,629,072 bytes, SHA-256 `b089ada4df20908f7d148981a395a09bf27fdd025cb2540606cae69bf96b1034`. It matches `exe-sha.txt`, `BUILD.txt` and the record.
- `seal-console.log`: `seal_check exit=0`, `SEAL LOGS OK: headless, windowed, fallback, build console and the gate summary are all present`, `sha check exit=0 49 OK`, `desktop sha exit=0 49 OK`.
- `stills/`: 15 PNG files, all read from the file header as 1200x690. `licenses/`: 7 files. `logs/`: 18 files. Top level: 10 files.

## 5. `CREDITS.md` (new in 11.116) and the licence texts

**Holds.** The file is new: the 11.115 folder in `build/old-builds/StarlightHollow-11.115-2026-12-28/` has no `CREDITS.md`. The stamped `CREDITS.md` is identical to `docs/qa/651/CREDITS.md`.

- It points to `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md` and `licenses/`. All three exist in the stamp and in the Desktop copy.
- `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md` and `licenses/` are byte-identical to the 11.115 copies. `CREDITS.md` says "the same credits files as 11.115", which is true.
- The licences cited in the credits and the files that ship:
  - Apache License 2.0 (Kokoro-82M voice clips) -> `licenses/Apache-2.0.txt`.
  - MIT (Godot Engine 4.7.2) -> `licenses/MIT-Godot.txt`.
  - MIT (project work) -> `licenses/MIT-StarlightHollow.txt`.
  - CC0 1.0 (Quaternius packs) -> `licenses/CC0-1.0.txt`.
  - Bitstream Vera / DejaVu Sans -> `licenses/LICENSE-DejaVu.txt`.
  - SIL Open Font License 1.1 (Fredoka, Nunito) -> `licenses/OFL-Fredoka.txt`, `licenses/OFL-Nunito.txt`.
- All seven licence texts ship and are referenced by name in the credits table (`RUNTIME_CREDITS.md` lines 187-195).
- Note (not a defect): the shipped licence files have CRLF line endings, so their raw SHA-256 differs from the table. After removing `\r`, every file matches its table SHA-256 exactly, and the three stated font-text sizes (4,388 / 4,385 / 8,816 bytes) are the LF sizes. The licence text is the upstream text. The same files shipped in 11.115.
- The dev skills in `ASSET_CREDITS.md` are marked as not included in the Godot export. No licence text is missing from the folder.

## 6. Ally zip

**Holds.**

- `C:/Users/error/Desktop/StarlightHollow-ally-11.116.zip`: 141,075,221 bytes, 53 entries (50 files + 3 directory entries `licenses/`, `logs/`, `stills/`), SHA-256 `59a5093a9e5b09e6a6eea48fef7f9a7e006f2fcb0f18e4e87fe2c641b1ca9c4e` (matches `zip-sha.txt`).
- I extracted it and ran `diff -rq` against the final Desktop folder: identical (all 50 files, no difference).

## 7. Desktop state

**Holds.** The Desktop has one playable build folder, `StarlightHollow-11.116-2026-12-28`, plus the ally zip files. `StarlightHollow-11.115-2026-12-28` is in `C:/Users/error/freebuff/build/old-builds/` (its EXE SHA-256 is `9b1c38c7...`, the same value the 11.115 control probe log prints).

## 8. The 15 stills and the packed-EXE logs

**Holds.**

- 9 stills `170-01..170-09` from the windowed boot (`docs/qa/651/logs/window.log` lists the same 9 names and byte counts; the boot ran a copy of the stamped EXE, `packed-651.sh` `run_boot window`). The log prints `BUILD170_EXPORT ok=true checks=38 failures=0`, `version=godot-alpha.11.116`, `window=(1200, 690)`, `adapter=AMD Radeon Graphics`.
- 2 stills `start-picture.png`, `control.png` from the GL fallback title boot (`run_boot gl-fallback` runs the stamped EXE with `--qa-start294 --qa-tag=gl`; `gl-fallback.log` has `START294 shot=start-picture` and `START294 shot=control`). The 2 files in the stamp match the 2 files the script copies from the GL stills folder.
- 4 stills `644-ending-card.png`, `644-ending-moss.png`, `644-ending-star.png`, `644-ending-title.png` from `qa_644_ending_stills.gd` run with `--main-pack pack.exe`, where `pack.exe` is a copy of the stamped EXE (`packed-651.sh` `ending` step). `ending-1200x690.log` prints `END644_STILL` for each of the four with byte counts that match the four stamp files, `version=godot-alpha.11.116`, `window=(1200, 690)`, `QA qa_644_ending_stills: 12 check(s), 0 failure(s), 57 s`.
- All 15 stills are 1200x690 and come from the packed EXE data, not from the dev tree.
- Boot and check logs (`headless.log`, `window.log`, `gl-fallback.log`, `ending-1200x690.log`, and the stamp copies): ERROR = 0, SCRIPT ERROR = 0. The four boot/check stderr files are 0 bytes.
- Other stderr files hold only the expected payoff FAIL line for the over-budget probes, the `2 resources still in use at exit` message (plus an exit-leak WARNING) for `qa_492_hit_miss_guard`, and the 3 `LandmarkArt` authoring messages for `island_hours_smoke` (the record notes these).
- Boot and probe times match `packed-console.txt`: headless 28 s 37/0; window 48 s 38/0; gl-fallback 74 s; ending 61 s 12/0; `qa_third_person` windowed 56/0 42 s (`ASSIST band third=0.92 first=0.96`, `AIM283 gap=0.17258 rad`); headless `qa_492_hit_miss_guard` 36/0 6 s; `island_hours_smoke` 290/0 32 s; headless `qa_third_person` 54/0 34 s.
- Destinations match the record in every `qa_opening_loop` log: 1200x690 Grove (343,87) / Words (344,88); 1280x720 Grove (348,85) / Words (348,86); `HANDOFF ... queue=0` in all.

## 9. Frame numbers - is 11.116 worse than 11.115?

Read from the logs:

| run | log | PAYOFF_FRAME | size |
|---|---|---|---|
| 11.116 run 1 | `probes-1200x690-qa_opening_loop-run1.log` | max=22.64 over_budget=1 over=[22.6] samples=631 | 1200x690 |
| 11.116 run 2 | `probes-1200x690-qa_opening_loop-run2.log` | max=34.74 over_budget=19 samples=479 | 1200x690 |
| 11.116 run 3 | `extra-116-1200-run3.log` | max=23.43 over_budget=2 over=[23.4, 22.8] samples=631 | 1200x690 |
| 11.115 control | `extra-115-1200-control.log` | max=23.78 over_budget=1 over=[23.8] samples=631 | 1200x690 |
| 11.116 run 1 | `probes-1280x720-qa_opening_loop-run1.log` | max=32.14 over_budget=19 samples=476 | 1280x720 |
| 11.116 run 2 | `extra-116-1280-run2.log` | max=25.39 over_budget=1 over=[25.4] samples=630 | 1280x720 |

- The 11.115 control log is `mode=main-pack` with the 11.115 Desktop EXE (`pack_sha256=9b1c38c7...`) and took 130 s, at 14:52 local, between 11.116 run 3 (14:50) and 1280x720 run 2 (14:55). So the same-hour comparison is real.
- **1200x690: 11.116 is not worse than 11.115.** The same-hour control (23.78 ms) is slower than both clean 11.116 runs (22.64 and 23.43 ms). Both builds are 1-2 frames over 22.2 ms on today's host. 11.115's 21.35 ms / 0 over was taken earlier (its 648 log).
- **1280x720: the evidence cannot say whether 11.116 is worse.** One clean run reads 25.39 ms (1 of 630 over by 3.19 ms), above 11.115's 24.17 ms (1 of 631 over by 1.97 ms) from the quieter host. The gap is 1.22 ms, which is smaller than the 1.5-2.5 ms host drift seen today (11.115 itself read 21.35 ms earlier and 23.78 ms at this hour). No same-hour 11.115 control ran at 1280x720, and there is only one clean 11.116 run at that size. The code difference is palette and light values only; the probe and ceiling are unchanged. Treat it as possibly host noise, unproven either way.
- Disturbed runs (1200 run 2: 19 over, 22.4-34.7 ms; 1280 run 1: 19 over, 23.6-32.1 ms) sit between clean runs of the same EXE. The record calls them host-load artifacts; the log order supports that.

## 10. Leak check - does the ending skip reach any other zone or hour?

**No leak.**

- `apply_zone_light` is called only from `island_hour.gd:177` (`apply_hour`), which is reached on island entry (`enter`, line 81), the hourglass turn (`_cycle`, line 211), `set_zone_light` (`island_runtime.gd:1517`), the zone lantern (`zone_lantern.gd:334`) and the meadow ending re-apply (`meadow.gd:5191`). There is no other caller.
- The guard tests `id == "meadow"` only. `ZONE_LIGHT` keys are `meadow`, `grove`, `falls`, `peaks`, `words`; the other four zones keep their full ambient, air and key.
- For `meadow` before the ending is done, the zone air runs as in 649 (gate `ending643` shows `ZONE_AIR` for the normal dawn hub).
- After the ending is done, `meadow` skips the zone air at every hour, so the hub keeps the 11.115 ending dusk (fog 0.000306, ambient 0.759 after reload). That is the ruled behaviour and matches 11.115, which had no zone air at all.
- `island_hour.gd` has no change between 11.115 and 11.116, so the shared hour values (including the 643 ending boost) are the same as 11.115. The five palettes in `content.json` are untouched.

## Doc errors found

1. **`docs/qa/651/BUILD-NOTES.md` (and the record) do not carry the named-target forgiveness correction from 11.115.** The brief requires the notes to keep that line ("the forgiving named-target rule is unchanged on purpose"). 11.115's `BUILD-NOTES.md` item 3 has it; the 11.116 notes only describe the colour pass and the ending rule. This is a required line missing, not a false claim. (The stamp copy of `BUILD-NOTES.md` is identical to the repo copy, so adding it would change the stamp hash and need a re-seal.)
2. **Record section 7: "`logs/` (20 files: ...)" is wrong.** The stamp's `logs/` folder holds 18 files. The list also leaves out `extra-116-1200-run3.log` and `extra-116-1280-run2.log`.
3. **Record section 5: "`PAYOFF_FRAME` over 631 samples" is not true for every run.** Run 2 at 1200x690 has 479 samples, 1280x720 run 1 has 476, 1280x720 run 2 has 630. Only the two clean 1200x690 runs and the control have 631.
4. **"19 frames 25-35 ms throughout" (record table and `BUILD-NOTES.md`) is slightly off.** The 1200x690 disturbed run's `over=[...]` list starts at 22.4 and 25.0 ms (range 22.4-34.7 ms); the 1280x720 disturbed run's list starts at 23.6 and 26.8 ms. Both are still far above the ceiling.
5. Small note: the record says the `qa_492_hit_miss_guard` stderr is "only `2 resources still in use at exit`"; the stderr also has `WARNING: 20 ObjectDB instances were leaked at exit`. It is a warning, not an ERROR, so the meaning is unchanged.

## Could not check

- The pre-fix dev-tree run quoted in record section 0 ("`qa_643_ending` 69 checks / 0 failures ... 2 `ZONE_AIR` lines only") has no log in `docs/qa/651/`. The gate log shows the same 2 `ZONE_AIR` lines and the same values, so the claim is consistent, but the dev-tree run itself was not re-run.
- The clone's `build/qa/651-gate` folder no longer exists on disk, so I could not compare `run-651-green/` against the clone copy; the committed folder matches the logs and summary.
- Host load and "quieter host" cannot be verified from files; the frame verdict uses the same-hour control and the log order only.
- No human play, pad, touch or handheld run was done. No stills were viewed for this audit; the check was counts, sizes and log provenance only.

## End verdict

**GO** for handing 11.116 to a human.

- Build defects: none found.
- Doc errors: the four items above (missing named-target forgiveness line in the notes; `logs/` 20 vs 18 files; "631 samples" blanket claim; "25-35 ms" range), plus the small stderr wording note.
- Not checkable here: the dev-tree pre-fix run, host quietness, human play, visuals by eye.
