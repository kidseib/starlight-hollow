# 446 — Independent audit of piece 444: Grove and Peaks look cuts, friends off axis

Date: 19 December 2026.
Branch: `godot-development`.
Start HEAD = origin: `e3936e8` (code `932dda5`, docs `e3936e8`), tree clean, version `godot-alpha.11.75`.
Audit scope: read-only review of piece 444. No game code, probe, asset, threshold or configuration was changed; only docs changed (this file, §11 appended to `docs/qa/444-look-cuts-2.md`, `HANDOFF.md`, `MISSION_STATE.md`).

**Verdict: PASS WITH CORRECTIONS.** The cuts, counts, moved positions, draw/primitives after-run, probe and suite are verified; no functional defect was found. The 444 record has several wrong or unsupported wording/number claims and one evidence-provenance problem; they are listed in section 8 and corrected in §11 of the 444 record.

**Working-tree note.** During this audit the workspace working tree became dirty with in-progress edits for piece 445 (from 10:12 UTC onward; they include a staged removal of `grove-storybook.glb`). Those edits were left untouched. The first suite attempt was stopped when the parse errors started, and its partial logs were moved to gitignored `godot/build/qa/446-work/aborted-dirty/`. The confirming suite and all audit probes ran in a separate git worktree at `e3936e8` (`godot/build/qa/446-work/clean`, scratch, own import cache); the suite summary records `commit=e3936e8...`, `tree=clean`. The clean worktree was removed after the audit. Piece 445 committed and pushed its code and docs (`1bb8916`, `7853b27`, `fe4c463`) during the audit; this audit commit is docs only and sits on top of 445. Logs remain in gitignored `godot/build/qa/446/` and `godot/build/qa/446-work/`.

## 1. Scope checked

- `git diff --stat ce2de16..932dda5` = 9 files, 360+/159−; `git diff 932dda5..e3936e8 -- godot/` is empty.
- Docs commit `e3936e8` touches only `HANDOFF.md`, `MISSION_STATE.md`, `docs/qa/444-look-cuts-2.md`.
- `932dda5` is a child of `ce2de16`; `godot/VERSION` stays `godot-alpha.11.75`; no guard, preset, `qa.ps1`, allowlist or build/export path changed in 444.
- `qa_444_look_cuts_2.gd` extends `qa_base`, uses its guard, has 24 success-path `_check(` calls (3 early `_go` failure branches add 3 more on failure), and `_complete()` is the true last statement of `_scenario()`. `run_suite.sh` adds `look_cuts_2` at line 98 directly before `guard_fixture` at line 99; entry count 85 (was 84).

## 2. Claims verified against the code and archived logs

All counts below were re-read from the committed `e3936e8` blobs and the archived 444 logs; they are not taken from the 444 reply. "Before" values come from the archived `before.log`, `probe-before.log` and the code diff, not from a new run on `ce2de16` except where section 3 says otherwise.

- **Grove:** old `grove-storybook.glb` model (`GroveStorybook`, 9 meshes at `(14,-0.10,-2)`) is gone; landmark interaction, ray target, wonder, reading light, motes and star-wick moved to `GroveStorybookShrine` at `(-5.00,-0.11,1.00)` (gap 0.00 m); wick `(-4.62,3.20,3.33)`, 2.36 m from the shrine (was `(12.77,3.21,0.01)`, 17.79 m); `GroveEdges` 18 → absent; tufts 420 → 150; guardian `(-5.20,-0.10,22.40)` axis 2.70 → 5.20 m; keyhole `(-2.80,2.10,25.00)` axis 0 → 2.80 m, 7.54 m from spawn; `Friend0` `(-16,-0.08,28.00)` axis 16.0 m (content terrain y −0.1395 + 0.06 node offset).
- **Peaks:** `PeaksSummitCrown` absent; `PeaksSpire` still at `(0,-0.46,14)` with target and wonder; `PeaksStarCrystals` 16 → 8, at the eight kept old cleared spots listed in the record; `PeaksDress` 605 → 281 (snow 6, shards 34, boulders 7, grass 208, blooms 24, posts 2; six families); hearth `(-22.20,-0.45,23.10)`, axis 22.20 m (was `(-13.20,-0.61,23.60)`, 13.20 m), 29 meshes, flame and target kept; `Friend0` `(-16,-0.54,29.50)` axis 16.0 m (content terrain y −0.5989 + 0.06).
- **Falls:** `Friend0` `(-18, terrain, 30.00)` axis 18.0 m; no other Falls change in 444.
- **Draws/primitives:** the archived `before.log`/`after.log` values match the 444 table exactly; see section 6 for the audit rerun of the after side and the before-numbers caveat.
- **Save keys/ids:** the `content.json` diff changes no item id, landmark kind or save key; friend ids stay `Friend0` etc.; `extra_lines.json` and `manifest.json` are unchanged in 444; `VERSION` unchanged.

