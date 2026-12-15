# 334 — Open affordances: a market that reads as a market and a bridge worth crossing

Date: 15 December 2026  
Branch: `godot-development`  
Start HEAD: `5ce79bc07a413cfc5f3fc1e25c1738d458084681`  
Code commit: `37a39e5` · probe commit: `4067a92`  
Build 11.63 stays sealed: `godot/VERSION` unchanged, no export, no seal folder touched.

## 1. Result

- The market reads as a market from the north approach at child eye height, 16.71 m
  and 10.93 m away: all four stalls carry cloth fronts, the trail stall is dressed
  like the rest, a taller red/cream/blue striped canopy marks the centre, produce
  trays and hanging goods add colour, and the path along the left stays open.
- The bridge reads as a bridge and gives a reason to cross: a full pale stone deck
  with kerbs, low parapets, timber handrails, three piers and both ramps; five red
  chevrons point across the deck to the far gate; two warm lantern entry posts and
  low rope posts mark the near bank; the far gate has an ochre banner, a cream band,
  a tall crest with red/amber flags and a warm lantern.
- Full suite: `entries=75 pass-lines=3459 fail-lines=0 exit=0 verdict=SUITE PASSED`
  (75 logs, 3,459 `^PASS`, 0 `^FAIL`, recounted).
- Perf Low 1080p: idle 65.6 fps, pickups 64.3 fps, relight 98.0 fps (before
  66.0 / 65.2 / 98.5); floor 45 fps met in every phase; no frame cost beyond
  run noise.
- Reachability unchanged: `REACH327_SUMMARY taken=126/126 failures=0`.

## 2. What changed, file by file

- `godot/world/meadow_world.gd` — market: `_market_read` now dresses all 4 stalls
  (the trail stall was blank); added `_market_focal` with a taller striped canopy at
  (6.95, 10.90) (4 posts, 12 red/amber/blue/cream sloped panels, finial, central
  warm lantern, eave strips), 2 flanking side poles with strips and sagging lantern
  ropes, produce trays of round coloured orbs on every stall lip (both sides), 2
  hanging produce bunches per stall, and ground barrel/crate/tray produce at the
  way in. Hanging goods use 3 MultiMeshes (`MarketHangingLanterns` 9,
  `MarketHangingFruit` 16, `MarketHangingStrips` 12) that sway gently every other
  frame. New shared palette materials: red `#a8322a`, amber `#d99a4e`, blue
  `#3a3f8f`, produce orange `#e2571f`, gold `#f0a11c`, green `#7c8f3a`.
- `godot/world/meadow_world.gd` — bridge: the authored GLB's visual is hidden and
  `_bridge_body_read` builds the visible body in the same frame with the project's
  stone/cream/wood materials (15 humped deck slabs, edge kerbs, 6 parapet segments
  and cream caps per side, 3 posts/3 rails per side, 3 stone piers, sloped ramp
  slabs and foot timbers per side). Added the far-gate ochre banner with cream band,
  crest mast/crossbar, red/amber flags and warm orb, enlarged gate lamp heads and
  arch-lantern globe; near entry lantern posts at 7.05 m / across ±2.55 m with
  hanging strips; low posts and sagging rope along both shoulders at 6.75–8.45 m /
  across ±1.98 m; 5 red chevrons (10 arms) on the deck crown pointing to the far
  gate. Reeds are skipped through z < 16.5 m in the approach corridor and lily pads
  are kept out of the bridge corridor; both draw their random values before the
  skip, so later scatter keeps its old spots.
- `godot/world/meadow_lanterns.gd` — one decorative lit path-lantern post (route
  point (-7.4, 12.8)) moved from `side: -1` (it stood almost on the bridge ramp
  centreline) to `side: +1`; still 7 posts, 3 lit, no gameplay change.
- `godot/tools/qa/qa_334_places.gd` (+ `.uid`) — new probe: 4 fixed child-eye
  stills, sight rays to banner/lantern/crown from 12/8/4 m, checks for focal pieces,
  5 chevrons (10 arms), `PondBridgeRead`, and hanging sway; 10 checks / 0 failures.
