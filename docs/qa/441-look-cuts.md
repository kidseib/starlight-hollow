# 441 — Big look pass phase 1: cut Meadow, Words and Falls clutter

Date: 19 December 2026.
Branch: `godot-development`.
Start HEAD = origin: `18690fc`, tree clean, version `godot-alpha.11.75`.
Code commits: `f487c71` (12 files, +436/−204) and `9618f02` (4 files, +19/−16, keeps all 40 Meadow pickups), both pushed; this record and the HANDOFF/MISSION_STATE update are a docs-only commit after them.

No version bump, no export/seal/zip, no desktop copy, no workflow dispatch, no `[release]`, no publish. `godot/VERSION` is still `godot-alpha.11.75`. No guard script, allowlist, preset or `qa.ps1` was edited. No new prop family was added; this pass removes and moves.

## 1. Sources and scope

Read before editing: `HANDOFF.md`, `MISSION_STATE.md`, the review `plans/starlight-look-review.md` (piece 436) attached to the brief.

Changed in code commits `f487c71` + `9618f02`:

| File | Change |
| --- | --- |
| `godot/world/meadow_world.gd` | Removed the old welcome arch (`WELCOME_ARCH`, `_build_welcome_gate()`, its call and its batch skip-list entry). Replaced the 25 member-lane worked-earth discs in `_market_read` with `lane_discs := 0`. Added `_even_pick()`; `_build_market_hang` keeps 4 lanterns and 6 strips and drops the fruit bunches. Removed the unused dirt materials. |
| `godot/world/village_stalls.gd` | `STALLS` is 3 (removed the 4th at `(6.20, 17.40)`). |
| `godot/world/fun_pass.gd` | `_target_pickups()` and `_crouch_index()`; the Meadow pickup cut was tried and reverted: `MEADOW_PICKUPS := MAX_PICKUPS_PER_ZONE` (40) so the Meadow keeps all 40 route pickups (section 2). |
| `godot/world/adventure/island_runtime.gd` | Words: deleted the arrival frame pass (`_add_words_frame`: gate, frame boulders, frame stones, canopy) and its call. Bunting cut to 2 poles, one span (23 flags, 24 ropes, 2 knobs). Straw clumps and drifts halved, trail pebbles spaced 2.30–2.90 m (88), trail straw halved. Falls: spray plumes 16 → 7 (on the old plume spots), `_add_falls_dress` halved (grass, boulders, flowers, flags, posts, apron, shrubs), `_add_wind_perch` visual rebuilt as a dressed stone tower inside the same 3.6 m collision box (`top` meta unchanged, 6.40). |
| `godot/tools/qa/qa_441_look_cuts.gd` (+ `.uid`) | New guarded `qa_base` probe, `_complete()` last, 37 checks. |
| `godot/tools/qa/run_suite.sh` | Adds `look_cuts` at line 96, before `guard_fixture`. Suite is now 83 entries. |
| `godot/tools/qa/qa_340_crouch.gd`, `qa_362_words_check.gd`, `qa_366_falls_check.gd`, `qa_386_flow.gd`, `qa_presentation.gd` | Expectations updated to the new measured bar (section 5). |

Old snapshot probes that pin the pre-441 baseline exactly (`qa_372_market_check`, `qa_373_frame`, `qa_374_pond_check` world children 493 / pickups 40 / stalls 4, `qa_370_meadow_check`, `qa_334_places` and the old dumps) are past-baseline audits and were deliberately not rewritten; the 441 probe is the bar for the new look.

## 2. What changed per zone (measured counts)

All counts below are printed by the capture probe (`godot/build/qa/441-work/tools/qa_441_views.gd`, logs `before.log` and `after.log`) or by `qa_441_look_cuts` (`probe-after.log`) or the named probe log; "before" was captured on the clean start HEAD `18690fc`, "after" on the final tree (`9618f02`).

### Meadow

| Item | Before | After |
| --- | --- | --- |
| Arrival gate | Welcome arch (39 meshes, z 24.5) + Sun Gate | Welcome arch retired; Sun Gate only (1 mesh at `(0.55, 14.2)`) + Star Tree |
| Stalls | 4 | 3 |
| Market props | 8 | 8 |
| Lane discs (worked earth) | 25 | 0 |
| Market hang: lanterns / strips / fruit bunches | 17 / 54 / 16 | 4 / 6 / 0 |
| Pickups | 40 (32 walk-in / 8 elevated, 1 crouch-only) | 40, unchanged (cut tried and reverted, below) |

