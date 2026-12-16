# 351 — Zone read survey and Grove fix

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD: `1ba5ffe` (clean, origin equal), version `godot-alpha.11.67`.  
Commits: `1bee9f0` (Grove art, builder, probes, credits and licence rows),
`5070146` (ground-sites audit of the new Grove art), `b3ec1d2` (survey, fix and
perf record) plus the suite/checkpoint update commit on top.  
No version bump, export or seal folder touched. Art, layout, dressing, QA tools
and record docs only.

> **353 correction (16 December 2026).** The 352 audit and the 353 fix pass
> corrected three things in this record: the shared random stream re-rolled the
> Grove's random trees (16 of 20 tree colliders), both ridge rings and all 56
> clouds, which this record did not list — 353 restored them to their `1ba5ffe`
> places (`docs/qa/353-grove-fix.md`); pickup 15 sat 0.25 m from a re-rolled
> trunk and is now clear; and the original perf verdict below was not
> reproduced by the 352 audit, whose matched quad read about 6% slower mean
> frame time after 351. The 353 record has the corrected matched runs and
> plain numbers. The two wording errors below (first-suite commit and trail
> ribbon width) are corrected in place.

## 1. How the survey was done

`godot/tools/qa/qa_351_zone_reads.gd` put the child at a fixed third-person
main-line stand for nine places and saved a 1280×720 still for each (19 checks,
0 failures; log in `godot/build/qa/351-zone-reads/qa_351_zone_reads.log`):

| Still | Place | Stand | Look at | Draws | Prims before |
| --- | --- | --- | --- | ---: | ---: |
| `351-01-meadow` | Meadow hub | `(0, -1, 28)` | `(0, 2, 0)` | 955 | 1,127,771 |
| `351-02-market` | Meadow market | `(6, -1, 6)` | `(9, 0, 5)` | 237 | 632,913 |
| `351-03-grove` | Letterleaf Grove | `(0, 0, 30)` | `(0, 2, 0)` | 671 | 862,760 |
| `351-04-peaks` | Peaks | `(0, -1, 30)` | `(0, 10, 14)` | 421 | 803,437 |
| `351-05-words` | Words | `(0, 0, 30)` | `(0, 3, 14)` | 562 | 851,325 |
| `351-06-cove` | Cove | `(0, 1, 30)` | `(0, 9, 14)` | 389 | 799,937 |
| `351-07-falls` | Falls | `(0, 0, 30)` | `(0, 6, 14)` | 817 | 906,149 |
| `351-08-bridge` | Pond bridge (Meadow) | `(-7, -1, 15)` | `(-18, 1, 2)` | 307 | 751,173 |
| `351-09-far-gate` | Far gate (Meadow) | `(-22, -1, -3)` | `(-18, 4, 2)` | 951 | 1,218,045 |

All nine stills were opened and read, then the Grove was read again after the
fix (`godot/build/qa/351-zone-reads-after/`, same log name) and the new
`351-03-grove` still was opened. The survey is a hand read of the pictures: no
numeric score was invented for it.

## 2. Ranked reads, weakest first

1. **Letterleaf Grove — weakest.** Bright generic green field, broad brown
   trails, pale cream block stones reused from the common edge kit, ordinary
   common trees and flower scatter; the strongest thing on the line is the gold
   keyhole/puzzle frame, not a Grove landmark. The only Grove landmark sat
   off-line at `(14, -2)` and was hidden from the arrival.
2. **Cove.** Clear, unique white lighthouse centred on the line makes it a
   place, but the pale sand field around it is wide and sparse, and the
   blue-violet frames repeat the project's generic frame look.
3. **Words.** Dusk rose palette, coral bushes, the timber gate, stage and
   bunting give it its own dusk character; quieter mid-ground behind the gate.
4. **Peaks.** Tall slate spire with green roof and lit window, pink crystals
   and starry sky give a strong, unique silhouette and colour key.
5. **Falls.** Misty teal air, pale slabs and bridge, counting wheel and mill
   frame read as a working falls; the dress is a little busy beside the path.
6. **Meadow hub.** Welcome arch and sun emblem, Star Tree, tents, bench and bee
   skep and busy flowers read as a warm home hub.
7. **Market.** Striped stalls and awnings, cloth skirts, produce trays, blue
   pavilion, bunting and a worn earth lane clearly read as a market.
8. **Pond bridge.** Lit post pair, flags, pale bridge and far gate frame the
   crossing well, with a busy foreground.
9. **Far gate.** The far-bank view layers lamp posts, banner, crest mast,
   flags and orb with the Star Tree and pond behind; the most authored view.