- `docs/qa/334-open-affordances.md` — this record.

Static additions are collected under `MarketFocal334` (126 meshes → 10 draws) and
`PondBridgeRead` (169 meshes → 7 draws) so `StaticGeometryBatch` keeps draw calls
near the old count.

## 3. Before/after stills

All four pairs use the same camera positions, 1280×720, HUD hidden, child eye height
= ground + 1.45 m.

| Still | Camera |
|---|---|
| `334-market-16m` | approach x=1.15, z=20.6, eye ground+1.45; looks at market centre (7.63, ground+1.35, 5.2); 16.71 m |
| `334-market-10m` | same x, z=14.0; same look; 10.93 m |
| `334-bridge-12m` | path 4 at `CENTRE + ALONG*(DECK_HALF+0.1+12)`; eye ground+1.45; looks at far gate `arch_point()` ground+1.95; fov 70 |
| `334-bridge-8m` | same line, +8; same look; fov 70 |

Files:
- Before: `godot/build/qa/334/before-stills/{334-market-16m,334-market-10m,334-bridge-12m,334-bridge-8m}.png`
- After: `godot/build/qa/334/after-stills/{334-market-16m,334-market-10m,334-bridge-12m,334-bridge-8m}.png`
- Logs: `.../before-stills/qa_334_places.log` and `.../after-stills/qa_334_places.log`

I opened and compared all eight stills (downscaled views) and a close crop of the
8 m bridge centre.

### Market 16 m

- **Before:** the trail stall fills the right foreground with a blank brown board
  and plain green roof; the rest of the market is small behind the tree and lamps.
  No centre, almost no visible goods.
- **After:** the trail stall now has its cloth apron/stripes, trays of red/orange/gold
  round produce on the lip, hanging coloured bunches and a lantern; a taller
  red/cream/blue striped canopy with an amber finial and warm lantern rises behind
  it as the centre of the square; barrel, crate and produce tray sit at the right of
  the way in. The left path and sightline are open.

### Market 10 m

- **Before:** red stall and blue pavilion on the right, flat and sparsely dressed;
  no focal point and little colour on the stalls.
- **After:** the taller striped canopy dominates the right-centre with four posts,
  striped roof panels, central lantern, eave strips and side poles; produce trays
  and hanging bunches are visible on the stalls, with the barrel and crate tray in
  the foreground right. The blue pavilion and red stall remain behind; the left path
  is clear.

### Bridge 12 m

- **Before:** bridge and pond are small and low-contrast behind path clutter; the
  far gate is hard to pick out; no entry marker.
- **After:** the pale stone span, parapets and red deck chevrons read in the centre;
  two warm lane lamps flank the near approach; the far gate's ochre/cream banner,
  crest flags and warm lantern show above the deck, with the tall white spire
  landmark behind. Foreground path pickups and lamps remain, but the bridge and far
  gate are centred and readable.

### Bridge 8 m

- **Before:** the mouth of the trail is dominated by the opening-quest green vine
  tangle at left of centre; the bridge is hard to read as a crossing, and a lit path
  lantern stood on the ramp centreline.
- **After:** the repaired humped stone deck is clear in the centre with pale kerbs,
  low parapets and cream caps, inner timber handrails, and five red chevrons
  pointing to the far gate. Entry lanterns, low rope posts and scrolled strips line
  both shoulders; the far gate crest and flags sit above the end of the deck. The
  opening-quest vine tangle remains at the left foreground (it is a story gameplay
  object and was not moved or deleted), but the deck, chevrons and far gate are open
  to its right.

## 4. Sightline, route and reachability checks

- `qa_334_places.gd`: **10 checks / 0 failures**. Rays from 12 m / 8 m / 4 m on the
  bridge approach to the far banner and lantern hit nothing at all three stands.
  The crown ray at 12 m hits only the physics collider of `FunPickup30` at
  (-8, 0, 13) — the same collider hit as before, not a visual blocker; the 8 m and
  4 m crown rays hit nothing. Market focal group = 37 pieces; `deck_chevron` = 10
  arms; `PondBridgeRead` exists; hanging lanterns change transform between frames.