## 3. Old-tree failure proof for the new probe

The archived `444-work/probe-before.log` was not produced by the committed probe text (section 8 item 1). This audit copied the committed `qa_444_look_cuts_2.gd` and `.uid` into a `git archive ce2de16 godot` scratch tree (`godot/build/qa/446-work/oldtree/godot`) and ran it with a copy of the clean `e3936e8` import cache:

- Command: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --audio-driver Dummy --path godot/build/qa/446-work/oldtree/godot --script res://tools/qa/qa_444_look_cuts_2.gd`
- Log: `godot/build/qa/446-work/probe-before-rerun.log`
- **Exit 1, 24 checks, 15 failures, 17 s.** Old values printed: `landmark_shrine_gap=19.24`, `own_bodies=2 own_shapes=2 total_shapes=3 low_only=false`, `wick=(12.77,3.21,0.01) shrine_gap=17.79 explorer_gap=34.44`, `edges=true`, `tufts=420`, guardian `x=-2.70 axis=2.70`, keyhole `x=0.00 axis=0.00 spawn=7.00`, Grove/Peaks/Falls `Friend0` axes 10.0/10.0/12.0, `crown=true`, `crystals=16`, `dress pieces=605`, hearth `x=-13.20 axis=13.20`.

The 15 failures are the same list the record gives (wording `was 17.8 m away` in the committed probe). The probe has `_complete()` last and is a real suite entry: line 98 directly before `guard_fixture` line 99, 85 entries.

## 4. Voiced/story lines and save ids

Grep of voiced/story text in `godot/content/*.json`, scripts and extra lines at `e3936e8`:

- No line names the Peaks crown, the removed crystals, the Grove kerb stones/`GroveEdges`, the clearing tufts, the Peaks dress pieces or the Snow Puff hearth.
- No line names the keyhole hoop or its old axis position. No line locates the guardian on the entry axis.
- Grove storybook lines remain true with the shrine as the storybook: `opening-lantern-grove`, `opening-lantern-wick-near`, `opening-lantern-wick-take`, `opening-lantern-dark`, `story-first-wick`, `landmark-grove`, `secret-hidden-bbe2026e`, `grove-book` and `secret-grove-moonribbon` ("It slipped out of the storybook...").
- Observation: the `grove-moonribbon` collectible itself is unchanged at `(12.3,-0.168,0.8)`, about 17.5 m from the moved storybook shrine (the old book was about 3.2 m away). The line is still lore-true ("slipped out"), but the pickup is no longer beside the storybook. Open item for the owner, not a 444 cut defect.
- `qa_443_words_landmarks` (Words-only probe) on the clean `e3936e8` worktree: `qa_443_words_landmarks` on the clean `e3936e8` worktree: exit 0, 49 checks / 0 failures, 7 s (`446-work/words_landmarks.log`); `QA443 words lines=178 runtime_lamp=yes`, `landmarks named=20 gate_lines=0`. It covers Words only, so the Grove/Peaks text was checked by grep/read (above). `qa_meadow_route` on the clean worktree: exit 0, 39 checks / 0 failures, 48 s (`446-work/meadow_route.log`); `ROUTE_ANSWER arrive=(0.0,0.0,32.0) spot=(-3.0,2.0,25.0) gap=7.8 screen=true clear=true`; `GROVE_ANSWER reached at=(-2.0,0.0,27.0)`.
- Friend intro lines are species-only; `honey_lines.json` Guardian line has no location. Save ids/keys unchanged (section 2).

## 5. Reachability, collision sanity and both views

Audit scratch probe `godot/build/qa/446-work/tools/qa_446_physics.gd` (not a tracked probe) ran headless on the clean `e3936e8` worktree:

Result: **30 checks, 0 failures, 25 s, exit 0** (`godot/build/qa/446-work/physics.log`). Measured:

- **Grove shrine/dais:** landmark and shrine at `(-5.000,-0.105,1.000)`, terrain −0.105, gap 0.000 m. One own collider, `StorybookDais` cylinder: local radius 1.92, height 0.35, scale 1.35 → world radius 2.592 m, height 0.4725 m; centre y 0.138; top 0.479 m above terrain, bottom 0.007 m above terrain. 32/32 vertical rays over the dais hit its top; 0 landmark hits at radius 2.9 m outside the rim. (The shrine model mesh extends farther than the dais because it includes the book and quill; the collider is the dais cylinder only.)
- **Interaction:** the camera-to-target ray hits the landmark `ZapTarget` in both views (2/2). Pressing E from `(-4.4, 7.4)` sets `wonder_cooldown` to 7.70 in both views (2/2). Note: at `(-4.6, 5.2)` the eye ray starts inside the landmark's 4.6 m local (6.2 m world) cube target, so `RayCast3D` does not hit from inside and cooldown stayed 0; the target size/`target_at` are unchanged from the old book and were only relocated, so that near-volume dead zone is pre-existing geometry, not a 444 regression. E works from the approach path in both views.
- **Dais walk / no step trap:** walking north from `(-5, 5.4)` stops at `z=3.93`, radius 2.93 m from centre (just outside the 2.59 m rim); child y stays −0.07 (terrain −0.09). Backing out reaches `z=11.79`, radius 10.79 m. There is no tall box, no outside collider and no wall; the rim is a single 0.48 m step.
- **Keyhole:** spot `(-2.8, 2.0998, 25.0)`; on screen in both views (2/2); walking to it answers it (`reached=true`, child gap 1.56 m).
- **Guardian:** `(-5.2, -0.105, 22.4)`, ground gap 0.000; walk approach ends 2.15 m away; on screen in both views (2/2).
- **Peaks hearth:** `(-22.2, -0.446, 23.1)`, ground gap 0.000, axis 22.20 m; target `CharacterBeatTarget` at `(-22.05, 0.574, 22.94)`; walk from 8 m on the lane side ends 4.08 m away; on screen and target ray hits in both views (2/2 each).
- **Friends:** Grove `Friend0` `(-16,-0.132,28)`, ground gap 0.008, axis 16.00 m, both views 2/2; Peaks `Friend0` `(-16,-0.531,29.5)`, gap 0.068, axis 16.00, both views 2/2; Falls `Friend0` `(-18,0.677,30)`, gap 0.065, axis 18.00, both views 2/2. Falls terrain at `(-18, 30)` is 0.612, matching content y 0.6117; all three friends' content y values match measured terrain.

## 6. Draws and primitives — audit rerun

Audit rerun on clean `e3936e8`: third-person copy of the 444 views probe (`446-work/tools/qa_446_views.gd`, log `446-work/after-views.log`, 5 checks / 0 failures, 33 s) and a first-person copy (`qa_446_views_fp.gd`, log `446-work/fp-views.log`, 5/0, 31 s). Both ran windowed D3D12 at 1280x720, HUD hidden, 12 warm frames, same four stands. The first-person copy waits 4 frames after teleporting before aiming (first capture attempt was mis-aimed because `_aim_at` reads the camera position in first person; fixed before the recorded run).

| Stand | Before (record's archived log) | After (record's archived log) | Audit after rerun | Audit delta vs before |
| --- | --- | --- | --- | --- |
| Grove arrival | 681 / 864,922 | 652 / 852,024 | **651 / 851,504** | −30 / −13,418 |
| Grove mid | 431 / 787,478 | 439 / 789,290 | **440 / 789,690** | +9 / +2,212 |
| Peaks arrival | 422 / 804,833 | 402 / 788,868 | **403 / 788,868** | −19 / −15,965 |
| Peaks mid | 318 / 791,216 | 317 / 778,795 | **318 / 778,795** | 0 / −12,421 |

The rerun does not reproduce 444's after side bit-exactly: draws differ by ±1 and primitives by up to 520 at the two Grove stands; Peaks primitives match and draws differ by +1. This is run-to-run dynamic/culling variation at the warm frame (same tree, same stands, same settings). The trend is unchanged: Grove arrival down, Grove mid slightly up, Peaks arrival down, Peaks mid flat. 444's archived values match its own `after.log` and sit inside that noise band; the §3 table is one run, not a fixed constant. First-person stills are in `446-work/fp-views/` (4 images; Peaks arrival and mid were viewed: the spire stands alone against the sky with no crown, with the HUD hidden and the aim toward the spire target so ground dress is mostly below frame; Grove first-person PNGs were captured but not viewed). Host CPU percentages vary run to run and are not comparable.

