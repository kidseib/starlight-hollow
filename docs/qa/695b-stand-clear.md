# Piece 695b - stand clearance fix (hoop vs child capsule and rails)

Date: 2026-12-30. Branch `godot-development`; base HEAD `a64ce97` (696 audit). No `VERSION`
bump, no export, no build, no full gate, no reseal, no Desktop copy touched. Smoke probes only.

This fixes the two defects that `docs/qa/696-audit-695.md` found in the 695 stand polish, and
the three wording slips in `docs/qa/695-stand-notice.md`. The 695 record keeps its tests and
numbers; a short note at its top points here.

## 1. What changed

Game code: `godot/world/roll_stand.gd` only.

- **Hold ring raised 1.00 -> 1.20 m.** `HOLD_EXTRA` 0.08 -> 0.28 (hold =
  `BALL_R + CHILD_R + PUSH_EXTRA + HOLD_EXTRA` = 0.55 + 0.33 + 0.04 + 0.28 = 1.20 m; touch radius
  `hold + TOUCH_BAND` = 1.26 m). The child's capsule radius is 0.33 m, so her nearest surface is
  at 1.20 - 0.33 = 0.87 m from the ball centre. The brief said "about 1.15 m"; 1.20 m is 0.05 m
  more. It lifts the lit capsule gap at rest and at the held ring to 0.040 m while the hoop
  outer stays at the old 0.67-0.68 m width (it does not hold while W is held: see section 3). (A 1.15 m hold alone cannot clear a 1.098 m lit hoop: 1.15 - 0.33 = 0.82 m. The
  capsule gap at 1.15 m would need a lit hoop outer below about 0.79 m for margin.)
- **Ring brought back to a modest radius and raised off the rails.** `RING_R` 0.90 -> 0.68,
  `RING_TUBE` 0.26 -> 0.18 (tube diameter; tube radius 0.090), `RING_Y` 0.18 -> 0.27.
  Unlit: outer 0.68, inner hole 0.50, tube spans y 0.180..0.360. Lit (uniform scale 1.22, as
  before): outer 0.8296, inner hole 0.610, tube radius 0.1098, tube spans y 0.160..0.380.
  Godot scales the mesh about the `Ring` node origin, whose y stays 0.270; the ring probe
  measured this transform. (The 696 audit script multiplied the y offset by the scale too; that
  would give a higher lit low of 0.220 m. The real transform gives the tighter 0.160 m used
  here.)
- **Kept as they were:** same `TorusMesh` (24 x 8, 384 tris, 1 draw), same `gold_mat`, same
  `GOLD_OFF #efdfb4`, same lit emission (`GOLD_COLOR`, energy 1.38 in this Forward+ run) and lit
  scale 1.22, same `RingGlow` `OmniLight3D` under `ring_node` (`#efdfb4`, 0.30, 5.0 m,
  attenuation 1.6, no shadow, at (0, 0.45, 0)). Stand cost measured **8 draws / 1,308 tris /
  3 materials / 1 light** (probe `CLEAR695B stand`).

QA probe: `godot/tools/qa/qa_roll_stand.gd` only. The hold ring moved, so the probe's
hold-derived anchors moved with it; no bar value or tolerance changed and no check was dropped:

- `hold_gap` and `touch_gap` are read from the stand's own constants (1.20 / 1.26 m).
- Push start spots moved from `hold + 0.15` at 1.00 m (= 1.15 m) to `hold + 0.15` at 1.20 m
  (= 1.35 m), so the walk-in to first touch is the same 0.09 m. The diagonal start keeps the
  same direction and the same 0.28 m beyond the hold ring (1.28 -> 1.48 m).
- The gap sampler window is `hold + 0.02` (was the fixed 1.02) and first touch is
  `hold + TOUCH_BAND` (1.26, was 1.06).
- Gap windows keep the same tolerances around the new hold ring: push/seat `gap_max <=
  hold + 0.05` (1.25, was 1.05), side and wrong-side closest `< hold + 0.02` (1.22, was 1.02);
  lower bound `BALL_GAP - GAP_SLACK` = 0.82 unchanged.
- Bars unchanged: `p95 <= 22.2 ms`, 0 frames over 22.2 ms, `draws <= 10.5`, `prims <= 2000`,
  push speed cap 2.6 m/s, stand cost and site rules. No look stop changed; the ring look anchor
  follows `ring_mesh.global_position`, and the new hold-ring stills use the stand's hold radius.

