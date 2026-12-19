# 442 — Independent audit of piece 441 (look cuts phase 1) and the confirming clean-tree suite

Date: 19 December 2026.
Branch: `godot-development`.
**Verdict: FAIL.** All look cuts, counts, draw measurements, the new probe and the confirming full clean-tree suite check out (83 entries, 3,632 PASS, 0 FAIL, exit 0, `SUITE PASSED`). Piece 441 is still not clean: it deleted the Words arrival gate while three voiced Words lines still point at that gate (the post, the step and "by the gate"), and its record has false or unsupported statements. The failing items are listed in §9 and corrected in `docs/qa/441-look-cuts.md` §10.

Start HEAD = origin `eef8016cbb15e04d6a0905bfbbc6540fc9a40e82`, tree clean, version `godot-alpha.11.75` (not bumped). 442 is audit-only docs: this record, §10 corrections in `docs/qa/441-look-cuts.md`, `HANDOFF.md`, `MISSION_STATE.md`. No game code, probe, threshold, version, export file or guard was changed by this audit.

My logs are in gitignored `godot/build/qa/442/` (full suite) and `godot/build/qa/442-work/` (focused reruns, scratch). I deleted nothing from `godot/build/qa/441-work/`.

## 1. Scope

`git diff 18690fc..eef8016`: 15 paths, 3 commits:

| Commit | Files |
| --- | --- |
| `f487c71` code | 12 files, +436/−204: `qa_340_crouch.gd` 7/3, `qa_362_words_check.gd` 7/8, `qa_366_falls_check.gd` 8/7, `qa_386_flow.gd` 8/6, new `qa_441_look_cuts.gd` 310/0 + `.uid` 1, `qa_presentation.gd` 2/1, `run_suite.sh` 1, `island_runtime.gd` 45/136, `fun_pass.gd` 22/4, `meadow_world.gd` 22/37, `village_stalls.gd` 3/2. |
| `9618f02` code | 4 files, +19/−16: `qa_340_crouch.gd` 4/4, `qa_386_flow.gd` 3/3, `qa_441_look_cuts.gd` 4/3, `fun_pass.gd` 8/6 (keeps 40 Meadow pickups). |
| `eef8016` docs | 3 files, +200/−1: `HANDOFF.md` +2, `MISSION_STATE.md` +4/−1, `docs/qa/441-look-cuts.md` +195. |

`git diff 9618f02..eef8016 -- godot/` is empty, so the confirming suite on `eef8016` ran the same `godot/` as the final code commit `9618f02`. No workflow, guard, allowlist, preset, `qa.ps1`, `build.ps1`, `check_pack.ps1`, `VERSION` or `project.godot` change; 0 tracked exe/zip/pck; `git diff --check 18690fc..eef8016` exit 0.

## 2. Claim check: cuts and counts

The old code is read from the `18690fc..9618f02` diff; the "before" values are from the archived `441-work/probe-before.log` and `441-work/before.log` (captured on `18690fc`), and the "after" values are from `441-work/probe-after.log`, `441-work/after.log` and my suite log `build/qa/442/look_cuts.log`.

### Meadow

| Claim | Evidence | Status |
| --- | --- | --- |
| Old welcome arch retired; Sun Gate and Star Tree kept | Old code preloaded `WELCOME_ARCH` and built `MeadowWelcomeArch` (39 meshes, z 24.5); new code removes the constant, `_build_welcome_gate()`, its call and its batch skip entry. Probe after: `MeadowWelcomeArch` absent, `MeadowSunGate` and `star_tree_alpha8` present. Before/after preview stills show the brown arch gone and the lane open to the Sun Gate. No runtime code still references the removed names (only old snapshot probes and the new probe text). | Proven |
| Stalls 4 → 3; props stay 8 | `VillageStalls.STALLS` has 3 entries; the 4th at `(6.20, 17.40)` is removed. Probe: 4 → 3; props 8 → 8. | Proven |
| Lane discs 25 → 0 | Old `_market_read` built the 25 worked-earth discs; new code sets `lane_discs := 0` and `static_pieces := 0`. Probe: 25 → 0. | Proven |
| Market hang 17 lanterns / 54 strips / 16 fruit → 4 / 6 / 0 | `_build_market_hang` applies `_even_pick(..., 4)` and `_even_pick(..., 6)` and sets `_hang_fruit_data = []`; after log: lanterns 4, strips 6, fruit 0 (node absent). | Proven |
| Pickups stay at 40 because thinning broke `first_sixty` | `MEADOW_PICKUPS := MAX_PICKUPS_PER_ZONE` (40); route points are capped at `MAX_INTERACTIONS_PER_ZONE` (40), so the new even-index mapping is identical to the old sequential loop for every zone (`route_points.size() <= 40`). Probe/after: 40, crouch 1, covers 1. Archived trials: 24 → 7.2 s (`first-run/first_sixty.log`), 28 → 5.5 s, 30 → 7.1 s, 32 → 6.6 s, 34 → stuck at 7/34 (7.0/min); 40 → 4.6 s max gap, 31.0/min, 38/40 reached (my suite `first_sixty.log` matches). | Proven |

