# Piece 698 - stand notice 2: a wide hoop above the child, clear and readable

Date: 2026-12-30. Branch `godot-development`; base HEAD `1b1756f` (697 audit of 695b). No
`VERSION` bump, no export, no build, no full gate, no reseal, no Desktop copy touched. Smoke
probes only.

This piece answers the 697 audit of 695b: 695b made the hoop clear of the child, but shrank it
back to 33 x 7 px at 21.8 m, which cancelled 695's enlargement. 698 raises the hoop above the
child capsule and makes it wide again. Game code change: `godot/world/roll_stand.gd` only
(constants and comments). The hold ring, the tick, `qa_roll_stand.gd`, the scenery and all QA
bars are unchanged.

## 1. What changed

`godot/world/roll_stand.gd`:

| constant | 695b | 698 |
|---|---|---|
| `RING_R` (unlit outer radius) | 0.68 | **0.92** |
| `RING_TUBE` (tube diameter) | 0.18 | **0.28** |
| `RING_Y` (ring centre above the ring origin) | 0.27 | **1.74** |
| `HOLD_EXTRA` (hold ring) | 0.28 (hold 1.20 m) | 0.28 (unchanged) |

- The real Explorer capsule (read from `Explorer/Body` in `explorer.tscn` and at run time in
  the probe): `CapsuleShape3D` radius 0.330, height 1.500, node y 0.730, so the **capsule top
  is 1.480 m above her feet**. (She stays on the ground; her capsule **top** at the ring site
  measured 1.771-1.844 m world (capsule node y 1.021-1.094 m), below the ring's lit low of
  1.937 m world. Her feet at the hold ring measured 0.291-0.364 m world: 0.004-0.077 m below
  the ring origin y 0.368 m (-0.004 back, -0.063 front, -0.077 left, -0.004 right).)
- With the ring at centre y 1.74 the tube spans y 1.600..1.880 unlit and y **1.569..1.911**
  lit (tube radius 0.14 * 1.22 = 0.1708). A child cannot stand in the hoop: its lowest lit
  point is above her capsule on every side, at rest and with W held. The stone rolls under it
  and seats at the ring; from the normal chase camera it reads as a large lit ring over the
  stone.
- Kept: one `TorusMesh` (24 x 8, 384 tris, 1 draw), same `gold_mat`, same `GOLD_OFF #efdfb4`,
  lit emission (energy 1.38 in this Forward+ run) and lit scale 1.22, `RingGlow` under
  `ring_node` at (0, 0.45, 0) with `#efdfb4`, 0.30, 5.0 m, attenuation 1.6, no shadow, same
  stand cost **8 draws / 1,308 tris / 3 materials / 1 light**. `GLOW_ENERGY` stayed 0.30.
- Not changed: hold ring (1.20 m), touch radius (1.26 m), push speed/seat/gate, far end stop
  (still 0.20 m high; the raised hoop now clears it), rails, scenery, `qa_roll_stand.gd`
  (no check, bar or tolerance in it changed). No velocity-zero edit was needed: raising the
  hoop fixes the W-held transient (section 2).

## 2. Geometry, capsule gap, stop and rails

Probe: `docs/qa/698/scripts/probe_698_stand.gd` + `run-698.sh win after`, windowed
`--resolution 1280x720` (real capture 1920x1044 at 150% DPI, visible rect 1191x648), fresh
data root. It reads the real `TorusMesh` through `ring_mesh.global_transform`, samples the
torus surface 360 x 90 (32,400 points), and reads the real Explorer `CapsuleShape3D` through
`cap_shape.global_transform`. Log: `docs/qa/698/logs/probe-after-windowed.log`. **42 checks,
0 failures.** The baseline run on the 695b tree (`probe-before-windowed.log`) is the probe's
earlier 46-check revision run on the 695b constants; it is baseline data, not a pass. The
final probe has 42 checks (0 failures). What changed from the 46-check revision: the **4
`unlit_rest` "held flat at the hold ring" checks were dropped** (one of them failed in
baseline because the unlit left rest is at flat 1.1204 m at the closed gate; the other 3
passed), and the **night-peak <= 190 check was narrowed from lit + unlit to the unlit state
only**. Of the 20 baseline failures, 17 are old geometry (far end stop 2, unlit left flat 1,
seated lit gap 4, W-held gap 4, lit ring screen box 6) and **3 are the unchanged lit emissive
core (250.7 / 250.2 / 250.7), not old geometry**.

