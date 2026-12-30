# Piece 695 - stand notice and ring size (look-and-feel polish)

Date: 2026-12-30. Branch `godot-development`; base HEAD `930d1dd`.
No `VERSION` bump, no export, no build, no full gate, no reseal, no Desktop copy touched.
Smoke probes only.

Note (695b): the 696 audit found that the 695 ring width crossed the child capsule and dipped
into the rail tops. Piece 695b (`docs/qa/695b-stand-clear.md`) fixes both: the hold ring is now
1.20 m and the ring is 0.68 outer / 0.18 tube / centre y 0.27. This file stays as the 695
record, with the wording slips below corrected.

## 1. What changed

One game file: `godot/world/roll_stand.gd`.

- **Ring (item 2).** The pale champagne floor hoop at the ring end of the trough
  (`Scenery.ring(ring_node, RING_R, RING_TUBE, Vector3(0, RING_Y, 0), gold_mat)`) went from
  outer radius 0.67, tube 0.12, centre y 0.09 to **outer radius 0.90, tube 0.26, centre y 0.18**
  (`RING_R`, `RING_TUBE`, `RING_Y`). Inner radius 0.64; the hoop spans y 0.05..0.31 and reaches
  the rails' outer faces (0.91 m), so it is now as wide as the trough and rises 0.17 m above the
  rail tops. Same `TorusMesh` (384 tris, 1 draw), same `gold_mat`, same colour `GOLD_OFF #efdfb4`
  (`GOLD_OFF` unchanged). The lit look is unchanged: emission on, scale 1.22 (`_apply_lit_look`).
  At 1.22 the lit ring reaches outer 1.10 m, inner 0.78 m; the seated stone (radius 0.55 at
  centre y 0.55) has radius about 0.41 at y 0.18 and 0.51 at y 0.34, so the lit ring clears the
  stone (computed, not photographed in 695).
- **Glow (item 1).** One `OmniLight3D` named `RingGlow` as a child of `ring_node`: colour
  `GOLD_OFF #efdfb4`, energy 0.30, range 5.0 m, attenuation 1.6, no shadow, at local (0, 0.45, 0)
  above the ring. No mesh, no draw, no triangle, no material, no prompt, no marker, no UI.
  It is hidden with the stand (`stand.visible = false`). Same absolute light at every hour.
  First trial at energy 0.55 was rejected: night ring max luminance 246.8 of 255 (noon 247.5),
  which is not quiet at night. Reduced to 0.30 and re-measured (numbers below).

Stand cost (`stand.mesh_cost()` + probe count): **draws 8, tris 1308, materials 3** (unchanged);
lights 0 -> 1.

## 2. How it was measured

- Probe `docs/qa/695/scripts/probe_695_notice.gd`, runner `docs/qa/695/scripts/run-695.sh <tag> [diff]`.
  Windowed (`--resolution 1280x720`, dummy audio, engine on the tree, not the export).
  On this host the real window was **1920x1044** (150% DPI), visible rect 1191x648, so all
  pixel numbers below are in the 1920x1044 frame; divide by 1.5 for 1280x720 logical pixels.
- Size: the torus surface is sampled, projected with `cam.unproject_position(...)` times
  `pscale = frame size / visible rect`, and the printed `ring_px_w x ring_px_h` is the projected
  pixel bbox of the ring.
- Visible pixels and brightness: the frame with the stand shown minus the same frame with
  `stand.visible = false` (difference >= 10 per channel) gives the visible stand pixels
  (`stand_px`) and the visible ring pixels (`ring_visible_px`, inside the ring bbox). Ring
  brightness is luminance on the shown frame over the visible ring pixels (0..255).
- Views (same stops as 690a): `arrival` = Grove spawn (0, 32) with the arrival yaw (facing
  north); `spawn_look` = same spot turned to the stand (54.4 m from the ring);
  `elbow_walk` = child walked 8 s along the real trail from spawn, camera facing the walk
  direction (child (18.1, 14.5), chase camera 29.3 m from the ring, child 21.8 m from the stand
  middle); `elbow_look` = same stop aimed at the stand; `elbow_eye` = first person at the elbow
  (25.2 m from the ring); `trail_spot` = (29, 7), the 690a trail arrival spot (camera 17.1 m
  from the ring). Hours: `green-noon`, `dusk`, `night`.
