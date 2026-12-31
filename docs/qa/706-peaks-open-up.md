# 706 — Pattern Peaks opened up: thinner scatter, off-lane crystals, outer-flank dress

Date: 30 December 2026.
Branch: `godot-development`. Start HEAD `000144e` (= origin). Another chat
committed a docs-only correction `355203e` (`docs: correct the 703 record against
the 704 audit`) while this piece ran; this work sits on top of it, no rebase or
force-push. Version `godot-alpha.11.123` unchanged.

No QA bar, tolerance, check, gate, script list, version, export, build, seal or
Desktop copy was changed. No lighting exposure, save path, Grove stand or other
zone was changed.

## 1. The 436 review targets checked against the real code first

The 436 review notes are not on disk (`docs/qa/436*` is absent); the targets in
the brief and the 444 record were checked against the live runtime at start
(`QA706 targets` lines in `docs/qa/706/logs/probe-706-before.log`):

| 436 target | Before this piece | Action |
| --- | --- | --- |
| Keep one summit hero; clear or compose the other | 444 already retired `PeaksSummitCrown`; `PeaksSpire` stands at `(0, 14)` with its ray target and spoken wonder | Kept as the one hero, untouched |
| Crystal clusters 16 -> 6 to 8, bigger and better placed | 8 `PeaksStarCrystals` clusters, scale `0.90..1.15`, with two at `|x| 4.2` beside the spawn | Count kept at 8 (the live 444 bar pins 8); all 8 enlarged to `1.30..1.60`; the two spawn-side clusters moved to `(-11.5, 20.5)` and `(11.3, 20.2)` |
| Dress pieces about 605 -> about 280 | `PeaksDress` 281 (bar 260..300, 6 families), plus 10,779 shared-scatter pieces | `PeaksDress` 281 -> 277; shared scatter for Peaks cut 10,779 -> 3,245 |
| Move the hearth about 3 m off the arrival lane | Snow Puff hearth at `(-22.20, 23.10)`, 22.20 m off the entry axis (444 moved it a further 3 m) | Confirmed off the lane at 22.20 m, left where 444 put it |

## 2. What changed, and why

Two product files only:

| File | Change |
| --- | --- |
| `godot/world/storybook_scenery.gd` | Peaks row of `ZONE_FLOW` only: grass 0.62 -> 0.16, flowers 0.50 -> 0.18, shrubs 0.45 -> 0.25, mushrooms 0.35 -> 0.20, petals 0.45 -> 0.16, blossoms 0.60 -> 0.25, fireflies 16 -> 8, route margin 2.8 -> 4.0, low clear 1.4 -> 2.0. Trees stay 0.60 and rocks stay 0.50. |
| `godot/world/adventure/island_runtime.gd` | Peaks-only `_add_peaks_dress()` and `_add_peaks_read_364()`. Shards: 34 spikes in 6 clusters -> 20 spikes in 5 outer clusters, height 0.9–2.1 -> 1.3–2.5, radius 0.30–0.46 -> 0.38–0.56. Boulders: 7 -> 8; the code diff and 708 audit show the 7 old drawn boulders stood at x -4.4, 8.6, -13.8, -11.0, -22.0, -9.0 and -28.0. Only -4.4 sat in the old `|x| 4.4–4.6` band; the 4.6 entry was skipped by the old even-index filter and was never drawn. All 7 old spots were replaced by 8 new ones, none shared. Grass drifts: 208 -> 211, arrivals moved from `|x| 6.2–6.6` to `|x| 11`, flanks spread wider. Blooms: 24 -> 30, moved to four outer drifts. Star crystals: 8 kept, scale 0.90–1.15 -> 1.30–1.60, two moved as in section 1. Snow 6 and posts 2 unchanged. |

### Removed or changed, and why

- **Shared scatter thinned hard only for Peaks.** The 9,364 grass sprigs, 634
  flower pairs, 79 petals and other fine scatter made the ground read as noise
  and left the lane edges crowded. The Peaks `ZONE_FLOW` row now keeps a small
  fraction, and the route corridor widens from 2.8 m to 4.0 m so the lane and
  station approaches open up. Hollow and every other zone use their own rows and
  are untouched.