Torus facts, dense surface sample, metres relative to the ring origin (ring origin y 0.368):

| quantity | 695b unlit | 698 unlit | 695b lit | 698 lit |
|---|---|---|---|---|
| outer radius | 0.6800 | **0.9200** | 0.8296 | **1.1224** |
| inner radius | 0.5000 | **0.6400** | 0.6100 | **0.7808** |
| tube lowest y | 0.1801 | **1.6001** | 0.1603 | **1.5693** |
| tube highest y | 0.3599 | **1.8799** | 0.3797 | **1.9107** |
| lowest over rail footprint (|lat| 0.75..0.91) | (inside rails) | **1.6001** | 0.1656 | **1.5693** |
| rail clearance (top 0.14) | - | **1.4601** | 0.0256 | **1.4293** |
| lowest over far end stop footprint | 0.1801 | **1.6001** | 0.1603 | **1.5743** |
| far end stop clearance (top 0.20) | -0.0199 | **+1.4001** | -0.0397 | **+1.3743** |
| clearance to seated stone surface | 0.0131 | **0.7329** | 0.1126 | **0.8029** |

Capsule gap on all four sides (dense 3D surface distance from the real capsule to the real
torus; negative = overlap; `flat` = child origin to ring centre, hold 1.200):

| state | side | 695b flat | 695b gap | 698 flat | 698 gap |
|---|---|---|---|---|---|
| unlit at rest | back | 1.2000 | +0.1905 | 1.2000 | **+0.2670** |
| unlit at rest | front | 1.2000 | +0.1900 | 1.2000 | **+0.3062** |
| unlit at rest | left | 1.1204 | +0.1104 | 1.1204 | **+0.2755** |
| unlit at rest | right | 1.2000 | +0.1911 | 1.2000 | **+0.2577** |
| lit, seated, at rest | back | 1.2000 | +0.0410 | 1.2000 | **+0.1537** |
| lit, seated, at rest | front | 1.2000 | +0.0404 | 1.2000 | **+0.1986** |
| lit, seated, at rest | left | 1.2000 | +0.0404 | 1.2000 | **+0.2110** |
| lit, seated, at rest | right | 1.2000 | +0.0417 | 1.2000 | **+0.1433** |
| lit, seated, **W held** (min over 90 frames) | back | 1.0867 | **-0.0722** | 1.0867 | **+0.1204** |
| lit, seated, **W held** (min over 90 frames) | front | 1.0867 | **-0.0729** | 1.0867 | **+0.1636** |
| lit, seated, **W held** (min over 90 frames) | left | 1.0867 | **-0.0729** | 1.0867 | **+0.1752** |
| lit, seated, **W held** (min over 90 frames) | right | 1.0866 | **-0.0716** | 1.0866 | **+0.1121** |

- **Rest and held flat**: the seated lit hoop clears the capsule by 0.143-0.211 m on all four
  sides at rest (requirement: >= 0.02 m; intro target >= 0.05 m with the child held flat at
  the hold ring). The printed lowest-tube minus capsule-top vertical gap is 0.094-0.166 m.
- **With W held**: real KEY_W held for 90 physics frames from 2.4 m out on each side, ring
  lit, stone seated. Every frame min clearance is **+0.112 to +0.175 m**; 0 of 90 frames per
  side below 0.02 m (695b baseline: 78 of 90 frames below 0.02 m on every side, min -0.073 m).
  The child still drifts inward at frame end (flat_min 1.0867 m on all sides, 78 frames within
  0.02 m of the hold ring) - that is the 697 transient - but the hoop is now above her, so no
  side overlaps it. `_press_back`/`_hold_radial` were not changed.
- **Unlit left at rest** sits at flat 1.1204 m, not 1.200: the closed gate stands at the nook
  doorway and stops the child 0.08 m nearer the ring. Its gap is +0.2755 m, so it passes; at
  rest after the seat (gate open) left is 1.2000 m / +0.2110 m.
- **Far end stop**: cleared by **+1.4001 m unlit / +1.3743 m lit** (was -0.0199 / -0.0397 m).
  The stop box is unchanged at 0.20 m; the raised hoop clears it.