- `village_stalls.log`: **18 checks / 0 failures** — the world builds 4/4 stalls
  and 8/8 props, the child walks the row (548 samples, reaches z 7.1, 0 slow
  frames, 0 footprint entries, 0 collider entries), and stops at the counter face.
- `bridge_cross.log`: **8 checks / 0 failures** — the child walks from 7.0 m
  before the near end to -6.0 m on the far side (76 frames on deck, y_min -1.61,
  lateral 0.03, step 0.10, camera jump 0.04, no fall).
- `path_lanterns.log`: **7 checks / 0 failures** — 7 posts, 3 lit, 0 floating,
  0 buried, 0 wrong light states, minimum walked clearance **0.68 m** (was 0.50+
  bar; moving one post to the opposite shoulder improved clearance).
- `reachability.log`: **`REACH327_SUMMARY taken=126/126 failures=0`** — every
  pickup and find is still reachable by the walk probe.
- `qa_bridge_sight.gd` also passes (2 checks / 0 failures); `qa_bridge_capture.gd`
  passes 5 checks / 0 failures (the hidden authored GLB node still reports its 7
  surfaces and span 12.08 m; see caveats).

## 5. Performance before/after (Low preset, 1920×1080)

Command (both runs):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Scenario tools/qa/qa_331_perf.gd -Out build/qa/334/<before-perf|after-perf>
```

Logs:
- Before: `godot/build/qa/334/before-perf/qa_331_perf.log`
- After: `godot/build/qa/334/after-perf/qa_331_perf.log`

Cache and host state:
- Before cache: `cold=false imported_files=16462 user_shader_cache_files=269 user_dir=C:/Users/error/AppData/Roaming/Godot/app_userdata/Starlight Hollow/`
  Host: before `cpu_load=27% procs=264 free_mb=4867`; after `cpu_load=16% procs=263 free_mb=4849`.
- After cache: `cold=false imported_files=16494 user_shader_cache_files=269 user_dir=C:/Users/error/AppData/Roaming/Godot/app_userdata/Starlight Hollow/`
  Host: before `cpu_load=18% procs=264 free_mb=4790`; after `cpu_load=24% procs=263 free_mb=4785`.
  (Both runs are warm cache; the imported-file count moved by 32 with the new probe/import state, user shader cache unchanged.)

| Phase | Before mean fps | After mean fps | Delta |
|---|---:|---:|---:|
| idle | 66.0 | 65.6 | -0.4 |
| pickups | 65.2 | 64.3 | -0.9 |
| relight | 98.5 | 98.0 | -0.5 |

Raw lines:

```text
BEFORE
QA331_PERF idle frames=80 fps_mean=66.0 ms_mean=15.15 ms_p95=16.96 ms_p99=17.73 ms_max=18.01 over22=0 under75=75
QA331_PERF pickups frames=222 fps_mean=65.2 ms_mean=15.34 ms_p95=17.08 ms_p99=18.09 ms_max=19.42 over22=0 under75=211 event_frames=[0:10.9ms, 24:17.0ms, 49:16.1ms]
QA331_PERF relight frames=229 fps_mean=98.5 ms_mean=10.15 ms_p95=12.52 ms_p99=13.06 ms_max=25.79 over22=1 under75=2 max_at=110
QA331_TAKES requested=3 took_field=3 sound_plays=4 streak=3
QA331_RELIGHT_DONE lit=true lit_frame=110 hold=1.00 portal_pulses=1

