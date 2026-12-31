# 713 — The Singing Falls opened up: shared scatter cut hard, lane dress off the lane, perch dressed for wind

Date: 31 December 2026.
Branch: `godot-development`. Start HEAD `5642eea` (= origin, build 11.124 plus its
audit docs), tracked tree clean (30 pre-existing untracked foreign files remain
unstaged). No rebase or force-push. Version `godot-alpha.11.124` unchanged.

No QA bar, tolerance, check, gate, script list, version, export, build, seal or
Desktop copy was changed. No lighting exposure, save path, Grove stand or other
zone was changed. Two product files only:
`godot/world/storybook_scenery.gd` (Falls row of `ZONE_FLOW`) and
`godot/world/adventure/island_runtime.gd` (Falls-only `_add_falls_dress()`,
`_add_perch_dress()` and the WindPerch stone tone).

## 1. The look-review targets checked against the real code first

The 436 review notes are not on disk; the brief targets were checked against
the live runtime at start (`QA713 targets` line in
`docs/qa/713/logs/probe-713-before.log`):

| Review target | Before this piece | Action in 713 |
| --- | --- | --- |
| Dress 514 pieces -> about 250 | 441 already cut `FallsDress` 514 -> 259; bar `qa_441` 200..290 and `qa_366` pins 259 exact | Kept at 259; the uncut clutter was **11,965 shared-scatter pieces**, cut to 3,202 |
| Spray plumes 6–8 | 7 (`FallsSprayPlumes`) | Kept at 7, same 7 spots (pinned by `qa_441` and `qa_366`) |
| Wheel and cascade as one picture; move wheel 4–5 m sideways or pull cascade back | Cascade `(0.00, 11.60)` on the wheel centre line behind the wheel at `(0.00, 14.00)`; arrival eye sees the wheel unobstructed (`sight_on_wheel=true`) | **Kept both in place**; see section 2 for why this is the call |
| Wind perch reads as a box | 441/611 rebuilt it as a 22-part stone tower (pinned exact by `qa_611` in the suite); in the stills it still reads as a pale box with a flat cap | Kept the pinned 22-part stack; added a landing rail, timber X braces on the four lower faces and a weather vane with two streamers under `PerchDress`, and gave the body stone a tone that separates it from the sky |
| Arrival stations and friend sit near `(-12, 30)` | 441/444 already moved them: nearest stop to entry axis 16.0 m (`qa_441 axis_min`), Friend0 at `(-18, 30)`, axis 18.0 m | Confirmed; no further move needed |
| Nothing floats, overlaps or sinks | 2 frame shrubs floated 0.73–0.88 m; 3 core overlaps (boulder/bush at `(-6.4,27.6)`/`(-6.0,28.4)`, boulder/bush at `(1.6,18.6)`/`(2.8,18.6)`, bush/frame shrub at `(-4.6,30.2)`/`(-4.4,29.4)`) | Frame shrubs re-seated on the ground; the 3 bushes moved; 0 floats, 0 overlaps |

## 2. What changed, and why

### Shared scatter cut hard for Falls only

`ZONE_FLOW["falls"]` (was grass 0.70, flowers 0.50, shrubs 0.45, rocks 0.50,
mushrooms 0.40, trees 0.65, petals 0.50, blossoms 0.60, fireflies 18, route
margin 2.8, low clear 1.5, bed leaves 3) now reads: grass 0.16, flowers 0.16,
shrubs 0.25, rocks 0.50, mushrooms 0.18, trees 0.60, petals 0.14, blossoms
0.22, fireflies 8, route_margin 4.2, low_clear 2.2, bed_leaves 2 — the same cut
709 made for Words. Other zones use their own rows and are untouched. Falls
shared-scatter solids stay **28 before, 28 after** (collision smoke bar 24; no
tree or rock collider was lost or left behind, since scatter colliders are
created only in the loop that keeps each drawn tree/rock instance).

### Falls dress: same 259 pieces, moved off the lane and off each other

`FallsDress` stays 259 pieces in the same 8 families (191 grass, 5 bushes,
7 boulders, 19 flowers, 7 wind-ring flags, 4 wind posts, 24 path apron slabs,
2 frame shrubs) — pinned by `qa_366` (exact 259, 8 batches) and inside the
`qa_441` 200..290 bar. Inside that count:

- **Two lane-side grass drifts moved to the flanks:** `(-2.4, 19.4, r2.6)` ->
  `(-9.6, 21.6, r2.2)` and `(1.9, 19.0, r2.4)` -> `(12.2, 17.2, r1.9)`. Those
  two drifts (51 clumps) stood either side of the lane below the landing.
- **Lane-mouth boulder moved:** `(-2.9, 31.2, 0.62)` -> `(-12.8, 31.0, 0.62)`;
  it sat 2.9 m off the entry axis and overlapped the path apron.
- **Three bushes moved:** `(-4.6, 30.2)` -> `(-8.8, 27.4)` (was inside the frame
  shrub at `(-4.4, 29.4)`); `(-6.0, 28.4)` -> `(-11.4, 25.6)` (overlapped the
  boulder at `(-6.4, 27.6)`); `(2.8, 18.6)` -> `(6.4, 17.0)` (overlapped the
  boulder at `(1.6, 18.6)`).
- **Frame shrubs re-seated:** the blob sphere is 1.0 tall at scale 1 and
  y-scaled 0.62–0.80, so its centre at `size * 1.05` put the bottom 0.73–0.88 m
  in the air. The centre is now `size * 0.30`, so the bottom sits just under
  the ground (worst gap after 0.02 m at a bush). Same two shrubs, same spots.

### Wind perch: dressed for wind around the pinned tower

`qa_611_windperch` (in `run_suite.sh`) pins the `WindPerch` stack to exactly 22
mesh parts with named heights, the 3.6 x 6.4 x 3.6 collision box, `top` = ground
+ 6.4, and camera sight lines from the arrival path. That stack is unchanged
(`P611 PARTS total=22 ...` before and after). The perch read was improved around
it, all under `PerchDress` (new meshes, no collider, no light):

- **Landing rail** (`PerchRail`): 4 posts (0.12 m square) and 4 top rails
  (0.10 to 0.12 m thick) around the cap edge at ±1.74 m, so the top reads as a
  balcony/perch, not a flat cap.
- **Timber X braces** (`PerchBracesNS`, `PerchBracesEW`): two crossing beams on
  each of the four lower faces, between the base and the first band; they break
  the plain pale face into a built tower.
- **Weather vane** (`PerchVane`): a timber rod and arrow with an accent-colour
  tail fin and two accent streamers on the south-east cap corner.
- **Stone tone:** the body/tower stone lerp toward trunk 0.30 -> 0.46 (the same
  value as the Falls dress stone) so the tower no longer matches the pale sky.
  `qa_611` does not pin material colour; no height or size changed.

The added perch parts are visual only: the rail has no collider (a child can walk
through it at the cap edge), and the landing disc and `top` are unchanged.

### Decision: wheel and cascade stay on the centre line

The brief left the choice: move the wheel 4–5 m sideways, or pull the cascade
back. **I moved neither, and this is the call:**

1. Both moves are blocked by live bars I was told not to move. `qa_441` (in the
   suite) requires cascade `x` within 0.05 of 0.0 and `z` in 11.5..11.7, and
   wheel `z` within 0.5 of 14.0; `qa_366` requires wheel `(0, 14)` and cascade
   `(0, 11.6)`.
2. A pull-back was already tried and reverted in 441. The 5 m pull-back figure
   (low west pool 0.003 m from the walked wheel-to-falls-sub trail) comes from
   the 441 record and the `qa_441` code comment; it was not re-measured in 713,
   and the 441 audit notes there is no kept log for that z 6.6 trial. The kept
   z 10.6 trial (1 m pull-back) gives 16 low water vertices, nearest 1.044 m
   from the bowed trail (441 record/audit), which already fails the
   `qa_366` 1.25 m clearance bar.
3. The stills show the cascade already works as a gateway framing the wheel on
   the wheel's own centre line, not as two objects fighting: arrival-day and
   mid-day show the wheel inside the twin cascade's open stone gate, with the
   steps leading up to it, and the 441 sight line (`sight_on_wheel=true`) proves
   nothing blocks the wheel from the arrival eye.

If the owner still wants them separated, it needs a decision to change the 441
and 366 bars (the cascade footprint and its camera occluder move with it).

## 3. Measured counts before and after