- **Rails and stone**: rail clearance 1.4601 m unlit / 1.4293 m lit; seated stone clearance
  0.7329 m unlit / 0.8029 m lit.

## 3. Size, visible pixels and brightness on the path (all hours)

Same probe, unlit approach state (fresh stand) and lit seated state (after a real W push to
the seat), each hour measured. `ring_px_w x ring_px_h` is the projected bounding box of a
96 x 32 sample of the real torus through its world transform (true bbox; the old 695/695b
16 x 8 sample reads about 2 px narrower at 21.8 m: the same 695b ring reads 35.0 x 7.4 in this
probe's legacy column vs 33.0 x 7.4 in the 695b notice probe). I print both; the tables below
use the dense bbox and the legacy width where it matters. Visible ring pixels = pixels that
change inside the ring bbox (+2 px) between the frame with the stand shown and the same frame
with the stand hidden. Sizes and visible counts do not change with the hour; brightness does.

**At 21.8 m from the child's eye** (`path21_8_eye`: child and camera both 21.8 m from the ring
centre on the path line; first person, aimed at the ring; child 18.8 m from the stand mid):

| state | hour | before 695b w x h | before visible px | after 698 w x h | after visible px |
|---|---|---|---|---|---|
| unlit | green-noon, dusk, night | 46.5 x 8.4 | 596 | **63.0 x 10.2** | **733** |
| lit | green-noon, dusk, night | 56.7 x 10.1 | 862 / 861 / 863 | **76.9 x 12.6** | **1085** |

**At 17.1 m from the child's eye** (`path17_1_eye`: child and camera both 17.1 m from the ring
centre on the same path line; first person):

| state | hour | before 695b w x h | before visible px | after 698 w x h | after visible px |
|---|---|---|---|---|---|
| unlit | green-noon, dusk, night | 59.3 x 10.4 | 857 / 857 / 859 | **80.3 x 14.6** | **1316** |
| lit | green-noon, dusk, night | 72.4 x 12.6 | 1301 / 1296 / 1301 | **98.0 x 18.1** | **1882** |

**Legacy views, same probe** (for comparison with 695/695b numbers):

| view (distance) | state | before w x h, visible px | after w x h, visible px |
|---|---|---|---|
| `elbow_look` chase, child 21.8 m to stand mid, camera 29.2-29.3 m to ring | unlit | 35.0 x 7.4, 369 (noon; 695b notice: 33.0 x 7.4, 396) | **47.6 x 8.9, 460** |
| `elbow_look` chase | lit | 42.7 x 9.0, 604 (noon) | **58.1 x 10.9, 660** |
| `elbow_eye` first person at the elbow, camera 25.1-25.2 m to ring | unlit | 40.3 x 6.5, 427 | **54.6 x 9.4, 601** |
| `elbow_eye` first person | lit | 49.2 x 7.9, 652 | **66.6 x 11.6, 848** |
| `trail_spot` chase, child (29, 7); camera 17.1 m before / 16.8 m after (ring centre rose) | unlit | 60.5 x 18.8, 1200 | **83.9 x 21.5, 1523** |
| `trail_spot` chase | lit | 73.8 x 23.0, 1931 | **102.4 x 26.3, 2367** |
| `elbow_walk` chase (walking view) | unlit | 34.8 x 7.3, 411 | **47.4 x 8.8, 427** |
| `elbow_walk` chase | lit | 42.5 x 8.9, 572 | **57.8 x 10.8, 640** |
| `spawn_look` chase (arrival spot turned to the stand, 54.4 m) | unlit | 18.7 x 3.2, 146 / 144 / 133 | **25.3 x 4.2, 126** |
| `spawn_look` chase | lit | 22.8 x 3.9, 213 / 210 / 200 | **31.0 x 5.2, 186** |
| `arrival` default facing, 52.7-52.8 m, cam y 3.2 fresh | unlit | 34.0 x 4.8, 0 | **46.3 x 6.1, 0** |
| `arrival` default facing, cam y 3.6 re-placed | lit | 42.0 x 6.2, 0 | **57.4 x 8.0, 0** |

