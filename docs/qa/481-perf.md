# Piece 481 — cut the worst frame cost on ErrorAlly

Date: 20 December 2026. Branch `godot-development`, start HEAD = origin =
`22cb6c3` ("480: audit build godot-alpha.11.78..."), tree clean. Host
`ErrorAlly`. No Desktop build, `starlight-build-11.78`, or sealed folder was
touched.

Result: one small, look-preserving cut in `godot/world/adventure/opening_quest.gd`
and `godot/world/meadow.gd`. It removes 175,724 primitives per frame (-20.5%) in
the Meadow pickup window in third person and 100,136 (-13.1%) in first person,
with the same particles, colour, size and timing. Frame rate and GPU render
time on ErrorAlly did not move measurably (see section 4); the cut removes
vertex load, not the draw-call cost this desktop GPU is bound by.

## 1. Method

Probe `godot/build/qa/481-work/perf481.gd` (git-ignored), run through the
repo's own Windows QA runner:

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 ^
  -Out build/qa/481-work/<run> -Scenario build/qa/481-work/perf481.gd -Env QA481_MODE=tp|fp
```

Each process measures one view; a cold process per view, warm shader cache.
Windows, 3 s settle + 3 s sample each (Meadow pickup: 1.2 s idle, then 3.4 s
pickup window with three `_take_pickup` calls at 0.38 s spacing, HUD visible).

- Four fixed stands from the `qa_454_views.gd` rule: 3.0 m in front of each
  zone's first Puff (`Friend0`), `(fx+0.35, ground+0.12, fz+3.0)`, aiming at
  `(fx, fy+0.62, fz)`, in Grove, Falls, Words, Peaks.
- Meadow pickup stand from `qa_331_perf.gd`: `p0 + (1.6, 0, 1.6)`,
  `y = _ground_at + 0.08`; pickup at `(-5.24, -0.02, 19.54)`.
- Third person (TP): settled chase camera (`set_physics_process(false)` +
  600 × `_update_chase_camera(1/60)`). First person (FP): `third_person=false`
  + `_apply_view()`.
- Engine numbers recorded per window: frame delta, `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`,
  `RENDER_TOTAL_PRIMITIVES_IN_FRAME`, `RENDER_TOTAL_OBJECTS_IN_FRAME`,
  `viewport_get_measured_render_time_cpu/gpu`. `TIME_PROCESS`/`TIME_PHYSICS_PROCESS`
  monitors gave nonsense (405/329 ms) and were dropped.
- Environment (same for every run, before and after): `ErrorAlly`, GPU
  `AMD Radeon Graphics`, API `12_0`, renderer `forward_plus`, driver `d3d12`,
  window `1280x720`, viewport `1152x648`, desktop screen `1920x1080`,
  quality `low` (default), vsync off, window focused, warm cache
  (`cold=false`, `imported_files=25632`, `user_shader_cache_files=281`).
- Desktop state: fast host state. Host CPU 16-40% before, 13-40% after;
  static memory 284→437 MB before, 284→439 MB after. No other job of mine
  was running. The slow host state seen in piece 343 (43.8 fps pickup window)
  was not present today; all windows held 59.9-81.6 fps here.

## 2. Before the change (messages as they came out)

Third person, one run (`before-tp-1`):

| Window | frames | fps mean | ms mean | ms p99 | ms max | over22 | draws | prims | rcpu ms | rgpu ms |
|---|---|---|---|---|---|---|---|---|---|---|
| Grove | 182 | 60.5 | 16.53 | 17.31 | 17.40 | 0 | 342 | 728,461 | 0.93 | 11.11 |
| Falls | 182 | 60.5 | 16.53 | 17.37 | 17.40 | 0 | 344 | 715,895 | 0.99 | 10.96 |
| Words | 182 | 60.6 | 16.51 | 17.16 | 17.29 | 0 | 98 | 689,783 | 0.45 | 9.32 |
| Peaks | 182 | 60.5 | 16.53 | 17.18 | 17.36 | 0 | 298 | 723,363 | 1.12 | 9.85 |
| Meadow pickup idle | 74 | 61.1 | 16.36 | 19.38 | 19.97 | 0 | 392 | 857,020 | 1.29 | 11.07 |
| Meadow pickup window | 204 | 59.9 | 16.69 | 17.82 | 21.05 | 0 | 393 | 856,096 | 1.36 | 10.94 |

First person, one run (`before-fp-1`):

| Window | frames | fps mean | ms mean | ms p99 | ms max | over22 | draws | prims | rcpu ms | rgpu ms |
|---|---|---|---|---|---|---|---|---|---|---|
| Grove | 242 | 80.3 | 12.45 | 17.44 | 19.64 | 0 | 488 | 788,704 | 1.81 | 9.62 |
| Falls | 182 | 60.4 | 16.57 | 17.19 | 17.50 | 0 | 466 | 781,827 | 1.48 | 10.11 |
| Words | 182 | 60.5 | 16.52 | 17.20 | 17.30 | 0 | 108 | 693,193 | 0.53 | 7.83 |
| Peaks | 182 | 60.5 | 16.52 | 17.23 | 17.27 | 0 | 331 | 763,460 | 1.06 | 10.05 |
| Meadow pickup idle | 74 | 61.1 | 16.37 | 17.45 | 17.58 | 0 | 347 | 763,961 | 1.27 | 10.35 |
| Meadow pickup window | 204 | 60.0 | 16.68 | 17.32 | 17.44 | 0 | 350 | 764,210 | 1.22 | 10.61 |

Logs: `godot/build/qa/481-work/before-tp-1/perf481.log`,
`.../before-fp-1/perf481.log`.

## 3. Where the cost is (engine numbers, not guesses)

Worst window by primitives: Meadow pickup window, third person (856,096
primitives, 393 draws, 10.94 ms GPU, 1.36 ms render CPU). Attribution probes:
`godot/build/qa/481-work/diag481.gd` and `diag481b.gd`, same stand, same
environment.

Census at the stand (`DIAG481_CENSUS`): 1,132 visible mesh nodes (777
primitive-built, 355 props), 384 in frustum; 16 MultiMeshInstance3D holding
14,516 instances; 602 unique meshes; 468 unique materials; 44 of 48 lights
visible; 15 Label3D, 20 sprites, 25 particle nodes; 17 frustum variant keys.

Hide-one-group runs (`DIAG481_SAMPLE`, Meadow pickup TP; base 393 draws /
856,659 prims / rcpu 1.37 / rgpu 10.45):

| Hidden group | draws | prims | prims delta | rgpu ms | rcpu ms |
|---|---|---|---|---|---|
| none (base) | 393 | 856,659 | — | 10.45 | 1.37 |
| emitters (8 nodes) | 389 | 678,928 | **-177,731 (-20.8%)** | 10.89 | 1.26 |
| props (343 nodes) | 248 | 699,246 | -157,413 | 10.62 | 0.75 |
| primitives (777 nodes) | 173 | 799,864 | -56,795 | 10.33 | 0.65 |
| sprites (7 nodes) | 393 | 856,784 | +125 | 11.07 | 1.25 |
| labels (0 nodes) | 392 | 856,450 | -209 | 10.72 | 1.35 |
| hud (1 node) | 374 | 855,202 | -1,457 | 10.27 | 1.36 |

Second probe at the same stand (`DIAG481B_SAMPLE`, base 391 draws / 854,640
prims / rcpu 1.74 / rgpu 10.29, frame 12.97 ms):

| State | draws | prims | rcpu ms | rgpu ms | frame ms |
|---|---|---|---|---|---|
| base | 391 | 854,640 | 1.74 | 10.29 | 12.97 |
| lights off (all visible Light3D) | 389 | 854,216 | 1.16 | 9.59 | 16.43 |
| particles off (7 CPUParticles3D) | 388 | 676,810 | 1.09 | 10.96 | 16.48 |
| labels + sprites off | 391 | 854,793 | 1.27 | 10.44 | 16.51 |
| HUD off | 375 | 853,865 | 1.30 | 10.68 | 16.52 |
| MultiMeshes off (16 nodes) | 381 | 390,845 | 1.32 | 10.11 | 16.51 |
| all MeshInstance3D off | 30 | 642,710 | 0.43 | 4.33 | 5.56 |

(Cause of the 60 fps rows: after the "all meshes off" row the frame was 179.8
fps, 5.56 ms; the 16.43-16.52 ms rows are the same ~60 Hz present cadence the
probe saw in every other window.)

Reading of the numbers:

- **Primitives — top attributable single cost:** the 7 visible particle
  emitters are 177,830 primitives, 20.8% of the window. Four of them use a
  **default `SphereMesh` (radial 64 × rings 32 = 4,224 triangles per
  particle)** for a 6-8 cm glowing mote. The other three emitters in the same
  window (and every other mote in the game) use a 5 × 3 sphere (40 triangles)
  or an 8-triangle prism. Source lines, from the particle census (`amount`,
  `mesh_tris`, world position):
  - `godot/world/adventure/opening_quest.gd:152` — opening-quest beam motes,
    `amount = 24` each, three live nodes at `(-7.80,0.17,15.20)`,
    `(5.60,1.96,13.20)`, `(0.00,15.86,4.00)`, `mesh_tris = 4224`.
  - `godot/world/adventure/opening_quest.gd:336` — FirstSpark motes,
    `amount = 18`, at `(-6.50,2.59,24.92)`, `mesh_tris = 4224`.
  - (Same defect, hidden until the gate opens: `godot/world/meadow.gd:1841`,
    GateBloom `amount = 42`, one-shot, `visible = false` at the stand.)
- **Draw calls / materials — what this desktop GPU actually times:** 393
  draws, 602 unique meshes, 468 materials; GPU time is 10.29 ms and falls to
  4.33 ms only when all MeshInstance3D are hidden (30 draws left from
  MultiMesh + particles). Hiding props or primitives did not lower GPU time in
  the one hide test, and MultiMesh off (463,795 primitives less) did not
  either. So ErrorAlly's desktop Radeon is draw/shading bound, not vertex
  bound; that cost needs static merging and material sharing across the
  Meadow, which is not a smallest-change fix and was not attempted here.
- **Lights:** 44 visible, all without shadows; lights off saves 0.70 ms GPU
  (10.29 → 9.59) and 2 draws. None is new waste in this window; left alone.
- **Scripting:** render CPU 1.2-1.4 ms in the window; not the cost.
- **Particles:** hiding all particles did not lower GPU time on this desktop
  (10.96 vs 10.29 base, within noise).

## 4. Fix and why it cannot be seen

Change: add `radial_segments = 5` and `rings = 3` to the three `SphereMesh`
particle meshes at `godot/world/adventure/opening_quest.gd` (beam motes and
FirstSpark motes) and `godot/world/meadow.gd` (GateBloom). That makes them the
same 40-triangle sphere every other mote in the game already uses
(`fun_pass.gd` GuideSparkles, `meadow.gd` restore/nest motes, `honey.gd`,
`island_hour.gd` fireflies, `island_quest.gd` spray, `lesson_station.gd`,
`zone_lantern.gd`, `character_beat.gd`). Per particle: 4,224 → 40 triangles
(105.6× fewer). Nothing else changes: same particle `amount`, lifetime,
emission, velocity, gravity, scale, colour, `standard` additive material,
radius and height (0.032-0.055 m), same node positions and parent nodes.

Why unseen: each is a 6-11 cm bright emissive dot with the same material and
colour as neighbouring motes that already use the 5 × 3 sphere; at the child's
camera distance the silhouette and glow are the same. No object, sound, light,
label, position, id, save key, voice clip, glyph, quest hook or quality
setting was removed or changed. No merge of coplanar geometry was done.

## 5. After the change (same probe, same stands, same cache state)

Third person (`after-tp-1`; host CPU 20-40%, static memory 284→439 MB,
focused, warm cache):

| Window | fps before → after | ms mean before → after | draws before → after | prims before → after | prims delta | rgpu ms before → after |
|---|---|---|---|---|---|---|
| Grove | 60.5 → 60.3 | 16.53 → 16.60 | 342 → 342 | 728,461 → 728,515 | +54 (noise) | 11.11 → 10.66 |
| Falls | 60.5 → 60.4 | 16.53 → 16.55 | 344 → 344 | 715,895 → 715,895 | 0 | 10.96 → 10.55 |
| Words | 60.6 → 60.5 | 16.51 → 16.52 | 98 → 98 | 689,783 → 689,782 | -1 (noise) | 9.32 → 8.43 |
| Peaks | 60.5 → 60.5 | 16.53 → 16.53 | 298 → 298 | 723,363 → 723,363 | 0 | 9.85 → 10.72 |
| Meadow pickup idle | 61.1 → 61.0 | 16.36 → 16.40 | 392 → 392 | 857,020 → 681,292 | **-175,728 (-20.5%)** | 11.07 → 11.61 |
| Meadow pickup window | 59.9 → 59.9 | 16.69 → 16.69 | 393 → 393 | 856,096 → 680,372 | **-175,724 (-20.5%)** | 10.94 → 10.80 |

(`after-tp-1` pickup window: 204 frames, p99 17.79 ms, max 19.67 ms, over22=0,
takes at 0/23/46; rcpu 1.36 → 1.47 ms.)

First person (`after-fp-1`; host CPU 13-37%, static memory 284→439 MB,
focused, warm cache):

| Window | fps before → after | ms mean before → after | draws before → after | prims before → after | prims delta | rgpu ms before → after |
|---|---|---|---|---|---|---|
| Grove | 80.3 → 81.6 | 12.45 → 12.26 | 488 → 488 | 788,704 → 788,707 | +3 (noise) | 9.62 → 9.40 |
| Falls | 60.4 → 60.0 | 16.57 → 16.67 | 466 → 466 | 781,827 → 781,827 | 0 | 10.11 → 10.53 |
| Words | 60.5 → 60.5 | 16.52 → 16.53 | 108 → 108 | 693,193 → 693,193 | 0 | 7.83 → 8.43 |
| Peaks | 60.5 → 60.5 | 16.52 → 16.54 | 331 → 331 | 763,460 → 763,460 | 0 | 10.05 → 10.50 |
| Meadow pickup idle | 61.1 → 61.2 | 16.37 → 16.35 | 347 → 348 | 763,961 → 663,833 | **-100,128 (-13.1%)** | 10.35 → 10.47 |
| Meadow pickup window | 60.0 → 59.9 | 16.68 → 16.68 | 350 → 351 | 764,210 → 664,074 | **-100,136 (-13.1%)** | 10.61 → 10.54 |

(`after-fp-1` pickup window: 204 frames, p99 17.38 ms, max 17.43 ms, over22=0;
Falls had one 39.47 ms frame, `over22=1`.)

Logs: `godot/build/qa/481-work/after-tp-1/perf481.log`,
`.../after-fp-1/perf481.log`.

Honest reading:

- Primitives in the Meadow pickup window fell by 175,724 (-20.5%) in third
  person and 100,136 (-13.1%) in first person; idle follows. All four fixed
  stands are unchanged (their only differences are ±54 primitives of runtime
  noise, 0 draws).
- Frame rate and GPU render time on ErrorAlly did not improve measurably:
  pickup window 59.9 fps both, rgpu 10.94 → 10.80 ms TP, 10.61 → 10.54 ms FP,
  all within the ±0.6-0.9 ms noise visible in unchanged windows (Peaks TP
  9.85 → 10.72, Words rgpu 7.83 → 8.43 FP). This desktop GPU is draw-call
  bound (see section 3), so cutting vertex work does not show in its timer.
  No fps gain is claimed for ErrorAlly. The gain is 175,724 fewer primitives
  per frame of constant vertex load in the worst window, which is what a
  weaker ROG Ally iGPU has less headroom for.

## 6. Full suite

Command run on the work tree after the code change (git-ignored
`build/qa/481-perf`):

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/481-perf
```

