# Piece 703 - Grove stand lit hoop: warm shaped light at night, and the hoop reads as held

Date: 2026-12-30. Branch `godot-development`; start HEAD `72a6281` = `origin/godot-development`
(702 audit), tracked tree clean (only the pre-existing untracked foreign logs and `*.uid`).
Record corrected 2026-12-30 after the 704 audit (docs only); numbers and wording below now
match `docs/qa/703/logs/` and `docs/qa/704-audit-703.md`. No product change, no rebuild.
No `VERSION` bump, no export, no build, no reseal, no Desktop copy touched. One product file
changed: `godot/world/roll_stand.gd`. No QA bar, tolerance, check or `qa_roll_stand.gd` line
changed. `RING_R 0.92`, `RING_TUBE 0.28`, `RING_Y 1.74`, the hold radius, the seat timing and
the save path are untouched.

## What was wrong (before numbers, reused from `docs/qa/703/logs/probe-703-before-summary.txt`)

The lit hoop at night was a flat near-white bar: emission `#ffe1ad` at energy 1.376 (the
shared Forward+ lit gold) clipped on red and green. Core 249.0/255 at the arrival camera and
249.6/255 at 21.8 m, every hoop pixel clipped (272/272 and 550/550). From the side the hoop
floated above the stone with nothing connecting it to the stand.

## What changed (`godot/world/roll_stand.gd`, old -> new)

1. **Lit gold emission colour.** Old: Forward+ `GOLD_COLOR.lerp(FP_LAMP_CREAM, FP_LAMP_CREAM_MIX)`
   = `#ffe1ad`, other backend `GOLD_COLOR` = `#ffd489`. New: `LIT_GOLD_COLOR = #ab8d59` on both.
   Energy unchanged: Forward+ `GOLD_GLOW * FP_LAMP_ENERGY = 1.6 * 0.86 = 1.376`, other backend
   `GOLD_GLOW = 1.6`. Used by `_lit_gold_with` (shared `gold_mat`: nook floor gold ring,
   pedestal seed, gate seam) and by the new hoop material. Lit albedo unchanged (`#ffd997`).
2. **Hoop-only lit material `ring_lit_mat`** (new `_ring_lit_material()`), a duplicate of
   `gold_mat` used only on `ring_mesh` when lit (`_apply_lit_look` sets
   `ring_mesh.material_override = ring_lit_mat if lit else gold_mat`). It carries the same
   albedo/roughness/rim, emission `#ab8d59` at the same energy, `emission_operator =
   BaseMaterial3D.EMISSION_OP_MULTIPLY`, and `emission_texture` = a 1 x 64 `GradientTexture2D`
   across the torus tube UV.y (`_ring_shade()`): 0.0 inner 0.62, 0.25 top ridge 1.00, 0.50
   outer 0.70, 0.75 underside 0.34, 1.0 inner 0.62 (stops `RING_SHADE_INNER 0.62`,
   `RING_SHADE_RIDGE 1.0`, `RING_SHADE_OUTER 0.70`, `RING_SHADE_UNDER 0.34`). The tube UV
   layout was checked in the engine: `docs/qa/703/scripts/check_torus_uv.gd` prints 0.0 inner,
   0.25 top, 0.50 outer, 0.75 under. Unlit, the hoop still uses `gold_mat`, so the unlit look
   and the first-run "nook gold shares the ring material" check are unchanged.
3. **Pre-warm.** `_warm_lit_gold()` previously warmed a duplicate of `gold_mat`; it now draws
   its 3-frame under-floor quad with `ring_lit_mat`, so the emission shader and the gradient
   texture are ready before the seat frame swaps the material onto the hoop.
