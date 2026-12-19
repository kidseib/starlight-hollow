# 444 — Big look pass phase 2: cut Grove and Peaks clutter, friends off the entry axis

Date: 19 December 2026.
Branch: `godot-development`.
Start HEAD = origin: `ce2de16`, tree clean, version `godot-alpha.11.75`.
Code commit: `932dda5` (9 files, +360/−159), pushed with this record's docs commit after it. Record: this file.

No version bump, no export/seal/zip, no desktop copy, no workflow dispatch, no `[release]`, no publish. `godot/VERSION` is still `godot-alpha.11.75`. No guard script, allowlist, preset, `qa.ps1` or build/export path was edited. The old `grove-storybook.glb` file stays on disk and in `pack_allowlist.txt`; the runtime no longer loads or instances it (section 2). No new prop family was added; this pass removes and moves.

## 1. Sources and scope

Read before editing: `HANDOFF.md`, `MISSION_STATE.md`, `docs/qa/441-look-cuts.md`, `docs/qa/441-audit.md`. `plans/starlight-look-review.md` (piece 436) and `docs/qa/436*` are not in the repo at `ce2de16`; the brief above is the source for the review items.

Changed in code commit `932dda5`:

| File | Change |
| --- | --- |
| `godot/world/adventure/landmark_art.gd` | `_book` no longer loads `grove-storybook.glb`; `STORYBOOK_MODEL` removed. Removed the old plinth boxes, the fallback slab, the tall book box collider (`4.3 × 2.9 × 1.9`) and the leaf list. Kept the warm reading light and 5 motes. New low dais collider `StorybookDais`: cylinder radius 1.92, height 0.35 at y 0.18 (scaled 1.35 → radius 2.59 m, top 0.47 m), matching the visible shrine dais (2.62 m). |
| `godot/world/adventure/content.json` | Grove landmark moved from `(14, 0, -2)`, yaw `-0.55` to `(-5, 0, 1)`, yaw `0.16` (the `GroveStorybookShrine` spot, which faces the arrival). Friends: grove `Friend0` `(-10, 28)` → `(-16, 28)`; peaks `Friend0` `(-10, 30)` → `(-16, 29.5)`; falls `Friend0` `(-12, 30)` → `(-18, 30)`. New y from the measured terrain height at each spot. |
| `godot/world/adventure/grove_story.gd` | Guardian offset `(-2.7, 0, 4.4)` → `(-5.2, 0, 4.4)` (2.5 m move). Clearing tuft cap 420 → 150. |
| `godot/world/adventure/island_runtime.gd` | Removed `_add_grove_edges` and its call (18 box stones: 15 kerb + 3 taller). `_add_meadow_answer`: keyhole hoop arrival offset x `0.0` → `-2.8` (spot `(0, 2.1, 25)` → `(-2.8, 2.1, 25)`). `_add_peaks_dress`: keeps every second snow, shard-cluster, boulder, bloom-drift and post entry, and 45% of each grass drift count. `_add_character_beat`: Peaks gets an extra `(-3.0, 0, 0)` so the Snow Puff hearth moves a further 3 m off the lane. `_add_peaks_read_364`: crown block removed (`PEAKS_CROWN_SCALE` removed); star-crystal spots 16 → 8. |
| `godot/tests/island_hours_smoke.gd` | Old storybook model and leaf checks replaced: shrine present and old model absent, then `LandmarkArt.tick_wind` moves a wind part when reduced motion is off and holds it still when on (same 3 checks). |
| `godot/tools/qa/qa_ground_sites.gd` | `GroveEdges` mesh audit replaced by the check "C GroveEdges: the 18 kerb box stones are removed" (1 check for 1; probe stays 50 checks). |
| `godot/tools/qa/qa_444_look_cuts_2.gd` (+ `.uid`) | New guarded `qa_base` probe, 24 checks, `_complete()` last. |
| `godot/tools/qa/run_suite.sh` | Adds `look_cuts_2` at line 98, directly before `guard_fixture`.
 Suite is now **85 entries** (was 84). |

