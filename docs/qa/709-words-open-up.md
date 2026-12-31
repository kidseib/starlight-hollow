# 709 — The Whispering Words opened up: half the glade dress, thinner scatter, open stops

Date: 30 December 2026.
Branch: `godot-development`. Start HEAD `17c295e` (= origin, the 706 Peaks
commit). No rebase or force-push. Version `godot-alpha.11.123` unchanged.

No QA bar, tolerance, check, gate, script list, version, export, build, seal or
Desktop copy was changed. No lighting exposure (shared 0.960), save path, Grove
stand or other zone was changed. Two product files only:
`godot/world/storybook_scenery.gd` (Words row of `ZONE_FLOW`) and
`godot/world/adventure/island_runtime.gd` (Words-only `_add_words_dress()` and
`_add_words_trails()`).

## 1. The 436 review targets checked against the real code first

The 436 review notes are not on disk (`docs/qa/436*` and
`plans/starlight-look-review.md` are absent); the brief targets and the 441/444
records were checked against the live runtime at start (`QA709 targets` lines in
`docs/qa/709/logs/probe-709-before.log`):

| 436 target | Before this piece (already true from 441, confirmed) | Action in 709 |
| --- | --- | --- |
| Arch and stage read as one hero | `WordsStoryArch` 1 mesh in front of the 11-mesh `StorysongStage` at `(0,14)`, ray target and spoken wonder; no gate/frame competing | Kept; stage and arch untouched |
| Remove the gate or the bunting, not both left fighting | 441 removed `WordsGate`; `WordsFrameCanopy`, `WordsFrameBoulders`, `WordsFrameStones` are absent | Kept one bunting span on 2 poles (23 flags, 24 ropes, 2 knobs); gate absent |
| Delete canopy blobs and dark entry boulders | Frame canopy/blobs and frame boulders already gone in 441; 12 `WordsDressBoulders` still stood in the glade, six beside the arrival lane at `z 28–36.2` | Deleted all 12 glade boulders (`WordsDressBoulders` node gone; six near-entry + six mid-glade). Far `WordsTrailBoulders` (10) kept |
| Bunting down to one span of about 24 flags | 2 poles, 23 flags, 24 ropes (from 6 poles / 68 flags / 75 ropes in 441) | Kept; pinned by 441 and `qa_362` (flags 20–28, ropes 20–30) |
| Halve straw clumps (scale 1.9 to 2.9) and the 175 trail pebbles | 441 halved them: `WordsDressGrass` 263 (scale 1.90–2.90), `WordsTrailPebbles` 88, `WordsDressPebbles` 30 | Trail pebbles stay 88 and dress pebbles 30 (pinned by `qa_362`); straw cut again **263 → 99**, moved out to the flanks, scale stays 1.90–2.90 |
| Give the 11 stops room to breathe | 6 stations + 5 puzzles, 11 stops, minimum gap 10.2 m | Stop clear radius in glade dress 3.2 → 4.5 m, landmark clearance 7.0 m, scatter route margin 2.8 → 4.2 m, low clear 1.5 → 2.2 m, station flower beds 3 → 2 leaves; mid-lane page stone skipped; trail lantern moved out of the stop view |

## 2. What changed, and why

### Removed or changed

- **Shared scatter cut hard for Words only.** Words was still carrying 11,443
  shared scatter pieces (10,008 grass sprigs, 638 flower pairs, 89 petals, etc.)
  on top of 817 Words dress pieces. The Words `ZONE_FLOW` row now reads: grass
  0.68 → 0.16, flowers 0.48 → 0.16, shrubs 0.45 → 0.25, mushrooms 0.40 → 0.18,
  petals 0.50 → 0.14, blossoms 0.60 → 0.22, fireflies 18 → 8, route margin
  2.8 → 4.2, low clear 1.5 → 2.2, bed leaves 3 → 2. Trees (0.60) and rocks
  (0.50) stay so the solid edge frame and rock colliders stay. Other zones use
  their own rows and are untouched.