4. **Dim contact geometry** (stone surface `_stone`, no collider, no light):
   - `BaseRing` `MeshInstance3D` child of `Ring`: `TorusMesh` inner `0.68`, outer `0.84`
     (`BASE_RING_INNER` / `BASE_RING_OUTER`), `rings 16`, `ring_segments 4` (128 tris), at
     ring-local y `0.22` (`BASE_RING_Y`), resting on the trough rails / end stop around the
     seated stone. 1 new draw, 128 tris, 0 new materials.
   - two stone posts `0.06 x 1.48 x 0.06` (`POST_W`, `BASE_RING_Y` to `POST_TOP = 1.70`) at
     ring-local x `+/-0.78` (`POST_R`), added as 2 boxes to the existing `StandStone`
     MultiMesh (24 tris, 0 new draws). They rise from the base ring into the hoop rim.
   - `ring_node.position` now reuses the same `ring_local` vector computed for the posts
     (same value).
   Not changed: `RingGlow` (energy 0.30, range 5, y 0.45), lit scale 1.22, `GOLD_COLOR`,
   `GOLD_OFF`, `GOLD_GLOW`.

## After numbers (probe 703, windowed D3D12, request 1280x720, capture 1920x1044, pscale 1.61)

Same probe as before (`docs/qa/703/scripts/probe_703.gd`, `run-703.sh after`, 3 checks 0
failures, exit 0). Padded = the before method (ring bbox + 2 px, frame with ring shown minus
the same frame with `ring_mesh` hidden). Core = strictly inside the hoop's projected box (no
pad; added in this turn so bright background pixels on the bbox border are not counted; the
before log predates this column, but before the lit night hoop was a clipped slab: at arrival
max 249.0 / p90 248.7 / mean 245.4, clip 272/272; at 21.8 m max 249.6 / p90 249.0 / mean
248.6, clip 550/550, so its core was the same flat slab). Luminance 0..255; `clip` = pixels with any
channel >= 250.

| view | state | hour | before max / p90 / mean / clip / rgb | after max / p90 / mean / clip / rgb | after core max / p90 / mean / clip / rgb |
|---|---|---|---|---|---|
| arrival 52.7 m | unlit | noon | 227.2 / 212.6 / 181.2 / 13 / 206,181,118 | identical | 216.6 / 208.5 / 173.8 / 1 / 197,174,114 |
| arrival 52.7 m | unlit | night | 103.7 / 94.3 / 74.0 / 0 / 71,75,75 | identical | 94.9 / 86.3 / 69.3 / 0 / 66,71,70 |
| path 21.8 m | unlit | noon | 225.8 / 200.3 / 163.5 / 9 / 188,163,99 | identical | 225.8 / 200.3 / 163.5 / 9 / 188,163,99 |
| path 21.8 m | unlit | night | 250.1 / 105.3 / 67.1 / 4 / 65,69,65 | 250.0 / 96.8 / 66.3 / 2 / 64,68,64 | 250.0 / 96.8 / 66.3 / 2 / 64,68,64 |
| side 3.5 m | unlit | noon | 195.1 / 153.6 / 107.8 / 0 / 113,111,75 | 239.9 / 156.2 / 108.7 / 6 / 114,112,76 | 227.0 / 156.7 / 109.3 / 3 / 115,113,76 |
| side 3.5 m | unlit | night | 245.0 / 113.5 / 85.7 / 5 / 85,86,85 | 221.3 / 115.1 / 86.3 / 0 / 86,87,85 | 216.8 / 115.1 / 86.7 / 0 / 86,87,85 |
| arrival 52.7 m | lit | noon | 251.0 / 250.7 / 249.9 / 272 / 255,255,210 | 243.5 / 239.9 / 199.7 / 128 / 230,199,122 | 243.3 / 235.5 / 197.5 / 115 / 229,197,120 |
| **arrival 52.7 m** | **lit** | **night** | **249.0 / 248.7 / 245.4 / 272 / 255,250,195** | **179.9 / 174.1 / 130.3 / 0 / 150,128,92** | **176.1 / 171.2 / 127.9 / 0 / 147,126,90** |
| path 21.8 m | lit | noon | 251.0 / 250.2 / 249.7 / 548 / 255,255,208 | 242.9 / 226.8 / 188.5 / 228 / 223,187,105 | 242.7 / 222.1 / 186.5 / 209 / 222,184,104 |
| **path 21.8 m** | **lit** | **night** | **249.6 / 249.0 / 248.6 / 550 / 255,255,199** | **250.0 / 163.0 / 126.8 / 6 / 147,125,86** | **178.6 / 148.5 / 123.3 / 0 / 143,121,83** |
| side 3.5 m | lit | noon | 250.4 / 249.5 / 243.2 / 110897 / 249,249,198 | 231.2 / 185.4 / 145.9 / 6231 / 169,145,89 | 231.2 / 185.9 / 146.7 / 6231 / 170,146,89 |
| **side 3.5 m** | **lit** | **night** | **251.5 / 250.1 / 243.1 / 110843 / 249,249,200** | **195.6 / 165.3 / 131.8 / 0 / 151,129,94** | **195.6 / 165.6 / 132.6 / 0 / 152,130,95** |
| chase 4.5 m | lit | noon | 251.2 / 250.0 / 238.7 / 53634 / 245,244,197 | 241.5 / 218.2 / 195.4 / 31296 / 232,193,113 | 241.5 / 218.2 / 196.0 / 31296 / 232,194,113 |
| **chase 4.5 m** | **lit** | **night** | **251.5 / 249.8 / 235.6 / 53631 / 241,241,193** | **179.5 / 175.0 / 150.3 / 0 / 173,148,104** | **179.5 / 175.0 / 150.8 / 0 / 174,148,104** |