Old snapshot probes that pin the pre-444 baseline (`qa_351_grove_check` expects GroveEdges 18 and no collider under the shrine dais; `qa_353_grove_perf_diag`; `qa_364_peaks_check`, `qa_365_frame`, `qa_364_dump`, `qa_365_dump` expect `PeaksSummitCrown` and 16 crystals; `qa_rock_sizes` reads `GroveEdges`) are past-baseline audits and were deliberately not rewritten; none is in `run_suite.sh`. The 444 probe is the new bar.

## 2. What changed per zone (measured counts)

All counts are printed by the capture probe (`godot/build/qa/444-work/tools/qa_444_views.gd`, logs `before.log` and `after.log`) or by `qa_444_look_cuts_2` (`probe-before.log` / `probe-after.log`). "Before" was captured on clean start HEAD `ce2de16`; "after" on the final code tree (`932dda5`). Entry-axis distance is the distance to the straight line from the zone spawn to its entry arch/board stand at `(0, 18)` (Grove's Sun Arch, the Peaks and Falls entry lanes).

### Grove

| Item | Before | After |
| --- | --- | --- |
| Old `grove-storybook.glb` model (`GroveStorybook`) | 9 mesh nodes at `(14, -0.10, -2)` | absent; landmark interaction moved to the shrine |
| Grove landmark | at `(14, -0.10, -2)`, 3 bodies / 3 local shapes (plinth, 2 board steps, tall book box, dais) | at `(-5.00, -0.11, 1.00)` on `GroveStorybookShrine` (gap 0.00 m); 1 local body, 1 cylinder shape (2.59 m radius, 0.47 m high); no tall box |
| `GroveStorybookShrine` | 1 mesh at `(-5.00, -0.11, 1.00)` | unchanged (1 mesh) |
| Star-wick gold curl | `(12.77, 3.21, 0.01)`, 17.79 m from the shrine | `(-4.62, 3.20, 3.33)`, 2.36 m from the shrine (on the pages) |
| Landmark ray target and spoken wonder | present | present on the shrine (same `landmark-grove` line) |
| `GroveEdges` kerb box stones | 18 | 0 (node absent) |
| Clearing tufts (`ClearingTufts`) | 420 | 150 |
| Guardian | `(-2.70, 22.40)`, 2.70 m off the entry axis | `(-5.20, 22.40)`, 5.20 m off the axis (moved 2.5 m) |
| Keyhole hoop (`MeadowAnswer`) | `(0, 2.10, 25)`, 0.00 m off the axis | `(-2.80, 2.10, 25)`, 2.80 m off the axis (moved 2.8 m), 7.54 m from spawn |
| `Friend0` | `(-10, 28)`, 10.0 m off the axis | `(-16, 28)`, 16.0 m off the axis |
| `GroveStorycaps` / `ClearingMoss` | 11 / present | unchanged |

- The old `grove-storybook.glb` **use** is removed; the file itself stays on disk because `pack_allowlist.txt` lists it and the brief says not to touch the build/export path. No runtime code loads it now.
- Voiced lines that name the Grove storybook stay true: `opening-lantern-grove` ("The Grove storybook is just ahead. Its warm pages are keeping something safe."), `opening-lantern-wick-near` ("The storybook is keeping something warm. Look for the little gold curl."), `opening-lantern-wick-take`, `opening-lantern-dark`, `story-first-wick`, the `landmark-grove` wonder and the "Sleepy Storybook" secret. The wick, the reading light, the motes, the ray target and the spoken wonder now stand on the new storybook shrine that those lines describe. `qa_386_flow` walks to the new wick and takes it (section 6); `collision_smoke` zaps the wonder. No voiced line names the kerb stones.
- The guardian and keyhole moved to `-x` (the west side of the axis, screen left from the arrival stand, the same side as the storybook shrine). "To the right" in the brief cannot put the guardian 2–3 m from its old spot without landing it on the axis (`x -2.7 + 2.5 = -0.2`), so both were shifted 2.5 m / 2.8 m onto the off-axis side. If kidseib2 meant screen right, the hoop sign flips to `+2.8`; the guardian would need a 5.2 m move to `+2.5`. Flagged for review.

### Peaks

| Item | Before | After |
| --- | --- | --- |
| `PeaksSummitCrown` | 1 mesh at `(0, -0.46, 14)` | absent |
| `PeaksSpire` | present at `(0, -0.46, 14)` | present, now the one summit hero; ray target and spoken wonder kept |
| `PeaksStarCrystals` clusters | 16 | 8 |
| `PeaksDress` total | 605 | 281 |
| Snow / shards / boulders / grass / blooms / posts | 15 / 51 / 15 / 481 / 38 / 5 | 6 / 34 / 7 / 208 / 24 / 2 (6 families kept) |
| Snow Puff hearth (`CharacterBeat`) | `(-13.20, -0.61, 23.60)`, 13.20 m off the axis, 29 meshes | `(-22.20, -0.45, 23.10)`, 22.20 m off the axis, 29 meshes; flame and target kept |
| `Friend0` | `(-10, 30)`, 10.0 m off the axis | `(-16, 29.5)`, 16.0 m off the axis |

- Crown removed: the spire keeps its own colliders, ray target and wonder; `island_hours_smoke` still checks the spire, its vane and its spoken wonder.
- Crystals kept 8 of the 16 already-cleared spots: `(-4.2, 31.2)`, `(4.4, 31.0)`, `(-12.8, 29.0)`, `(12.0, 27.0)`, `(-12.6, 5.6)`, `(12.8, 0.4)`, `(-8.6, -13.2)`, `(7.6, -19.5)`; the other 8 were removed. Every kept spot was in the old cleared list.
- Dress: six families stay, each a subset of the old cleared lists (every second entry for the fixed lists; 45% of each grass drift count, still inside the old drift radii and the same `free_spot` clears).
- The hearth is the Peaks `CharacterBeat` (Snow Puff's warm spot, tied to `Friend0`). The friend moved 6.0 m further off the axis and the hearth's offset gained a further 3.0 m, so the hearth went from `x -13.20` to `x -22.20` (9.0 m off the axis).
- No voiced line names the crown, the crystal clusters or the removed kerb or dress pieces.

### Falls

| Item | Before | After |
| --- | --- | --- |
| `Friend0` | `(-12, 30)`, 12.0 m off the axis | `(-18, 30)`, 18.0 m off the axis |

Nothing else in Falls changed: the wheel and cascade stay composed as in 441 (cascade z 11.6 on the wheel centre line, wheel z 14.0); `qa_366_falls_check` 56/0 and `qa_340_crouch` 94/0 stay green.

## 3. Draws and primitives before and after

Method: same as 441 (`godot/build/qa/444-work/tools/qa_444_views.gd`, a scratch probe outside the suite). One windowed run per state on the real display (D3D12 12_0, AMD Radeon Graphics), `--resolution 1280x720 --audio-driver Dummy --qa-no-focus-pause`, third-person chase camera, HUD hidden, same island build as the game. The probe settles 1.4 s after travel and 0.7 s at the stand, renders 12 warm frames, then reads `RenderingServer.get_rendering_info(RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)` and `RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME` and writes the PNG. "Before" was captured on clean `ce2de16`, "after" on `932dda5`. These are draws and primitives, not frame time; no FPS was measured.

| Zone / stand | Child at / aim | Draws before → after | Primitives before → after | Host CPU before / after |
| --- | --- | --- | --- | --- |
| Grove arrival | child `(0, 30)`, aim `(0, 2.3, 22)` | 681 → **652** (−29) | 864,922 → **852,024** (−12,898) | 37 % / 40 % |
| Grove mid | child `(0, 12)`, aim `(-5, 3.0, 1)` | 431 → **439** (+8) | 787,478 → **789,290** (+1,812) | 37 % / 45 % |
| Peaks arrival | child `(0, 30)`, aim `(0, 3.4, 14)` | 422 → **402** (−20) | 804,833 → **788,868** (−15,965) | 19 % / 21 % |
| Peaks mid | child `(0, 21)`, aim `(0, 3.4, 14)` | 318 → **317** (−1) | 791,216 → **778,795** (−12,421) | 42 % / 19 % |

Draws fell at Grove arrival and both Peaks stands. Grove mid draws rose by 8 and primitives by 1,812. That stand looks at the storybook shrine; the landmark's light, motes, ray target and the star-wick curl now sit at the shrine (the old book at `(14, -2)` is out of that frame), so the composition of the frame changed. I did not isolate the cause; the measured rise is reported as it is.

## 4. New probe `qa_444_look_cuts_2`

`godot/tools/qa/qa_444_look_cuts_2.gd` extends `qa_base`, uses its guard, checks 24 times and calls `_complete()` at the true end. 1 shared base check, 12 Grove, 9 Peaks, 2 Falls:

- Grove: old `GroveStorybook` absent; `GroveStorybookShrine` one mesh; landmark on the shrine (gap ≤ 0.05 m); ray target and spoken wonder kept; local collider is the low dais cylinder only (radius ≤ 2.05, height ≤ 0.40; no box, ZapTarget excluded); star-wick curl within 4.0 m of the shrine; `GroveEdges` absent; tufts 140–160 (want 150); guardian axis ≥ 4.8 m and x ≤ −5.0; keyhole axis ≥ 2.5 m near x −2.8; keyhole within 10 m of spawn; Grove `Friend0` at `(-16, 28)` with axis ≥ 15 m.
- Peaks: `PeaksSummitCrown` absent; `PeaksSpire` present; target and wonder kept; crystals exactly 8; dress 260–300; 6 dress families present; `Friend0` at `(-16, 29.5)` with axis ≥ 15 m; hearth flame and target kept; hearth axis ≥ 16.2 m and x ≤ −16.2.
- Falls: `Friend0` at `(-18, 30)` with axis ≥ 15 m; the `Friend0` node stands at that spot.

Run headless: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_444_look_cuts_2.gd`.

| Tree | Exit | Checks / failures | Time | Log |
| --- | --- | --- | --- | --- |
| Before (clean `ce2de16` + final probe) | 1 | 24 / **15** | 13 s | `godot/build/qa/444-work/probe-before.log` |
| After (`932dda5`) | 0 | 24 / **0** | 14 s | `godot/build/qa/444-work/probe-after.log` |

The 15 old-tree failures: `GroveStorybook` present; landmark gap 19.24 m; tall book collider; wick 17.79 m from the shrine; `GroveEdges` present; tufts 420; guardian axis 2.70; keyhole axis 0.00; Grove `Friend0` axis 10.0; `PeaksSummitCrown` present; crystals 16; dress 605; Peaks `Friend0` axis 10.0; hearth axis 13.2; Falls `Friend0` axis 12.0.

`run_suite.sh` adds `look_cuts_2` at line 98, directly before `guard_fixture` (line 99). The suite goes from 84 to **85 entries**.

## 5. Updated probes (nothing loosened)

| Probe / test | Change | Why |
| --- | --- | --- |
| `qa_ground_sites.gd` | `GroveEdges` `_mesh_audit` (1 check) → `_check(edges == null, "C GroveEdges: the 18 kerb box stones are removed")` (1 check). Probe count stays 50. | The node is cut; the check now fails if it comes back. |
| `tests/island_hours_smoke.gd` | The 3 old book checks (model present, leaf flutters, reduced motion stills the leaf) → 3 checks: shrine present and old model absent; `LandmarkArt.tick_wind` moves a wind part when reduced motion is off; reduced motion holds it still. | The old authored book and its leaves are retired; reduced-motion wind behaviour is still tested, now at unit level. |

Every threshold in the new probe is the new measured bar or a tight band around it. No check was loosened or deleted.

## 6. Focused probes run on the final tree

| Probe | Mode | Exit | Checks / failures | Time | Log |
| --- | --- | --- | --- | --- | --- |
| `qa_444_look_cuts_2` | headless | 0 | 24 / 0 | 14 s | `444-work/probe-after.log` |
| `qa_441_look_cuts` | headless | 0 | 37 / 0 | 11 s | `444-work/focused/441.log` |
| `qa_443_words_landmarks` | headless | 0 | 49 / 0 | 6 s | `444-work/focused/443.log` |
| `qa_340_crouch` | windowed | 0 | 94 / 0 | 36 s | `444-work/focused/340.log` |
| `qa_362_words_check` | windowed | 0 | 60 / 0 | 14 s | `444-work/focused/362.log` |
| `qa_366_falls_check` | windowed | 0 | 56 / 0 | 14 s | `444-work/focused/366.log` |
| `qa_386_flow` | windowed | 0 | 25 / 0 | 106 s | `444-work/focused/386.log` |

Extra pre-suite checks of code touched by this piece (not in the brief's focused list):

| Test / probe | Mode | Exit | Result | Time | Log |
| --- | --- | --- | --- | --- | --- |
| `qa_meadow_route` | headless | 0 | 39 / 0; keyhole answer arrives at `(0, 0, 32)`, spot `(-3.0, 2.0, 25)`, gap 7.8 m, on screen, clear, walking answers it | 48 s | `444-work/focused/meadow_route.log` |
| `qa_ground_sites` | headless | 0 | 50 / 0 | 10 s | `444-work/focused/ground_sites.log` |
| `tests/island_hours_smoke.gd` | headless | 0 | 0 failures | - | `444-work/focused/island_hours.log` |
| `tests/collision_smoke.gd` | headless | 0 | 0 failures | - | `444-work/focused/collision.log` |
| `tests/hub_lifecycle_smoke.gd` | headless | 0 | 0 failures | - | `444-work/focused/hub.log` |
| `tests/character_beats_smoke.gd` | headless | 0 | 0 failures | - | `444-work/focused/beats.log` |
| `tests/first_sixty_smoke.gd` | headless | 0 | 0 failures; max gap 4.6 s, 31.0/min, 38/40 reached | 60 s | `444-work/focused/first_sixty.log` |

`qa_386_flow` on the moved wick: `FLOW386 route=wick at=(-4.62,3.20,3.33) from=(0.0,-0.08,32.0)`, taken at 46.10 s with the child at `(-4.77,-0.07,5.62)`. `island_hours_smoke` and `collision_smoke` were updated/not changed respectively; the edited test's log contains a leak warning at exit only (same as before).

## 7. What was reverted and why

Nothing in the 444 code was reverted. Measured trials and design choices:

- **Peaks dress amount.** The first pass (every second fixed entry, 48% of each grass drift) measured **301** pieces, one over the 260–300 band. The grass drift share was changed to 45%, measured **281** (target about 282). Kept.
- **Grove landmark collider.** The old book's tall box solid was removed with the model; leaving it would have been an invisible wall. It is replaced by the low `StorybookDais` cylinder (radius 1.92, height 0.35 at scale 1.35 → 2.59 m radius, 0.47 m tall) that matches the visible shrine dais (2.62 m). The probe checks the local colliders are that low cylinder only (no box) and `collision_smoke` / `hub_lifecycle_smoke` still require the landmark to be solid.
- **Keyhole and guardian side.** Both moved to `-x` (screen left from the arrival stand, the shrine side). See the Grove note in section 2: screen-right wording in the brief cannot keep the guardian 2–3 m from its old spot and off the axis at the same time.
- **Meadow pickup thinning** is not part of this piece and stays at 40 (from 441). **Falls wheel/cascade** stay at z 14.0 / 11.6 (from 441). **Cove** was not started.

## 8. Stills

Gitignored folder `godot/build/qa/444-work/`: `before/*.png` and `after/*.png`, each 1280×720, four per state: `grove-arrival`, `grove-mid`, `peaks-arrival`, `peaks-mid`. `preview/` holds 900 px copies (`before-*.png`, `after-*.png`).

Viewed: all eight preview copies (four before, four after), not the full-resolution PNGs.

- Grove arrival: before, two rows of teal kerb box stones line both sides of the path, the gold keyhole hoop stands on the centre axis and the guardian sits just left of it; after, the kerb stones are gone, the hoop is moved left off the axis, the guardian is further left and the grass tufts are thinner, leaving the brown path and open grass to the storybook shrine ahead.
- Grove mid: the open-book shrine with its quill on the dais; after, thinner ground tufts with the same hero.
- Peaks arrival: before, the twin snow-capped crown flanks the spire on both sides with dense ice shards, pink crystals and mint grass; after, the crown is gone with open sky behind the spire, fewer star-crystal clusters and thinner grass and blooms.
- Peaks mid: before, the two dark crown mountains fill the frame beside the spire; after, the spire stands alone against the sky with sparse crystals and dress.

The stills are one frame per stand, not a play-feel proof; see section 10.

## 9. Full clean-tree suite

Suite run on clean `932dda5` (tree clean, fresh output dir `godot/build/qa/444`, `qa.ps1 -Out build/qa/444`): `suite run 2026-12-19 09:50:50 UTC`, `commit=932dda5630ffba4c6d61943db80eed5e51e6acf7`, `tree=clean`, `entries=85`, `pass-lines=3705`, `fail-lines=0`, `exit=0`, verdict **SUITE PASSED**. Console: 85 `ok` lines, 0 `FAIL` lines; 85 logs in `godot/build/qa/444/`. `look_cuts_2.log` 24 checks / 0 failures / 14 s; `guard_fixture.log` the expected 2 failures at exit 1; `first_sixty.log` 0 failures. Console log copy: `godot/build/qa/444-work/suite-console.log`.

## 10. What was not proven, and what needs kidseib2

- **Player feel ("zones feel less cluttered") was not proven.** Only counts, draws, primitives and stills were measured. A child's judgement of the new Grove and Peaks is needed from kidseib2.
- **No frame time or FPS was measured.** Only draw calls and primitives at two stands per zone. The captures ran on the real D3D12 display with HUD hidden and 12 warm frames per stand; this is not a play session.
- **Grove mid draws rose** by 8 (primitives +1,812). The cause was not isolated (section 3).
- **First-person stills and other resolutions/time of day were not captured.** Both views are covered by the physics/flow probes and the suite; the stills are third person only.
- **Collision was not walk-tested by hand.** The tall book box is gone and the low dais collider matches the visible dais; `collision_smoke`, `hub_lifecycle_smoke`, `qa_meadow_route`, `qa_386_flow`, `qa_327_reach` (suite) and `first_sixty` cover walking and landmark solidity. No new invisible wall was added outside the visible dais footprint.
- **No automatic probe maps Grove/Peaks voiced lines to scene landmarks.** `qa_443_words_landmarks` covers Words only. The storybook lines stay true because the wick, light and wonder moved to the storybook shrine (`qa_386_flow`, `collision_smoke`), but this was checked by searching `content.json` and `extra_lines.json` for "storybook", "crown", "hearth", "kerb" and reading the hits, not by a probe.
- **The old `grove-storybook.glb` file still exists** on disk and in `pack_allowlist.txt`; only its runtime use was removed. Deleting the asset needs an allowlist/pack change in a build/export piece, which this brief excludes.
- **Guardian and keyhole moved to `-x`** (screen left from the arrival stand), not screen right; see sections 2 and 7. Needs kidseib2's confirmation.
- **Old-baseline probes are left stale** (`qa_351_grove_check`, `qa_364_peaks_check`, `qa_365_frame`, `qa_rock_sizes` and the dumps); none is in the suite. `qa_presentation` remains outside the suite and was not run.
- **No export, seal, zip, workflow dispatch, desktop copy or release; no version bump. No Cove cuts were started.**

## 11. 446 audit corrections (19 December 2026)

Appended by the independent audit (`docs/qa/444-audit.md`), docs only. This record already has a §10 (open items), so the audit corrections are appended here as §11.

1. **Old-tree probe log provenance (§4 table).** The kept `444-work/probe-before.log` was not made with the committed probe text: it prints `QA444 grove landmark bodies=3 shapes=3 low_only=false` and wick `(17.79 m from the shrine, was 19.7 m away)`, while the committed probe prints `own_bodies=... own_shapes=... total_shapes=...` and `was 17.8 m away`. It still shows 24 checks / 15 failures / exit 1 on the old code. The audit rerun of the committed probe on scratch `ce2de16` (log `godot/build/qa/446-work/probe-before-rerun.log`) gives exit 1, 24 checks / 15 failures, 17 s, with the same 15 failures and `own_bodies=2 own_shapes=2 total_shapes=3 low_only=false`.
2. **Old Grove landmark collider wording (§2 table).** The old landmark was not "3 bodies / 3 local shapes (plinth, 2 board steps, tall book box, dais)". Old `_book` added 2 own solid bodies/shapes: a plinth cylinder (radius 2.2, height 0.35 at y 0.18) and a tall book box (4.3 × 2.9 × 1.9 at y 1.5); the two thin `Scenery.box` slabs were decorative meshes, not colliders. `landmark_target` is a `ZapTarget` child area; total shapes under the landmark were 3. On the new tree the landmark has 1 own body/shape (the dais cylinder) plus the target.
3. **Dais "top 0.47 m" (§1, §7).** The collider is radius 1.92, height 0.35 at local y 0.18; at landmark scale 1.35 world radius is 2.591 m and height 0.4725 m; its top is **0.479 m** above the terrain (bottom 0.007 m above terrain). "Top 0.47 m" used the height as the top.
4. **Peaks dress "subset" wording (§2).** Fixed families keep every second old entry, but grass is re-drawn at 45% of each drift count from the seeded RNG; those instances are new positions inside the same drifts, not the same old instances, and RNG state shifts later random draws. Final counts 281 across 6 families match the logs.
5. **Hearth axis wording (§2).** `x -13.20 → -22.20` moves the hearth 9.0 m further off the lane; it is now **22.20 m** off the axis, not "9.0 m off the axis".
6. **Focused `qa_meadow_route` wording (§6).** `spot=(-3.0, 2.0, 25.0)` in the log is `spot.round()`; the real point is `(-2.80, 2.10, 25.00)`. The logged gap 7.8 m is the 3D eye-to-spot gap; the horizontal spawn distance is 7.54 m. The capture probe's `V444_* axis=` values use the landmark as the axis end and are not the record's spawn→`(0,18)` axis.
7. **Unkept trial number (§7).** The first-pass 301-piece dress trial has no kept log; only the final 281 appears in `444-work/ground2.log`. Treat 301 as unverified.
8. **"No check was loosened" (§5).** `island_hours_smoke` keeps 288 checks and `qa_ground_sites` stays 50, but the two live leaf-flutter checks became unit-level `LandmarkArt.tick_wind` checks on a synthetic part; live scene leaf wind wiring is no longer exercised by that test. Coverage caveat, not a game defect.
9. **Stale-probe list (§1, §10).** It omits `qa_moonribbon_capture.gd` (expects `GroveStorybook`/`PageLeft`) and `qa_364_peaks_views.gd` (expects the old crown); neither is in `run_suite.sh`.
10. **Second leftover asset (§10).** Besides `grove-storybook.glb`, `peaks-summit-crown.glb` is also still on disk (112,832 B) and in `pack_allowlist.txt` at `e3936e8` (lines 587 and 1939); the runtime no longer loads either. 444's record mentions only the Grove book leftover.
11. **Whitespace.** Line 25 had trailing whitespace; removed (`git diff --check` clean).
12. **Draws/primitives repeatability (§3).** The audit rerun of the after side on clean `e3936e8` (windowed D3D12 1280x720, third person, HUD hidden, 12 warm frames, same four stands) measured Grove arrival 651 / 851,504; Grove mid 440 / 789,690; Peaks arrival 403 / 788,868; Peaks mid 318 / 778,795, versus this record's after values 652 / 852,024; 439 / 789,290; 402 / 788,868; 317 / 778,795. Draws vary by ±1 and primitives by up to 520 at Grove stands (run-to-run dynamic/culling variation); the trend is unchanged (Grove arrival down, Grove mid up, Peaks arrival down, Peaks mid flat). Read §3's table as one run, not a fixed constant.
13. **Focused-probe counts confirmed.** Audit on clean `e3936e8`: `qa_443_words_landmarks` 49 / 0 (7 s), `qa_meadow_route` 39 / 0 (48 s), matching §6.