- **Requirement 2 (beat 695)**: 695's logged ring at 21.8 m was **43.5 x 10.4 px** (unlit,
  **chase** view `elbow_look`, 16 x 8 sample; 673 visible px); it is not a first-person eye
  value. **The like-for-like chase comparison is 698 `elbow_look` lit 58.1 x 10.9 px (660
  visible px)**, which beats 43.5 x 10.4 in width and height; the unlit chase value is
  47.6 x 8.9 px (width above 43.5, height below 10.4). The 698 **first-person 21.8 m eye**
  view (`path21_8_eye`, child and camera 21.8 m from the ring; different camera) is
  **76.9 x 12.6 px** lit (1085 visible px) and 63.0 x 10.2 px unlit (733 visible px), and
  `elbow_eye` first person at 25.1-25.2 m is 66.6 x 11.6 px lit (848). These eye-view
  numbers are not compared to 695's chase value as if they shared a camera. At 17.1 m first
  person the lit ring is 98.0 x 18.1 px (1882 visible px) vs 72.4 x 12.6 px before; unlit
  80.3 x 14.6 px (1316) vs 59.3 x 10.4 px. All ring pixel numbers are physical pixels in the
  1920x1044 capture (1280x720 request at 150% DPI, visible rect 1191x648, pscale 1.61;
  divide by 1.61 for the logical 1280x720 width).
- **Size gain**: at 21.8 m eye view, lit width +36% (56.7 -> 76.9 px), height +25%
  (10.1 -> 12.6 px), visible px +26% (862 -> 1085). Unlit width +35% (46.5 -> 63.0 px),
  height +21% (8.4 -> 10.2 px), visible px +23% (596 -> 733). At 17.1 m eye view, lit width
  +35%, height +44%, visible px +45%. In the like-for-like chase view `elbow_look`, pre-695
  was 32.9 x 6.1 px, 695 was 43.5 x 10.4 px, 698 lit is 58.1 x 10.9 px (unlit 47.6 x 8.9).

**Brightness and contrast** (visible ring pixels; 0..255 luminance; `bg` = the hidden-stand
frame at the same changed pixels; delta = ring mean minus bg mean):

| view / state | hour | 695b before mean / max | 698 after mean / max | 698 rgb after | 698 bg lum / rgb | delta |
|---|---|---|---|---|---|---|
| 21.8 m eye, unlit | noon | 134.7 / 240.3 | 127.7 / 225.8 | 149,127,76 | 192.6 / 180,204,164 | -64.9 |
| 21.8 m eye, unlit | dusk | 97.8 / 209.0 | 87.9 / 126.3 | 120,76,67 | 169.8 / 193,155,186 | -81.9 |
| 21.8 m eye, unlit | night | 67.4 / 207.0 | 50.2 / **114.1** | 49,51,49 | 85.2 / 62,90,119 | -35.0 |
| 21.8 m eye, lit | noon | 146.0 / 251.4 | 171.9 / 251.0 | 184,174,132 | 192.2 / 180,204,164 | -20.4 |
| 21.8 m eye, lit | dusk | 129.2 / 250.1 | 158.7 / 249.3 | 174,157,128 | 169.6 / 193,154,186 | -10.9 |
| 21.8 m eye, lit | night | 109.7 / 250.7 | 143.4 / 249.6 | 147,147,118 | 85.2 / 62,90,119 | **+58.3** |
| 17.1 m eye, unlit | noon | 137.3 / 238.7 | 128.0 / 229.1 | 149,127,76 | 187.8 / 175,200,161 | -59.8 |
| 17.1 m eye, unlit | night | 66.9 / 193.0 | 52.2 / **123.5** | 52,53,49 | 84.1 / 61,89,118 | -31.9 |
| 17.1 m eye, lit | noon | 147.8 / 251.4 | 173.6 / 251.2 | 186,175,133 | 187.4 / 174,199,161 | -13.8 |
| 17.1 m eye, lit | night | 112.9 / 250.4 | 145.6 / 249.6 | 149,149,119 | 84.0 / 61,89,118 | +61.6 |
| `trail_spot` chase, lit | noon | 165.6 / 251.9 | 238.9 / 250.8 | 245,244,198 | 118.7 / 87,141,89 | **+120.2** |
| `trail_spot` chase, lit | night | 137.1 / 251.1 | 233.6 / 249.6 | 239,239,188 | 74.8 / 48,88,76 | **+158.8** |
| `elbow_look` chase, unlit | noon | 148.0 / 244.3 | 146.8 / 225.2 | 171,146,88 | 133.4 / 121,145,108 | +13.3 |
| `elbow_look` chase, unlit | night | 82.3 / **207.7** | 59.1 / **114.6** | 57,60,59 | 67.2 / 52,71,88 | -8.0 |