Probe: `docs/qa/713/scripts/probe_713.gd`, windowed D3D12 on the real GPU,
1422x800 captured image (1152x648 logical canvas). Logs
`docs/qa/713/logs/probe-713-{before,after}.log`. Before was taken on the
unmodified `5642eea` tree (same probe, files stashed), after on the final tree.
Before: 53 checks / 2 failures (the 2 floating frame shrubs and the 3 real core
overlaps). After: **53 checks / 0 failures**, 52 s.

### Dress pieces

| Piece | Before | After |
| --- | ---: | ---: |
| `FallsDress` MultiMesh pieces (`falls_mm`) | 259 | 259 |
| — `FallsDressGrass` | 191 | 191 |
| — `FallsDressBushes` | 5 | 5 |
| — `FallsDressBoulders` | 7 | 7 |
| — `FallsDressFlowers` | 19 | 19 |
| — `FallsWindRing` / `FallsWindPosts` | 7 / 4 | 7 / 4 |
| — `FallsPathApron` | 24 | 24 |
| — `FallsFrameShrubs` | 2 | 2 |
| `FallsSprayPlumes` | 7 | 7 |
| Shared scatter total | 11,965 | **3,202** |
| — `ScatterGrass` | 10,518 | 2,336 |
| — `ScatterFlowerStems` / `Heads` | 646 / 646 | 399 / 399 |
| — `ScatterShrubs` | 13 | 7 |
| — `ScatterRocks` | 22 | 21 |
| — `ScatterMushroomStems` / `Caps` | 8 / 8 | 4 / 4 |
| — `ScatterPetals` | 82 | 23 |
| — `ScatterBlossoms` | 4 | 1 |
| — `ScatterFireflies` | 18 | 8 |
| **All counted pieces (Falls dress + plumes + shared scatter)** | **12,231** | **3,468** |
| Shared-scatter solid bodies | 28 | 28 |

Shared scatter falls **11,965 -> 3,202 (−8,763, −73.2%)**; all counted pieces
**12,231 -> 3,468 (−8,763, −71.6%)**. `FallsDress` itself is unchanged at 259
(441 already made the 514 -> 259 cut; the 441/366 pinned counts hold: 259
pieces, 8 families, 7 plumes).

### Arrival, mid-zone, edge, stop and perch camera counts