- **One shared scatter tree and its collider removed.** The wider 4.2 m
  scatter route margin dropped one shared scatter tree at `(-14.43,-3.45)`
  (north-east of the stage, off the lane and off every stop approach), with
  its cylinder collider: Words trees 21 → 20, shared-scatter solids 27 → 26.
  The 710 audit walked it: before, the child stalled there (`reached=false
  walked=2.87 max_stall=272`); after, it walks through (`reached=true
  walked=6.83`).
- **Glade boulders deleted.** `WordsDressBoulders` (12) was the dark stone layer
  in `_add_words_dress`, including the six dark entry boulders at
  `(-7.6,28)`, `(7.8,28.4)`, `(-10.8,31.6)`, `(11.2,30.6)`, `(-8.4,36)`,
  `(8.6,36.2)`. The family is gone; the far-band `WordsTrailBoulders` (10 kept
  of 12 spots) still carry dark value out on the long walks.
- **Straw tussocks cut again and moved outward.** 263 near-lane big clumps
  (drifts at `|x| 5.6–9.4`, `z 25.6–33.8`) → **99** in 8 outer drifts at
  `|x| 10.5–13.2`; the 436 scale range `1.9–2.9` is unchanged (`1.90–2.90`).
- **Bushes, hue stones and orb lanterns moved to the flanks and reduced.**
  Bushes 12 → 6 at `|x| 10–13.8`; `WordsDressHueStones` 10 → 4 larger stones at
  `(-15.5,30.5)`, `(15.8,30.0)`, `(-12.8,6.0)`, `(12.8,5.5)`; orb lanterns
  6 → 4 at `(-8.2,32.0)`, `(8.4,32.2)`, `(-8.6,22.0)`, `(9.0,21.6)` (the
  `z 26.6` pair hugging the lane is removed). This also clears all six
  baseline overlaps: four hue stones overlapped entry boulders or a page stone,
  and two overlapped lantern posts at `(-4.6,32.4)`/`(-4.4,33.0)` and
  `(4.8,33.0)`/`(4.6,33.4)`.
- **Blooms halved and moved outward.** 96 → 56: six warm drifts cut from 10
  per drift near the lane to 6 per drift at `|x| 10.5–13`; lilac drift 12 → 6
  at `(-11.0,26.5)`; three cool drifts (mint, sky, violet) cut from 10 to 5
  each at `|x| 10–11.8`. Colour family kept at lower density.
- **Tall page stones reduced.** 5 → 4: the slab at `(-16.4,20)` stood 4.3 m from
  the `words-sound` stop; the wider 4.5 m stop clearing skips it. The four
  remaining outer slabs stay.
- **Trail straw thinned again.** 222 → 101: route bank candidates 26 → 12 per
  route, held 2.6–7.0 m off the walks; six far drift counts cut about half.
  Trail pebbles (88) and dress pebbles (30) unchanged: `qa_362_words_check`
  pins both exact counts.
- **Stop room.** The dress `keep` radius for stations+puzzles went 3.2 → 4.5 m,
  friends 3.0 → 3.6 m, portals 3.4 → 4.2 m, plus a new 7.0 m landmark clearing;
  scatter `route_margin` 2.8 → 4.2 m and `low_clear` 1.5 → 2.2 m. Ground
  pieces within 4 m of a stop fell **497 → 103** (within 5 m 1,168 → 287;
  nearest 1.77 → 3.03 m). The remaining nearest pieces are the pinned trail
  pebbles along each stop approach.
- **Trail lantern out of the stop view.** The path lantern used fraction 0.60
  and sat at `(-17.13,22.71)`, 1.12 m from the `(-18,22)` stop camera and
  6.77 m from `words-sound`; it now uses fraction 0.80 at `(-23.17,24.52)`,
  9.97 m from `words-sound` and 7.16 m from `words-path`, still clear of the
  stop view. The 3 trail lanterns and their 3 lights are kept (one moved).

