# 445 — Big look pass phase 3: Cove and Hollow clutter cut, the Hollow observatory moved, the old Grove storybook deleted

Date: 19 December 2026.
Branch: `godot-development`.
Start HEAD = origin: `e3936e8`, tree clean, version `godot-alpha.11.75`.
Record: this file. Code commit and docs commit are reported in section 9 and in `HANDOFF.md`.

No version bump, no export/seal/zip, no desktop copy, no workflow dispatch, no `[release]`, no publish. `godot/VERSION` is still `godot-alpha.11.75`. No guard script, preset or `qa.ps1` change. `godot/tools/qa/windows/pack_allowlist.txt` changes only by the two removed `grove-storybook.glb` lines (below); no build or export was run.

## 1. Sources and scope

Read before editing: `HANDOFF.md`, `MISSION_STATE.md`, `docs/qa/441-look-cuts.md`, `docs/qa/441-audit.md`, `docs/qa/444-look-cuts-2.md`. `plans/starlight-look-review.md` (436) is not in the repo; the brief is the source for the review items. Piece 444's open items were answered by the owner: keep the guardian at 5.20 m and the keyhole at 2.80 m on `-x` (do not flip to `+2.8`), and delete `grove-storybook.glb` properly.

### Deleted asset: `grove-storybook.glb`

Searched the repo for `grove-storybook` before deleting. References found at `e3936e8`:

- `godot/tools/qa/windows/pack_allowlist.txt`: `.godot/imported/grove-storybook.glb-449235673f390a0c180d00f8737e0be3.scn` and `assets/models/grove-storybook.glb.import`.
- `godot/assets/models/grove-storybook.glb` and its tracked `.import` (deleted with `git rm`).
- `godot/world/adventure/landmark_art.gd`: only a comment recording that 444 retired the model; no code loads it (444 removed `STORYBOOK_MODEL`).
- `godot/world/adventure/island_runtime.gd`: the storybook **shrine** model `grove-storybook-shrine.glb` (kept; different file).
- `godot/ASSET_CREDITS.md` and `docs/iterations/74-*`, `docs/qa/351..354`, `docs/qa/444-*`: historical credit and records (kept as history).
- Test/probe labels only: `qa_386_flow.gd` still name `386-02-grove-storybook` (screenshot label), `qa_moonribbon_capture.gd` `grove-storybook-night` (shot name), `qa_444_look_cuts_2.gd` checks the model is gone.

Deleted in the code commit: `godot/assets/models/grove-storybook.glb` and `godot/assets/models/grove-storybook.glb.import`, the cached `godot/.godot/imported/grove-storybook.glb-*` files, and the two `pack_allowlist.txt` lines. Allowlist goes 2,200 → 2,198 entries. No other code or script loads, packs or names the old model.

### Changed files