**Same place with different props.** Grove was the clearest case: it read as
the same generic green field as Cove's open ground, and as the shared ground
scatter (grass, flowers, tiny red-cap mushrooms, petals, common trees) used in
every zone, only with different frames on it. Meadow and the market share
timber, cream and cloth props, but the stalls and awnings give the market its
own silhouette; bridge and far gate deliberately share the crossing kit. The
Grove's pale cream blocks were the same edge-block family seen elsewhere and
pulled the eye away from any Grove story.

## 3. The fix: Letterleaf Grove only

The Grove now has one clear landmark on the main walking line, one prop family
no other zone has, and its duplicate signatures removed or re-toned.

**Landmark — `GroveStorybookShrine`.** A giant open storybook on a mossy dais:
sun page and moon page, cream pages with green rules, dark-green cover and
edge, a red ribbon bookmark, a tall cream quill with a green rib and nib, and
an indigo inkpot. Built in `tools/blender/build_grove_shrine.py` (Blender
4.5.3) and placed at `(-5, ground, 1)`, yaw `0.160` facing the arrival, scale
`1.28` (10.74 m above its foot). It is 1 mesh node, 1 surface, 1 draw; no
collider, ZapTarget, light, script or per-frame work. Its 2.62 m dais radius
keeps 4.07 m from the nearest pickup, 2.74 m from the nearest trail centre
(the trail ribbon half-width is 1.13–1.37 m, so the dais edge is at least
1.37 m beyond the ribbon edge), 0.92 m from the nearest watcher
stone and clear of all non-terrain colliders.

**Unique family — `GroveStorycaps`.** 11 violet-indigo storycap mushrooms with
cream spots and pale stems in one MultiMesh (1 draw, 1 surface), sizes 0.52 to
1.05, placed around the shrine and the arrival walk. Every cap keeps at least
2.42 m from a trail centre, 2.57 m from a pickup, and clear of non-terrain
colliders (0.60 m sphere tested at 0.4, 0.9 and 1.5 m height). Their colour and
scale are unlike the shared tiny red-cap scatter and the existing red toadstool.

**Re-tone and removal.** The existing 18 `GroveEdges` blocks changed from pale
cream to deep mossy forest stone (`#31594d` lerped to `#4f7a62` by 0.35), same
18 instances and one draw. `godot/world/storybook_scenery.gd` now skips the
shared tiny mushroom pair and petal scatter for `grove` only (three fewer
draws); all other zones keep them. The change removes 3 old draws and adds 2
new ones: one fewer draw in the Grove when all are in view.

**What was not touched.** No pickup, story line, portal, input, take, reach,
crouch, save or movement rule changed. `qa_351_grove_check.gd` passed 36
checks, 0 failures: 40 pickups still present with six sampled bases unchanged
(worst shift 0.000 m), the letters quest still has 3 items, portal count
unchanged (1), no collision or ZapTarget under the landmark or caps, and the
shrine pages face the arrival (dot 1.000). No fog or exposure ceiling changed.

| Model | Triangles | Surfaces | Bytes | SHA-256 |
| --- | ---: | ---: | ---: | --- |
| `godot/assets/models/grove-storybook-shrine.glb` | 2,240 | 1 | 190,796 | `194dd5fc95bcc92981a41039919d7ed8ea9c04a014f1f7db63ee952419bb086c` |
| `godot/assets/models/grove-storycap.glb` | 860 | 1 | 80,244 | `2ae8bf3c18d840af549ba494ab50f3828f817c9ee84e603a5cf9df3f78c2d009` |

Builder SHA-256: `376a6be2aa1ed4fc29f7d4b68fbe67aed6505afb1ce809843fe6d9bfb1844588`.
Credits are in `godot/ASSET_CREDITS.md` (Project-generated Grove read pass) and
the matching row is in `docs/licence-audit.md` §2b. Both models are original
project work, author Starlight Hollow project (kidseib2), MIT licence
<https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>;
no third-party asset was added.

## 4. Before and after stills

Same three child stands and looks both times (`qa_351_grove_views.gd`, 1280×720,
all six opened):

| Still | Child stand | Look | Before draws / prims | After draws / prims |
| --- | --- | --- | --- | --- |
| `351-grove-main` | `(0, ground+0.12, 30)` | `(0, ground+2.4, 0)` | 671 / 862,760 | 671 / 859,670 |
| `351-grove-mid` | `(2.8, ground+0.12, 11)` | `(-5, ground+3.4, 1)` | 491 / 806,238 | 490 / 804,592 |
| `351-grove-shrine` | `(-8.8, ground+0.12, 6.6)` | `(-5, ground+3.0, 1)` | 403 / 787,942 | 407 / 789,066 |