`frame_draws` and `frame_prims` are the engine rendering counters averaged over
6 settled frames at mist (the zone's day hour); `nodes`, `surfaces`,
`instances`, `tris`, `materials` and `material_keys` are the visible scene-mesh
tally for the island at that camera.

| View | Before | After | Change |
| --- | ---: | ---: | ---: |
| Arrival (child `(0,30)`, aim wheel) — frame draws | 520.3 | 520.0 | −0.3 |
| Arrival — frame primitives | 617,600 | **326,751** | **−290,849 (−47.1%)** |
| Arrival — visible instances | 13,208 | 4,477 | −8,731 |
| Arrival — triangles | 670,715 | **379,018** | **−291,697 (−43.5%)** |
| Arrival — nodes / surfaces | 587 / 596 | 593 / 602 | +6 / +6 |
| Arrival — materials / material keys | 319 / 212 | 318 / 214 | −1 / +2 |
| Mid (child `(0,21)`, aim wheel) — frame draws | 399.0 | 396.0 | −3.0 |
| Mid — frame primitives | 603,152 | **312,223** | **−290,929 (−48.2%)** |
| Mid — visible instances | 13,229 | 4,498 | −8,731 |
| Mid — triangles | 689,259 | **397,562** | **−291,697 (−42.3%)** |
| Mid — nodes / surfaces | 608 / 617 | 614 / 623 | +6 / +6 |
| Mid — materials / keys | 337 / 212 | 336 / 214 | −1 / +2 |
| Edge (child `(18,26)`, aim wheel) — frame draws | 476.5 | 482.3 | **+5.8** |
| Edge — frame primitives | 589,568 | **299,275** | **−290,293 (−49.2%)** |
| Edge — triangles | 674,975 | **383,278** | −291,697 |
| Stop (child `(-17,23)`, aim `falls-count`) — frame draws | 223.0 | 223.0 | 0 |
| Stop — frame primitives | 534,981 | **244,978** | **−290,003 (−54.2%)** |
| Stop — triangles | 672,635 | **380,938** | −291,697 |
| Perch (child `(5,30)`, aim perch) — frame draws | 333.0 | 339.0 | **+6.0** |
| Perch — frame primitives | 548,165 | **258,608** | **−289,557 (−52.8%)** |
| Perch — triangles | 670,715 | **379,018** | −291,697 |

Primitives fell by about 290,000 (47–54%) and triangles by 291,697 (42–44%)
at every view. Draws are flat at arrival, mid and stop; they rise by **+6 at the
perch view and +5.8 at the edge view** because the new perch dressing (three
perch MultiMeshes plus the six vane meshes) is in those frames — the same
dressing that makes the perch read as a perch. Active materials fall by 1 at
every view (arrival 319 -> 318, mid 337 -> 336, stop and perch 319 -> 318,
edge 317 -> 316); `material_keys` rise by 2 (212 -> 214) because the new
perch timber and accent keys are new keys, not more active materials.
`frame_draws` varies by ±1–2 run to run.

### `COST688` cost lines and bars

Both reads are mine, on the same machine: before on the unmodified `5642eea`
tree, after on the final tree (windowed, logs
`docs/qa/713/logs/smoke-{before,after}-roll_win.log`):

| Line | Before (`5642eea`) | After (713) |
| --- | --- | --- |
| `COST688 view pairs` | `pairs=12 add_draws=8.92 add_prims=1545.2` | `pairs=12 add_draws=6.83 add_prims=743.0` (one run; see note below) |
| `COST688 frames_seat` | `frames=195 vsync_off=1 before_mean_ms=16.54 lit_frame_ms=16.87 after_mean_ms=16.67 p95_ms=17.15 max_ms=17.75 over_22_2=0` | `frames=195 vsync_off=1 before_mean_ms=16.56 lit_frame_ms=17.31 after_mean_ms=16.68 p95_ms=17.16 max_ms=17.46 over_22_2=0` |
| `ROLL688 mesh` | `draws=9 tris=1460 materials=3` | `draws=9 tris=1460 materials=3` |

The stand-pair bars pass both times: before 8.92 <= 10.5 draws and 1,545.2 <=
2000 primitives; after **6.83 <= 10.5 draws and 743.0 <= 2000 primitives**.
**Correction (piece 715):** the `COST688 view pairs` after line does not
reproduce. Clean-window re-runs of `qa_roll_stand` on the same 713 product gave
`6.08 / 668.7` (standalone, 715) and `7.92 / 1134.5` (gate, 715), and the 714
audit on a clean window got `9.00 / 1563.0` (its before was `8.92 / 1523.2`).
The 713 after line was one run's value, not an effect of 713 (the Grove stand,
roll code and `qa_roll_stand.gd` did not change) and not proven to be a
throttled window; the stand-pair readout swings run to run with the rendered
stand-off frame. Every run is inside the bars (<= 10.5 draws, <= 2000 prims).
The seat frame bar passes both times: p95 17.15 -> **17.16 ms** (bar <= 22.2 ms),
max 17.75 -> 17.46 ms, **0 frames over 22.2 ms** both times. The Grove stand,
the roll code and `qa_roll_stand.gd` were not edited. The Falls total frame
draws above are the whole scene at the Falls cameras, not the 10.5-draw
stand-pair bar.

## 4. Walk, grounded props and overlaps

Windowed probe with real injected `InputEventKey` W; every segment reached its
target with no hole, no fall-through and no snag (`QA713 walk` lines, after):

| Segment | Frames | Walked | End clearance | Min / max clearance | Max drop | Holes / below | Max stall far | Reached |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: | --- |
| Arrival `(0,31.2)` → `(0,17.5)` (up the steps) | 119 | 14.24 m | 0.22 m | 0.02 / 1.18 | 0.07 | 0 / 0 | 0 | yes (remain 0.54 m) |
| Far side `(0,9.5)` → `(0,-6.0)` | 134 | 15.10 m | 0.02 m | 0.02 / 0.02 | 0.00 | 0 / 0 | 0 | yes (remain 0.40 m) |
| Left edge `(-15,31)` → `(-15,11)` | 176 | 19.61 m | 0.02 m | 0.02 / 0.02 | 0.01 | 0 / 0 | 0 | yes (remain 0.79 m) |
| Right edge `(19,31)` → `(19,11)` | 171 | 19.29 m | 0.02 m | 0.02 / 0.02 | 0.00 | 0 / 0 | 0 | yes (remain 0.71 m) |
| 11 stops (6 m toward the stop from each stop) | 28–29 each | 3.11–3.22 m | 0.02 m | 0.02 / 0.02 | 0.00 | 0 / 0 | 0 | yes, all 11 (remain 2.74–2.89 m) |