`godot/build/qa/481-perf/suite-summary.txt`:

```
suite run 2026-12-20 14:23:14 UTC
commit=636952394865ae1836580fc4ccfd831cc39a813d
tree=clean
entries=91
pass-lines=4455
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`flicker` entry: `ok   flicker (0 failures)`, `flicker.log` 63 PASS lines, 0
FAIL lines; no new coplanar rows (no geometry was merged). No test, check or
limit was changed.

## 7. What is still not proven

- No measurement on a real ROG Ally, and no measurement in the slow host state
  that gave the 43.8 fps pickup window in piece 343. The 45 fps floor in that
  state is **not** shown to be raised by this change.
- The desktop GPU timer on ErrorAlly did not move; the primitive reduction
  will only turn into frame time on a vertex/bandwidth-bound GPU, which was
  not measured here.
- The top desktop GPU cost — 393 draws, 602 unique meshes, 468 materials in
  the Meadow pickup window, and 44 lights (lights off = 0.70 ms) — remains.
  It needs static mesh merging / material sharing / light pruning, which is
  larger than a smallest-change fix and was not done. No performance gain in
  frame time is claimed for this piece on ErrorAlly beyond the primitive count.
- Those three source sites (three live beam emitters plus FirstSpark in the
  stand's census; GateBloom hidden) were the only `SphereMesh.new()` calls in
  `godot/world` without `radial_segments`; other meshes (props, terrain,
  MultiMesh scatter) were not audited for over-fine geometry.