AFTER
QA331_PERF idle frames=79 fps_mean=65.6 ms_mean=15.25 ms_p95=16.83 ms_p99=17.84 ms_max=18.21 over22=0 under75=76
QA331_PERF pickups frames=219 fps_mean=64.3 ms_mean=15.56 ms_p95=17.01 ms_p99=19.12 ms_max=20.18 over22=0 under75=211 event_frames=[0:10.5ms, 24:15.8ms, 49:14.5ms]
QA331_PERF relight frames=227 fps_mean=98.0 ms_mean=10.21 ms_p95=12.43 ms_p99=13.47 ms_max=24.59 over22=1 under75=3 max_at=109
QA331_TAKES requested=3 took_field=3 sound_plays=4 streak=3
QA331_RELIGHT_DONE lit=true lit_frame=109 hold=1.00 portal_pulses=1
```

Floor 45 fps: met in all three phases after (lowest 64.3 fps). Aim 75+:
relight meets it (98.0 fps); idle and pickups were 66.0 / 65.2 before and are
65.6 / 64.3 after — unchanged below the aim, as before. The first after pass
cost frames (50.7 / 48.0 / 72.0 fps) with ~140 unmerged new meshes and 57
transforms updated every frame; merging `MarketFocal334` and `PondBridgeRead`
into batched containers, cutting fruit bunches to 16, and updating sway on every
second frame recovered the baseline numbers above.

Stand draw counts / primitives (same still cameras):

| Still | Before draws / prims | After draws / prims |
|---|---:|---:|
| market 16 m | 533 / 791,734 | 537 / 820,194 |
| market 10 m | 345 / 722,494 | 359 / 756,986 |
| bridge 12 m | 418 / 786,630 | 408 / 774,338 |
| bridge 8 m | 246 / 742,002 | 230 / 725,397 |

## 6. Hard rules checked

- Sign on the dark plate: untouched (no edits to sign/arch code or label text/plate).
- Pickups: untouched; no pickup moved, 24 elevated / 96 walk-in rule, portal
  clearance 0.10 m and 2.35 m trigger unchanged (`fun_pass.gd` not modified).
- Reach, aim allowance, walk-in max base height, child movement, camera, saves,
  story lines, input actions: untouched (`explorer.gd`, `wind_puff.gd`,
  `fun_pass.gd`, `opening_quest.gd`, save/input files not modified).
- No new system; only world dressing and one decorative path-lantern side swap.
- `godot/VERSION` not bumped; no export; build 11.63 seal folder not touched.

## 7. Full suite

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/334
```

`godot/build/qa/334/suite-summary.txt`:

```text
suite run 2026-12-15 15:08:57 UTC
commit=5ce79bc07a413cfc5f3fc1e25c1738d458084681
tree=dirty
entries=75
pass-lines=3459
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Recount from the 75 logs: 3,459 `^PASS`, 0 `^FAIL`, 0 logs containing a FAIL
line. `tree=dirty` because the gate ran on the working tree with the 334 edits
before they were committed (only the files in §2); the gate was green before the
commits and push. Known pre-existing `CylinderMesh surface_get_format` teardown
noise appears in some windowed logs and is not a FAIL line.

## 8. What I could not prove / caveats

- No child playtest, no human visual judgement beyond my own viewing of the stills;
  no controller/touch/ROG Ally run; audio was Dummy-driver only.
- The authored `meadow-pond-bridge.glb` was found to have height/width axes swapped
  in the Blender box builder (deck exported 0.24 m wide × 3.4 m tall, plus broken
  voussoirs/parapets), which is why the old span showed water between its parapets.
  The model was not rebuilt in that pass because Blender was not on PATH and the
  pass did not look for the portable toolchain copy, leaving the builder defect
  unfixed, so the old GLB stayed hidden and the visible bridge body was built
  procedurally in `meadow_world.gd` from existing materials; the model was rebuilt
  in 337 (`docs/qa/337-bridge-model.md`). At 334 time `qa_bridge_capture` still
  read the hidden mesh's 7 surfaces and 12.08 m span, so that check did not audit
  the visible body; `qa_334_places` and the stills were the evidence for the 334
  visible body, and 337 fixed the builder, made the authored mesh visible, removed
  the code-built body and updated the capture probe.
- The 8 m still keeps the opening-quest vine tangle in the left foreground because
  it is a story gameplay object; it was not moved or removed. The deck, direction
  chevrons and far gate remain visible around it.
- The 12 m crown ray still hits `FunPickup30`'s collider at (-8, 0, 13), unchanged
  from before; the banner/lantern rays are clear at all three stands.
- Perf is from one warm run per side on this host, with desktop load recorded;
  run-to-run host drift is visible in the recorded CPU load, and only relight meets
  the 75+ aim (idle/pickups were below it before this pass as well).
