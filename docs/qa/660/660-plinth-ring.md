# 660 — the gold ring on the payoff plinth must read as the goal

Date: 2026-12-29. Tree: `godot-development` at `29adb36` plus this piece.
Build 11.117 is sealed and untouched; nothing was exported. The 659 caption-hold
work (`dc0f83b`) is unchanged.

Outcome in one line: in the ending's dusk light the plinth ring was a 3.5 cm
cream hairline seen edge-on; it is now a 2.3 m / 10 cm amber-gold band plus two
crossed 1.8 m upright gold hoops around the heart (same gold as the pylon, no
new light), and it reads as a gold goal from near, mid and far.

## 1. First look — before stills

Stills: `docs/qa/660/stills/before/plinth-{near,mid,far,far-hud}.png`
(1200x690; first person, `explorer.third_person = false` + `_apply_view()`,
child eye 1.45 m, aimed at plinth + (0, 0.85, 0); HUD hidden for the three
distance stills, shown for `-far-hud`). Probe `docs/qa/660/scripts/qa_660_plinth.gd`,
runner `run-660.sh`, log `logs/before.log` (7 checks / 0 failures, 58 s,
stderr 0). State: Words, `star-wick`, `star-lantern-lit`, `story-ending`, all
seven `lantern-<zone>` flags, `hour.apply_hour("dusk", false)`:
`PLINTH660 hour=dusk fog=0.000524 ambient=0.883 ending=true zone=words lit=true`.
Poses: gap 4.5 / 11 / 21 m on the north approach at x = -34, z = -23 / -16 / -6;
all three see the ring on screen, unoccluded (`POSE660 ... occluded=false`).

What was hard to see, and why:

- **Near (4.5 m).** The ring is a thin pale-cream oval (a hairline) around a
  bright white socket. It does not read as gold; it reads as a white blob with
  a pale outline. The dark bush in front-left covers its left third, and the
  ring is almost flat: from eye height its 1.56 m circle projects as a narrow
  ellipse. Cause: tube 0.035 m (radius 0.78 m), horizontal, at y 0.64, and
  `Scenery.material("#ffd36e", 0.70)` which on Forward+ mixes 45 % cream into
  the emission and lowers it to 0.60 — so it is cream, close to the sand.
- **Mid (11 m).** A ~15 px pale sliver at the pylon foot, left half behind the
  bush; the white socket dot is bigger than the ring line and pulls the eye to
  a pebble, not to a ring.
- **Far (21 m).** The ring is about a 10 px pale line merged with the pylon's
  own yellow base and the guide bee; the socket is a white dot. No ring shape,
  no goal read. (The far pose also stands under the "Shift Duck under" cover —
  its HUD prompt is visible in `-far-hud` — and the first-person blaster view
  model sits lower right; both are the real in-game view.)
- In one word: at distance the ring had too little **mass** (3.5 cm edge-on)
  and the wrong **colour** (cream, not gold) to stand against the tan sand,
  the amber pylon and the pale dusk sky.

(A first probe pass had the third-person player body still drawn in first
person and shot the inside of the child's own model; the probe now calls
`explorer._apply_view()` and `camera_push = Vector3.ZERO`. Those frames were
overwritten.)

## 2. What changed

`godot/world/adventure/starlight_lantern.gd`, `_build_plinth()` and `_apply_lit()` only:

| part | before | after |
|---|---|---|
| main ring `plinth_ring` | outer r 0.78 m, tube 0.035 m, y 0.64, `Scenery.material("#ffd36e", 0.70)` | outer r 1.15 m (2.3 m across), tube 0.10 m, y 0.64, same place, no shadow |
| ring material | cream-leaning `Scenery.material` | `_solid_glow("#ffc24d", "#ff9a2e", 1.15, 0.35)` — the pylon's gold family (pylon gold is `#ffc24d / #ffaa2e / 1.35`), kept a little under the socket's 2.0 so it reads gold, not white |
| accent `plinth_halo` (new) | — | two crossed upright gold hoops, outer r 0.90 m, tube 0.09 m, centre y 1.05 (bottom 0.15, top 1.95), same gold material: one rotated `x = PI/2` (faces the north–south approach), one rotated `z = PI/2`; no shadow |
| visibility | `plinth_ring.visible = lit` | ring as before; hoops `scale = ONE` when lit, `0.001` when dark (the `payoff_ring` warm trick) so they are drawn, tiny, from the Words arrival |