### Kept, and why

The `WordsStoryArch` (1 mesh) and `StorysongStage` (11 meshes) with its four
owned collision bodies, ray target, `StagePennant` and spoken wonder; the single
bunting span (2 poles, 2 knobs, 23 flags, 24 ropes); all 6 stations, 5 puzzles
(11 stops), 3 friends, 5 finds/secrets, 1 portal; the `words-sound` and
`words-rhyme` and far stops' clear approach; the 30 lane pebbles, 88 trail
pebbles, 4 page stones, 6 far trail posts, 10 far trail boulders, 3 trail
lanterns, 4 hue stones, 6 coral/sage bushes, 4 orb lanterns, 56 blooms, 99
straw tussocks; every remaining shared tree (20) and rock (19) collider plus
edge trees (one scatter tree and its collider at `(-14.43,-3.45)` were
removed; see above). Words shared-scatter solids are **27 before, 26 after**
(collision guard needs 24); no collider was added or left behind by a removed
prop because the removed boulders/hue stones/lantern posts had no collider (the
`shadow` flag in `_dress_multimesh` is not a collider), and scatter colliders
are created only in the loop that keeps each tree/rock instance, so the removed
tree's collider went with it. The 443 Words-landmark probe passes 49/0, so
every voiced Words line still names a landmark that exists in the scene or
content.

Two content notes, both pre-existing and not changed by 709: "6 stations + 5
puzzles" is 11 content entries but 10 unique ids — `words-cat` is both the
station at `(-3,-8)` and the puzzle at `(-11.97,-25.65)` (both positions exist
and are reachable; 10 `lesson_station` nodes are named by id). The
`words-paper-boat` find node sits 2.34 m off its content spot (the 443
Words-landmark probe still passes 49/0).

## 3. Measured counts before and after

Probe: `docs/qa/709/scripts/probe_709.gd`, windowed D3D12 on the real GPU,
1422x800 captured image (1152x648 logical canvas). Logs
`docs/qa/709/logs/probe-709-{before,after}.log`. Before: 54 checks / 1 failure
(the 6 real overlap pairs above). After: **54 checks / 0 failures**, 58 s.

### Dress pieces

| Piece | Before | After |
| --- | ---: | ---: |
| `WordsDress` + `WordsTrail` + bunting MultiMesh pieces (`words_mm`) | 817 | **463** |
| — `WordsDressGrass` (straw tussocks) | 263 | **99** |
| — `WordsDressBushes` | 12 | 6 |
| — `WordsDressPebbles` | 30 | 30 |
| — `WordsDressBoulders` | 12 | **0** |
| — `WordsDressBlooms` | 96 | 56 |
| — `WordsDressPosts` | 5 | 4 |
| — `WordsDressLanternPosts` / `Orbs` | 6 / 6 | 4 / 4 |
| — `WordsDressHueStones` | 10 | 4 |
| — `WordsTrailStraw` | 222 | **101** |
| — `WordsTrailPebbles` | 88 | 88 |
| — `WordsTrailBoulders` / `Posts` | 10 / 6 | 10 / 6 |
| — `WordsBuntingPoles` / `Knobs` / `Ropes` / `Flags` | 2 / 2 / 24 / 23 | 2 / 2 / 24 / 23 |
| Trail lanterns / lights (holders, not MultiMesh) | 3 / 3 | 3 / 3 |
| Shared scatter total | 11,443 | **3,128** |
| — `ScatterGrass` | 10,008 | 2,265 |
| — `ScatterFlowerStems` / `Heads` | 638 / 638 | 398 / 398 |
| — `ScatterShrubs` | 14 | 7 |
| — `ScatterRocks` | 19 | 19 |
| — `ScatterMushroomStems` / `Caps` | 8 / 8 | 4 / 4 |
| — `ScatterPetals` | 89 | 25 |
| — `ScatterBlossoms` | 3 | 0 |
| — `ScatterFireflies` | 18 | 8 |
| **All counted pieces (Words MultiMesh + shared scatter)** | **12,260** | **3,591** |
| Shared-scatter solid bodies | 27 | 26 |