Before stills: `godot/build/qa/351-before-grove-views/`; after stills:
`godot/build/qa/351-after-grove-views/`.

- **Arrival / main line.** Before: pale cream blocks scattered along the path,
  bare generic trees and green field, gold keyhole ring and green guardian fill
  the centre. After: the blocks are deep moss green, violet storycaps appear on
  the grass, and the open book's sun/moon pages and the tall cream quill appear
  left of centre behind the gold ring and guardian; the quill tip rises above
  the ring. The gold ring and guardian still overlap part of the book in this
  exact frame; the landmark is clearly visible and again on the centre path.
- **Centre path.** Before: empty green patch with the keyhole ring left and a
  wooden stand right; no landmark. After: the full storybook shrine is the
  centre of the frame, with sun/moon pages, ribbon, quill, inkpot, violet caps
  at its foot and teal stones lining the trail. The quill's feather tip is
  cropped at the top edge of this close frame.
- **Shrine close stand.** Before: flat flowered grass with old frames behind.
  After: the shrine fills the frame with violet caps left and mossy stones in
  the foreground; the existing old book stays at the right background. The
  quill top is cropped at this close stand too.

**Does the Grove now read as its own place?** Yes, by hand read of the
before/after stills: the giant open storybook and quill give the arrival and
centre path a Grove-only silhouette, the violet storycaps give it a colour
family no other zone has, and the moss-green stones replace the shared cream
blocks. The arrival frame is still partly crowded by the gameplay keyhole ring
and guardian; the centre-path frame is the clean hero view. This is a visual
judgement, not a child playtest or a numeric readability score.

## 5. Matched perf before and after

Protocol: `qa_351_grove_perf.gd`, Low preset, 1920×1080 window (1152×648
viewport), vsync off, warm cache, 180 process frames per stand; two stands,
`main` at arrival `(0, 30)` looking at `(0, 2, 0)` and `approach` at `(2.8, 11)`
looking at `(-5, 3.4, 1)`. Before was run from a clean extracted `1ba5ffe`
tree in temp with the same probe copied in; after from the committed project
tree; order was before-a, after-a, before-b, after-b, before-c, after-c,
before-d, after-d. All 8 runs exited 0 and passed their checks. Logs:
`godot/build/qa/351-perf-match/`.