The "before" numbers are the 444 record's archived `before.log` values from clean `ce2de16`; this audit did not re-capture the before side (one rerun of the after side was the brief). The diff `ce2de16..932dda5` supports the before-side cuts.

## 7. Confirming full clean-tree suite

Suite run in the dedicated clean worktree at `e3936e8` with a fresh output directory `godot/build/qa/446` (logs written to the project path; clean worktree scratch): `suite run 2026-12-19 10:54:42 UTC`, `commit=e3936e8bc8dbf212b7c187a75877e8a664a28096`, `tree=clean`, `entries=85`, `pass-lines=3705`, `fail-lines=0`, `exit=0`, verdict **SUITE PASSED** (85 `.log` files plus `suite-summary.txt`). Console: 85 `ok` lines, 0 `FAIL` (log `446-work/suite-console.log`); `look_cuts_2.log` 24 checks / 0 failures; `guard_fixture.log` the expected loud crash (exit 1, 2 failures). These counts match the 444 suite exactly. An earlier attempt on the concurrently dirtied workspace was stopped and is not evidence (`446-work/aborted-dirty/`).

## 8. Corrections to the 444 record

All are applied as §11 of `docs/qa/444-look-cuts-2.md` (the record already had a §10 for open items, so the corrections are appended as §11) and the trailing space at line 25 was removed.