Notes on the table:

- **Night lit hoop (the goal):** peak luminance at the arrival camera 249.0 -> 179.9
  (core 176.1, max channel 202), at 21.8 m core peak 178.6 / p90 148.5 / mean 123.3 with
  **0 clipped hoop pixels**, side 195.6, chase 179.5. Before, the lit night hoop was a flat
  clipped slab: at 21.8 m max 249.6 / p90 249.0 / mean 248.6, clip 550/550; at arrival max
  249.0 / p90 248.7 / mean 245.4, clip 272/272. The after spread
  (ridge 1.0, outer 0.70, underside 0.34) gives a bright top, a softer rim and a dim
  underside: rgb (147,126,90) mean at arrival, core pixel (206,177,126), warm gold instead
  of (255,250,195) white.
- **Padded vs core at night:** the 6 padded clip px at 21.8 m and the 2 unlit path px are
  bbox-border background pixels, not the hoop: the probe's `top=` list shows them at
  (938,513), (939,513), (982,513), (985,513), (983,514), (984,514) with rgb 255,255,208-211
  (bluish white, ambient life / sky behind the ring; (961,518) is from the unlit path-night
  top list, rgb 255,255,211) while the hoop core is rgb 143-147,121-126,83-86. The before log also
  had 4-5 such stray pixels (before path unlit night max 250.1 from 4 stray px).
- **Unlit:** arrival unlit numbers are identical to before (noon 227.2 / 212.6 / 181.2 /
  13; night 103.7 / 94.3 / 74.0 / 0) and path unlit noon is identical (225.8 / 200.3 /
  163.5 / 9). Path unlit night is not identical: after max 250.0 / p90 96.8 / mean 66.3 /
  clip 2 vs before 250.1 / 105.3 / 67.1 / clip 4. The 2 clipped after pixels are stray
  background pixels at (961,518) and (962,518), rgb 255,255,210-211; the before log had 4
  clipped pixels at 21.8 m (before max 250.1, no pixel list). The hoop core is unchanged
  (p90 96.8 after, 105.3 before; max 250.0 after, 250.1 before). The
  night peak bar for the unlit case (190) is untouched; the ring itself stays at 103.7 at
  arrival and p90 96.8 at 21.8 m (105.3 before). The side unlit noon padded max rose
  195.1 -> 239.9 only because ring edge pixels now anti-alias against the new stone post
  behind the rim. The before log has no core line; before padded p90 153.6 / mean 107.8,
  after core p90 156.7 / mean 109.3 (after padded p90 156.2), unchanged within noise.
- **Day lit (changed, reported):** the lit hoop at noon now reads warm gold (mean
  199.7 arrival, was 249.9). Its top ridge still clips on the red channel in sunlight
  (noon max channel 255, max lum 243.3-243.5, 115/259 arrival core px, 31296/57941 chase px
  by the any-channel >= 250 rule). This is the daytime lit state only; the unlit day look is
  unchanged.