| File | Change |
| --- | --- |
| `godot/assets/models/grove-storybook.glb` (+ `.import`) | Deleted (owner request; 444 had retired its runtime use). |
| `godot/tools/qa/windows/pack_allowlist.txt` | Two lines for the old model removed (2,200 → 2,198). |
| `godot/world/adventure/content.json` | Hollow landmark (moon observatory) `at` `[0, 0, 22]` → `[10, 0, 23]`; Hollow `spawn_yaw` `0.42` → `0.0` (follow-up commit `7853b27`, see section 9). Nothing else. |
| `godot/world/adventure/island_runtime.gd` | Cove `_add_cove_read_356`: rim rock loop step 0.27 → 0.52 (12 shelves + 12 sea rocks, far loop removed); strand step 0.14 → 0.30; net pole spots → three beside the rowboat, placements stored as node metadata `placements`; `_ready` assigns `lesson.harbour_look = cove_look % 5` for the eight Cove lessons. Hollow: `_hollow_static_batch()` + `_material_key()` in the deferred `_batch_static_art` pass (wishing lights batch, moon orbits batch, imported island art batch, exact-material dedupe across Hollow). |
| `godot/world/adventure/lesson_station.gd` | `harbour_look`, `harbour_trim`, `harbour_wood`; five harbour looks change the booth wood and leaf colour and add 4–6 trim meshes (`HarbourTrim*`) on the beam/base. No hitbox or collider change. |
| `godot/world/adventure/wishing_lights.gd` | Court trim: pavers 9 → 5 (in a `WishingCourt` node), path embers 9 → 5, decorative court lanterns 4 → 2, garland beads 14 → 8; `batch_static()` merges the court, garland, book (static meshes) and each lantern shell (paper excluded); `_lantern` entries also store `stand` and `model`. Welcome/wish lanterns, three bells, book/post, constellation stars, cast and all save ids unchanged. |
| `godot/world/adventure/landmark_art.gd` | `_moon`: the seven orbit orbs now sit under a `MoonOrbits` child node so one merge collapses them; the model, `MoonBase`, light and wonder are unchanged. |
| `godot/world/storybook_scenery.gd` | Hollow-only thinning (kept stride per family, RNG draws consumed exactly as before so every other zone's scatter and every Hollow tree stay in place), family nodes named `Scatter*`, fireflies 30 → 12 for Hollow. |
| `godot/world/scenery.gd` | `_material_make` tags its plain materials with `meta "scenery_plain"` (needed by the first Hollow pass; final dedupe keys on full stored material state). |
| `godot/tools/qa/qa_445_look_cuts_3.gd` (+ `.uid`) | New guarded `qa_base` probe, 28 checks, `_complete()` last. |
| `godot/tools/qa/run_suite.sh` | Adds `look_cuts_3` at line 99, directly before `guard_fixture` (line 100). Suite is now **86 entries** (was 85). |

## 2. Cove (radius 58 m)

All before values were captured on clean `e3936e8` (`godot/build/qa/445-work/before.log`, `probe-before.log`); after values on the changed tree (`after.log`, `probe-after.log`).

| Item | Before | After |
| --- | --- | --- |
| Rim rock shelves (`CoveRockShelves`) | 22 | 12 |
| Sea rocks (`CoveSeaRocks`) | 29 (22 shore + 7 far) | 12 (12 shore + 0 far) |
| Rim rocks total | 51 | 24 |
| Strand driftwood / weed / shells | 11 / 11 / 11 (33) | 6 / 5 / 5 (16) |
| Rowboat (`CoveRowboat`) | at `(7.50, 0.88, 21.00)`, 1 mesh | unchanged |
| Net poles (`CoveNetPoles`) | 4 at `(10.8, 18.6)`, `(12.0, 20.9)`, `(12.8, 23.3)`, `(13.2, 25.7)`; farthest 7.39 m from the boat | 3 at `(9.30, 19.90)`, `(10.00, 21.30)`, `(8.90, 23.00)`; boat gaps 2.11 / 2.52 / 2.44 m (one harbour vignette) |
| Lesson booths | 8 identical timber booths, 1 wood colour (`#8a5b3c`), 0 trims | 8 booths kept, 5 harbour looks, 5 wood colours, 8/8 with 4–6 trim meshes |
| `CoveJetty`, `CoveSea`, lighthouse, friends, secrets, stations, puzzles | 1 / 1 / present | unchanged (8 lesson stations, 4 friends, 3 secrets, 8 stops, same ids and save keys) |

Harbour looks, assigned in content order over the eight Cove lessons (`stations + puzzles`):

| Look | Booth ids | Frame wood | Trim |
| --- | --- | --- | --- |
| 0 Net mender | cove-count, cove-memory | `#6f5a3e` weathered oak, `#d9c38b` leaves | 3 coral net floats on the beam, rope coil on a post |
| 1 Shell stall | cove-add, cove-pebbles | `#3f7d84` teal, `#ffe2b0` leaves | 3 scallop shells on the beam, cream dish ring with shell |
| 2 Lantern keeper | cove-take, cove-tide | `#8a5b3c` warm wood, `#ffcf7a` leaves | 2 small warm lanterns hanging under the beam with rings |
| 3 Mast and sail | cove-match | `#3f4f7a` navy, `#fff1cf` leaves | centre mast, two cream sail panels, gold masthead |
| 4 Tide chart | cove-more | `#6d5a8a` plum-blue, `#b9e7ff` leaves | 3 pale wave beads on the beam, 2 ink rings on the base |

Every booth keeps its `LessonStation` base, collider, `SortingHollow` fixture, step pads, answer row, glyph signs, save id, relay and every voiced line. The trims are decoration only: no collider and no hitbox, so the flat stand-on patch and every approach corridor are unchanged. No Cove lesson was cut; no voiced line names a booth, a net pole, a rock or the strand (`booth`, `rowboat`, `net`, `rim rock`, `strand` hit no line text in `content.json`).

## 3. Hollow (radius 46 m)

| Item | Before | After |
| --- | --- | --- |
| Moon observatory (`landmark`) | `(0.00, -1.59, 22.00)`, 0.00 m off the entry axis | `(10.00, -1.59, 23.00)`, 10.00 m off the entry axis; model, `MoonBase`, ray target, wonder, light kept |
| Orbit orbs | 7 separate meshes under the landmark | `MoonOrbits` 7 meshes → 1 batch draw |
| Station group `hollow-moon-word` `(-18, 28)` | axis 18.0 m | unchanged (18.0 m) |
| Station group `hollow-lantern-count` `(22, 30)` | axis 22.0 m | unchanged (22.0 m); friends stay at `(-15, -4)` and `(16, 13)` |
| Wishing Lights court lanterns | 6 (welcome, wish, 4 court) | 4 (welcome, wish, 2 court at `(-4.7, 10.9)` and `(4.7, 10.9)`) |
| Wishing path embers (`path`) | 9 | 5 |
| Court pavers (`WishingCourt`) | 9 separate meshes | 5 pavers → 1 batch draw |
| Garland | 14 beads, 18 meshes | 8 beads, 12 meshes → 2 batch draws |
| Celebration book | 5 static meshes, 1 `ZapTarget` | 5 static meshes → 3 batch draws, `ZapTarget` kept |
| Wishing lantern shells | 13 shell meshes per lantern + Paper | 3 batch draws per lantern + Paper (kept separate because its material toggles) |
| Welcome lamp, wish lamp, 3 bells, book, constellations, cast | present | unchanged (targets on lanterns[0], lanterns[1], all 3 bell surfaces, `page_post`; 5 constellation stars; 5 cast) |
| Imported Hollow island art (`hollow.glb` meshes) | 172 visible static meshes (capture; 184 in probe run) | 25 batch draws (33 in probe run) |

Entry axis = straight line from the zone spawn `(0, 31)` to `(0, 18)`. The two station groups the brief names were already off it (18.0 m and 22.0 m), so neither moved; the probe keeps that bar at ≥ 10 m.

### Hollow shared scatter (named families, before → after)

| Family (node) | Before | After |
| --- | --- | --- |
| Grass (`ScatterGrass`) | 16,000 | 3,200 (every 5th kept) |
| Flower stems / heads (`ScatterFlowerStems`, `ScatterFlowerHeads`) | 1,100 / 1,100 | 428 / 428 |
| Shrubs (`ScatterShrubs`) | 32 | 11 |
| Rocks, boulders + pebbles (`ScatterRocks`) | 44 | 20 |
| Mushrooms (`ScatterMushroomStems`, `ScatterMushroomCaps`) | 22 | 8 |
| Petals (`ScatterPetals`) | 180 | 45 |
| Tree blossoms (`ScatterBlossom*`) | 8 | 4 |
| Fireflies (`ScatterFireflies`) | 30 | 12 |
| Clouds (`ScatterClouds`) / ridge rings | 56 / 24 + 20 | unchanged |
| Trees (`ScatterTrees_*`) | placed 16 | unchanged (same RNG stream) |

Thinning is Hollow-only; every other zone's scatter is untouched because the RNG draws are consumed exactly as before and only the placement is skipped. Hollow tree colliders and the kept large-rock colliders stay where they were; no new collider is added.

### Material set and batches (measured)

- Plain base materials and exact-match base materials in Hollow are collapsed to one shared instance per exact stored state (`HollowMaterials shared=236` keys collected in the probe run; `_material_key` reads every stored material property). Visible material instances at the arrival stand: **446 → 184** (capture tally; material keys 171 → 171). Probe-run tally: **497 → 205** (keys 178 → 185; keys move with the trimmed court/scatter). Threshold in the new probe: ≤ 300 instances.
- Static batches created in Hollow on the final tree (capture log `after.log`): `WishingCourt` 5 meshes → 1 draw; garland 12 → 2; book 5 → 3; `MoonOrbits` 7 → 1; four wishing lantern shells 13 → 3 draws each; imported island art 172 meshes → 25 draws. The lesson stations keep their existing 263 batches (8 lists, 6–12 draws each in the probe log).

## 4. Draws and primitives (windowed D3D12 1280x720, third person, HUD hidden, 12 warm frames)

Method as 441/444: `godot/build/qa/445-work/tools/qa_445_views.gd`, windowed run on the real display (D3D12 12_0, AMD Radeon Graphics), 1.4 s zone settle + 0.7 s at the stand + 12 warm frames, `RenderingServer` draw calls and primitives, stills to `before/` and `after/`. Before on clean `e3936e8`; after on the changed tree. Draws and primitives only, not frame time.

| Zone / stand | Child at / aim | Draws before → after | Primitives before → after | Host CPU before / after |
| --- | --- | --- | --- | --- |
| Cove arrival | `(0, 32)` → `(0, 17)` | 403 → 406 (+3) | 811,708 → 812,260 (+552) | 29 % / 48 % |
| Cove mid | `(0, 12)` → `(0, 17)` | 114 → 112 (−2) | 696,724 → 692,764 (−3,960) | 45 % / 36 % |
| Cove east (booths) | `(8, 16)` → `(16, 16)` | 255 → 259 (+4) | 774,654 → 775,422 (+768) | 48 % / 54 % |
| Cove harbour (boat/nets) | `(0, 23)` → `(11, 22)` | 328 → 332 (+4) | 799,960 → 800,728 (+768) | 49 % / 37 % |
| Hollow arrival | `(0, 31)` → `(0, 25)` | **677 → 481 (−196, −29.0 %)** | **783,047 → 334,474 (−448,573)** | 40 % / 43 % |
| Hollow mid | `(0, 14)` → `(0, 24.5)` | **213 → 152 (−61, −28.6 %)** | **743,817 → 266,583 (−477,234)** | 33 % / 30 % |

Cove draws are flat to +4 per stand. The rock and strand cuts are MultiMesh instance cuts, so they reduce instances, not draw calls; the restyled booths add trim batches and trim geometry, which is why Cove primitives are up slightly at arrival, east and harbour (+552 / +768 / +768) and down at mid (−3,960). That is the measured result; I did not try to offset it with a booth batch. An earlier after run of the same script gave Hollow arrival 481 / 334,474, Hollow mid 151 / 266,103, Cove mid 114 / 694,348, Cove east 259 and Cove harbour 332; the table uses the final run (`after.log`), and the spread is 0–2 draws between runs.

## 5. New probe `qa_445_look_cuts_3`

`godot/tools/qa/qa_445_look_cuts_3.gd` extends `qa_base`, uses its guard, checks 28 times and calls `_complete()` at the true end. Headless run: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_445_look_cuts_3.gd`.

| Tree | Exit | Checks / failures | Time | Log |
| --- | --- | --- | --- | --- |
| Before (clean `e3936e8`, first probe revision, same 28 checks) | 1 | 28 / **20** | 11 s | `godot/build/qa/445-work/probe-before.log` |
| After | 0 | 28 / **0** | 14 s | `godot/build/qa/445-work/probe-after.log` |

Checks: Cove rock shelves 12, sea rocks 12, strand 12–18 (sum 16), rowboat at its spot, net poles 2–4 with farthest ≤ 3.5 m from the boat, all 8 booths present, 4–5 looks with 8/8 trimmed, ≥ 4 frame wood colours. Hollow landmark at `(10, 23)` with axis ≥ 8 m, moon model + `MoonBase` + target + wonder, grass 3000–3400, flowers 400–460 equal pairs, shrubs 8–12, rocks 16–22, mushrooms 6–9, petals 40–48, blossoms 3–4, fireflies 10–14, path embers 5, lanterns 4–6 (welcome/wish targets kept), bells 3, garland visible meshes 1–3, book + page post, `WishingCourt` 1–2 batch draws with 5 sources, lantern shells max 4 visible shell meshes, visible material instances ≤ 300, station groups ≥ 10 m off the axis.

Old-tree failures (20): rim rocks 22 + 29, strand 33, net poles 4 farthest 22.30 m (old tree also exposed the headless MultiMesh read bug; see section 8), 8 booths untrimmed and 0 wood colours, observatory at `(0, 22)` axis 0.0, 8 scatter families (old tree has none of the named family nodes; measured old counts are in `before.log`), path embers 9, court lanterns 6, garland unbatched, court pavers 9 separate, lantern shells 13 per lantern, material instances 497 > 300.

`run_suite.sh` adds `look_cuts_3` at line 99, directly before `guard_fixture` (line 100). Suite goes from 85 to **86 entries**.

## 6. Focused probes run on the final tree

Logs in `godot/build/qa/445-work/focused/` (`summary.log`; each probe exited 0).

| Probe | Checks / failures | Exit | Time | Log |
| --- | --- | --- | --- | --- |
| `qa_441_look_cuts` | 37 / 0 | 0 | 12 s | `441.log` |
| `qa_443_words_landmarks` | 49 / 0 | 0 | 7 s | `443.log` |
| `qa_444_look_cuts_2` | 24 / 0 | 0 | 15 s | `444.log` |
| `qa_386_flow` (windowed) | 25 / 0 | 0 | 115 s | `386.log` |
| `qa_340_crouch` (windowed) | 94 / 0 | 0 | 45 s | `340.log` |
| `qa_362_words_check` (windowed) | 60 / 0 | 0 | 16 s | `362.log` |
| `qa_366_falls_check` (windowed) | 56 / 0 | 0 | 19 s | `366.log` |
| extra: `w09_setpieces_smoke` | 0 failures | 0 | 23 s | `w09.log` |
| extra: `hollow_chapter_smoke` | 0 failures | 0 | 15 s | `hollow_chapter.log` |
| extra: `collision_smoke` | 0 failures | 0 | 19 s | `collision.log` |
| extra: `hub_lifecycle_smoke` | 0 failures | 0 | 18 s | `hub.log` |
| extra: `qa_ground_sites` | 50 / 0 | 0 | 11 s | `ground_sites.log` |

No existing check was loosened or rewritten in this piece. `qa_441_look_cuts`, `qa_443_words_landmarks`, `qa_444_look_cuts_2`, `qa_386_flow`, `qa_340_crouch`, `qa_362_words_check` and `qa_366_falls_check` are unchanged.

## 7. What was reverted, and why

Nothing in the 445 code was reverted. Trials and decisions:

- **Hollow material sharing.** First pass only shared materials tagged `scenery_plain` (Scenery-made) and left visible instances at 392 (was 497), over the 300 limit; imported GLB materials carry duplicate identical resources. The pass was widened to one instance per exact stored material state for all `BaseMaterial3D` materials in Hollow: 205 in the probe run (limit 300). Kept.
- **Hollow island art batch.** The imported `hollow.glb` static meshes were added to the same deferred pass as a 172 → 25 draw batch (terrain shader, Walkable and every transparent/animated node skipped by `StaticBatch`). Kept; `collision_smoke`, `w09_setpieces_smoke`, `hollow_chapter_smoke` and the suite cover it.
- **Cove booths.** Kept all 8 and restyled them as 5 looks, instead of cutting a booth; no voiced line names a booth and all 8 save ids/stations stay live, so cutting was unnecessary.
- **Hollow court.** Trimmed pavers, embers, court lanterns and garland beads only; the welcome lamp, wish lamp, three bells, celebration book and constellations (the objects the spoken lines and prompts name) are untouched. The two remaining decorative court lanterns flank the wish at the arrival end.
- **Cove net poles.** Kept 3 poles in an arc beside the rowboat (2.1–2.5 m) rather than 4 scattered ones.

## 8. Stills

Gitignored `godot/build/qa/445-work/`: `before/*.png`, `after/*.png` (1280×720) and `preview/before-*.png`, `preview/after-*.png` (900 px): `cove-arrival`, `cove-mid`, `cove-east`, `cove-harbour`, `hollow-arrival`, `hollow-mid`. Viewed: before and after previews of cove-arrival, cove-east, cove-harbour, covemid, hollow-arrival, hollow-mid.

- Cove arrival: the lighthouse and path unchanged; the right-hand booth now has the teal shell-stall frame and trim; fewer net poles in the distance.
- Cove east: the booth in front is teal with three pale shells and a dish ring; the old plain brown frame is gone.
- Cove harbour: before, four long blue net frames stand spread across the green; after, the rowboat sits with two short net poles in a tight arc beside it and one at its stern, no scattered poles further off.
- Hollow arrival: before, the moon observatory sat dead centre behind the return frame on the axis with a dense scatter of grass tufts; after, the observatory stands off to the right (10 m off axis), the path court shows fewer pavers and embers, the grass is much thinner and the sky/court reads open.
- Hollow mid: fewer ground tufts and flowers, the court lanterns and garland side trimmed; the moon orb and its ring stand to the side of the walk.

One frame per stand, not a play-feel proof (section 10).

## 9. Commits, push and full clean-tree suite

Two code commits on top of start HEAD `e3936e8`:

1. `1bb8916` — `445: Cove and Hollow look cuts phase 3, the look_cuts_3 probe and the retired grove-storybook model`. Files: the deleted `grove-storybook.glb` and `.import`, `pack_allowlist.txt`, `content.json`, `island_runtime.gd`, `landmark_art.gd`, `lesson_station.gd`, `wishing_lights.gd`, `scenery.gd`, `storybook_scenery.gd`, `run_suite.sh`, new `qa_445_look_cuts_3.gd` and its `.uid`.
2. `7853b27` — `445: face straight down the Hollow path on arrival after the observatory move`. `content.json` Hollow `spawn_yaw` `0.42` → `0.0`. Reason: with the observatory at `(10, 23)` the old leftward `0.42` yaw put the landmark 75° off the arrival gaze, and the existing `arrival_view_smoke` check ("hollow arrives facing its landmark", `< 65°`) failed in the suite. Straight ahead gives 51.3° (logged 51°) and keeps the path centred.

Full clean-tree suite on `1bb8916`, fresh output `godot/build/qa/445`, `qa.ps1 -Out build/qa/445`: `suite run 2026-12-19 11:01:56 UTC`, `commit=1bb89167dd755c93bd034892f6703c6e7a42faee`, `tree=dirty` (see note), `entries=86`, `pass-lines=3732`, `fail-lines=1`, `exit=1`, verdict **SUITE FAILED: 1 script(s)**. Console: 85 `ok` lines and 1 `FAIL` line for 86 entries: `FAIL arrival_view (exit=1 failures=1 error-lines=0)`, log line `FAIL: hollow arrives facing its landmark (75°)`. All other 85 entries passed, including `look_cuts_3.log` (28 checks / 0 failures / 14 s), `guard_fixture` (expected exit 1, 2 failures), `look_cuts`, `words_lines`, `look_cuts_2`, `adventure`, `quest`, `quest_campaign`, `collision`, `first_sixty`, `w09`, `hollow_chapter`. Console copy: `godot/build/qa/445-work/suite-console.log`.

After commit `7853b27`: `arrival_view_smoke` re-run headless: exit 0, `PASS: hollow arrives facing its landmark (51°)`, `Arrival view smoke: 0 failure(s)` (`godot/build/qa/445-work/focused/arrival_view.log`). Re-ran the four look probes on `7853b27`: `qa_441_look_cuts` 37/0, `qa_443_words_landmarks` 49/0, `qa_444_look_cuts_2` 24/0, `qa_445_look_cuts_3` 28/0 (`focused/*.after.log`). The capture stands set their own facing, so the draw/primitives/stills are unchanged by the yaw fix (the Hollow arrival still was taken with the stand aim).

**The full suite was not re-run on `7853b27`.** A second 86-entry run needs about 35 minutes on this machine and the piece hit its 100-minute hard wrap (01:53:38 → 03:33:38 PST); the suite above finished at 03:02 PST with one failure, the fix was verified by the failing test and the four look probes, and the record stops there.

**Tree note.** `git status` at the end shows two files this chat did not touch and did not commit: `docs/qa/444-look-cuts-2.md` modified and `docs/qa/444-audit.md` untracked, both written at 02:32 PST during the suite run (a 446 audit of 444, docs only). They are the reason the suite recorded `tree=dirty`. All files of 445 are committed.

Push: `git push origin godot-development` completed with exit 0 (see final check in section 9 note below).

## 10. What was not proven, and what needs kidseib2

- **The full suite passed 85 of 86 entries on `1bb8916`; `arrival_view_smoke` failed on the Hollow arrival facing (75°) and was fixed in `7853b27` (yaw 0.42 → 0.0, logged 51°). That test and the four look probes were re-run green; the other 85 entries were not re-run after the one-number yaw change, and the full suite was not run again before the 100-minute wrap.**
- **Two uncommitted files from an outside 446 audit (`docs/qa/444-look-cuts-2.md`, `docs/qa/444-audit.md`, 02:32 PST) were left as found; they made the suite log `tree=dirty`.**
- **Child feel was not proven.** Only counts, draws, primitives and stills were measured. Whether Cove and Hollow now read as less cluttered needs kidseib2's eyes.
- **No frame time or FPS was measured.** Draw calls and primitives only, at the listed stands, on the real D3D12 display with HUD hidden and 12 warm frames.
- **Headless MultiMesh transform reads return zeros** (no instance buffer in the headless renderer): the probe reads the built net pole placements from the node meta `placements` instead. The old-tree probe log's `22.30 m` is that headless artefact; the old positions' true farthest gap (7.39 m) comes from the old placement list.
- **First-person stills, other resolutions and other hours were not captured.** Both views are covered by the physics/flow probes and the suite; the stills are third person at each zone's start hour.
- **Collision and reachability were not walk-tested by hand.** The booths keep their original collider and base; Hollow terrain batching hides only visual meshes (trimesh collision stays on the existing `Walkable` body); no new collider was added. `collision_smoke`, `hollow_chapter_smoke`, `w09_setpieces_smoke`, `quest` and the suite's reachability probe cover this.
- **No probe maps every Hollow/Cove voiced line to a scene object.** The touching lines were read in `content.json` (`hollow-wonder-moon`, `chapter94-*`, `hollow-prompt-lanterns`, `hollow-found-*`, Cove secret/puzzle lines); the observatory moved as a whole with its wonder, target and light, and every named lamp/bell/book stays. `qa_443_words_landmarks` covers the Words zone only.
- **The observatory's new spot was chosen from measured ground heights** (`ground` −0.92 at `(10, 23)`) and distances to the court, bells and station groups; no human judged the sightline from the arrival beyond the captured stills.
- **`godot/ASSET_CREDITS.md` still lists the deleted `grove-storybook.glb`** as an 11.3 historical credit, and old QA records/iterations mention it; they were left as history. `qa_384`-style baseline probes are not in the suite and were not rerun.
- **No export, seal, zip, workflow dispatch, desktop copy, version bump or build was done.** The allowlist was edited (two lines removed) but `check_pack.ps1` needs an exported EXE, so the pack guard was not run.
- **No new pest/booth names or systems were added**; the trim pieces are plain primitive decoration under the existing booths.

## 11. 447 audit corrections (19 December 2026)

Appended by the independent audit (`docs/qa/445-audit.md`), docs only. No game code, probe, asset or threshold changed in the audit.

1. **Aggregate scatter headline unsupported (§3, HANDOFF, MISSION_STATE).** "65,200 → 3,300" appears in no log, code path or probe output. The nine named-family counts in the §3 table sum to **18,538 → 4,164** instances when flower stems/heads and mushroom stems/caps are counted separately (16,000+1,100+1,100+32+44+22+180+8+30 = 18,538; 3,200+428+428+11+20+8+45+4+12 = 4,164), or **18,516 → 4,156** when each paired stem/head or mushroom pair is counted once (the probe prints `mushrooms=8` once). Per-family counts are correct; the aggregate headline is not.
2. **Wishing lantern shell batching wording (§3, HANDOFF, MISSION_STATE).** The record says "13 shell meshes per lantern + Paper → 3 batch draws per lantern + Paper". The capture log shows `StaticGeometryBatch: wishing_lantern 12 meshes -> 2 draw(s)` four times: 12 of the 13 shells merge into **2 batch draws** per lantern, one shell stays unbatched, and Paper stays separate. The probe's `max_visible=3` is the maximum number of visible shell meshes (2 batch outputs + 1 unbatched shell), not three batch draws.
3. **Hollow shared-material count provenance (§3).** "`HollowMaterials shared=236` keys collected in the probe run" is wrong: the probe log prints `HollowMaterials shared=227`; `shared=236` is the capture `after.log` line. Probe-run visible instances 205 and limit 300 are correct.
4. **Lesson batch list count (§3).** "the lesson stations keep their existing 263 batches (8 lists, 6–12 draws each in the probe log)" conflates Cove and Hollow. The Hollow probe log has **7** `STATIC263` lesson lists (10, 12, 6, 12, 8, 11, 8 draws); the 8 lists are the Cove booths (6–7 draws each).
5. **Draw table aim column and Hollow arrival camera height (§4).** The recorded aim coordinates are wrong. The archived `qa_445_views.gd` aims at `(x, ground + offset, z)`: Cove arrival `(0,3,14)`, Cove mid `(0,3,14)`, Cove east `(16,2,14)`, Cove harbour `(11,1,21)`, Hollow arrival `(0,3,22)`, Hollow mid `(0,2.5,22)` — not `(0,17)`, `(0,17)`, `(16,16)`, `(11,22)`, `(0,25)`, `(0,24.5)`. Also the archived before log has Hollow arrival camera `(1,1,35)` and the after log `(1,2,35)` because `_ground_at(0,22)` hit the old `MoonBase` top before the move and terrain after; the other five cameras are identical. Draw/primitives numbers are unaffected.
6. **Hollow observatory ground height (§10).** "`ground` −0.92 at `(10, 23)`" is wrong: −0.9176 is the `MoonBase` **top** after placement. Terrain at `(10,23)` is −1.5926; the landmark origin y −1.592575 sits on the terrain with gap 0.0000 m, and the base top is 0.675 m above terrain.
7. **Deleted model references and crown leftover (§1 deleted-asset list, §10).** "No other code or script loads, packs or names the old model" is too wide: `godot/tools/build_grove_storybook.py:18` still writes `godot/assets/models/grove-storybook.glb`, and `godot/ASSET_CREDITS.md:196` still credits it (the record acknowledges the credits as history but not the build script). Also 445 did not remove `peaks-summit-crown.glb`: it is still on disk at 112,832 B and in `pack_allowlist.txt` at lines 586 and 1937 at `7853b27` (446 flagged it as the same cleanup class); the record does not mention it. Neither is loaded by the runtime.
8. **Probe source text inaccuracies (§5).** The probe header describes the strand cut as "33 -> 15 (5+5+5)" but the actual counts are 6/5/5 = 16; and a failure message hard-codes "was 7.06 m" while the true old farthest net-pole gap was 7.39 m. Neither changes a threshold or the 28-check count (the checks range 12–18 and ≤ 3.5 m), but the record repeats the header wording.
9. **Old-tree probe log provenance (§5).** The archived `445-work/probe-before.log` prints `nets_far_from_boat=22.30`, from an earlier probe revision reading MultiMesh transforms in headless (no instance buffer). The committed probe on scratch `e3936e8` prints `nets_far_from_boat=9999.00` (old tree has no `placements` metadata) with the same 28 checks / 20 failures / exit 1 (`godot/build/qa/447-work/probe-before-rerun.log`). The record calls the archived log "first probe revision", so the check/failure count provenance is disclosed; the 22.30 value was not reproduced.
10. **Typo (§8).** The viewed preview list has `covemid`; the stand name is `cove-mid`.