1. **Old-tree probe log provenance.** The kept `444-work/probe-before.log` was not produced by the committed probe text: it prints `QA444 grove landmark bodies=3 shapes=3 low_only=false` and wick `(17.79 m from the shrine, was 19.7 m away)`, while the committed probe prints `own_bodies=... own_shapes=... total_shapes=...` and `was 17.8 m away`. It still shows 24 checks / 15 failures / exit 1 against the old code. Section 3 replaces that provenance with an audit rerun of the committed probe on scratch `ce2de16`.
2. **Old Grove landmark collider wording (§2 table).** The old landmark was not "3 bodies / 3 local shapes (plinth, 2 board steps, tall book box, dais)". Old `_book` added 2 own solid bodies/shapes: a plinth cylinder (`radius 2.2`, `height 0.35` at y 0.18) and a tall book box (`4.3 × 2.9 × 1.9` at y 1.5); the two thin `Scenery.box` slabs were decorative meshes, not colliders. `landmark_target` is a `ZapTarget` area child of the landmark. On the new tree the landmark has 1 own body/shape (the dais cylinder) plus the same target.
3. **Dais "top 0.47 m" (§1 table, §7).** The collider is `radius 1.92`, `height 0.35` at local y 0.18, landmark scale 1.35: world radius 2.591 m, world height 0.4725 m; its top is about **0.479 m** above the terrain (bottom about 0.007 m above terrain). "Top 0.47 m" used the height as the top. The measured visible rim and comparison are in section 5.
4. **Peaks dress "subset" wording (§2).** The fixed families keep every second old entry, but grass is re-drawn at 45% of each drift count from the seeded RNG; those instances are new positions inside the same drifts, not the same old instances, and RNG state shifts later random draws. Final counts 281 / families 6 match the logs.
5. **Hearth axis wording (§2).** `x -13.20 → -22.20` is a move of 9.0 m further off the lane; the hearth is now **22.20 m** off the axis, not "9.0 m off the axis".
6. **Focused `qa_meadow_route` wording (§6).** The log's `spot=(-3.0, 2.0, 25.0)` is `spot.round()`; the real point is `(-2.80, 2.10, 25.00)`. The logged gap 7.8 m is the 3D eye-to-spot gap; the horizontal spawn distance is 7.54 m. The capture probe's `V444_* axis=` values use a different axis end (the landmark position) and are not the record's spawn→`(0,18)` axis.
7. **Unkept trial number (§7).** The first-pass 301-piece dress trial has no kept log; only the final 281 is in `444-work/ground2.log`. Treat 301 as unverified (like the earlier 442 z6.6 note).
8. **"No check was loosened" (§5).** `island_hours_smoke` keeps 288 checks and `qa_ground_sites` stays 50, but the two live leaf-flutter checks became unit-level `LandmarkArt.tick_wind` checks on a synthetic part; live scene leaf wind wiring is no longer exercised by that test. This is a coverage caveat, not a game defect.
9. **Stale-probe list (§1, §10).** It omits `qa_moonribbon_capture.gd` (expects `GroveStorybook`/`PageLeft`) and `qa_364_peaks_views.gd` (expects the old crown); neither is in `run_suite.sh`.
10. **Second leftover asset (§10).** Besides `grove-storybook.glb`, `peaks-summit-crown.glb` is also still on disk (112,832 B) and in `pack_allowlist.txt` (lines 587 and 1939 at `e3936e8`); the runtime no longer loads either. 444's record mentions only the Grove book leftover.
11. **Whitespace.** `docs/qa/444-look-cuts-2.md` line 25 had trailing whitespace; fixed (now `git diff --check` is clean for this audit's docs commit).

## 9. Judgment on the open items

- **Grove mid draws +8 (audit rerun +9) — not a real defect.** 444 reported the rise and did not hide it; the frame composition changed (shrine, light, motes, target and wick moved into view), and exact counts vary by ±1 draw / ≤520 primitives between runs on the same tree. It remains an open measurement question and a small one; no budget or claim is broken. The cause was not isolated by 444 or by this audit.
- **Leftover `grove-storybook.glb` — accepted, not a 444 defect.** Piece 445 is deleting the file (the concurrent 445 work already stages its removal). 444 correctly left the allowlist/build path untouched; the runtime no longer loads the asset at `e3936e8`.
- **Leftover `peaks-summit-crown.glb` — not a 444 defect, but a record omission.** It is also still on disk (112,832 B) and in `pack_allowlist.txt` at `e3936e8` (lines 587, 1939), same class as the book leftover; the runtime no longer loads it. This is a pack-cleanup item for 445/follow-up, not a cut failure.
- **Guardian and keyhole side — needs kidseib2 confirmation, not a defect.** Both moved to -x (screen left from the arrival stand) because moving right cannot keep the guardian near its old spot and off the axis (`-2.70 + 2.5 = -0.2`); the record flags this. The moved positions are reachable, solid and visible in both views (section 5).
- **Moonribbon proximity — observation only.** `secret-grove-moonribbon` ("It slipped out of the storybook...") remains true; the collectible stays at `(12.3,-0.168,0.8)`, about 17.5 m from the moved storybook shrine. No line or save id broke; the owner may decide whether the ribbon should move with the book.
- **`island_hours_smoke` coverage caveat — not a defect.** The two live leaf-flutter checks became synthetic `LandmarkArt.tick_wind` unit checks, so live leaf wind wiring is no longer asserted there; the rest of the test still covers the spire/vane/wonder and the suite stays at 288 checks / 0 failures.
- **Landmark target near-volume dead zone — pre-existing, observation only.** The book's 6.2 m cube target means an eye ray starting inside it (standing at z ≈ 5.2 or closer to the shrine) does not hit via `RayCast3D`; E from the approach path works in both views. Target size/at came from the old book unchanged, only relocated.

## 10. What was proved, what was not

**Proved:** every runtime cut/move/count in the 444 brief (section 2), the new probe's guard, `_complete()` placement, suite entry and old-tree failure (section 3), no voiced/story line naming removed things and no save-id change (section 4), reachability/collision sanity and both-view visibility for the moved pieces (section 5), the after-side draws/primitives (section 6), and a clean-tree suite on `e3936e8` (section 7).

**Not proved:** visual/play feel and a child's judgment of clutter; frame time/FPS (no timing measured, only draw calls/primitives); all resolutions/time of day; jump-on/off the dais was not simulated in first person (the collider is a single 0.48 m cylinder with no other collider or wall, and walk-in stops at the rim and back-out passes); Grove first-person stills were captured but not viewed (both-view physics checks cover Grove); the 444 before-side draws were not re-captured (taken from archived `before.log` plus diff); 444's claims about remote workflow dispatch, `[release]`, publishing, desktop copy, export/seal/zip were not checked (local scope shows no such files/changes in `godot/` and no version bump); the original archived `probe-before.log` was not produced by the committed probe text and its values are replaced by the audit rerun.