- Before values are identical for every segment (same frames, walked, clearance,
  holes and stalls), except the probe's first draft used a 0.6 m arrival radius
  on the left edge that overran the target; both before and after quoted here
  use the same final probe (0.9 m radius on edges).
- Arrival climbs the Falls steps on their ramp: clearance peaks at 1.18 m over
  the terrain as the child stands on the step slabs/landing, ends 0.22 m above
  terrain, `is_on_floor=false` at the end sample (she has just stepped off the
  flight); `qa_493_zone_flow` confirms the spawn -> wheel line is clear
  (`FLOWGUARD zone=falls line=18.0 m checked=14.6 m samples=30 blocked=0`).
- All 11 stops (5 stations + 6 puzzles) reach within 2.74–2.89 m of the stop
  centre, on the floor, 0.02 m clearance, zero stalls. Before the same.
- `qa_362_words_check` walk "through the gate" unchanged (Words).
- **Nothing a child could walk through before is solid now, and nothing solid
  was made walk-through:** no collider was added or removed. Falls solid bodies
  are 28 before and after (collision smoke `Authored trees and rocks are solid
  in falls (28)` both runs); the moved boulder/bushes and the re-seated frame
  shrubs never had colliders (dress MultiMeshes with `shadow=false` do not
  create bodies). The new perch rail and vane are visual only; the pinned
  WindPerch collision box is unchanged.
- Grounded prop check over the 252 checked `FallsDress` pieces (`checked=252`):
  before `floating_gt_0.30=2`, `worst_gap=0.88 at FallsFrameShrubs@(-4.4,29.4)`,
  `lowest_gap=-0.46`; after **`floating_gt_0.30=0`, `sink_lt_-1.20=0`,
  `worst_gap=0.02 at FallsDressBushes@(6.4,17.0)`, `lowest_gap=-0.46`**, and the
  715 pack probe names that lowest piece: `FallsDressBoulders@(-5.4,20.2)` (same
  -0.46 m before and after; inside the -1.20 m sink bar).
- Overlap check over the 18 core upright blocks (7 boulders, 5 bushes, 4 wind
  posts, 2 frame shrubs; the low ridge bank and flat path apron are ground
  cover, as in 709): **3 overlaps before -> 0 after**, minimum gap before
  −0.41 m, after **1.05 m** between `FallsDressBoulders@(-6.4,27.6)` and
  `FallsDressBushes@(-8.8,27.4)`.
- Stop room: ground pieces within 4 m of a stop fell **530 -> 128** (within 5 m
  1,198 -> 292; ground pieces counted 11,459 -> 3,019; nearest 3.00 -> 2.63 m).
- The 7 spray plumes keep their 7 fixed spots (`qa_441 plumes=7`).

## 5. Stills

Real-GPU D3D12 captures, 1422x800 PNG, 10 before and 10 after in
`docs/qa/713/before/` and `docs/qa/713/after/`:
`713-<tag>-{arrival,mid,edge,stop,perch}-{day,noon}.png` (day = mist, the Falls
start hour; noon = green-noon).

Viewed as 960 px downscaled copies: before arrival-day, arrival-noon, mid-day,
mid-noon, edge-day, stop-day, stop-noon, perch-day; after arrival-day,
arrival-noon, mid-day, mid-noon, edge-day, stop-day, perch-day, perch-noon.
Before edge-noon and perch-noon, and after edge-noon and stop-noon, were
captured but not individually viewed.

- **Arrival:** before, the lane led up the apron slabs and steps to the wheel
  framed inside the twin cascade's open stone gate, with grass drifts either
  side of the lane and station signs and frames left and right; after, the same
  composition with thinner ground: grass tufts and flowers still stand at the
  flanks and in the foreground, but there are fewer of them (9.5% of day pixels
  and 9.9% of noon pixels changed); the lane-side drifts and the lane-mouth
  boulder are off the lane, and the perch at the right shows its X braces and
  landing rail. The after still is thinner, not bare. No lighting shift seen
  between the two day stills.