- **Facts line (after):** `scale=1.220 mat_class=StandardMaterial3D emission=ab8d59
  energy=1.376 albedo=ffd997 em_tex=yes draws=9 tris=1460 materials=4 lights=1
  base_ring=pos=(0.0, 0.22, 0.0) inner=0.680 outer=0.840 rings=16 seg=4 faces=128
  mat=shared_stone`, `ring_shade tex=1x64 stops=[0.0, 0.25, 0.5, 0.75, 1.0] inner=0.62
  ridge=1.00 outer=0.70 under=0.34`. Before: draws=8 tris=1308 materials=3 lights=1
  base_ring=absent, emission=ffe1ad, em_tex=no. On the first (unlit) run the stand still
  has 3 shared materials (`ROLL688 mesh draws=9 tris=1460 materials=3`: stone, moss,
  gold_mat); the 4th material (`ring_lit_mat`) exists only when lit. Lights stay 1.

## Why the contact geometry (and why these numbers)

The side still before shows a horizontal hoop at y 1.74 above the stand with nothing
joining it to the stand. Geometry: the seated stone top is ground+1.10; the unlit hoop
underside is ground+1.60 (0.50 m above the stone top) and the lit hoop underside
ground+1.569 (0.47 m); the radial gap from the hoop inner hole to the seated stone is
0.09 m unlit / 0.23 m lit. No reading gives 0.30 m (an earlier draft said 0.30 m). A base
ring alone on the ground would not touch the hoop, so the smallest thing that gives real
contact is two slim stone posts from the base ring up into the hoop tube: 2 boxes in the
existing `StandStone` MultiMesh (+24 tris, 0 draws) and one 16 x 4 torus base ring on the
existing stone surface (+128 tris, +1 draw, 0 new materials). Posts at radius 0.78 from the
ring centre sit under the unlit tube (radius 0.64-0.92) and under the inner half of the lit
tube (0.78-1.12); they enter the tube from below and end at y 1.70 inside it. Base ring
outer 0.84 and posts outer 0.81 stay inside the 0.87 m nearest capsule surface at the
1.20 m hold ring (3 cm / 6 cm clear), so the child cannot clip them at the seated hold
(the last 0.25 m before seating differs; see Not proven). Nothing new
is a collider and nothing new is a light.

## Stills (1920x1044, real GPU, D3D12; `docs/qa/703/before/` and `docs/qa/703/after/`)

14 before and 14 after PNG, same names with tag `before` / `after`:
`703-<tag>-{arrival,path21_8,side,chase}-{unlit,lit}-{green-noon,night}.png` (chase exists
for lit only, as in the before set). Viewed by me (downscaled to 960 px, plus a 4x crop of
the arrival lit night ring at 1520,420):

- `703-after-side-lit-night.png`: warm gold hoop with a bright top and darker underside, held
  by two stone posts rising from a stone base ring around the stone. No white slab, no float.
- `703-after-chase-lit-night.png`: warm gold halo around the stone with visible shading; the
  nook floor gold bars and gate seam are warm gold now, not white.
- `703-after-side-lit-green-noon.png`: warm gold hoop in daylight, same posts and base ring.
- `703-after-side-unlit-green-noon.png` and `703-after-side-unlit-night.png`: unlit gold hoop
  unchanged; posts and base ring visible as dim stone.
- `703-after-arrival-lit-night.png` (and the 4x crop): a small warm gold bar at the right of
  the arrival view, with a thin post under it; no white bar.
- `703-after-path21_8-lit-night.png`: the stand and the warm gold hoop at 21.8 m.

## Smoke set (`docs/qa/703/scripts/smoke-703.sh`, `docs/qa/703/logs/smoke-summary.txt`)

Same runs and flags as `docs/qa/700/scripts/smoke-700.sh` (windowed 1280x720, Dummy audio,
boots from the tree with `--qa-build-170`, fresh data root per run). All eight exit 0,
0 `SCRIPT ERROR` / `ERROR: FAIL` lines, summary ends `SMOKEDONE`.