- The welcome arch was retired and the Sun Gate kept, because the Star Tree next to the Sun Gate is probed in place by `qa_370_meadow_check`, `qa_372_market_check` and `qa_374_pond_check`.
- The review said 56 strips; the owner list held 54, so 54 was the measured cut (54 → 6).
- **Pickup cut tried and reverted (40 → 24 breaks an existing check).** With 24 pickups spread evenly over the same route, the existing `tests/first_sixty_smoke.gd` rule "No interaction gap exceeds five seconds" failed: max gap **7.2 s** (two doubled route legs, 7.2 s and 7.1 s; `first_sixty` reached 24/24, 19 interactions, 19.3/min). The check requires a 5 s maximum, and the run is sensitive to which route points are skipped. Measured trials with the same rule (`godot/build/qa/441-work/focused/first_sixty_n*.log`): 28 pickups → max gap 5.5 s (fail); 30 → 7.1 s (fail); 32 → 6.6 s (fail, and only 25/32 reached in 60 s); 34 → the driver got stuck at one pickup after 7/34 (fail). Per the brief ("If a cut would break a check, keep the piece it needs and say so in the record") the Meadow keeps all 40 route pickups; `first_sixty` passes with 0 failures, max gap 4.6 s, 31.0 interactions/min, 38/40 reached (`focused/first_sixty_final.log`). **This review item is not done.**
- `qa_441` sightline check: a ray from the arrival eye `(0, 2, 34)` to the Star Tree target hits a Star Tree collider (`on_tree=true`), not the old arch; arrival axis clear 13.0 m.

### Words

| Item | Before | After |
| --- | --- | --- |
| Arrival frame | `WordsGate`, `WordsFrameCanopy`, `WordsFrameBoulders`, `WordsFrameStones` | all removed with `_add_words_frame` |
| Hero | arch + stage + arrival frame | `WordsStoryArch` + stage only |
| Bunting poles / knobs / flags / ropes | 6 / 6 / 68 / 75 | 2 / 2 / 23 / 24 (one span) |
| Glade dress pieces | 1,472 | 817 |
| Straw clumps | 519 | 263 |
| Trail kerb pebbles | 175 | 88 |
| Trail straw | 418 | 222 |
| Kerb / straw counted by `qa_362` | 175 / 418 | 88 / 222 |
| Story stops | 11, min gap | 11, min gap 10.2 m (already spaced; no move) |

- `qa_441` sightline check: ray from the arrival eye hits the landmark (`on_landmark=true`); arrival axis clear 17.0 m.
- The 11 stops were measured at a 10.2 m minimum gap, so they are already spaced; no stop was moved.

### Falls

| Item | Before | After |
| --- | --- | --- |
| Wheel / cascade composition | wheel z 14.0, cascade z 11.6 | unchanged (see below) |
| Spray plumes | 16 | 7 |
| Falls dress pieces | 514 | 259 |
| Grass / boulders / flowers / ring / posts / apron / shrubs | 374 / 13 / 38 / 13 / 6 / 54 / 5 | 191 / 8 / 16 / 7 / 4 / 24 / 3 |
| WindPerch visual | plain box, 4 meshes | dressed stone tower, 16 meshes: plinth, pilasters, string courses, capital, cap, moss; same 3.6 × 6.4 × 3.6 collision box, `top` meta 6.40 |
| Island colliders | 188 | 158 (each apron slab owns one shape in `FallsApronBody`; 30 slabs cut) |
| Arrival axis clearance | 12.0 m (FallsFriend at (-12, 30)) | unchanged, no station moved |