Cache lines in every before log: `cold=false imported_files=2104
user_shader_cache_files=270`; every after log: `cold=false
imported_files=17012 user_shader_cache_files=270`. The extracted before copy
has fewer imported files; the user shader cache count and user dir are the
same. Static memory was 350 MB before and 351–352 MB after. Host CPU load was
8–34% across the runs (logged before and after each stand's sample); run-start
load was 26/8/23/21% before and 19/14/16/16% after.

| Run | Tree | Main host before→after | Main fps | Main draws / prims | Main over22 | Approach host before→after | Approach fps | Approach draws / prims | Approach over22 |
| --- | --- | --- | ---: | --- | ---: | --- | ---: | --- | ---: |
| before-a | `1ba5ffe` | 30→22% | 60.3 | 671 / 868,116 | 2 | 23→26% | 69.6 | 488 / 807,508 | 2 |
| after-a | 351 | 32→21% | 55.6 | 671 / 865,586 | 2 | 14→21% | 64.3 | 489 / 806,438 | 3 |
| before-b | `1ba5ffe` | 20→20% | 53.6 | 671 / 868,356 | 4 | 34→12% | 58.5 | 488 / 807,508 | 2 |
| after-b | 351 | 13→21% | 54.8 | 671 / 865,586 | 2 | 20→15% | 62.8 | 489 / 806,438 | 2 |
| before-c | `1ba5ffe` | 11→19% | 54.3 | 672 / 868,932 | 2 | 16→13% | 62.5 | 488 / 807,508 | 2 |
| after-c | 351 | 18→16% | 54.5 | 671 / 865,586 | 2 | 14→23% | 65.0 | 489 / 806,438 | 2 |
| before-d | `1ba5ffe` | 14→20% | 53.2 | 671 / 868,356 | 6 | 20→20% | 60.2 | 489 / 807,796 | 2 |
| after-d | 351 | 14→13% | 53.3 | 671 / 865,586 | 2 | 15→13% | 63.2 | 489 / 806,438 | 2 |

**Means.** Main: before 55.35 fps → after 54.55 fps (−0.80 fps, −1.4%).
Approach: before 62.70 fps → after 63.83 fps (+1.13 fps, +1.8%). The 45 fps
floor was met in every run (worst mean 53.2 fps). Primitive counts fell at both
stands: main mean 868,440 → 865,586 (−2,854, −0.33%), approach 807,580 →
806,438 (−1,142, −0.14%). Main draw calls are flat at 671 in every after run
(671/671/672/671 before); the approach perf stand read 488/488/488/489 before
and 489 after, while the same-stand still probe read mid 491 → 490. Frames
over 22.2 ms were 8 vs 14 at main and 9 vs 8 at approach across 180 frames per
run; p95 ranges overlap (main before 20.68–21.75 ms vs after 20.02–21.01 ms;
approach 17.43–19.53 ms vs 17.05–18.60 ms).

**Inside noise?** Yes. With four interleaved pairs the main difference is
driven by one fast before run (60.3 fps) and the paired mean change is −0.80 fps
against a before spread of 7.1 fps; approach gains 1.13 fps against a before
spread of 11.1 fps. Neither is a separable frame-cost change on this host.
Draw calls are flat at the arrival main line; the approach count is flat within
the one-draw frustum variance of the before runs, and the code budget is one
fewer draw when all three removed layers are in view. The close detail still
reads 403 → 407 draws, so draws are not lower at every stand.

## 6. Checks and suite

- `qa_351_grove_check.gd`: 36 PASS, 0 FAIL, exit 0. Verifies the shrine (1 mesh,
  1 surface, scale 1.28, facing arrival, no collision/ZapTarget, 10.74 m tall),
  11 storycaps (1 surface, no collision/ZapTarget), 18 green `GroveEdges`, no
  tiny mushroom/petal layers in the Grove, pickups/story items/portals, all
  clearances above, and frustum visibility from arrival (book and quill top)
  and centre path (book and upper shaft; quill tip projects above the 1152×648
  viewport top by 66.6 px, so the feather tip is cropped in that close frame).
- `qa_340_crouch.gd`: 94 PASS, 0 FAIL, exit 0, run separately on this tree
  (`godot/build/qa/351-crouch-check/`).
- Full suite on clean committed tree `5070146` (2026-12-16 04:52:33 UTC):
  `entries=75 pass-lines=3459 fail-lines=0 exit=0 verdict=SUITE PASSED`; 75
  logs, 3,459 PASS and 0 FAIL recounted; log dir
  `godot/build/qa/351-suite2/`. Subtotals: `art_style` 44/0, `game_feel`
  43/0, `reachability` 126/126 (`REACH327_SUMMARY taken=126/126 failures=0`,
  128 PASS lines), `bridge_cross` 8/0, `version_stamp` 9/0, `ground_sites`
  50/0.
- The first suite run on `b3ec1d2` read 3,456 pass lines: removing the three
  shared Grove layers (`_build_mushrooms` stems and caps, `_build_petals`) also
  removed the three per-layer checks `qa_ground_sites.gd` used to count in
  the Grove. `qa_ground_sites.gd` now audits the replacement art with the same
  ground-only rule: `GroveStorycaps` 11 instances / 0 proud, `GroveEdges` 18
  instances / 0 proud, and the shrine foot 0.000 m from ground. The probe
  stays at 50 PASS and 0 FAIL; no existing check was removed or loosened.

## 7. Could not prove

- No child or human playtest: the survey ranking and "reads as its own place"
  are one adult's judgement from 1280×720 stills, with no comprehension test,
  eye tracking or per-zone numeric readability score.
- No pixel-level occlusion or line-of-sight check: the probe checks frustum
  containment and clearances. In the arrival still the gold keyhole ring and
  green guardian overlap part of the book; in the mid and close stills the
  quill's feather tip is cropped by the frame top. The arrival frame still
  holds the book pages and the quill top.
- Perf covers two stands, warm cache, Low preset and one machine (D3D12,
  AMD Radeon Graphics) with four interleaved runs per side and host load
  8–34%. No cold cache, high preset, profiler frame breakdown or GPU timing was
  measured; sub-2 fps effects cannot be separated from host noise. Before ran
  from an extracted copy with 2104 imported files vs 17012 after (shader cache
  count equal at 270, same user dir).
- Draw calls are flat at the main line (671 → 671) and mid still (491 → 490),
  not lower at every stand: perf approach reads 489 after vs 488–489 before,
  and the close detail still is 403 → 407. The code removes 3 draws and adds 2.
- No profiler allocation trace was taken; "no per-frame allocation" rests on
  inspection: the new code runs once during island build, and no tick, signal
  or input handler was added.
- No export, packed build or seal was made or tested, by brief. The 351 probes
  ran from the source tree only. The full-suite result and the unchanged
  sub-suites are recorded above; no child-facing text changed.
- No audio was added or listened to; no fog, exposure, light or hour override
  was changed. All nine survey stills are hand reads of one stand per place;
  bridge, far gate and market are sub-views inside Meadow, not separate zones.