| run | mode | exit | checks | time |
|---|---|---|---|---|
| `qa_roll_stand` (`roll_win`) | windowed 1280x720 | 0 | **116 / 0** | 189 s |
| `qa_roll_stand` (`roll_hl`) | headless | 0 | **108 / 0** | 112 s |
| `qa_third_person` (`tp_hl`) | headless | 0 | **54 / 0** | 31 s |
| `qa_third_person` (`tp_win`) | windowed 1280x720 | 0 | **56 / 0** | 39 s |
| boot `--qa-build-170` (`boot_hl`) | headless | 0 | **37 / 0** | 30 s |
| boot `--qa-build-170` (`boot_win`) | windowed 1280x720 | 0 | **38 / 0** | 45 s |
| `hit_miss` (`hit_miss`) | headless | 0 | **36 / 0** (`Hit/miss sound guard: 36 check(s), 0 failure(s)`) | 8 s |
| `qa_feel` (`feel_win`) | windowed 1280x720 | 0 | **13 / 0** | 38 s log (43 s wall) |

Check counts are unchanged from 700 (116/108, 54/56, 37/38, 36, 13). Time is the log's
internal seconds; `smoke-summary.txt` also records wall time (`sec=`, e.g. roll 194 s wall,
feel 43 s wall).

Cost line (`qa_roll_stand` windowed, `COST688 frames_seat`):

```
frames=195 vsync_off=1 before_mean_ms=16.55 lit_frame_ms=16.25 after_mean_ms=16.70 p95_ms=17.15 max_ms=17.46 over_22_2=0
```

Bar unchanged: p95 <= 22.2 ms, 0 frames over. Compare the 11.123 gate run (p95 16.99, max
17.26, lit 16.67), 702's audit run (p95 17.20, max 17.90, lit 17.27) and 700 (p95 16.96,
max 18.94, lit 17.14): **no frame-cost increase measured**; this run's lit frame is 1.0 ms
lower than 702's, within run-to-run variation. No new light source was added (lights 1).
Other cost lines this run: `ROLL688 mesh draws=9 tris=1460 materials=3` (bars draws <= 10,
tris <= 1600, materials <= 3, all hold); `COST688 view pairs=12 add_draws=8.83
add_prims=1387.7` (bars +10.5 draws / +2000 prims hold; pair sampling varies run to run);
tick `outside_mean_us=0.62 inside_mean_us=0.88`. All four `ROLL693 close_path` lines pass
(`early`, `late`, `idle`, `devquit`).

## Defects and notes

- **Unproven, not from a log or the commit:** an earlier attempt was said to keep the
  default emission operator (ADD), so the gradient texture added light instead of scaling
  it and the night hoop went brighter (mean rgb 252,241,219). That failed attempt is in no
  703 log and not in the commit message. The final code does use `EMISSION_OP_MULTIPLY`.
- **Left, low:** the lit hoop at noon still clips its red channel on the top ridge in
  sunlight (max lum 243, max channel 255, 115/259 arrival core px, 31296/57941 chase px at
  noon). The unlit day look is unchanged; dimming the lit albedo or emission further to
  clear noon would cost night brightness, so it is left and reported.
- **Left, low:** the padded probe counts a few clipped background pixels inside the ring's
  bbox at night (6 at 21.8 m, 2 unlit path; before had 4-5). They are ambient-life / sky
  pixels at rgb 255,255,210-213, not the hoop; the core stat shows 0 clipped hoop pixels at
  night in all four views.
- **Left, accepted:** the hoop has no collider (jump-through accepted in 700). The new base
  ring and posts also have no collider, like the trough rails today: before the seat the
  child can walk through them when the ball is not at the ring; once seated the 1.20 m
  radial hold keeps her 0.03 m clear of the base ring and 0.06 m from the posts (this holds
  only at the seated hold; the last 0.25 m before seating is not clear, see Not proven).
- **Left, carried:** a hard kill inside the 1.5 s save delay loses `roll-grove` (graceful
  closes flush). Not touched by 703.
- **Note:** the base ring (ring-local y 0.22) rests on the trough rails and its far arc
  passes just over the end stop, which the seated ball already overlaps.