### Words

| Claim | Evidence | Status |
| --- | --- | --- |
| Arrival frame deleted; arch + stage as hero | `_add_words_frame()` and its call are deleted (`WordsGate` 12 meshes, 4 frame boulders, 2 frame stones, 6 canopy blobs). Probe before fails the 4 node checks; after passes all 4 and `WordsStoryArch` has 1 mesh. Before/after preview stills show the dark timber gate and frame gone. | Proven |
| Bunting 6 poles / 6 knobs / 68 flags / 75 ropes → 2 / 2 / 23 / 24 | `pole_specs` keeps only the two inner poles; one span with step 0.36 gives 24 ropes and 23 flags. Probe and capture logs: 6/6/68/75 → 2/2/23/24. | Proven |
| Words dress 1,472 → 817; straw 519 → 263; trail pebbles 175 → 88; trail straw 418 → 222 | Code halves the grass drifts (`/ 2`), spaces trail pebbles 2.30–2.90 m instead of 1.15–1.45 m, halves route straw (52 → 26) and drift counts. Probe and after log: pieces 817, straw 263, pebbles 88, trail straw 222 (before 1,472 / 519 / 175 / 418). `WordsDressPebbles` stays 30. | Proven |
| 11 stops, min gap 10.2 m, no stop moved | Probe before and after: `stops=11 min_gap=10.2`; `content.json` is not in the diff. | Proven |

### Falls

| Claim | Evidence | Status |
| --- | --- | --- |
| Spray plumes 16 → 7 | The runtime spot list and probe `SPOTS` both hold the same 7 old spots (the probe check fails on old code with 16 and passes with 7). Logs: 16 → 7. | Proven |
| Falls dress 514 → 259 (grass 374 → 191, boulders 13 → 8, flowers 38 → 16, ring 13 → 7, posts 6 → 4, apron 54 → 24, shrubs 5 → 3) | Code halves drifts / cuts spot lists; capture logs match every number (also bushes 11 → 6). `qa_366` after: 8 batches, 259 pieces, no kerb. | Proven |
| Colliders 188 → 158 | `FallsApronBody` adds one `CollisionShape3D` per apron slab; slabs 54 → 24 removes 30 shapes. `qa_366` after: 158. | Proven |
| WindPerch rebuilt from 4 boxes to a 16-mesh tower in the same 3.6 m collision box, `top` 6.40 | Code builds 16 meshes (plinth, step, core, 4 columns + 4 brackets, 2 bands, capital, cap, moss); the `BoxShape3D` stays `Vector3(3.6, 6.4, 3.6)` at y 3.2 and `top = ground + HEIGHT` (6.4). Probe after: 16 meshes, top 6.40 m over ground (before 4 meshes). | Proven |
| Wheel / cascade unchanged; cascade pull-back tried and reverted | `cascade_at` stays `(0, 0, 11.6)`; `qa_366` `CASCADE_CENTRE_Z := 11.6` unchanged; wheel stays z 14.0. After: nearest low water 1.455 m from a route, 195 water vertices within 4 m of the wheel frame, nearest 0.217 m. Archived pull-back logs: z 10.6 → 16 low water vertices, nearest 1.044 m; z 9.6 → 179, 0.444 m; z 8.6 → 718, 0.022 m (and water leaves the 4 m wheel band). | Proven (conclusion); see §9 for the missing z 6.6 log |