- Stills (1920x1044 PNG): `docs/qa/695/stills/695-before-<hour>-<view>.png` and
  `695-after-<hour>-<view>.png` for views `arrival`, `elbow_look`, `elbow_eye`
  (hours green-noon, dusk, night) and `trail_spot` (green-noon, dusk); debug diff images
  `695-debug-diff-{before,after}-trail_spot.png`. Logs: `docs/qa/695/logs/probe-before.log`,
  `probe-after.log`, `probe-*-summary.txt`.
- The before run used an earlier print line without the frame-size field; values are the same
  metrics on the same stills (frame size from the PNG: 1920x1044).

## 3. Numbers

### Ring on-screen size (projected bbox, px in the 1920x1044 frame) and visible ring pixels

| view (distance to ring) | before w x h | after w x h | width | height | visible ring px before -> after (noon) |
|---|---|---|---|---|---|
| `elbow_look` chase, 21.8 m child / 29.3 m cam | 32.9 x 6.1 | **43.5 x 10.4** | +32% | +70% | 403 -> 673 (+67%) |
| `elbow_walk` chase, same stop, walking view | 32.8 x 6.1 | 43.4 x 10.3 | +32% | +69% | 387 -> 652 (+68%) |
| `elbow_eye` first person, 25.2 m | 38.0 x 5.0 | 50.2 x 9.4 | +32% | +88% | 394 -> 718 (+82%) |
| `trail_spot`, 17.1 m | 58.7 x 16.8 | 78.4 x 25.5 | +34% | +52% | 1343 -> 2137 (+59%) |
| `spawn_look`, 54.4 m | 17.6 x 2.5 | 23.1 x 4.6 | +31% | +84% | 122 -> 190 (+56%) |
| `arrival`, 52.8 m, default facing | 32.0 x 3.8 | 42.3 x 6.8 | (behind foliage) | | 0 -> 0 |

In 1280x720 logical pixels (frame / 1.5): at the elbow chase view the ring is
**21.9 x 4.1 -> 29.0 x 6.9 logical px**; first person **25.3 x 3.3 -> 33.5 x 6.3**;
at 17.1 m 39.1 x 11.2 -> 52.3 x 17.0. Rounding: about 29 x 7 logical px at 21.8 m.

### Ring brightness (visible ring pixels, luminance 0..255) and stand pixels

| view | hour | ring mean lum before -> after | ring max lum before -> after | ring rgb after (noon/dusk/night) | stand_px before -> after |
|---|---|---|---|---|---|
| `elbow_look` | green-noon | 110.8 -> 136.1 (+23%) | 215.5 -> 234.6 | 157,136,82 | 10528 -> 10675 |
| `elbow_look` | dusk | 75.1 -> 95.9 (+28%) | 120.1 -> 180.2 | 124,86,73 | 10140 -> 10236 |
| `elbow_look` | night | 46.1 -> 65.4 (+42%) | 100.5 -> 172.3 | 66,67,57 | 9629 -> 10102 |
| `elbow_walk` | green-noon | 112.1 -> 136.8 | 222.5 -> 232.0 | 157,137,82 | 9446 -> 9864 |
| `elbow_walk` | dusk | 75.6 -> 96.2 | 121.6 -> 178.0 | 125,86,73 | 9400 -> 9718 |
| `elbow_walk` | night | 46.8 -> 65.4 | 98.5 -> 167.8 | 66,67,57 | 9688 -> 9980 |
| `elbow_eye` | green-noon | 101.6 -> 127.9 | 223.2 -> 239.3 | 149,127,77 | 17158 -> 17682 |
| `elbow_eye` | dusk | 70.5 -> 88.9 | 120.1 -> 182.1 | 119,78,68 | 12904 -> 12339 |
| `elbow_eye` | night | 41.4 -> 56.6 | 96.5 -> 166.2 | 57,57,52 | 15295 -> 15724 |
| `trail_spot` | green-noon | 121.6 -> 162.9 (+34%) | 204.6 -> 237.6 | 185,165,97 | 45081 -> 45466 |
| `trail_spot` | dusk | 74.9 -> 111.7 (+49%) | 112.2 -> 188.0 | 140,103,80 | 43841 -> 45502 |
| `spawn_look` | green-noon | 115.4 -> 135.0 | 221.3 -> 238.5 | 149,136,95 | 2048 -> 2153 |
| `spawn_look` | dusk | 88.3 -> 102.3 | 125.9 -> 186.9 | 128,92,88 | 1642 -> 1694 |
| `spawn_look` | night | 45.2 -> 61.5 | 91.7 -> 166.3 | 60,62,60 | 1631 -> 1580 |
| `arrival` | green-noon | 0 -> 0 | 0 -> 0 | - | 333 -> 347 |
| `arrival` | dusk | 0 -> 0 | 0 -> 0 | - | 247 -> 240 |
| `arrival` | night | 0 -> 0 | 0 -> 0 | - | 194 -> 201 |