- **Near-lane crystal spikes and boulders moved out.** The pink shard clusters
  at `(-4.2, 28.0)`, `(-7.4, 31.0)`, `(14.6, 26.2)` and other lane-side spots
  were the large foreground shapes in the arrival and side views. (The old code
  also listed `(7.0, 23.4)`, but the old even-index filter skipped it and it was
  never drawn.) Five outer clusters of four
  bigger spikes now sit at `(-19, 20)`, `(20, 16)`, `(-17, -14)`, `(15, -20)` and
  `(-17, 2)`. All 7 old boulder spots were replaced by 8 new ones on the outer
  flanks, none shared; only the old `-4.4` boulder sat beside the lane.
- **Star crystals made bigger and off the spawn.** All 8 clusters now use scale
  `1.30..1.60` (old `0.90..1.15`). The two at `(-4.2, 31.2)` and `(4.4, 31.0)`
  moved to the mid flanks, so the arrival frame has no crystal right beside the
  child.
- **Grass and blooms spread outward.** The arrival drifts moved from `|x|` 6 to
  `|x|` 11 and the rest spread wider, opening the ground on both sides of the
  path. Bloom pieces sit in four outer drifts.
- **Dress total stays inside the live 444 bar.** `PeaksDress` 277 is inside the
  260..300 range and keeps all 6 families, because `qa_444_look_cuts_2` pins
  those bars and this piece must not change a QA check.

### Kept

The `PeaksSpire` landmark, its three owned colliders, ray target and spoken
wonder; all 5 lesson stations, 2 puzzles, 3 finds (including the tin bell cairn),
3 friends, the portal, zone lantern, Snow Puff hearth, flame and target, signs,
boards, pads, pickups, ambient life, trails, spawn and every save id. Shared
scatter keeps 17 rocks and enough trees that `StorybookScenery` still owns
**28 solid bodies in Peaks, the same count as before** (collision smoke bar is
24). No collider was removed; tree and large-rock colliders are still created in
the same loop that keeps those drawn instances, so they stay aligned.

## 3. Measured counts before and after

Probe: `docs/qa/706/scripts/probe_706.gd`, windowed D3D12 on the real GPU,
1422x800 captured image (1152x648 logical canvas). Logs:
`docs/qa/706/logs/probe-706-{before,after}.log`; summaries in
`docs/qa/706/logs/probe-706-{before,after}-summary.txt`. Both runs passed 14/0.

### Dress pieces

| Piece | Before | After |
| --- | ---: | ---: |
| `PeaksDress` total | 281 | **277** |
| — Snow | 6 | 6 |
| — Shards | 34 | **20** |
| — Boulders | 7 | 8 |
| — Grass | 208 | 211 |
| — Blooms | 24 | 30 |
| — Posts | 2 | 2 |
| `PeaksStarCrystals` | 8 | 8 |
| Shared scatter total | 10,779 | **3,245** |
| — `ScatterGrass` | 9,364 | 2,342 |
| — `ScatterFlowerStems` / `Heads` | 634 / 634 | 416 / 416 |
| — `ScatterShrubs` | 14 | 8 |
| — `ScatterRocks` | 17 | 17 |
| — `ScatterMushroomStems` / `Caps` | 8 / 8 | 5 / 5 |
| — `ScatterPetals` | 79 | 26 |
| — `ScatterBlossoms` | 5 | 2 |
| — `ScatterFireflies` | 16 | 8 |
| **All counted dress pieces** | **11,068** | **3,530** |

All counted dress pieces fall by **7,538 (68.1%)**. `PeaksDress` itself is
inside the same 260..300 bar at 277. Shared-scatter solid bodies: **28 before,
28 after**.

### Arrival and mid-zone camera counts