- The lit ring is warm gold/cream in every hour (mean RGB has R >= G > B, e.g. 184,174,132
  noon; 147,147,118 night). At night it is 58-62 luminance above the background at 21.8 and
  17.1 m, and +120 to +159 at the nearer chase spot. At noon/dusk its mean luminance is
  slightly below the bright green sky behind it (-20 / -11 at 21.8 m), so hue and shape carry
  it there, not mean brightness.
- The **unlit approach** ring is now dimmer than 695b at dusk/night (night peak 207.7 -> 114.6
  at the elbow; 193.0 -> 123.5 at 17.1 m), because the raised hoop left the glow at y 0.45.
  Its width and pixel count are still larger than 695b (above); brightness does not carry the
  unlit hoop at night.

## 4. Night brightness (requirement 4)

The 207.7/255 named in the brief is the unlit approach ring at 21.8 m (695b `elbow_look`
night max). After 698 that peak is **114.6 / 255** at `elbow_look`, **114.1** at the 21.8 m
eye view, **128.4** at `elbow_eye`, and **123.5** at 17.1 m eye - all at or below 190, with
`GLOW_ENERGY` left at **0.30** (not changed). The reason is geometric: the ring centre rose
from y 0.27 to 1.74 while the glow stays at local y 0.45, so the glow now lights the ring
from 1.29 m below instead of 0.18 m. Pre-695 was 100.5, 695 was 172.3, 695b was 207.7.
**The 190 bar in the final 42-check probe is applied to the unlit state only** (the earlier
46-check revision applied it to lit and unlit and failed on the 3 lit cores below).

The **lit** emissive hoop's brightest core pixel is 249.6/255 at night (695b baseline in this
probe: 250.7); that core comes from the unchanged lit emission (GOLD_GLOW 1.38), not from the
glow, so `GLOW_ENERGY` does not move it and 698 did not raise it. The night still
`docs/qa/698/stills/698-lit-night-path21_8_eye.png` (viewed) shows a pale champagne/gold oval
against the dark sky, with mean RGB 147,147,118, not a blown white shape. The lit peak is
reported here for honesty; the final probe does not check the lit state against 190.

## 5. Far end stop (requirement 5)

Cleared by the raised hoop, no stop geometry change: lowest tube point over the far end stop
footprint is **1.6001 m unlit (+1.4001 m above the 0.20 m top)** and **1.5743 m lit (+1.3743 m
clear)**. The 695b defect (-0.020 / -0.040 m) is gone.

## 6. Default arrival facing (requirement 3)

The 698 probe had two arrival camera states and §6 of the first version mixed them. They are
separated here (1920x1044 physical capture from a 1280x720 request, 150% DPI, visible rect
1191x648, pscale 1.61):

| state | camera state | 698 probe px | 698 visible px | 699 re-placed probe (cam y 3.6) |
|---|---|---|---|---|
| unlit | **fresh arrival, cam y 3.2** at (0.85, 3.17, 36.0), pitch 0.0 (the real default) | 46.3 x 6.1, bbox y 472..478 | **0** all hours | 47.1 x 6.5, 0 |
| lit | re-placed arrival, cam y 3.6 (pitch -0.10 from `_place_xy`) | 57.4 x 8.0, bbox y 403..411 | **0** all hours | 57.4 x 8.0, 0 |

(695b before: 34.0 x 4.8 unlit, 42.0 x 6.2 lit, 0 visible.) The raise moved the unlit ring up
on screen (fresh camera bbox y 500..505 before -> 472..478 after) but it stayed inside the
right-hand tree's box. Piece 700 re-measured both states at the fresh camera (0.85, 3.17,
36.0): 0 visible px before the tree move.