- **Mid:** before and after are nearly the same picture (0.83% of day pixels
  and 2.28% of noon pixels changed): the wheel sits in the cascade gate behind
  the landing, with the "ALMOST" counter at left, and the foreground is not
  visibly cleaner in the after still. It reads as one gateway scene, not two
  objects fighting, in both.
- **Edge:** before, the pale tower read as a plain white box with a flat cap;
  after, the tower carries dark timber X braces on its lower faces, a landing
  rail around the cap and a teal weather vane with two streamers above it, and
  the body stone is a warmer tone against the sky. It reads as a built wind
  perch tower now; the beacon pole still stands in front of it on the east side.
- **Stop (`falls-count` at `(-17,17)`):** before, the stop ring, sign and friend
  stood in a field covered with fine repeated scatter and the waterfall cliff at
  right; after, the same stop in an open green field with sparse outer tufts,
  the cliff and sprays still at right, one boulder off at the far left edge. No
  floating prop seen.
- **Perch view `(5,30)`:** before, a pale box with a cap; after, rail, braces
  and vane visible against the sky.
- Stills are look evidence only, not a play-feel proof.

## 6. Focused probes and smoke set

Focused probes, run the same way before (unmodified `5642eea` tree, files
stashed) and after (final tree); headless, logs in
`docs/qa/713/logs/focused-{before,after}-*.log`:

| Probe | Before | After | Notes |
| --- | --- | --- | --- |
| `qa_441_look_cuts` | exit 0, 37 / 0 | **exit 0, 37 / 0** | Falls lines identical: cascade x 0.00 z 11.60, wheel z 14.00, plumes 7, dress 259, perch top 6.40 / 22 meshes, axis min 16.0, sight on landmark |
| `qa_443_words_landmarks` | exit 0, 49 / 0 | **exit 0, 49 / 0** | unchanged |
| `qa_444_look_cuts_2` | exit 0, 24 / 0 | **exit 0, 24 / 0** | Peaks dress 277 / 6 families; Falls Friend0 `(-18.0,30.0)` axis 18.00; Grove/Peaks lines identical |
| `qa_362_words_check` (not in `run_suite.sh`) | 59 / 1 | **59 / 1** | same pre-existing failure `WordsStoryArch adds no collider` (541 camera occluder; 709 record) |
| `qa_366_falls_check` (not in `run_suite.sh`) | 52 / 4 | **52 / 4** | same 4 pre-existing failures before and after: `all 7 spray plumes stand at their fixed spots (0 matched)` (headless MultiMesh readback), `FallsDress keeps its apron body and mill pool (11 children)` (stale expected count), `FallsTwinCascade adds no collider` (540 camera occluder), `the island keeps its 158 colliders ... (397)` (stale). Its 259-piece / 8-family check passes both runs |
| `qa_611_windperch` | exit 0, 40 / 0 | **exit 0, 40 / 0** | 22 WindPerch parts, stack/box/top/sight lines unchanged |
| `qa_493_zone_flow` | exit 0, 7 / 0 | **exit 0, 7 / 0** | `FLOWGUARD zone=falls ... blocked=0`; all 7 zones identical |
| `collision_smoke` | exit 0, 103 PASS / 0 | **exit 0, 103 PASS / 0** | `Authored trees and rocks are solid in falls (28)` both runs |
| `island_hours_smoke` | exit 0, 290 PASS / 0 | **exit 0, 290 PASS / 0** | unchanged |

Every PASS/FAIL line set of those 9 probes (masking only the `StaticBody3D`
instance number in the 441 sight line) is byte-identical between before and
after: the other zones are unchanged by count and signature.

Smoke set (`docs/qa/713/scripts/smoke-713.sh`, fresh data root and out dir per
run; before logs `smoke-before-*`, after logs `smoke-after-*`):