No cut removed a station, puzzle, friend, secret, portal, pickup, stair, pad, or collider that a route needs: the 30 removed colliders are apron slabs over the same terrain, and the confirming suite passed `reachability`, `collision`, `collision_audit`, `first_sixty`, `quest`, `quest_campaign`, `adventure`, all story/narration probes and `slice`. The one story-related loss is textual and is in §9.

## 3. Draws, primitives and stills

`before.log` and `after.log` (`441-work/tools/qa_441_views.gd`, a scratch probe: 1280×720, D3D12, third person, HUD hidden, 12 warm frames, 1.4 s settle) match the record's table exactly:

| Zone / stand | Draws before → after | Primitives before → after | Host CPU before / after |
| --- | --- | --- | --- |
| Meadow arrival | 956 → 897 | 1,140,965 → 1,116,246 | 32 % / 29 % |
| Meadow mid | 683 → 659 | 980,972 → 961,727 | 33 % / 15 % |
| Words arrival | 574 → 564 | 884,141 → 853,173 | 34 % / 23 % |
| Words mid | 489 → 484 | 860,699 → 828,535 | 25 % / 48 % |
| Falls arrival | 818 → 818 | 908,279 → 900,537 | 37 % / 24 % |
| Falls mid | 746 → 745 | 904,789 → 897,293 | 53 % / 42 % |

The host CPU ranges in the record (25–53 % before, 15–48 % after) match the per-stand values. These are draws and primitives, not frame time; no FPS was measured.

Stills exist in gitignored `godot/build/qa/441-work/`: `before/` 6 PNG and `after/` 6 PNG (1280×720), plus 900 px copies in `preview/`. I viewed the preview copies `after-meadow-arrival`, `after-words-arrival`, `after-words-mid`, `after-falls-arrival`, `after-falls-mid`, `before-meadow-arrival` and `before-words-arrival`:

- Before Meadow arrival: the brown timber welcome arch spans the lane in front of the Sun Gate. After: the arch is gone; the lane is open to the Sun Gate, the Star Tree, the market stalls and the sign; the worked-earth discs are gone and the overhead trim is thin.
- Before Words arrival: a dark timber gate with a lintel and several bunting spans stands in front of the theatre arch, with dark frame rocks. After: the gate, frame and extra poles are gone; the red theatre arch and stage stand alone with one bunting span, and the trail is sparse.
- After Words mid: the open glade trail leads to the arch with far fewer pebbles and clumps.
- After Falls arrival and mid: the counting wheel and twin cascade stand unchanged; the near grass, boulders, flowers and shrubs are thin; the pale block tower right of the wheel is visible at distance (the 16-mesh build and 6.40 m top are verified by code and probe, not by detail in a 900 px preview).

I did not view `after-meadow-mid`, the before mid stills or the before Falls stills, or the full-resolution PNGs.

## 4. New probe `qa_441_look_cuts`

- Guarded: extends `qa_base`, does not override `_initialize`/`_run`/`_check`; `_complete()` is the last statement of `_scenario()`. A runtime script error also fails the probe through `qa_base`'s script-error logger.
- 37 checks: 1 from `_press_play`, 12 Meadow, 16 Words, 8 Falls. The suite log prints `QA qa_441_look_cuts: 37 check(s), 0 failure(s), 12 s`; archived after log matches.
- `run_suite.sh` adds `look_cuts` at line 96, directly before `guard_fixture` (line 97): 83 entries.
- Archived before log (`441-work/probe-before.log`): 37 checks / 20 failures / 12 s, exit 1 by `qa_base` (`quit(1 if errors else 0)`). The 20 failing lines match the record's list and the old code values (welcome arch, 4 stalls, 25 discs, 17 lanterns, 54 strips, 16 fruit, 4 frame nodes, 6 poles, 68 flags, 75 ropes, 1,472 pieces, 519 straw, 175 pebbles, 418 trail straw, 16 plumes, 514 dress, 4-mesh perch). **I did not re-run the probe on old code** (the audit rules forbid editing game code); the before numbers hold up against the old code in the diff and the archived log, which was produced at 22:59 on 18 December with the final probe text (`pickups=40` check).
- Probe limits (not false claims): the strips check has only an upper bound (`<= 6`), so deleting all strips would pass; the sightline checks are physics rays that hit colliders (non-colliding decor, such as the old arch, does not block them), so they prove no collider blocks the view, not visual occlusion; the Words/Falls rays hit the landmark's `QuestTarget` collider.