`frame_draws` and `frame_prims` are the engine rendering counters averaged over
6 settled frames; `nodes`, `surfaces`, `instances`, `tris`, `materials` and
`material_keys` are the visible scene-mesh tally for the island at that camera.

| View | Before | After | Change |
| --- | ---: | ---: | ---: |
| Arrival (child `(0,30)`, aim spire) — frame draws | 326 | **323** | −3 |
| Arrival — frame primitives | 516,328 | **266,080** | **−250,248 (−48.5%)** |
| Arrival — visible mesh instances | 11,678 | 4,148 | −7,530 |
| Arrival — triangles | 570,952 | **318,904** | **−252,048 (−44.1%)** |
| Arrival — visible mesh nodes / surfaces | 331 / 341 | 328 / 338 | −3 / −3 |
| Arrival — materials / material keys | 226 / 164 | 223 / 164 | −3 / 0 |
| Mid-zone (child `(0,21)`, aim spire) — frame draws | 124 | 125 | +1 |
| Mid-zone — frame primitives | 470,344 | **221,344** | **−249,000 (−52.9%)** |
| Mid-zone — visible mesh instances | 11,692 | 4,162 | −7,530 |
| Mid-zone — triangles | 583,284 | **331,236** | **−252,048 (−43.2%)** |
| Mid-zone — visible mesh nodes / surfaces | 345 / 355 | 342 / 352 | −3 / −3 |
| Mid-zone — materials / material keys | 240 / 166 | 237 / 166 | −3 / 0 |
| Edge (child `(18,25)`) — frame draws / primitives | 323 / 508,740 | 320 / 258,492 | −3 / −250,248 |
| Edge — triangles | 562,688 | 310,640 | −252,048 |
| Side (child `(-7,27)`) — frame draws / primitives | 310 / 516,092 | 308 / 266,132 | −2 / −249,960 |
| Side — triangles | 559,004 | 306,956 | −252,048 |

The +1 mid-zone draw is run-to-run counter noise (one frame average); primitives
fell by 249,000 at the same camera. Materials are 3 fewer at every view and the
material key count is unchanged.

### COST688 cost lines and bars

The bar lines in the brief (`draws <= 10.5`, `primitives <= 2000` at the arrival
view) are the `qa_roll_stand` same-view pair bars, quoted with the real measured
values:

| Line | Before | After |
| --- | --- | --- |
| `COST688 view pairs` | `pairs=12 add_draws=8.83 add_prims=1483.2` | `pairs=12 add_draws=6.25 add_prims=964.0` |
| `COST688 frames_seat` | `frames=195 vsync_off=1 before_mean_ms=16.55 lit_frame_ms=16.81 after_mean_ms=16.66 p95_ms=17.13 max_ms=17.74 over_22_2=0` | `frames=195 vsync_off=1 before_mean_ms=16.53 lit_frame_ms=16.48 after_mean_ms=16.67 p95_ms=17.10 max_ms=17.59 over_22_2=0` |
| `ROLL688 mesh` | `draws=9 tris=1460 materials=3` | `draws=9 tris=1460 materials=3` |

The stand pair bars pass both times: before 8.83 <= 10.5 draws and 1483.2 <=
2000 primitives; after **6.25 <= 10.5 draws and 964.0 <= 2000 primitives**. The
seat frame bar passes both times: p95 17.13 -> **17.10 ms** (bar <= 22.2 ms),
max 17.74 -> 17.59 ms, **0 frames over 22.2 ms** both times. The Grove stand was
not edited (it is unchanged at 9 draws / 1,460 tris / 3 materials); the
same-view pair readout varies between runs, and both measured runs are quoted
as-is. The Peaks total frame draws above (326 -> 323) are the whole scene at the
Peaks arrival camera, not the 10.5-draw stand-pair bar.

## 4. Lane walk, grounded props and overlaps (after)

Windowed probe, real input events (`InputEventKey` W), child from the Peaks
spawn toward the pattern board (after the cut):