Night is the dimmest hour after the change (mean 65.4 vs 136.1 at noon at the elbow), but the
night ring is no longer near-black (before rgb 44,47,46) and its peak pixel rose to 172 of 255
(white specks are not present in the night still; the hoop is a pale dim line). The glow pool on
the ground is small: `stand_px` at the elbow rises only about 1-5% (the ring and the trough bed
under it carry most of the change; one view falls, `elbow_eye` dusk 12904 -> 12339, -4.4%).

### Frame cost (lit-frame bar, unchanged: p95 <= 22.2 ms, 0 frames over)

`qa_roll_stand` windowed, `COST688 frames_seat` line (docs/qa/695/logs/smoke-roll_win.log):

```
frames=195 vsync_off=1 before_mean_ms=16.53 lit_frame_ms=17.19 after_mean_ms=16.68 p95_ms=17.10 max_ms=17.59 over_22_2=0
```

Baseline in the 693 gate on `11a5e72` (same stand code without the glow): `before_mean_ms=16.53
lit_frame_ms=17.11 after_mean_ms=16.69 p95_ms=17.11 max_ms=17.37 over_22_2=0`. The lit frame is
17.19 ms vs 17.11 ms (noise), p95 17.10 ms, 0 frames over 22.2 ms. Bar kept, no effect needed
to be cut for cost. The light was cut once for the night look (0.55 -> 0.30, see section 1).

The same 695 windowed run also printed (the scene draw/primitives difference of the stand on
minus off, same camera):

```
COST688 view pairs=12 add_draws=4.83 add_prims=674.2 (stand on minus off, same camera)
```

That is lower than the 691/692/693 readings (`7.67 / 1274.3`, `8.00 / 1411.0`, `8.08 / 1419.3`),
but it is not a cost change from 695: the stand's own mesh cost is unchanged at 8 draws / 1,308
tris (the ring is still 1 draw / 384 tris and the glow adds no draw), the pair check stayed
inside its bars (+<= 10.5 draws, +<= 2,000 primitives), and the same low readings occurred in
690a before this piece (gate2 `4.83 / 667.0`, trial3 `4.83 / 686.0`). It is pair-sampling
variation of the on/off scene draw count on this host; the next full gate should confirm the
number on the pushed tree.

## 4. Item 1 verdict: can a new player spot it from the path?

What the numbers and stills show:

- From the default arrival pose (spawn, facing north) the ring is **not visible**: 0 visible ring
  pixels before and after; the stand sits at the right edge of the frame (bbox x 1522..1837 of
  1920) behind the right-hand tree, with 333 -> 347 changed pixels showing through. The arch /
  station sign is not what hides it there; the frame edge and foliage do.
- Turned toward the stand from the same arrival spot (54.4 m): the ring is visible, 122 -> 190
  px, 17.6 x 2.5 -> 23.1 x 4.6 px, mean lum 115.4 -> 135.0 (noon). It is not fully hidden.
- From the trail at the stand distance (elbow, child 21.8 m from the stand middle; 690a live
  look stop (18.1, 14.5)): the stand is **not** behind the sign here. The station sign is at the
  left of the frame and the stand shows 9409-10675 changed pixels with the ring at 858..901 x
  514..525. The ring went from a thin pale sliver (32.9 x 6.1 px, 403 px visible) to a clearly
  thicker, raised pale-champagne hoop (43.5 x 10.4 px, 673 px visible, mean luminance +23% noon,
  +28% dusk, +42% night), and the trough bed around it is softly brighter.
- At the 9 m trail arrival spot (17.1 m to the ring, green-noon still
  `695-after-green-noon-trail_spot.png` vs `695-before-green-noon-trail_spot.png`) the hoop is
  now a bold pale ellipse around the trough end (78.4 x 25.5 px vs 58.7 x 16.8 px, 2137 vs 1343
  visible px, mean lum 121.6 -> 162.9).

Honest statement: a child who looks at the stand from the trail elbow now sees a wider, thicker,
brighter pale hoop and a softly lit trough end, and from 9 m it reads clearly as a ring. From the
default arrival facing the stand is still not in view (right edge, behind a tree), so a child
must look right or walk the trail to see it. **I cannot prove with these tools that a child who
does not know to look will notice it.** That needs a human walk (see section 6). No still was
saved from the exact station collider point (18, 12); the probe stops where the 690a live look
stopped (2.5 m before the station), so "not behind the sign" is measured at that stop only.