## 2. How it was measured

- `docs/qa/695b/scripts/probe_695b_clear.gd` + `run-clear.sh [win|hl]`: geometry (capsule gap
  unlit and lit on all four sides, rail low, seated stone, cost, material, glow), a real W push
  to the seat, live placement on all four sides at the hold ring in the lit state, and lit
  stills (chase back view, plus a side profile with a temporary `Camera3D` at
  `ring + (3.4, ground+1.55, -0.8)` looking between the ring and the child). Windowed run:
  26 checks, 0 failures; headless run: 26 checks, 0 failures. Logs
  `docs/qa/695b/logs/probe-clear-{windowed,headless}.log` and summaries.
- `docs/qa/695b/scripts/probe_695b_notice.gd` + `run-notice.sh`: the same views, size, visible
  pixels and brightness measurement as 695 (only the still prefix and a comment differ).
  Windowed at `--resolution 1280x720`; real window 1920x1044 (150% DPI), visible rect
  1191x648; pixel numbers below are in the 1920x1044 frame (divide by 1.5 for 1280x720 logical
  pixels). Log/summary: `docs/qa/695b/logs/probe-notice.log`, `probe-notice-summary.txt`.
- `docs/qa/695b/scripts/smoke-695b.sh`: the 8-run smoke set on the 695b tree, one fresh data
  root and out dir per run. Logs `docs/qa/695b/logs/smoke-*.log`, summary
  `docs/qa/695b/logs/smoke-summary.txt`.

## 3. Geometry numbers (audit defect fixes)

All values are in metres from the ball centre (the ring is centred on the seated stone; the
trough ground y is 0.368 at both the head and the ring, dy = 0.000).

| quantity | before 695 (690c) | 695 | 695b |
|---|---|---|---|
| hold ring radius | 1.000 | 1.000 | **1.200** |
| touch radius | 1.060 | 1.060 | **1.260** |
| ring outer radius, unlit | 0.670 | 0.900 | **0.680** |
| ring tube diameter | 0.120 | 0.260 | **0.180** |
| ring centre y | 0.090 | 0.180 | **0.270** |
| inner hole radius, unlit / lit | 0.55 / 0.671 | 0.640 / 0.781 | **0.500 / 0.610** |
| lit outer radius (x 1.22) | 0.8174 | 1.0980 | **0.8296** |
| capsule inner surface at hold | 0.670 | 0.670 | **0.870** |
| capsule gap, unlit (all 4 sides) | 0.000 (touching) | -0.230 (overlap) | **+0.190** |
| capsule gap, lit (all 4 sides, at rest / held ring) | -0.147 | -0.428 (overlap) | **+0.040** |
| tube lowest point, unlit | 0.030 | 0.050 | **0.180** |
| tube lowest point, lit | 0.017 | 0.021 | **0.160** |
| rail top | 0.140 | 0.140 | 0.140 |

- **Capsule gap, printed on all four sides** (`CLEAR695B side=...` lines): unlit back / front /
  left / right each `hold=1.200 capsule_inner=0.870 hoop_outer=0.680 gap=0.190`; lit each
  `hold=1.200 capsule_inner=0.870 hoop_outer=0.830 gap=0.040`. The live placement after the
  real push and `stand._seat()` also puts the child at `flat=1.200` on all four sides with
  `capsule_gap=0.040` (`CLEAR695B live side=...`). The 695 overlap of 0.428 m lit is gone.
  These gaps are at rest and at the held ring only. While W is held against the seated lit
  stone they do not hold: 697 measured frame-end flat 1.110-1.139 m and capsule clearance
  -0.020 to -0.050 m on the dense surface (the 698 baseline probe measured flat 1.087 m and
  -0.073 m); see `docs/qa/698-stand-notice-2.md`.
- **Rails:** the unlit outer 0.680 is inside the rails' inner faces (0.75), so the unlit hoop
  does not touch them. The lit outer 0.8296 reaches over the inner face, but the tube's lowest
  point over the whole hoop is 0.160 m (at radius 0.720, inside the rails), 0.020 m above the
  0.14 m rail top; the unlit low is 0.180 m, 0.040 m above. The lit outer 0.8296 does reach
  over the rail footprint (x = 0.83 at its outer equator, y 0.27). The clearance holds because
  the lowest tube point over the rail footprint (|lat| 0.75..0.91) is 0.1656 m, 0.0256 m
  above the 0.14 m rail top (697 dense sample); the whole-hoop low of 0.160 m gives the
  printed conservative 0.020 m clear. Probe check: `rail_clear` 0.040 unlit, 0.0256 lit, both
  pass. The 695 dip (0.075 m unlit / 0.035 m lit at the rail centre) is gone.