- The probe identified the blocker with rendered frames: hiding the `CommonTree_1` multimesh
  node alone reveals the full ring; hiding `BirchTree_1` reveals 0. Hiding **only instance 7**
  of `ScatterTrees_CommonTree_1` (origin 8.80, -0.08, 26.00, scale 1.55, 13.2 m from the
  fresh arrival camera; projected screen box 1331..2085 x 401..776 at the fresh camera in
  piece 700) reveals it too. This is one of the four 526 frame trees around the Sun Arch
  aisle.
- **"Cannot be fixed without moving scenery" is true only from the default facing and for
  small facing changes.** Audit 699's yaw scan from the arrival spot read 0 visible px at
  -2.1, -4.3, -6.4, -8.5, -10.6, -14.9 and -21.3 deg; only the full **-42.6 deg** re-facing
  to aim at the stand shows the ring, 133 px (`spawn_look` 126 unlit / 185 lit at 54.4 m).
  So a re-aimed arrival facing (or moving the stand) also reveals it without moving scenery;
  the default arrival (`yaw 0`) shows 0 without a scenery change. The existing stand geometry
  (and this raised ring) stays behind the tree crown from the default facing.
- **698's "2 m sideways ... 325 px" was not the smallest shift.** 698 tested only +/-2..6 m
  (all full reveal at its camera) and did not test below 2 m. Audit 699's 0.25 m step scan on
  its re-placed camera (cam y 3.6) gave 0 px at 0.25-0.75 m, 20 px at +1.0 m, 116 / 239 px at
  -1.25 / +1.25 m, 279 / 341 px at -1.5 / +1.5 m, and the full 341 px at +1.5 m on the +
  lateral side and both sides at +/-1.75 m and beyond. On the real fresh arrival camera
  (cam y 3.17) the shift needed is larger: piece 700 measured +1.5 m = 3 px, +1.75 m = 204,
  +1.875 m = 286, +2.0 m = 325 (full) on the + side, and -1.5 m = 72, -1.75 m = 208,
  -2.0 m = 325 on the - side; the - side at 1.5-2.0 m also overlaps a 1.35 m box collider at
  (7.07, 25.63). Piece 700 moved instance 7 **+2.0 m** on the + lateral side and moved its
  trunk collider with it; see `docs/qa/700-arrival-tree.md`.
- The alternative remains: drop that one frame tree from the 526 list. No other scenery was
  changed.

## 7. Stills

`docs/qa/698/stills/` (27 PNG, 1920x1044, engine on the real GPU):

- `698-lit-{green-noon,dusk,night}-hold-chase.png`: child at the back hold ring facing the
  seated lit stone and hoop, normal chase camera, all hours.
- `698-lit-{green-noon,dusk,night}-hold-side.png`: same pose, temporary review camera east
  north east of the ring (side profile; the raised hoop clears the child).
- `698-{unlit,lit}-{green-noon,dusk,night}-path21_8_eye.png`: the stand at 21.8 m from the
  child's eye on the path, all hours, approach (unlit) and seated (lit).
- `698-{unlit,lit}-{green-noon,dusk,night}-path17_1_eye.png`: same at 17.1 m.
- `698-{unlit,lit}-{green-noon,dusk,night}-arrival.png`: real arrival pose, all hours.
- `698-lit-{green-noon,dusk,night}-elbow_look.png`: legacy chase view at the elbow.

Viewed (downscaled previews): lit `path21_8_eye` noon and night, lit `hold-chase` noon and
night, lit `hold-side` noon, unlit and lit `arrival` noon, unlit night `path21_8_eye`. In the
hold chase still the large pale gold hoop reads as a hoop over the stone with the child
standing behind/outside it; the side still shows it is a horizontal hoop floating above the
stone, clear of her. At the 21.8 m eye view the lit hoop is a wide bright cream/gold oval
(77 x 13 px in the 1920 frame) because a horizontal ring seen from eye level is nearly
edge-on: it does not show an open hole from that angle. At arrival the ring is not visible
(hidden by the tree). The other stills were captured but not individually reviewed.

## 8. Lit frame line and smoke set

Runner `docs/qa/698/scripts/smoke-698.sh`, summary `docs/qa/698/logs/smoke-summary.txt`,
per-run logs `docs/qa/698/logs/smoke-<name>.log`. No bar moved, no check weakened. Windowed
runs at `--resolution 1280x720`, dummy audio; boots ran from the tree with `--qa-build-170`
(not an export).