Not touched: the socket, stone, bronze ring, six posts, materials of the
ending, hour, fog, sky, ambient, other scenery (including the bush), any light.
Style: the upright hoops are the sky lantern's own halo motif (crossed rings),
in the pylon's gold; the band is the same ring as before, just made to read.

No node was added that emits light; `light` in `_apply_lit()` is untouched
(2.4 lit / 0.18 dark). Added: 2 mesh instances, 1 material instance (same
StandardMaterial3D pass as the pylon gold), 2 torus primitives.

## 3. Frame cost at 1200x690 in the ending hour (`logs/before.log`, `logs/after.log`)

Same probe, same poses, windowed 1200x690 d3d12, Dummy audio; `FrameMeter`
5 s per pose with HUD on, after settling. Draw calls/objects read from
`Performance` at the end of each pose.

| pose (gap) | run | samples | avg ms | p50 | p95 | max | over 22.2 ms | draws | objects |
|---|---|---|---|---|---|---|---|---|---|
| near 4.5 m | before | 300 | 16.63 | 16.66 | 17.21 | 20.76 | 0 | 133 | 237 |
| near 4.5 m | after | 300 | 16.63 | 16.65 | 17.25 | 20.84 | 0 | 134 | 239 |
| mid 11 m | before | 300 | 16.64 | 16.69 | 17.11 | 17.73 | 0 | 156 | 324 |
| mid 11 m | after | 300 | 16.62 | 16.67 | 17.13 | 17.63 | 0 | 157 | 310 |
| far 21 m | before | 300 | 16.65 | 16.67 | 17.36 | 18.19 | 0 | 200 | 332 |
| far 21 m | after | 300 | 16.62 | 16.66 | 17.17 | 17.64 | 0 | 201 | 334 |

- All six runs sit on the 60 Hz cap (avg 16.62–16.65 ms), 0 samples over
  22.2 ms. The change costs **0.00 ms** at the cap (after avg equal to or
  0.02 ms under before) with **+1 draw** (134/157/201 vs 133/156/200; the two
  identical hoops appear to instance) and **+2 mesh instances**. Because the
  frames are vsync-capped, this shows "no regression at the cap", not spare
  headroom.
- A first before run read mid avg 22.02 / 93 over and far avg 17.96 / 26 over;
  it was shot before the body fix and with another process busy on the host.
  The table uses the clean rerun; repeat the comparison on an idle host before
  trusting the 0.02 ms detail.