`words_mm` falls **817 → 463 (−354, −43.3%)**, shared scatter **11,443 →
3,128 (−8,315, −72.7%)**, and all counted pieces **12,260 → 3,591 (−8,669,
−70.7%)**. The 441/`qa_362` pinned counts are unchanged: pieces <= 900, straw
<= 280 (>0), trail pebbles 88, dress pebbles 30, flags 23, ropes 24, poles 2.

### Arrival, mid-zone, edge and story-stop camera counts

`frame_draws` and `frame_prims` are engine rendering counters averaged over 6
settled frames at dusk (the zone's day hour); `nodes`, `surfaces`, `instances`,
`tris`, `materials` and `material_keys` are the visible mesh tally for the
island at that camera.

| View | Before | After | Change |
| --- | ---: | ---: | ---: |
| Arrival (child `(0,30)`, aim arch/stage) — frame draws | 498 | **494** | −4 |
| Arrival — frame primitives | 626,922 | **338,844** | **−288,078 (−45.9%)** |
| Arrival — visible mesh instances | 13,109 | 4,449 | −8,660 |
| Arrival — triangles | 680,124 | **388,248** | **−291,876 (−42.9%)** |
| Arrival — visible nodes / surfaces | 541 / 551 | 537 / 547 | −4 / −4 |
| Arrival — materials / material keys | 399 / 210 | 395 / 209 | −4 / −1 |
| Mid (child `(0,21)`, aim arch/stage) — frame draws | 422 | **418** | −4 |
| Mid — frame primitives | 600,023 | **311,945** | **−288,078 (−48.0%)** |
| Mid — visible mesh instances | 13,123 | 4,463 | −8,660 |
| Mid — triangles | 688,544 | **396,668** | **−291,876 (−42.4%)** |
| Mid — visible nodes / surfaces | 555 / 565 | 551 / 561 | −4 / −4 |
| Mid — materials / material keys | 411 / 212 | 407 / 211 | −4 / −1 |
| Edge (child `(18,26)`, aim arch/stage) — frame draws / primitives | 534.8 / 620,614 | 532.0 / 332,824 | −2.8 / −287,790 |
| Edge — triangles | 662,444 | 370,568 | −291,876 |
| Story stop (child `(-18,22)`, aim `words-sound`) — frame draws / primitives | 361.0 / 579,159 | 354.0 / 292,309 | −7 / −286,850 |
| Story stop — triangles | 679,992 | 388,116 | −291,876 |
| Story stop — nodes / surfaces / instances | 546 / 556 / 13,114 | 542 / 552 / 4,454 | −4 / −4 / −8,660 |
| Story stop — materials / keys | 402 / 213 | 398 / 212 | −4 / −1 |

Draws fell by 4–7 at every view; primitives fell by about 286,000–288,000
(45–49%); triangles fell by 291,876 (42–44%); materials fell by 4 everywhere.
`frame_draws` varies by ±1–2 between runs; draws and primitives are not frame
time.

### `COST688` cost lines and bars

The stand-pair bars from the brief (`draws <= 10.5`, `primitives <= 2000` at the
arrival view) are the `qa_roll_stand` same-view pair bars, quoted as measured:

| Line | Reference on the same `17c295e` tree (from `docs/qa/706/logs/smoke-roll_win.log`) | After (709 smoke) |
| --- | --- | --- |
| `COST688 view pairs` | `pairs=12 add_draws=6.25 add_prims=964.0` — 706's **after** value on `17c295e`, not a 709 before read¹ | `pairs=12 add_draws=9.00 add_prims=1582.0` |
| `COST688 frames_seat` | `frames=195 vsync_off=1 before_mean_ms=16.53 lit_frame_ms=16.48 after_mean_ms=16.67 p95_ms=17.10 max_ms=17.59 over_22_2=0` | `frames=194 vsync_off=1 before_mean_ms=16.49 lit_frame_ms=17.25 after_mean_ms=16.77 p95_ms=17.26 max_ms=17.54 over_22_2=0` |
| `ROLL688 mesh` | `draws=9 tris=1460 materials=3` | `draws=9 tris=1460 materials=3` |

¹ 706's own before value on `17c295e` was `8.83 / 1,483.2` (see
`docs/qa/706-peaks-open-up.md`). 709 did not touch the Grove stand, the roll
code or `qa_roll_stand.gd`, so the readout moves between runs on the same tree:
the 710 audit's clean real-tree 709 read is `COST688 view pairs=12
add_draws=5.58 add_prims=691.0`, and runs swung over 5.58–9.08 draws and
691–1,618 prims on either tree.

The Grove stand is untouched and its mesh line is unchanged. The stand-pair
addition varies between runs (706 measured 8.83 draws / 1,483.2 prims before
and 6.25 / 964.0 after on its own tree; 709 reads 9.00 / 1,582.0); the 709
values pass the bars: draws 9.00 <= 10.5, primitives 1,582.0 <= 2000, p95
17.26 ms <= 22.2 ms, 0 frames over 22.2 ms. The Words total frame draws above
(498 → 494 at arrival) are the whole scene at the Words arrival camera, not
the 10.5-draw stand-pair bar.

## 4. Walk, grounded props and overlaps (after)

Windowed probe with real injected `InputEventKey` W; every segment below
reached its target with no hole, no fall-through and no snag
(`QA709 walk` lines):

| Segment | Frames | Walked | End clearance | Min / max clearance | Max drop | Holes / below | Max stall far | Reached |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: | --- |
| Arrival `(0,31.2)` → `(0,16.8)` | 124 | 13.97 m | 0.02 m | 0.02 / 0.02 | 0.00 | 0 / 0 | 0 | yes (remain 0.43 m) |
| Far side `(0,9.5)` → `(0,-6.0)` | 134 | 15.10 m | 0.02 m | 0.02 / 0.02 | 0.00 | 0 / 0 | 0 | yes (remain 0.40 m) |
| Left edge `(-14.5,31)` → `(-14.5,11)` | 174 | 19.63 m | 0.02 m | 0.02 / 0.02 | 0.01 | 0 / 0 | 0 | yes (remain 0.37 m) |
| Right edge `(14.5,31)` → `(14.5,11)` | 174 | 19.60 m | 0.02 m | 0.02 / 0.02 | 0.00 | 0 / 0 | 0 | yes (remain 0.44 m) |
| 11 stops (6 m toward the stop from each stop) | 28–29 each | 3.11–3.22 m | 0.02 m | 0.02 / 0.02 | 0.00–0.01 | 0 / 0 | 0 | yes, all 11 (remain 2.78–2.89 m) |

- Every lane and edge walk held 0.02 m clearance on every sample: 124–174
  physics frames, max drop 0.01 m, zero holes, zero below-floor samples and
  zero far-stall frames.
- The stop walks reach within 2.78–2.89 m of each stop centre (stop solid/ring
  radius; the child stops at the approach edge, not inside the station solid),
  all 11 reached, each end clearance 0.02 m, `is_on_floor=true`.
- Grounded prop check over the 410 checked dress pieces (`checked=410`):
  `floating_gt_0.30=0`, `sink_lt_-1.20=0`, worst bottom gap 0.01 m at
  `WordsDressBlooms@(-9.9,30.2)` (before: 762 checked, same 0/0, worst 0.01,
  lowest −0.68).
- Overlap check over 36 core blocks (hue stones, bushes, page stones, trail
  boulders, trail posts, lantern posts, bunting poles):
  **6 overlaps before → 0 after**, minimum gap **0.73 m** between
  `WordsDressHueStones@(12.8,5.5)` and `WordsTrailBoulders@(16.0,6.0)`.

## 5. Stills

Real-GPU D3D12 captures, 1422x800 PNG, 8 before and 8 after in
`docs/qa/709/before/` and `docs/qa/709/after/`:
`709-<tag>-{arrival,mid,edge,stop}-{day,noon}.png` (day = dusk, the Words start
hour; noon = green-noon).

Viewed downscaled copies of 6 of the 8 before stills (arrival day/noon, mid day,
edge day, stop day/noon) and 7 of the 8 after stills (arrival day/noon, mid
day/noon, edge day, stop day/noon); before mid-noon, before edge-noon and
after edge-noon were captured but not individually viewed.

- **Arrival:** before, big straw clumps crowded both sides of the path and six
  glowing orb lanterns/hue stones sat near the lane with dark rocks behind;
  after, the lane is open from the child to the stage, the arch and stage read
  as one hero, bunting is one thin span, straw and bushes sit out at the edges,
  and no dark boulder remains in the glade. No lighting shift seen.
- **Mid:** before, dense pale straw and near-lane props between child and
  stage; after, open ground to the arch with the one bunting span across the
  top of the frame (the span is close to the mid camera; flags look large but
  it is the single pinned span). Kept.
- **Edge:** before, thick straw and dress across the flank; after, sparse outer
  tussocks, one page stone, a trail lantern and one coral bush; Stage is small
  in the distance. No floating or overlapping prop seen.
- **Story stop (`words-sound`):** before, the path trail lantern filled the
  bottom-centre of the frame 1.12 m from the camera and a tall page stone stood
  beside the child; after, both are gone from the view and the `words-sound`
  stop, its ring, its sign and the open field read clearly.
- Stills are look evidence only, not a play-feel proof.

## 6. Focused probes and smoke set

Focused probes on the final tree (all headless; logs `docs/qa/709/logs/`):

| Probe | Result | Log |
| --- | --- | --- |
| `qa_441_look_cuts` (Words look-cut bar) | exit 0, 37 checks / 0 failures, 19 s | `focused-look_cuts_441.log` |
| `qa_443_words_landmarks` | exit 0, 49 checks / 0 failures, 23 s | `focused-words_443.log` |
| `qa_493_zone_flow` | exit 0, 7 checks / 0 failures; `FLOWGUARD zone=words line=18.0 m checked=14.6 m samples=30 blocked=0` | `focused-zone_flow.log` |
| `collision_smoke` | exit 0, 103 PASS / 0 failures, 255 s (includes the Words station signs and boundary) | `focused-collision.log` |
| `island_hours_smoke` | exit 0, 290 PASS / 0 failures, 57 s | `focused-island_hours.log` |
| `qa_444_look_cuts_2` | exit 0, 24 checks / 0 failures, 34 s (Grove/Peaks/Falls guards unaffected) | `focused-look_cuts_444.log` |
| `qa_362_words_check` (not in `run_suite.sh`) | 60 checks / 1 failure: `ERROR: FAIL: WordsStoryArch adds no collider`. Cause found in code and pre-existing: `_add_camera_occluders_541` attaches a camera-only `CameraOccluder` `StaticBody3D` (layer 128, `camera_occluder` meta, mask 0) under the arch mesh; the probe counts any `CollisionObject3D` descendant. 709 did not touch the arch or camera occluders. Its other 59 checks pass, including pebbles 30/88, flags 23, ropes 24, walk through the gate. | `focused-words_362.log` |

Smoke set (`docs/qa/709/scripts/smoke-709.sh`, fresh data root and out dir per
run, logs `docs/qa/709/logs/smoke-*.log`):

| Run | Exit | Checks | Wall | Detail |
| --- | ---: | --- | ---: | --- |
| `qa_roll_stand` headless | 0 | 108 / 0 | 278 s | `ROLL688 mesh draws=9 tris=1460 materials=3` |
| `qa_roll_stand` windowed | 0 | 116 / 0 | 318 s | `ROLL688 mesh draws=9 tris=1460 materials=3`; `COST688 view pairs=12 add_draws=9.00 add_prims=1582.0`; `COST688 frames_seat frames=194 vsync_off=1 before_mean_ms=16.49 lit_frame_ms=17.25 after_mean_ms=16.77 p95_ms=17.26 max_ms=17.54 over_22_2=0` |
| `qa_third_person` headless | 0 | 54 / 0 | 65 s | — |
| `qa_third_person` windowed | 0 | 56 / 0 | 65 s | — |
| boot headless (`--qa-build-170`) | 0 | 37 / 0 | 90 s | `BUILD170_EXPORT ok=true checks=37 failures=0` |
| boot windowed (`--qa-build-170`) | 0 | 38 / 0 | 59 s | `BUILD170_EXPORT ok=true checks=38 failures=0` |
| `hit_miss` | 0 | 36 / 0 | 20 s | `Hit/miss sound guard: 36 check(s), 0 failure(s)` |
| `qa_feel` windowed | 0 | 13 / 0 | 43 s | `QA qa_feel: 13 check(s), 0 failure(s)` |

A first windowed `qa_roll_stand` launch overlapped another chat's read-only
audit `qa_roll_stand` on the same GPU and failed only the two frame checks
under contention (p95 30.86 ms, 28 frames over 22.2 ms). It was discarded. The
runs quoted above are the clean rerun on the final tree, with no other Godot
process running when the windowed set started; `smoke-709.sh` ran the four
headless runs (`headless` mode, 15:43–15:50) and then the four windowed runs
(`windowed` mode, 15:50–15:59) into the same summary.

## 7. What is not proven, and what needs a human

- **The feel goal is not proven.** "Opened up, one hero, stops breathe" is
  judged from counts and stills, not from a child or a human playtest.
- **No frame-time measurement on Words itself.** Draws, primitives, triangles
  and materials were measured at four views; FPS/p95 on the Words cameras was
  not. `COST688 frames_seat` is the Grove stand window, untouched and passing.
- **One machine / renderer / run.** Windows D3D12 on AMD Radeon Graphics, Dummy
  audio, 1422x800 captured image; no hardware controller, touch, ROG Ally, GL
  branch, dusk/night beyond Words' own dusk+noon, or exported build was checked.
- **No full clean-tree suite / export / build / reseal.** Only the focused
  probes and the requested 8-run smoke set ran; `godot/VERSION` stays
  `godot-alpha.11.123`.
- **Old snapshot probes stay stale.** `qa_362_words_check` is not in
  `run_suite.sh` and now fails one check on the pre-existing 541 camera
  occluder (section 6); `qa_441_look_cuts` remains the live Words look bar and
  passes 37/0. No other zone's probe expectation was retired.
- **Bar limits.** `qa_362` pins 30 dress pebbles and 88 trail pebbles exact;
  `qa_441` pins 2 bunting poles, 20–28 flags, ropes <=30, pieces <=900 and
  11 stops. 709 stays inside every one; if you want fewer pebbles or the
  bunting span removed, that needs an owner decision on those bars.
- **No quantitative exposure check.** Exposure 0.960 untouched; dusk and noon
  stills were captured and most viewed, with no pixel/exposure metric.
- **Human look needed:** arrival at dusk and noon (lane, one hero, one bunting
  span), the thinner edge view, and the `words-sound` stop view; also whether
  the mid-camera bunting span (flags close to the camera) is acceptable and
  whether 99 straw clumps / 3,591 total pieces is the right density for Words.