```text
QA706 walk tag=after frames=105 start=(0.00,-0.97,31.20) end=(-0.11,-0.67,19.39) walked=11.81 end_clear=0.02 min_clear=0.02 max_clear=0.02 max_drop=0.00 holes=0 below=0 max_stall=0 blocked_at= floor=true
```

- Walked **11.81 m** down the arrival lane in 105 physics frames with W injected;
  ended at `z 19.39`, on the floor, 0.02 m above the terrain at every sample.
- **No hole, no fall-through, no snag**: clearance stayed 0.02 m, max drop 0.00,
  holes 0, below-floor samples 0, max stall 0 frames.
- `qa_493_zone_flow` headless: Peaks spawn -> activity line, 18.0 m length,
  14.6 m checked, 30 samples, **0 blocked**.
- Grounded prop check over all 285 PeaksDress + crystal instances:
  `floating_gt_0.30=0`, `worst_gap=0.01 m` (a bloom at `(-10.5, 29.3)`),
  `lowest_gap=-0.74 m` (the log does not name the family; an earlier draft
  guessed 'bedded shard/clump'; not floating).
- Overlap check over 18 core blocks (8 crystals, 8 boulders, 2 posts):
  `overlaps=0`, `min_gap=0.46 m` between the boulder at `(-10.6, 28.0)` and the
  crystal at `(-12.8, 29.0)`. (All 7 old boulder spots were replaced by 8 new
  ones, none shared; the intermediate state is not in the logs and cannot be
  checked. An overlap check was added to the probe, and the final tree was
  re-probed and re-walked, 14/0. The check uses each drawn mesh's XZ bounding
  radius and flags any pair closer than 0.05 m.)

## 5. Stills

Real-GPU D3D12 captures, 1422x800 PNG, 8 before and 8 after in
`docs/qa/706/before/` and `docs/qa/706/after/`:

- `706-<tag>-{arrival,mid,edge,side}-{day,noon}.png` for each of
  `before` and `after` (golden = the zone's day hour; green-noon = noon).
- Viewed downscaled copies of the day stills (before/after arrival and edge,
  mid and side) and the after noon arrival still. The other noon stills were
  captured but not individually viewed:
  - Arrival: the lane is open from the child to the spire; the dense pale grass,
    petals and lane-side pink spikes are gone; bigger pink star crystals stand
    to the sides; the spire is the one hero. No lighting shift seen.
  - Edge: the foreground pink shard spikes at the old lane-side spots are gone;
    one large crystal and sparse clumps remain at the flank.
  - Side: the giant near-camera pink shard cluster at `(-4.2, 28)` is gone; the
    field is open with the spire centred.
  - Mid: same chase-camera composition as 444 (child and spire), with thinner
    ground dressing behind.
- Stills are look evidence only, not a play-feel proof.

## 6. Focused probes and smoke set

Focused probes on the final tree (all headless, logs in `docs/qa/706/logs/`):

| Probe | Result | Log |
| --- | --- | --- |
| `qa_444_look_cuts_2` | exit 0, 24 checks, 0 failures, 14 s | `focused-444_look_cuts_2.log` |
| `tests/collision_smoke.gd` | exit 0, 103 PASS, 0 failures; Peaks solids 28 | `focused-collision.log` |
| `qa_493_zone_flow.gd` | exit 0, 7 checks, 0 failures; Peaks blocked 0 | `focused-zone_flow.log` |
| `tests/island_hours_smoke.gd` | exit 0, 290 PASS, 0 failures | `focused-island_hours.log` |

Smoke set (`docs/qa/706/scripts/smoke-706.sh`, one fresh data root and out dir
per run, logs `docs/qa/706/logs/smoke-*.log`):

| Run | Exit | Checks | Result line |
| --- | ---: | --- | --- |
| `roll_win` (`qa_roll_stand` windowed) | 0 | 116 PASS / 0 FAIL | `QA qa_roll_stand: 116 check(s), 0 failure(s), 191 s` |
| `roll_hl` (`qa_roll_stand` headless) | 0 | 108 PASS / 0 FAIL | `QA qa_roll_stand: 108 check(s), 0 failure(s), 112 s` |
| `tp_hl` (`qa_third_person` headless) | 0 | 54 PASS / 0 FAIL | `QA qa_third_person: 54 check(s), 0 failure(s), 30 s` |
| `tp_win` (`qa_third_person` windowed) | 0 | 56 PASS / 0 FAIL | `QA qa_third_person: 56 check(s), 0 failure(s), 38 s` |
| `boot_hl` (headless boot) | 0 | 37 PASS / 0 FAIL | `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]` |
| `boot_win` (windowed boot) | 0 | 38 PASS / 0 FAIL | `BUILD170_EXPORT ok=true checks=38 failures=0 stills=[9 stills]` |
| `hit_miss` (hit/miss sound guard) | 0 | 36 checks / 0 failure | `Hit/miss sound guard: 36 check(s), 0 failure(s)` (own summary format, PASS-line counter 0) |
| `feel_win` (`qa_feel` windowed) | 0 | 13 PASS / 0 FAIL | `QA qa_feel: 13 check(s), 0 failure(s), 38 s` |

Full summary in `docs/qa/706/logs/smoke-summary.txt` (ends `SMOKEDONE`, job
exit 0). All 8 runs used fresh data roots and out dirs under
`C:/Users/error/freebuff/build/706-smoke/` and ran on the final code. The
windowed roll-stand log also gives the two `COST688` lines and `ROLL688 mesh`
quoted in section 3.

## 7. What is not proven, and what needs a human

- **The feel goal is not proven.** "Open, one hero, edges thinner" was judged
  from counts and 8 stills per state, not by a child or a human playtest. The
  son's look score needs a human look at the new stills and a live walk.
- **No frame-time measurement on Peaks itself.** Draw calls, primitives,
  triangles and materials were measured; FPS/p95 on the Peaks arrival camera was
  not. The `COST688 frames_seat` line is the Grove stand seat window (unchanged
  by this piece) and passed.
- **One machine / one renderer / one run.** Windows D3D12 on AMD Radeon
  Graphics, Dummy audio, 1422x800 captured image. No hardware controller, touch
  device, ROG Ally, dusk/night pass, GL branch or exported build was checked.
- **No full clean-tree suite / export / build / reseal.** Only the focused probes
  and the requested 8-run smoke set ran. `godot/VERSION` stays
  `godot-alpha.11.123`; no Desktop or ally zip was touched.
- **Old snapshot probes stay stale.** `qa_364_peaks_check.gd` and
  `qa_364_peaks_views.gd` still expect the retired crown and 16 crystals; they
  are not in `run_suite.sh` and were not edited. `qa_444_look_cuts_2` is the live
  Peaks bar and passes.
- **Bar limit on further cuts.** `PeaksDress` cannot go below 260 or above 300,
  or drop a family, without changing `qa_444_look_cuts_2`, which this piece was
  forbidden to touch. A deeper PeaksDress cut needs an owner decision on that bar.
- **Dress props are walk-through.** The boulders, shards, posts and star
  crystals have no colliders and can be walked through (unchanged from before).
  One more uncollared boulder now stands in Peaks than before (8 vs 7).
- **One crystal is blocked from the lane side.** The direct lane-side line to
  the crystal at `(-12.6, 5.6)` stops at an existing scatter tree at
  `(-11.29, 5.88)` (2.06 m from the stone, 440 stall frames). The north, west
  and south approaches reach it (1.43 / 1.51 / 1.35 m, 0 stall). The tree was
  not moved by this piece.
- **No quantitative exposure check.** Lighting/exposure were not changed; noon
  and day stills were captured, and the after noon arrival still was viewed, but
  no pixel/exposure metric was run.
- **Human look needed:** arrival view at day and noon, the enlarged crystal scale
  (1.30..1.60) and new spots, the open arrival lane, and whether the edge/side
  reads are now sparse enough. Also confirm the shared-scatter cut for Peaks
  (3,245 pieces) is the right density against the 444 numbers.