- **Note:** the other lit gold on the same stand (nook floor gold ring, pedestal seed, gate
  seam; shared `gold_mat`) now also uses the warm `#ab8d59` emission instead of the old
  cream white; it was white-hot in the before stills and is part of the same stand's lit
  gold. This is a real change: the 704 audit measured it with a pixel mask (night p90
  249.3 -> 180.1, clipped 1090 -> 68 px; green-noon p90 249.8 -> 218.9, red-channel clip
  about the same). 703 did not measure it and saw it only in stills (see Not proven).

## Not proven

- No human or child has looked at the result yet. I viewed the after stills downscaled to
  960 px plus a 4x arrival crop only. Whether the warm gold reads well at night and whether
  the posts/base ring look right to a person is a human/art call.
- Only `green-noon` and `night` were measured (the 703 probe's two hours); dusk was not
  measured.
- The lit column was made with the stand's own `_seat()` while the child stayed at the
  arrival pose (same method as 700); `qa_roll_stand` seats it with real W input from the
  hold side, but no W push ending at the arrival camera was run.
- One machine, AMD Radeon, D3D12 Forward+, 150% DPI (1280x720 request -> 1920x1044 capture,
  visible rect 1191x648, pscale 1.61). The GL fallback / other-backend energy branch
  (`GOLD_GLOW` 1.6) was not run or measured in 703; no 4K, mobile, Ally or thermal check.
- Capsule clearance of the new base ring (computed 0.03 m) and posts (computed 0.06 m) at
  the seated hold is computed from the geometry only, not from a dense capsule-vs-post/torus
  scan like 699's. `qa_roll_stand`'s side and diagonal checks measure only the child-to-ball
  gap; they do not cover base ring or post clearance (and pass because the new parts have no
  collider).
- Near-seat overlaps are not checked by any 703 probe or test (704 audit geometry): when the
  stone stops just short of the seat (last unseated `s = 8.75`, `SEAT_R 0.25`) and the child
  is on the ring side, the hold is 1.20 m from the stone but only 0.95 m from the ring
  centre, so the capsule surface is 0.62 m and overlaps the base ring outer (0.84) by up to
  0.22 m and the post corner (0.8106) by 0.19 m. At `s = 8.75` the ball (r 0.55) also
  overlaps the base ring inner tube by about 8 mm (seated, it clears by about 0.206 m).
- The other lit gold on the same stand (nook floor gold ring, pedestal seed, gate seam) did
  change with the new colour; 703 did not isolate or measure it. The 704 audit measured it:
  night p90 249.3 -> 180.1, clipped pixels 1090 -> 68 (before max 250.8, after max 251.5);
  green-noon p90 249.8 -> 218.9. The whole-image diff is 2.02 (noon) / 2.81 (night), so
  ambient life also varies.
- The `ROLL688` shared-materials bar (<= 3) runs on the first unlit run only. The unlit
  stand has 3 materials (stone, moss, `gold_mat`); the lit stand has 4 (adds `ring_lit_mat`,
  printed in the after facts). The bar does not count the lit 4th material.
- One smoke run per mode (numbers vary run to run, especially the pair-sampled draws/prims).
- No pack/export proof: 703 is not exported, so nothing here was checked inside a packed EXE.

## What a human still has to look at

1. Walk to the Grove stand at night after seating the stone: is the hoop a warm gold light
   with a visible shape, bright enough to notice at 21.8 m and from the arrival view?
2. Look from the side: do the two thin posts and the low base ring read as the stand holding
   the hoop, or do they look odd against the trough rails and the nook?
3. Look at the lit hoop at noon: the ridge is still bright yellow-white in sunlight.
4. Walk around the stand before seating the stone: the base ring and posts have no collider
   and can be walked through (same as the trough rails today) - check it does not bother a
   child.
5. Check the nook's gold floor ring and gate seam at night now that they are warm gold, not
   white.

## Commits

- `703`: `godot/world/roll_stand.gd`, `docs/qa/703-stand-night-light.md`, `docs/qa/703/`
  (probe, runners, UI/torus check script, before + after logs and 28 stills),
  `MISSION_STATE.md`, `CHANGELOG.md`.