| Run | Before exit / checks | After exit / checks | After detail |
| --- | --- | --- | --- |
| `qa_roll_stand` windowed | 0, 116 / 0 (193 s) | **0, 116 / 0 (193 s)** | `COST688` lines in section 3; `ROLL688 mesh draws=9 tris=1460 materials=3` |
| `qa_roll_stand` headless | 0, 108 / 0 (115 s) | **0, 108 / 0** | `ROLL688 mesh draws=9 tris=1460 materials=3` |
| `qa_third_person` windowed | 0, 56 / 0 (43 s) | **0, 56 / 0 (44 s)** | — |
| `qa_third_person` headless | 0, 54 / 0 (34 s) | **0, 54 / 0** | — |
| boot windowed (`--qa-build-170`) | 0, 38 / 0 (44 s) | **0, 38 / 0 (46 s)** | `BUILD170_EXPORT ok=true checks=38 failures=0`, 9 stills |
| boot headless (`--qa-build-170`) | 0, 37 / 0 (29 s) | **0, 37 / 0** | `BUILD170_EXPORT ok=true checks=37 failures=0` |
| `hit_miss` | 0, 36 checks / 0 (7 s) | **0, 36 checks / 0** | own summary format |
| `qa_feel` windowed | 0, 13 / 0 (42 s) | **0, 13 / 0 (42 s)** | — |

Summary files: `docs/qa/713/logs/smoke-{before,after}-summary.txt` and
`focused-{before,after}-summary.txt`. The windowed after set ran alone on the
GPU; the before set also ran alone. Before windowed ran on the unmodified
working tree at `5642eea`; the before focused/headless runs ran with the two
product files stashed (tree at `5642eea`).

## 7. What is not proven, and what needs a human

- **The feel goal is not proven.** "Opened up, lane clear, perch reads as a
  perch" is judged from counts and stills, not by a child or a human playtest.
  The look needs a human look at the new stills and a live walk.
- **The wheel + cascade composition was not changed.** I decided to keep both
  on the centre line (section 2). If the review still reads them as fighting,
  that needs an owner decision to change the `qa_441` / `qa_366` placement bars;
  the 441 record says a 5 m cascade pull-back was measured and reverted (its
  kept z 10.6 trial already fails the trail clearance); that 5 m figure was not
  re-measured in 713.
- **The perch tower stack is pinned.** `qa_611` pins the 22-part `WindPerch`
  stack and collision box, so the tower itself was not rebuilt; the wind-perch
  reading was added around it (rail, braces, vane, stone tone) under `PerchDress`.
  The rail has no collider and can be walked through at the cap edge.
- **Draws rose +6 at the perch view and +5.8 at the edge view** from the new
  perch dressing, while primitives fell 47–54%. No frame-time measurement was
  taken on the Falls cameras; `COST688 frames_seat` is the Grove stand window,
  untouched and passing.
- **One machine / renderer / run.** Windows D3D12 on AMD Radeon Graphics, Dummy
  audio, 1422x800 captured image. No hardware controller, touch, ROG Ally, night
  hour beyond mist + green-noon, GL branch or exported build was checked.
- **No full clean-tree suite / export / build / reseal.** Only the focused
  probes and the 8-run smoke set (before and after) ran; `godot/VERSION` stays
  `godot-alpha.11.124`; no build, seal or Desktop copy was touched.
- **Stale probes stay stale.** `qa_362_words_check` (59/1, pre-existing camera
  occluder) and `qa_366_falls_check` (52/4, pre-existing headless readback and
  stale collider/child counts) are not in `run_suite.sh` and were not edited;
  both give the same lines before and after. `qa_441_look_cuts` remains the live
  Falls look bar and passes 37/0.
- **Bar limits on further cuts.** `qa_366` pins `FallsDress` to exactly 259
  pieces / 8 batches and the 7 plume spots; `qa_441` pins 200..290 pieces, 6–8
  plumes, cascade x/z and wheel z. `FallsDress` itself was therefore not cut
  below 259; a deeper Falls dress cut needs an owner decision on those bars.
- **Spray plume spots partly near props.** The plume at `(-8.2, 31.2)` stands
  about 1.9 m from the boulder at `(-9.8, 30.2)` (plume half-width 0.80 m,
  boulder radius 1.03 m); not overlapping by the probe's measure, not moved
  (spots pinned by 441/366).
- **No quantitative exposure check.** Exposure untouched; mist and noon stills
  were captured, most viewed, with no pixel/exposure metric.
- **Human look needed:** arrival at mist and green-noon (open lane, wheel in the
  cascade gate), the edge and perch views (does the rail/braces/vane dressing
  make the tower read as a wind perch), the `falls-count` stop view, and whether
  3,468 total pieces (3,202 shared scatter) is the right density for Falls.