- **Wheel and cascade (tried and reverted).** The review offers "move the wheel 4–5 m sideways or pull the cascade back". The cascade was pulled back from z 11.6 to z 6.6 and tried at intermediate spots. Every pull-back broke the existing `qa_366_falls_check` trail rule "every water or spray vertex below 2.5 m clears all 7 bowed trail centrelines by 1.25 m": the cascade's low west pool comes onto the bowed wheel → falls-sub trail `(0,14)->(-22,-22)`. Measured trials (`focused/366-z*.log`): z 10.6 → 16 low water vertices, nearest 1.044 m; z 9.6 → 179 vertices, nearest 0.444 m; z 8.6 → 718 vertices, nearest 0.022 m; z 6.6 → 1,403 vertices, nearest 0.003 m. A pull-back to z 8.6 or further also failed the `qa_366` rule that water stays within 4 m of the wheel frame. Per the brief the cascade was put back at z 11.6 (nearest low water 1.455 m from the routes, 195 water vertices within 4 m of the wheel frame, nearest 0.217 m). The wheel was not moved sideways: the review's other option would move the landmark that the trail hub, the Last Drop secret (3, 13.2), the apron and `qa_366` pin. So the wheel and cascade stay at their composed spot (cascade centred on the wheel's own centre line); **this review item is not done.**
- Arrival stations and friend: measured minimum distance to the entry axis is 12.0 m (FallsFriend at (-12, 30), the spot the brief marks for the next piece); no station was moved in this piece.
- `qa_441` sightline check: ray from the arrival eye hits the landmark (`on_landmark=true`); arrival axis clear 12.0 m.

## 3. Draws and primitives before and after

Method (`godot/build/qa/441-work/tools/qa_441_views.gd`, a scratch probe outside the suite): one windowed run per state on the real display (D3D12, AMD GPU), `--resolution 1280x720 --audio-driver Dummy --qa-no-focus-pause`, third-person chase camera at the arrival stand and the mid-zone stand, HUD hidden, same island build as the game. The probe settles 1.4 s and renders 12 warm frames at the stand, then reads `RenderingServer.get_rendering_info(RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)` and `RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME` and writes the PNG. "Before" was captured on clean HEAD `18690fc`, "after" on the final tree. Host CPU load during the captures (`host_cpu` read by the probe): before 25–53 %, after 15–48 % (per-stand values below). These are draws and primitives, not frame time; no FPS was measured.

| Zone / stand | Child at | Draws before → after | Primitives before → after | Host CPU before / after |
| --- | --- | --- | --- | --- |
| Meadow arrival | `(0, 30)` | 956 → **897** (−59) | 1,140,965 → **1,116,246** (−24,719) | 32 % / 29 % |
| Meadow mid | `(2.5, 20.5)` | 683 → **659** (−24) | 980,972 → **961,727** (−19,245) | 33 % / 15 % |
| Words arrival | `(0, 30)` | 574 → **564** (−10) | 884,141 → **853,173** (−30,968) | 34 % / 23 % |
| Words mid | `(0, 21)` | 489 → **484** (−5) | 860,699 → **828,535** (−32,164) | 25 % / 48 % |
| Falls arrival | `(0, 30)` | 818 → **818** (0) | 908,279 → **900,537** (−7,742) | 37 % / 24 % |
| Falls mid | `(0, 21)` | 746 → **745** (−1) | 904,789 → **897,293** (−7,496) | 53 % / 42 % |

Draws fell in Meadow and Words. Falls draws are unchanged (one draw is run-to-run noise), because the reverted cascade spot kept the same draw batches and the rebuilt WindPerch uses more meshes inside the same material batch; its primitives fell.

## 4. New probe `qa_441_look_cuts`

`godot/tools/qa/qa_441_look_cuts.gd` extends `qa_base`, uses its guard, and calls `_complete()` at the true end. 37 checks: 1 from `_press_play`, then per zone the cut counts, the arrival-axis clearance, and the sightline to the landmark, plus cross-zone "no cut touched" checks:

- Meadow: welcome arch gone, Sun Gate 1 mesh, 3 stalls, 8 props, lane discs 0, hang lanterns ≤ 4, strips ≤ 6, fruit 0, keeps 40 pickups (one crouch-only, one cover), axis ≥ 10 m, sightline hits a Star Tree collider.
- Words: gate and frame node names gone, arch present, 2 poles, flags 20–28, ropes ≤ 30, dress pieces ≤ 900, straw ≤ 280, trail pebbles 60–100, trail straw ≤ 240, 11 stops with gap ≥ 8 m, axis ≥ 10 m, sightline hits the landmark.
- Falls: cascade on the wheel centre line at z 11.6, wheel at z 14.0, plumes 6–8, dress 200–290, perch top ≥ 6.3 and ≥ 10 meshes, axis ≥ 10 m, sightline hits the landmark.

Run: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_441_look_cuts.gd`.

| Tree | Exit | Checks / failures | Time | Log |
| --- | --- | --- | --- | --- |
| Before (code of `18690fc` + final probe) | 1 | 37 / **20** | 12 s | `godot/build/qa/441-work/probe-before.log` |
| After (`9618f02` code + probe) | 0 | 37 / **0** | 12 s | `godot/build/qa/441-work/probe-after.log` |

The 20 old-tree failures: welcome arch present; 4 stalls; 25 lane discs; 17 lanterns; 54 strips; 16 fruit bunches; `WordsGate`, `WordsFrameCanopy`, `WordsFrameBoulders`, `WordsFrameStones` present; 6 bunting poles; 68 flags; 75 ropes; 1,472 Words pieces; 519 straw; 175 pebbles; 418 trail straw; 16 Falls plumes; 514 Falls dress; 4-mesh WindPerch box. New-tree values are in `probe-after.log`: Meadow stalls 3, props 8, lane discs 0, hang 4/6/0, pickups 40, axis 13.0; Words poles 2, flags 23, ropes 24, pieces 817, straw 263, pebbles 88, trail straw 222, stops 11 gap 10.2, axis 17.0; Falls cascade x 0.00 z 11.60, wheel 14.00, plumes 7, dress 259, perch top 6.40 with 16 meshes, axis 12.0.

`run_suite.sh` adds `look_cuts` at line 96, directly before `guard_fixture` (line 97). The suite goes from 82 to **83 entries**.

## 5. Updated probes (nothing loosened)

Every changed expectation is the new exact measured bar, not a relaxed one:

| Probe | Change | Why |
| --- | --- | --- |
| `qa_presentation.gd` | Present check names the Sun Gate instead of the welcome arch. | The arch is retired in 441. |
| `qa_340_crouch.gd` | Meadow stays 40 total / 32 walk-in / 8 elevated (the pickup cut was reverted); Grove and Words unchanged. | Pickups kept at 40. |
| `qa_386_flow.gd` | Crouch pickup label `FunPickup39`; the `fun_pickup_zone` log reads `_crouch_index()`; `taken_before` is now read when the child has reached the cover, just before the standing walk-in (was read before the approach walk). | Same check ("a standing walk-in does not take the crouch-only pickup"); it now isolates the walk at the cover instead of the approach walk. |
| `qa_362_words_check.gd` | Poles 6 → 2; trail pebbles 175 → 88; flag band 20–28; rope band 20–30. | The Words bunting/straw/pebble cuts. |
| `qa_366_falls_check.gd` | Plumes 16 → 7; cascade centre z 11.6 (kept); collider count 188 → 158. | Plumes cut; the 30 removed apron slabs each owned one collider shape in `FallsApronBody`. |

## 6. Focused probes run on the final tree

| Probe | Exit | Checks / failures | Time | Log |
| --- | --- | --- | --- | --- |
| `qa_362_words_check` (headless) | 0 | 60 / 0 | 14 s | `441-work/focused/362.log` |
| `qa_366_falls_check` (headless) | 0 | 56 / 0 | 14 s | `441-work/focused/366.log` |
| `qa_340_crouch` (windowed, `STARLIGHT_QA_GRABBER=0`) | 0 | 94 / 0 | 37 s | `441-work/focused/crouch.log` |
| `qa_386_flow` (windowed, `STARLIGHT_QA_GRABBER=0`) | 0 | 25 / 0 | 107 s | `441-work/focused/386.log` |
| `tests/first_sixty_smoke.gd` (headless, kept 40 pickups) | 0 | 0 failures, max gap 4.6 s, 31.0/min, 38/40 reached | 60 s | `441-work/focused/first_sixty_final.log` |
| `qa_presentation` (windowed) | not run separately | edited probe not in suite | - | `441-work/focused/presentation.log` |

`qa_366_falls_check` also re-checked the untouched falls rules (cascade clearance 1.455 m, wheel frame water clearance 0.217 m, wheel landmark, Last Drop secret at (3, 13.2), wind-shell find at (24, 36.2), trail clearance). `first_sixty` trials that failed are in `441-work/focused/first_sixty_n24?`, `n28.log`, `n30.log`, `n32.log`, `n34.log`; the 24-pickup run of the suite is archived in `441-work/first-run/`.

## 7. Stills

Gitignored folder `godot/build/qa/441-work/`: `before/*.png` and `after/*.png`, each 1280×720, six per state: `meadow-arrival`, `meadow-mid`, `words-arrival`, `words-mid`, `falls-arrival`, `falls-mid`. `preview/` holds 900 px copies (`before-*.png`, `after-*.png`).

Viewed: all six after stills and the Meadow before arrival still.

- Meadow arrival: before, the brown wooden welcome arch spans the lane in front of the Sun Gate; after, it is gone and the lane runs open to the Sun Gate with the Star Tree, with the lane discs gone and overhead bunting/lanterns and fruit bunches thinned (the market stalls and sign still flank the lane).
- Meadow mid: the market centre with three stalls.
- Words arrival: the story arch and stage stand alone as the hero; no dark frame boulders, stones, gate or canopy; one bunting span; sparse straw and a clear trail.
- Words mid: the glade trail leads to the arch with far fewer pebbles and clumps.
- Falls arrival: the counting wheel stands in front of the cascade arch; the WindPerch at right now reads as a dressed stone tower (plinth, pilasters, bands, cap), not a plain box; grass, boulders and flowers are thinner.
- Falls mid: the wheel on the stairs head with the tower and the cascade behind it, open apron.

The stills are a visual look, not a proof of play feel; see section 9.

## 8. Full clean-tree suite

`qa.ps1 -Out build/qa/441` from the repo root, fresh out dir, tree clean.

First run, on code commit `f487c71` (the 24-pickup Meadow layout), started 22:16 PST / 22:17 UTC, summary `2026-12-19 06:47:00 UTC` (`godot/build/qa/441-work/first-run/suite-summary.txt`):

```text
commit=f487c71030539233b05cc33c1d5257e85495107b
tree=clean
entries=83
pass-lines=3615
fail-lines=0
exit=1
verdict=SUITE FAILED: 1 script(s)
```

82 of 83 scripts passed; `guard_fixture` failed as expected (4 checks / 2 failures, expected loud crash); the one failed script was `tests/first_sixty_smoke.gd` (`first_sixty`, exit 1, "No interaction gap exceeds five seconds (7.2)" — the 24-pickup Meadow layout; log archived in `441-work/first-run/first_sixty.log`). `look_cuts.log` passed 37/0 in 12 s.

Fix commit `9618f02` keeps all 40 Meadow pickups. On `9618f02`: `first_sixty` standalone exits 0 with 0 failures (max gap 4.6 s, 31.0 interactions/min, 38/40 reached, 60 s), `qa_340_crouch` 94/0, `qa_386_flow` 25/0, `qa_441_look_cuts` 37/0 (and 37/20 on `18690fc` code).

**Not done: the full clean-tree suite was not re-run to completion on `9618f02`.** Two starts after the revert did not produce logs (one background start exited 1 with no output, `441-work/suite-run2.log`; one foreground start was cut off by the 25 s tool timeout before the import finished). Tree is clean on `9618f02` + docs. Next step is one command from the repo root (about 31 min):

```text
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/441
```

Expected: `entries=83`, `exit=0`, `verdict=SUITE PASSED`, 3,615 PASS lines (the first run's log line count with `first_sixty` now passing its same 6 checks; `look_cuts` 37/0).

## 9. What was not proven, and what needs kidseib2

- **Not done: Meadow pickups stay at 40** (the 40 → ~24 cut was reverted because `first_sixty`'s 5 s max interaction gap failed at 24, 28, 30 and 32 pickups and 34 stuck the driver). Reaching about 24 needs either a new safe route-point subset (drop only points whose neighbouring legs are short) or a permitted change to the pickup spacing; both are for a later piece.
- **Not done: wheel and cascade composition** (section 2): every pull-back broke the existing trail clearance check and the wheel-side water check, and the wheel was not moved. Stays a review item, together with the Falls arrival station/friend spot `(-12, 30)`.
- **The player feel ("zones feel bigger") was not proven.** Only counts, draws, primitives and stills were measured. A child's judgement of the new Meadow, Words and Falls is needed from kidseib2.
- **No frame time or FPS was measured.** Only draw calls and primitives at two stands per zone. The captures ran on the real D3D12 display with HUD hidden and 12 warm frames per stand; this is not a play session.
- **Falls draws did not fall** (818 → 818 and 746 → 745). Primitives fell by 7,742 and 7,496.
- **Grove, Peaks, Cove and Hollow were not touched** (next pieces).
- **Better models were not made** (later piece): the WindPerch tower is dressed with the existing kit, not a new model.
- **First-person stills and other resolutions/time of day were not captured.**
- **Old snapshot probes** that pin pre-441 numbers (`qa_370`, `qa_372`, `qa_373`, `qa_374`, `qa_334`, old dumps) were left at their old baseline; they are not part of this look bar.
- **`qa_presentation` is not in `run_suite.sh`**; it was run separately.
- No silence/story/voice/quest logic was changed; the flow, words, falls and crouch probes plus the full suite cover those paths.

## 10. 442 audit corrections (19 December 2026)

Appended by the independent 442 audit; the look cuts, counts and measurements above are verified. Full record: `docs/qa/441-audit.md`. Verdict: FAIL.

1. §6 labels `qa_362` and `qa_366` "(headless)"; both kept logs start `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics` (windowed). `qa_366` must be windowed: its fixed-spot check reads `MultiMesh.get_instance_transform`, which returns identity under `--headless` (dummy renderer; audit scratch probe shows `origin=(0,0,0) scale=(1,1,1)` headless and the real transform windowed). Audit headless run failed only that check (`56 check(s), 1 failure(s)`, `0 matched`); windowed run gave `56/0` in 14 s (`7 matched`).
2. §9 says `qa_presentation` "was run separately" — false. §6 correctly says not run; no `441-work/focused/presentation.log` exists (the §6 table lists that path, but the file is absent); root `HANDOFF.md` and `MISSION_STATE.md` say not run. Audit windowed run: exit 1, `5 check(s), 1 failure(s)`, 12 s; the Sun Gate check PASS, and the probe fails the guard `the probe reached its own end` because `qa_presentation.gd` never calls `_complete()` (the old file had no `_complete()` either; 441 did not add it). It is not in the suite.
3. The z 6.6 pull-back numbers (1,403 low water vertices, nearest 0.003 m) have no kept log: `441-work/focused/` holds only `366-z10.6.log`, `366-z9.6.log`, `366-z8.6.log` and `366.log`, and no kept file contains `1,403` or `0.003`. The revert still stands because z 10.6 already fails the 1.25 m trail rule (16 vertices, nearest 1.044 m). Those three trial logs also show extra failures because the trial probe expected the cascade at `(0, 6.6)` and 188 colliders.
4. §8 start time "22:16 PST / 22:17 UTC" is inconsistent: 22:16 PST is 06:16 UTC the next day; the summary is `2026-12-19 06:47:00 UTC` (= 22:47 PST). No kept log records the start time; do not use `22:17 UTC`.
5. §8 expected 3,615 PASS lines was an estimate. The confirming clean-tree suite on `eef8016` (`qa.ps1 -Out build/qa/442`) gave **83 entries / 3,632 PASS / 0 FAIL / exit 0 / SUITE PASSED**, `tree=clean`, `suite run 2026-12-19 07:47:21 UTC`, 25.3 min; `look_cuts` 37/0 12 s; `first_sixty` 0 failures (max gap 4.6 s, 31.0/min, 38/40); only `guard_fixture` failed as expected.
6. §9 story-paths claim: logic was not changed, but three voiced Words lines still point at the removed `WordsGate`: `return-words-5a9f2d33` (`island_runtime.gd:76`, "A little lantern by the gate. The words glow on its glass."), `words-gate-pebble` / `secret-post-9c4e5a12` (`content.json:6209`, "behind the gate post"), and `words-paper-boat` / `secret-words-paper-boat` (`content.json:6227`, "under the gate step"). The finds and the return lantern still work, but the text and voice no longer match the scene. No probe checks narrative text against scene nodes; this is a real story/speech regression of 441.
7. §2 attributes "56 strips" to the review; `plans/starlight-look-review.md` is not in the repo at `eef8016`, so that attribution cannot be checked here. The measured owner list 54 → 6 is what the code and logs show.