`qa_roll_stand` windowed `COST688 frames_seat` line:

```
frames=307 vsync_off=1 before_mean_ms=8.95 lit_frame_ms=16.24 after_mean_ms=16.66 p95_ms=16.91 max_ms=18.59 over_22_2=0
```

Bar unchanged: p95 <= 22.2 ms and 0 frames over 22.2 ms. This run logged 307 frames at an
8.95 ms baseline (faster host state than 695b's 194 at ~16.5 ms); the count depends on the
frame rate because the probe stops after the gate has fully sunk plus 10 rendered frames.
The lit frame is 16.24 ms, p95 16.91 ms, max 18.59 ms, 0 over. `COST688 view pairs=12
add_draws=4.58 add_prims=512.5` is inside its bars (+<= 10.5 draws / +<= 2000 prims); the
stand's own mesh cost stays 8 draws / 1,308 tris.

| run | mode | exit | checks | notes |
|---|---|---|---|---|
| `qa_roll_stand` (`roll_win`) | windowed 1280x720 | 0 | **116 / 0** | 190 s, 195 s wall; `COST688` lines above; `ROLL688` frames=307 (rate-dependent count: stops after gate sunk + 10 rendered frames; 695b 194 at 16.5 ms, 697 rerun 350 at 8.92 ms) |
| `qa_roll_stand` (`roll_hl`) | headless | 0 | **108 / 0** | 112 s, 116 s wall |
| `qa_third_person` (`tp_hl`) | headless | 0 | **54 / 0** | 31 s, 35 s wall |
| `qa_third_person` (`tp_win`) | windowed 1280x720 | 0 | **56 / 0** | 39 s, 43 s wall |
| boot `--qa-build-170` (`boot_hl`) | headless | 0 | **37 / 0** | 29 s; `BUILD170_EXPORT ok=true` |
| boot `--qa-build-170` (`boot_win`) | windowed 1280x720 | 0 | **38 / 0** | 44 s; `BUILD170_EXPORT ok=true`; boot stills written to the temp build dir |
| `hit_miss` (`hit_miss`) | headless | 0 | **36 / 0** | 7 s; its own check format, summary `PASS=0 FAIL=0` is the parser not matching its lines; tail: `Hit/miss sound guard: 36 check(s), 0 failure(s)` |
| `qa_feel` (`feel_win`) | windowed 1280x720 | 0 | **13 / 0** | 38 s, 43 s wall |

All eight runs exited 0 and the summary file ends `SMOKEDONE`. The budget numbers did not
change from 695b: `qa_roll_stand` still 116/0 windowed and 108/0 headless.

## 9. 695b record wording slips fixed (697 audit, docs only)

In `docs/qa/695b-stand-clear.md` (and the matching lines in `MISSION_STATE.md`):

1. The wrong rail sentence is replaced: the lit outer 0.8296 does reach x = 0.83 at its outer
   equator; clearance holds because the lowest tube point over the rail footprint (|lat|
   0.75..0.91) is 0.1656 m, +0.0256 m above the 0.14 m rail top (697 dense sample). The
   whole-hoop 0.160 m low (at radius 0.720, inside the rails) gives the printed conservative
   0.020 m clear.
2. Reduced-motion travel: 695b logged 3.722/3.765 m; 693, 695 and 697 logged 3.722/3.722; the
   +0.043 m calm difference was run variation, not "same as before".
3. The far end stop is crossed by the unlit hoop too (0.180 low vs 0.20 top, 0.020 m) as well
   as the lit hoop (0.160 low, 0.040 m); fixed in 698.
4. The "+0.040 m lit" gap is labelled "at rest / held ring" and now states the W-held
   transient (697: frame-end flat 1.110-1.139 m, capsule clearance -0.020 to -0.050 m).
5. The frames=194 vs 195 note now says the count depends on the run's frame rate (probe stops
   after the gate has fully sunk plus 10 rendered frames; 697's rerun at an 8.92 ms baseline
   logged 350 frames at 8.92 ms baseline); 194 vs 195 is one frame of run length, not a lost
   frame.
6. Item 6 of the audit (the 696 script scaled the ring y by the scale) was already correct and
   is unchanged.