- Payoff frame (extra, not in this piece's required smoke): `qa_opening_loop`
  1200x690, 37 checks. With the change: `PAYOFF_FRAME max=24.36 over=1` and
  `max=24.06 over=2` (1 failure each, payoff frame only; `logs/opening-loop-660.log`,
  `logs/opening-loop-660-run2.log`). Baseline file checked out for one run
  right after: `max=21.50 over=0`, 37 / 0 (`logs/opening-loop-660-baseline.log`).
  A hoops-removed diagnostic run was under heavy host load (36.44 ms, 33 over,
  37 / 2, stderr 803 bytes) and says nothing. The ~2.5 ms is **not attributed**:
  it may be the lit hoops filling the camera during the turn at the plinth, or
  host load from another task active in this tree (`docs/qa/661`, modified
  `meadow.gd` are not part of this piece). If a rerun on an idle host confirms
  it, the next move is to draw the hoops at full size in a dark bronze from the
  Words arrival (material swap on lit) so nothing new is drawn on the payoff
  frame.

## 4. After stills

`docs/qa/660/stills/after/plinth-{near,mid,far,far-hud}.png`, same poses, hour,
probe and framing as the before set; `logs/after.log` (7 checks / 0 failures,
57 s, stderr 0; `ring_radius=1.150 ring_thickness=0.100`).

- **Near:** a wide gold band on the plinth with a large upright gold hoop
  around the white heart — clearly gold, same amber as the pylon rings; the
  bush still hides only the left end of the band.
- **Mid:** the gold hoop stands about 45 px tall beside the pylon foot, above
  the bush, and reads as a ring/goal, not a pebble. The wide band is a gold
  ellipse on the ground beneath it.
- **Far (21 m):** the gold hoop is a distinct gold circle (~40 px in the
  1200x690 still) at the pylon foot, clearly separate from the tan hills and
  the white socket dot; the band reads as a gold line at its base. Smaller than
  at mid, but a ring and gold.
- **Far with HUD and reticle (`plinth-far-hud.png`):** the reticle sits at
  centre right of the hoop; the hoop is visible and gold with the quest card,
  Guide button, "Shift Duck under" prompt and control bar on screen. The ring
  does not flare or wash the HUD; it is geometry with a modest emission and no
  light, halo sprite or post glow.

## 5. Smoke (dev project, `docs/qa/660/scripts/smoke-660.sh`, `logs/smoke-console.txt`)

| probe | mode | result | sec | stderr |
|---|---|---|---|---|
| `qa_third_person` | headless | 54 checks / 0 failures | 33 | 0 |
| `qa_third_person` | windowed 1200x690 d3d12 | 56 checks / 0 failures | 43 | 0 |
| boot `--qa-build-170` | headless | exit 0, `BUILD170_EXPORT ok=true checks=37 failures=0` | 30 | 0 |
| boot `--qa-build-170` | windowed 1200x690 d3d12 | exit 0, `BUILD170_EXPORT ok=true checks=38 failures=0` | 42 | 0 |
| `qa_492_hit_miss_guard` (`hit_miss`) | headless | 36 checks / 0 failures | 8 | 133 (a leaked-ObjectDB exit WARNING, no ERROR) |
| `qa_643_ending.gd` — gate entry `ending643|window|tools/qa/qa_643_ending.gd` | window, started as `run_suite.sh` starts a window entry (1280x720, Dummy audio) | exit 0, 69 checks / 0 failures | 76 | 0 |

`END643 probe window=(1920, 1044) renderer=forward_plus data_root=user://qa-…`
(own data root); log `logs/smoke-ending643.log`. The mandatory gates —
`qa_third_person` and `ending643` — are green.

## 6. What is not proven

- No export; build 11.117 still has the old ring. No real audio (Dummy driver).
- Only one approach line (straight from the north) at three distances in
  `dusk`, first person, one host, one renderer (d3d12 Forward+). Not checked:
  other approach angles, third-person camera, other hours, the OpenGL/compat
  backend, HDR/other resolutions, and the ring in motion (no video captured).
- The pose frames are vsync-capped at 60 Hz: "0.00 ms" means no regression at
  the cap, not that there is no extra GPU work.
- The payoff frame (`qa_opening_loop`, not a mandated 660 gate) read 24.36 /
  24.06 ms with 1–2 samples over 22.2 ms against 21.50 ms on the baseline
  checked out immediately before; the hoops-removed diagnostic was spoiled by
  host load. Not determined whether the ~2.5 ms is the change or load. Rerun
  `qa_opening_loop` on an idle host before sealing a build with this.
- The ≤12 px of ring at 21 m and the guide bee / pylon base next to it: the
  ring now reads as a gold ring at far in the still, but child readability in
  motion was not tested with a person.
- `qa_660_plinth.gd` measures the ring's on-screen centre and a rough
  `ring_px` from the old horizontal-ring width, not the new hoop; the number
  is an indicator only, the stills are the evidence.

## 7. Commit

Code: `fix(660): make the plinth gold ring read as the goal at distance`
(`godot/world/adventure/starlight_lantern.gd`). Docs: this record,
`docs/qa/660/stills/{before,after}`, `docs/qa/660/scripts/{qa_660_plinth.gd,
run-660.sh,smoke-660.sh}`, `docs/qa/660/logs`.