- **Seated stone clearance** (kept clear; the seated ball has r 0.55 at y 0.55; at ring y 0.27
  its radius is 0.473): unlit tube-circle distance 0.653 vs need 0.640, clear 0.013 m; hole
  0.500 vs stone 0.473, clear 0.027 m. Lit: distance 0.772 vs need 0.660, clear 0.113 m; hole
  0.610 vs 0.473, clear 0.137 m. Positive in both states. (The far end stop top at 0.20 is
  still crossed by the unlit hoop too: unlit low 0.180 m crosses it by 0.020 m, lit low
  0.160 m crosses it by 0.040 m. The 696 audit marked it not new and not blocking, and
  must-fix 2 named the rail tops 0.14. Fixed in 698.)
- **Push feel (real W, touch, pad, reduced motion; smoke `roll_win`):** walk-in touch at 0.05 s,
  first move at 0.07 s; steady speed 2.61 m/s (cap 2.6, same as the 693/695 logs); seat at
  2.15 s, first lit distance 0.000 m, gate open 899 ms, drop 1.800 m; push/first-touch sound
  count once; touch push s=3.94, pad partial s=1.040 speed 0.95, reduced-motion travel
  3.722/3.765 m (693 and 695 logged 3.722/3.722; the 0.043 m calm difference in this run is run
  variation, 0.00 m in 697's rerun). Child gap on push 1.13-1.22 m (hold 1.20), side contact held
  at 1.20 m, push-back held 1.09-1.16 m, wrong side held at 1.09 m. All `qa_roll_stand` checks
  pass (116/0 windowed, 108/0 headless). No bar moved.

## 4. Ring size, arrival and elbow views, night brightness

Projected torus bbox in px (1920x1044) and visible ring pixels (stand shown minus hidden):

| view (distance to ring) | before 695 w x h | 695 w x h | 695b w x h | visible ring px before -> 695 -> 695b (noon) |
|---|---|---|---|---|
| `elbow_look` chase, child 21.8 m / cam 29.3 m | 32.9 x 6.1 | 43.5 x 10.4 | **33.0 x 7.4** | 403 -> 673 -> 396 |
| `elbow_walk` chase, same stop, walking view | 32.8 x 6.1 | 43.4 x 10.3 | **32.9 x 7.3** | 387 -> 652 -> 429 |
| `elbow_eye` first person, 25.2 m | 38.0 x 5.0 | 50.2 x 9.4 | **38.0 x 6.5** | 394 -> 718 -> 446 |
| `trail_spot`, 17.1 m | 58.7 x 16.8 | 78.4 x 25.5 | **59.4 x 18.5** | 1343 -> 2137 -> 1268 |
| `spawn_look`, 54.4 m | 17.6 x 2.5 | 23.1 x 4.6 | **17.5 x 3.2** | 122 -> 190 -> 157 |
| `arrival`, 52.8 m, default facing | 32.0 x 3.8 | 42.3 x 6.8 | **32.0 x 4.8** | 0 -> 0 -> 0 |

At 21.8 m the ring is now **33.0 x 7.4 px** in the 1920x1044 frame (22.0 x 4.9 logical px at
1280x720). Against the old ring (32.9 x 6.1): width +0.1 px (+0.3%), height +1.3 px (+21%),
mean luminance noon 110.8 -> 147.7 (+33%), max 215.5 -> 244.3. Visible ring pixels are 396 vs
403 (-2%). The height did not fall back to 6.1 (the thicker tube raised it), but the width is
the old width, and both are smaller than 695 (43.5 x 10.4, 673 px) because the hoop had to
shrink to clear the capsule. At 17.1 m it is 59.4 x 18.5 px (vs 58.7 x 16.8 old, 78.4 x 25.5
in 695).

Ring brightness at the elbow (visible ring pixels, luminance 0..255):

| hour | mean lum before -> 695 -> 695b | max lum before -> 695 -> 695b | rgb after (695b) |
|---|---|---|---|
| green-noon | 110.8 -> 136.1 -> **147.7** | 215.5 -> 234.6 -> **244.3** | 167,149,88 |
| dusk | 75.1 -> 95.9 -> **110.0** | 120.1 -> 180.2 -> **209.4** | 139,101,80 |
| night | 46.1 -> 65.4 -> **83.5** | 100.5 -> 172.3 -> **207.7** | 87,85,66 |

Night peak pixel at 21.8 m is **207.7 / 255** (695: 172.3; before 695: 100.5). The order by
hour is kept (mean noon 147.7 > dusk 110.0 > night 83.5), but the night ring got brighter than
695 with the same glow: the raised ring top (lit tube top 0.380 m) is closer to the unchanged
glow at y 0.45 (695 lit tube top was 0.339 m), so the same light reaches it more strongly.
The glow was not changed (the brief says keep it as it is); if a human finds night too bright,
`GLOW_ENERGY` is still the one knob. Other views: `elbow_walk` mean 146.3/107.9/82.3, max
244.3/207.6/211.7; `elbow_eye` mean 132.9/97.6/67.5, max 244.2/203.9/190.6; `trail_spot` noon
mean 173.6, dusk 129.4, max 245.4/223.8; `spawn_look` mean 136.4/106.3/70.1. `stand_px` at the
elbow is 10317/10259/9693 (before 10528/10140/9629; 695 10675/10236/10102).

Arrival pose (spawn, facing north): the ring is still not visible (0 visible ring pixels in all
three hours; the stand is at the right edge behind the right-hand tree; `stand_px`
360/223/189 noon/dusk/night). Turned to the stand (54.4 m): 17.5 x 3.2 px, 157/153/149 visible
px, mean 136.4/106.3/70.1 (not hidden). The arch/station sign is still not what hides it at
arrival.

## 5. Lit frame line and cost

`qa_roll_stand` windowed `COST688 frames_seat` line (`docs/qa/695b/logs/smoke-roll_win.log`):

```
frames=194 vsync_off=1 before_mean_ms=16.56 lit_frame_ms=16.81 after_mean_ms=16.68 p95_ms=17.09 max_ms=17.74 over_22_2=0
```

Bar unchanged: p95 <= 22.2 ms and 0 frames over 22.2 ms. This run's window is 194 rendered
frames. The count depends on the frame rate: the probe stops after the gate has fully sunk
plus 10 rendered frames, so a faster run logs more frames. 697's rerun on a faster host state
logged 350 frames at an 8.92 ms baseline; 695b, 693 and 695 at about 16.5 ms baseline logged
194-195 frames. 194 vs 195 is one frame of run length, not a lost frame. Baselines: 693 gate
lit 17.11 / p95 17.11 / max 17.37 / over 0; 695 lit 17.19 / p95 17.10 / max 17.59 / over 0.
695b: lit 16.81, p95 17.09, max 17.74, over 0. No effect needed to be cut.

Draw/primitives pair line in the same run:
`COST688 view pairs=12 add_draws=4.75 add_prims=514.0 (stand on minus off, same camera)`
inside its bars (+<= 10.5 draws, +<= 2000 prims). This is again lower than 695 (4.83 / 674.2)
and 690a/691/692/693 (4.58-8.17 / 431.7-1419.3) while the stand's own mesh cost stays 8 draws /
1,308 tris; it is pair-sampling variation of the on/off scene draw count, not a mesh change
(see the 695 record note and the 696 audit observation).

## 6. Smoke set (on the 695b tree)

Runner `docs/qa/695b/scripts/smoke-695b.sh`, summary `docs/qa/695b/logs/smoke-summary.txt`,
per-run logs `docs/qa/695b/logs/smoke-<name>.log`. No bar moved, no check weakened. Windowed
runs at `--resolution 1280x720`, dummy audio; boots ran from the tree with `--qa-build-170`
(not from an export).

| run | mode | exit | result |
|---|---|---|---|
| `roll_win` `qa_roll_stand` | windowed | 0 | 116 checks, 0 failures (196 s); `frames_seat` p95 17.09, max 17.74, over 0 |
| `roll_hl` `qa_roll_stand` | headless | 0 | 108 checks, 0 failures (116 s) |
| `tp_hl` `qa_third_person` | headless | 0 | 54 checks, 0 failures |
| `tp_win` `qa_third_person` | windowed | 0 | 56 checks, 0 failures |
| `boot_hl` boot `--qa-build-170` | headless | 0 | BUILD170_EXPORT ok=true, 37 checks, 0 failures |
| `boot_win` boot `--qa-build-170` | windowed | 0 | BUILD170_EXPORT ok=true, 38 checks, 0 failures |
| `hit_miss` `qa_492_hit_miss_guard` | headless | 0 | 36 checks, 0 failures |
| `feel_win` `qa_feel` | windowed | 0 | 13 checks, 0 failures |
| probe `probe_695b_clear` | windowed | 0 | 26 checks, 0 failures |
| probe `probe_695b_clear` | headless | 0 | 26 checks, 0 failures |
| probe `probe_695b_notice` | windowed | 0 | PASS=1, FAIL=0 |

All 8 smoke runs and both probes are green.

## 7. Stills (1920x1044 PNG, engine on the real GPU)

`docs/qa/695b/stills/`:

- `695b-after-{green-noon,dusk,night}-{arrival,elbow_look,elbow_eye}.png` and
  `695b-after-{green-noon,dusk}-trail_spot.png`: the 695 views with the new hoop (unlit
  approach state, as in the 695 probe).
- `695b-lit-{green-noon,dusk,night}-hold-back.png`: after the real W push to the seat, the
  child on the hold ring, normal chase view toward the lit hoop and stone.
- `695b-lit-{green-noon,dusk,night}-hold-side.png`: the child on the back hold point facing the
  ring, side profile from a temporary camera east-north-east of the ring, lit state. The gap
  between her legs/feet and the lit hoop is visible in all three hours (4 cm capsule gap).

I viewed the arrival, elbow_look, trail_spot, hold-back and hold-side stills (noon, dusk and
night for the hold stills). The child stands outside the lit hoop; the hoop no longer crosses
her legs. The 21.8 m still shows a small pale hoop (33 x 7.4 px) with a brighter ring than
before. The lit ring is not photographed from 21.8 m (the 21.8 m stills are the approach state);
the lit 21.8 m proof is the probe numbers only.

## 8. 695 record wording slips fixed (docs only)

In `docs/qa/695-stand-notice.md`:

- Section 1: seated stone radius at y 0.34 is **0.51** (was 0.47); the clearance conclusion is
  unchanged.
- Section 4: the elbow ring bbox is **858..901 x 514..525** (was 862..897 x 514..524).
- Section 3: added the 695 `COST688 view pairs=12 add_draws=4.83 add_prims=674.2` line, with
  the lower numbers quoted and the reason: pair-sampling variation of the on/off scene draw
  count on this host (same low readings in 690a; stand mesh cost stayed 8 draws / 1,308 tris;
  pair check inside bars), not a cost change from 695. Also noted `elbow_eye` dusk `stand_px`
  falls 4.4% (12904 -> 12339).
- Added a one-line note that 695b corrected items 1-2; the 695 record keeps its own numbers.

No reseal; the 695 record is docs only.

## 9. Not proven / limits

- No human walk, no child: whether a new player notices the stand from the path and whether the
  ring "reads" at 21.8 m is judged from the probe numbers and stills only. Width at 21.8 m is
  back to the old 32.9 px (33.0), height is 7.4 px (old 6.1, 695 10.4), and visible pixels are
  396 (old 403).
- One host, one DPI (150%, 1920x1044 window for a 1280x720 request), one renderer path (engine
  on the tree, Forward+). No export/DX12 pack, no full 127-entry gate, no ROG Ally/lower GPU,
  no 4K/mobile frame measurement.
- Night peak pixel at 21.8 m rose to 207.7/255 (695: 172.3) with the unchanged glow and raised
  hoop. Whether that is too bright is a human call; `GLOW_ENERGY` is the one knob and was not
  changed here.
- Dummy audio, no physical hardware input; the touch/pad probes drive injected events. The
  lit hold side stills use a temporary review camera, not the gameplay chase camera.
- The far end stop (top 0.20 m) is still crossed by the unlit hoop (0.020 m) and the lit hoop
  (0.040 m), as in 690a/690c; 696 marked it not new and not blocking, and the brief's must-fix
  2 named the rail tops (0.14 m). Fixed in 698.
- The station point (18, 12) was not measured; the probe still stops 2.5 m earlier as in 690a.

## Commits

- `695b`: `godot/world/roll_stand.gd` (hold ring 1.20, ring 0.68 / 0.18 / y 0.27),
  `godot/tools/qa/qa_roll_stand.gd` (hold-derived anchors/windows, same tolerances),
  `docs/qa/695b-stand-clear.md`, `docs/qa/695b/` (probes, runners, logs, stills),
  `docs/qa/695-stand-notice.md` (wording slips + 695b note), `MISSION_STATE.md`.