## 5. Item 2 verdict: does the platinum ring read at 21 m?

- At 21.8 m (child distance from the stand middle, chase camera 29.3 m from the ring):
  **32.9 x 6.1 -> 43.5 x 10.4 px** in the 1920x1044 frame (21.9 x 4.1 -> 29.0 x 6.9 logical px at
  1280x720). First person at 25.2 m: **38.0 x 5.0 -> 50.2 x 9.4 px** (25.3 x 3.3 -> 33.5 x 6.3
  logical px). Width +32%, height +70-88%, visible ring pixels +67-82%.
- Chosen route: rim thickness (tube 0.12 -> 0.26) and size (radius 0.67 -> 0.90), whichever
  costs less: same mesh, same 384 tris, same 1 draw, no new material, no new geometry family.
  Same pale champagne colour `#efdfb4`; noon rgb goes from 129,110,65 to 157,136,82 (brighter
  from the glow, same hue family).
- Honest limit: at 21.8 m in a 1280x720 logical window the ring is still only about 29 x 7
  logical px. It reads as a distinct pale hoop, not as a big feature; the shape reads clearly
  only from about 17 m and nearer (52 x 17 logical px at the 9 m spot). The 21 m view was
  judged from stills and pixel numbers, not by a walking player.

## 6. Smoke set (after both changes, on the 695 tree)

Runner `docs/qa/695/scripts/smoke-695.sh` (fresh data root and out dir per run, windowed at
`--resolution 1280x720`, dummy audio), summary `docs/qa/695/logs/smoke-summary.txt`, per-run
logs `docs/qa/695/logs/smoke-<name>.log`. No bar moved, no check changed.

| run | mode | exit | result |
|---|---|---|---|
| `roll_win` `qa_roll_stand` | windowed | 0 | 116 checks, 0 failures (189 s); `COST688 frames_seat` p95 17.10 ms, over_22_2=0 |
| `roll_hl` `qa_roll_stand` | headless | 0 | 108 checks, 0 failures (112 s) |
| `tp_hl` `qa_third_person` | headless | 0 | 54 checks, 0 failures |
| `tp_win` `qa_third_person` | windowed | 0 | 56 checks, 0 failures |
| `boot_hl` boot `--qa-build-170` | headless | 0 | BUILD170_EXPORT ok=true, checks=37, failures=0 |
| `boot_win` boot `--qa-build-170` | windowed | 0 | BUILD170_EXPORT ok=true, checks=38, failures=0 |
| `hit_miss` `qa_492_hit_miss_guard` | headless | 0 | 36 checks, 0 failures |
| `feel_win` `qa_feel` | windowed | 0 | 13 checks, 0 failures |
| probe `probe_695_notice` | windowed | 0 | PASS=1, FAIL=0 (after) |

Note: the headless `qa_roll_stand` counts 108 checks and windowed 116 (the probe skips the
frame-timing checks headless, as before). The boots ran from the tree with `--qa-build-170`
(the 690a smoke convention), not from an export.

## 7. Not proven / limits

- No human walk, no child, no eye tracking: whether a new player actually notices the stand
  from the path and whether the ring "reads" at 21 m to a player is judged from the stills and
  numbers only.
- One host, one DPI (150%, window 1920x1044 for a 1280x720 request), one renderer path (engine
  run on the tree). No 4K/mobile/lower-end GPU frame measurement; frame cost was measured
  windowed on this machine only, and the glow adds one omni light per stand (no shadow).
- No export build, no DX12 pack run, no full gate; the 693 gate numbers are only the baseline
  for the lit frame.
- The lit ring look (emission, scale 1.22, now outer 1.10 m) was not photographed in 695; the
  lit-state checks in `qa_roll_stand` pass (116/0) and clearance to the seated stone is
  arithmetic, not a still.
- Physical hardware input (pad, touch) and audio were not exercised here; those runs are
  headless/dummy-audio smoke probes.
- The night peak ring pixel (172 of 255) was left as is; if a human finds it too bright at
  night, lower `GLOW_ENERGY` in `godot/world/roll_stand.gd` (one constant) and re-run
  `docs/695` probe and `qa_roll_stand`.

## Commits

- `695 code + record`: `godot/world/roll_stand.gd` (ring size/rim, `RingGlow`),
  `docs/qa/695-stand-notice.md`, `docs/qa/695/` (probe, runners, logs, stills),
  `docs/qa/694-audit-693.md` (694 audit record, was untracked), `MISSION_STATE.md`.
  Base `930d1dd`.