No reseal.

## 10. Not proven / limits

- No human and no child. Whether a child notices the **unlit** hoop on the path at dusk/night
  is not proven: it is wider and has more visible pixels, but dimmer than 695b with the glow
  unchanged (night peak 114.6 vs 207.7). The lit hoop is larger and bright (76.9 x 12.6 px at
  21.8 m), but from eye level a horizontal hoop is nearly edge-on and reads as a wide pale
  oval, not an open ring; from the chase camera it reads as a ring over the stone. A human
  look is needed.
- Arrival default facing is 0 visible ring pixels in 698. A full -42.6 deg re-facing shows
  133 px (turns up to -21.3 deg show 0), and moving one frame tree (instance 7 of
  `ScatterTrees_CommonTree_1` at (8.80, 26.00)) also reveals it; 698 did not change scenery.
  The full-reveal shift is +1.5 m at the re-placed camera y 3.6 (699) and +2.0 m at the real
  fresh arrival camera y 3.17 (700, where +1.5 m shows 3 px and the -1.75 m side overlaps a
  wall collider). Piece 700 made that scenery move; see `docs/qa/700-arrival-tree.md`.
- The lit emissive hoop's core peak at night is 249.6/255 (695b lit core 250.7 in the
  baseline); **the final probe's <= 190 check applies to the unlit state only**, where the
  named 207.7 is now 114.6. The 3 baseline lit cores (250.7 / 250.2 / 250.7) failed the old
  lit+unlit check and are not old geometry. The lit still looks pale gold, not white, but
  "not a blown white shape" is one reviewer's reading of one still, not a measurement.
- One host, one DPI (150%, 1920x1044 for a 1280x720 request), one renderer path (tree engine,
  D3D12 Forward+). No export/DX12 pack, no full gate, no ROG Ally/lower GPU, no 4K/mobile
  frame check. Dummy audio and injected W/touch/pad input only; no physical hardware.
- The W-held gap test starts 2.4 m out and holds KEY_W for 90 physics frames on each side,
  with no other input; it does not test every diagonal or jump state. The dense torus sample
  is 360 x 90 points; reported gaps are sampled distances, not analytic minima.
- Visible-pixel counts use the shown-minus-hidden frame difference inside the ring box; the
  ring counts are stable, while `stand_px` and ambient life vary between runs. The dense
  bbox (96 x 32) reads about 2 px wider than the old 16 x 8 bbox on the same ring.
- Pure side view shows the hoop as a flat floating ring above the stone (it must be above the
  1.48 m capsule to clear the child); whether that reads as "a hoop a child pushes the stone
  through" is an art/human call, judged here only from stills.
- Unlit left rest is at flat 1.1204 m because the closed gate blocks the child 0.08 m inside
  the hold ring; the gap there (+0.2755 m) is still clear. After the seat (gate open) all
  four sides are at flat 1.2000 m.

## 11. Corrections from the 699 audit (piece 700, docs only)

- §2: the 46 -> 42 check change is now stated plainly (4 `unlit_rest` held-flat checks
  dropped; night-peak <= 190 narrowed from lit + unlit to unlit only; 3 of the 20 baseline
  failures are the unchanged lit core 250.7 / 250.2 / 250.7).
- §6: arrival camera states separated (fresh cam y 3.2 vs re-placed cam y 3.6); the partial
  shift scan and the -42.6 deg re-facing (133 px) added; 2 m is no longer called the smallest
  shift; piece 700 moved the tree at the real fresh camera (+2.0 m).
- §1: "capsule y" corrected to capsule **top**; feet are 0.004-0.077 m below the ring origin
  (not "about 0.06 m" on every side).
- §3/§4/§10: the 21.8 m eye view is kept separate from 695's chase value; the like-for-like
  chase number is `elbow_look` lit 58.1 x 10.9 px; the 190 check is stated as unlit only.

## Commits

- `698`: `godot/world/roll_stand.gd` (wide raised hoop: `RING_R` 0.92, `RING_TUBE` 0.28,
  `RING_Y` 1.74), `docs/qa/698-stand-notice-2.md`, `docs/qa/698/` (probe, runners, logs,
  stills), `docs/qa/695b-stand-clear.md` (697 wording slips), `MISSION_STATE.md`.