## 5. Changed probes (no check loosened, none deleted)

Source `_check(` line counts are unchanged in every edited probe: `qa_362` 36, `qa_366` 51, `qa_340` 59, `qa_386` 31.

| Probe | Change | Judgment |
| --- | --- | --- |
| `qa_340_crouch.gd` | Literals 40 / 32 / 8 replaced by `want_total` / `want_walk` / `want_elevated` with the same values 40 / 32 / 8. | Same bar; my windowed rerun 94/0. |
| `qa_362_words_check.gd` | `POLES` list 6 → 2; trail pebbles 175 → 88; flags `>= 50` → 20–28; ropes `>= 50` → 20–30. | New exact bar around the measured 23 flags / 24 ropes; pebbles exact 88; old tree would fail. Not loosened. My headless rerun 60/0, 9 s. |
| `qa_366_falls_check.gd` | `SPOTS` 16 → 7; Falls dress 514 → 259; colliders 188 → 158. `CASCADE_CENTRE_Z` stays 11.6; cascade, wheel, Last Drop, trail, wind-shell and frustum checks stay. | Same bar on the new measured counts. Must be run windowed (see §9 item 1). My windowed rerun 56/0, 14 s. |
| `qa_386_flow.gd` | Check text drops the `FunPickup39` label; `fun_pickup_zone` log reads `_crouch_index()`; `taken_before` is now read when the child is at the cover, just before the standing walk-in (was read before the approach walk). | Same two checks: the crouch walk takes the pickup; a standing walk-in does not. Reading `taken_before` at the cover narrows the check to the standing walk and avoids a pickup gained on the approach. No check deleted. My windowed rerun 25/0, 107 s. |
| `qa_presentation.gd` | The present check names `MeadowSunGate` + `star_tree_alpha8` instead of `MeadowWelcomeArch`. | The check itself passes in my run, but the probe fails its own guard because it never calls `_complete()` (pre-existing; see §9 item 2). Not in the suite. |

## 6. First 441 suite run (archived, on `f487c71`)

`441-work/first-run/suite-summary.txt`: `commit=f487c71030539233b05cc33c1d5257e85495107b`, `tree=clean`, `entries=83`, `pass-lines=3615`, `fail-lines=0`, `exit=1`, `verdict=SUITE FAILED: 1 script(s)`. The archived console (`441-work/suite-run.log`) has 82 `ok` lines and exactly one `FAIL`: `first_sixty (exit=1 failures=1)`; `look_cuts (0 failures)` and `guard_fixture (expected loud crash: exit=1 failures=2)` are ok. `first-run/first_sixty.log` shows `First sixty density smoke: 1 failure(s)` — `No interaction gap exceeds five seconds (7.2)`. This matches the record. The run's start time is not recorded in any kept log; the summary stamp is `2026-12-19 06:47:00 UTC` (= 22:47 PST).

## 7. Confirming clean-tree suite (this audit, `build/qa/442`)

Run from the repo root on clean `eef8016` (`godot/` identical to `9618f02`):

```text
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/442
```

`godot/build/qa/442/suite-summary.txt`:

```text
suite run 2026-12-19 07:47:21 UTC
commit=eef8016cbb15e04d6a0905bfbbc6540fc9a40e82
tree=clean
entries=83
pass-lines=3632
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Runner exit code 0; 83 logs; `grep -h '^PASS'` sum 3,632. Only `guard_fixture.log` has FAIL lines (4 checks, 2 failures, 3 s, expected loud crash: `the probe reached its own end` and `the probe printed no engine SCRIPT ERROR`); every other log has 0 failures.
- `look_cuts.log`: 37/0, 12 s, same after values as the 441 record (stalls 3, props 8, discs 0, hang 4/6/0, pickups 40, axis 13.0; poles 2, flags 23, ropes 24, pieces 817, straw 263, pebbles 88, trail straw 222, stops 11 gap 10.2, axis 17.0; cascade x 0.00 z 11.60, wheel 14.00, plumes 7, dress 259, perch top 6.40 / 16 meshes, axis 12.0).
- `first_sixty.log`: 0 failures; `FIRST_SIXTY: seconds=59.99 frames=3600 reached=38/40 interactions=31 per_minute=31.0 max_gap=4.6`; 23 PASS lines (22 in the failed 24-pickup run).
- Console: 83 `ok` lines including `ok look_cuts (0 failures)` and `ok guard_fixture (expected loud crash: exit=1 failures=2)`, ending `SUITE PASSED`.
- Log times: first `slice.log` 23:22:01 PST, last `quest_campaign.log` 23:47:20 PST, summary 23:47:21 PST (25.3 min).
- The record's expected 3,615 PASS lines was an estimate from the failed first run; the real count is 3,632 (first_sixty +1, and other probes with variable check counts). This is not an error in the cuts.

## 8. Open points judged

1. **Meadow pickups stay at 40 against the review's ~24: acceptable as a recorded trade-off, not a defect.** The existing `tests/first_sixty_smoke.gd` rule ("No interaction gap exceeds five seconds") failed at 24, 28, 30 and 32 pickups and the driver stuck at 34; the logs are kept and the kept route passes at 4.6 s. The review goal is not met and stays open for a later piece (a safe route subset or a permitted spacing change). The probe pins 40, so any later cut must update it.
2. **Wheel / cascade left as is: acceptable, not a defect.** The cascade pull-back already fails `qa_366`'s 1.25 m trail rule at z 10.6 (16 low water vertices, nearest 1.044 m), and z 9.6 / 8.6 fail more; the wheel is the pinned landmark (trail hub, Last Drop secret at `(3, 13.2)`, apron, `qa_366`). It stays a review item for a later piece. Record correction: the z 6.6 numbers have no kept log (§9 item 3).
3. **Old snapshot probes left at pre-441 numbers: acceptable as documented historical baselines, not a defect.** `qa_370`, `qa_372`, `qa_373`, `qa_374`, `qa_334` and the old dumps pin removed nodes (`MeadowWelcomeArch`, 4 stalls, `WordsGate` and frame, old trim counts); they are not in `run_suite.sh`, `qa.ps1`, `build.ps1` or the GitHub workflow (checked), and both the record and HANDOFF say so. They will fail if run by hand; a later piece may re-baseline or archive them.
4. **`qa_presentation` not run: this is a defect in the record and the probe, not in the look cuts.** The record contradicts itself (§6 says "not run separately", §9 says "it was run separately"), no `441-work/focused/presentation.log` exists, and root HANDOFF/MISSION_STATE say it was not run. When run by this audit (windowed), the edited Sun Gate check passes, but the probe exits 1 (`5 check(s), 1 failure(s)`) because `qa_presentation.gd` never calls `_complete()` and so fails the `qa_base` end guard. That gap predates 441 (the old file had no `_complete()` either); 441 edited the probe without running it and did not add `_complete()`. It is not in the suite, so no gate failed.

## 9. Defect and record corrections

**Defect (story / speech):** 441 deleted `WordsGate` (the Words arrival gate at z 26, posts at x ±3.5, with its warm lantern), but three voiced lines in normal play still describe that gate:

- `return-words-5a9f2d33` — `island_runtime.gd:76`, `OPENING_LAMP_LINES["words"]`: "A little lantern by the gate. The words glow on its glass." The return lantern still stands at `(-2.2, 24.5)`; the gate it points to is gone.
- `words-gate-pebble` / `secret-post-9c4e5a12` — `content.json:6209`, at `(3, 26.5)`: "A smooth pebble behind the gate post. It is still warm from the sun." The gate post is gone.
- `words-paper-boat` / `secret-words-paper-boat` — `content.json:6227`, at `(5.6, 28.9)`: "A paper boat under the gate step. Somebody wrote a wish on the sail." The gate and its step are gone.

The two finds and the return lantern still work (the items stay at their coordinates and the suite passes `reachability`, `words`-related checks and the story probes); the text and voice no longer match the scene. No probe checks narrative text against scene nodes, so the green suite does not catch it. Fix later by restoring a gate element or rewriting and re-voicing the three lines.

**Record corrections (appended as `docs/qa/441-look-cuts.md` §10):**

1. §6 table labels `qa_362` and `qa_366` "(headless)"; both kept logs start `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics` (windowed). `qa_366` must be windowed: its fixed-spot check calls `MultiMesh.get_instance_transform`, which returns identity under `--headless` (dummy renderer; my scratch `mm_probe.gd` prints `origin=(0,0,0) scale=(1,1,1)` headless and the real transform windowed). My headless `qa_366` run failed only that check (`56 check(s), 1 failure(s)`, `0 matched`); my windowed run passed `56/0` in 14 s, matching the record.
2. §9 says `qa_presentation` "was run separately" — false. §6 correctly says not run; no `441-work/focused/presentation.log` exists (the §6 table lists that non-existent path); root HANDOFF/MISSION say not run. My windowed run: exit 1, 5 checks / 1 failure, Sun Gate check PASS, fails the guard `the probe reached its own end` because the probe has no `_complete()`.
3. §2/§8 and HANDOFF say the z 6.6 pull-back gave 1,403 low water vertices at 0.003 m, citing `focused/366-z*.log`. No `366-z6.6.log` exists; `441-work/focused/` holds only `366-z10.6.log`, `366-z9.6.log`, `366-z8.6.log` and `366.log`, and no kept file contains `1,403` or `0.003`. The revert still stands on z 10.6 alone (16 vertices, nearest 1.044 m). Those three trial logs also show extra failures because the trial probe still expected the cascade at `(0, 6.6)` and 188 colliders.
4. §8 start time `22:16 PST / 22:17 UTC` is inconsistent: 22:16 PST is 06:16 UTC the next day; the summary is `06:47:00 UTC` (= 22:47 PST). No kept log records the start time; do not use `22:17 UTC`.
5. §8 expected 3,615 PASS lines: the confirming clean-tree suite gave **83 entries / 3,632 PASS / 0 FAIL / exit 0 / SUITE PASSED** (see §7).
6. §9 ("No silence/story/voice/quest logic was changed; the flow, words, falls and crouch probes plus the full suite cover those paths"): logic was not changed, but the three voiced Words lines in the defect above now point at the deleted gate, and no probe covers narrative text.
7. §2 attributes "56 strips" to the review; `plans/starlight-look-review.md` is not in the repo at `eef8016`, so that attribution cannot be checked here. The measured owner list of 54 → 6 is what the code and logs show.

## 10. What this audit re-ran and what it did not prove

**Re-ran by this audit (own logs in `godot/build/qa/442/` and `442-work/focused/`):**

| Run | Result |
| --- | --- |
| Full clean-tree suite `qa.ps1 -Out build/qa/442` (`eef8016`) | exit 0, 83 entries / 3,632 PASS / 0 FAIL, `tree=clean`, `SUITE PASSED`; only `guard_fixture` expected fail; `look_cuts` 37/0, 12 s; `first_sixty` 0 failures (4.6 s, 31.0/min, 38/40) |
| `qa_362_words_check` (headless) | exit 0, 60/0, 9 s |
| `qa_366_falls_check` (windowed) | exit 0, 56/0, 14 s (headless: 56/1, 0 matched — dummy MultiMesh readback, see §9 item 1) |
| `qa_340_crouch` (windowed) | exit 0, 94/0, 35 s; Meadow / Grove / Words 40 total, 32 walk-in, 8 elevated, 1 crouch-only, 1 cover |
| `qa_386_flow` (windowed) | exit 0, 25/0, 107 s |
| `qa_presentation` (windowed) | exit 1, 5 checks / 1 failure, 12 s; Sun Gate, Honey body and wings checks PASS; guard FAIL `the probe reached its own end` |

Read (not re-run): the archived `probe-before.log`, `probe-after.log`, `before.log`, `after.log`, focused logs, first-run summary and console, and the z-trial logs. Viewed 7 preview stills (listed in §3).

**Not proven / not done:**

- Did not restore `18690fc` to run `qa_441_look_cuts` on the old tree; the archived before log and the old-code values in the diff support the before numbers.
- Did not run the old snapshot probes (`qa_370`, `qa_372`, `qa_373`, `qa_374`, `qa_334`, old dumps).
- Did not run an export, seal, zip, desktop copy or GitHub workflow; no build was cut.
- No human look/feel review (kidseib2), no frame time or FPS measurement, no audio listening (Dummy audio only), no first-person or other-resolution still review.
- Did not view the full-resolution stills or all stills (viewed 7 of the 12 preview copies).
- The z 6.6 pull-back trial is unverified for lack of a kept log; the reverted decision is supported by z 10.6.
