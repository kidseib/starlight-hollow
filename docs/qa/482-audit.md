# Piece 482 — independent audit of the piece 481 frame-cost change

Date: 20 December 2026 (UTC). Branch `godot-development`, start HEAD = origin =
`2a86c58` ("481: record the perf measurements, the mote-sphere cut and the green
suite"), tree clean. Code commit `6369523` ("481: cut opening-beam and gate-bloom
mote particles to 40 triangles"), record commit `2a86c58`. Host `ErrorAlly`
(ROG Ally not used). Read-only on code: no game file, test, check, limit, build
or Desktop item was changed. New files are ignored evidence under
`godot/build/qa/482-audit/` (gate), `godot/build/qa/482-work/` (probe
`tri482.gd`, runs `audit-tp-1`, `audit-fp-1`) and this record.

## Verdicts

| # | Point | Verdict |
|---|---|---|
| 1 | HEAD, commit ids, clean tree, exact changed files | **PASS** |
| 2 | Diff touches only sphere geometry; values match other motes | **PASS WITH NOTE** |
| 3 | Triangle arithmetic (4,224 → 40, -20.5%) | **PASS** |
| 4 | Full gate rerun on this tree | **PASS** |
| 5 | Re-measure Meadow pickup window + stands, same probe | **PASS WITH NOTE** |
| 6 | Claims in 481-perf.md not supported / not reproducible | **PASS WITH CORRECTION** |
| 7 | Any 64x32 particle sphere left beside 5x3 motes | **PASS** |
| 8 | Desktop build, clone 11.78 and main VERSION untouched | **PASS** |

**Safe to keep:** yes. The change removes vertex work only, it is a subset of
the edit (10 inserted lines, 0 deleted), the gate is green and it broke nothing
I could find. It does not show a frame-rate gain on this host in my runs either.

## 1. Repo state and what changed — PASS

- `git pull origin godot-development`: already up to date.
- `git rev-parse HEAD` = `2a86c58ea60d47fbcfefdaae0c9ba39541af5498`; `git status
  --porcelain` empty (clean).
- `6369523` changes exactly two files, 10 insertions, 0 deletions:
  `godot/world/adventure/opening_quest.gd` (+7), `godot/world/meadow.gd` (+3).
- `2a86c58` adds only `docs/qa/481-perf.md` (+261 lines).
- `git diff --name-status 22cb6c3 2a86c58`: `A docs/qa/481-perf.md`,
  `M godot/world/adventure/opening_quest.gd`, `M godot/world/meadow.gd`. No
  other file changed. `godot/VERSION` and `godot/project.godot` are unchanged.

Every changed line (all added; nothing removed or edited):

`opening_quest.gd` `_build_sunbeam` (after `mote.height = 0.08`):
```
+	# 481: a 3 cm mote does not need the 4,224-triangle default sphere; every
+	# other mote in the game uses this 40-triangle form.
+	mote.radial_segments = 5
+	mote.rings = 3
```
`opening_quest.gd` `_build_spark` (after `mote.height = 0.064`):
```
+	# 481: 40-triangle mote, as every other mote in the game.
+	mote.radial_segments = 5
+	mote.rings = 3
```
`meadow.gd` `_build_gate_bloom` (after `spark.height = 0.11`):
```
+	# 481: 40-triangle mote; the default sphere is 4,224 triangles per particle.
+	spark.radial_segments = 5
+	spark.rings = 3
```

## 2. Diff content — PASS WITH NOTE

Only the two sphere-size properties (plus comments) were added at three sites:

| Site | Node / role | radius | height | material | amount | lifetime / emission / velocity / gravity / scale / colour |
|---|---|---|---|---|---|---|
| `opening_quest.gd:_build_sunbeam` (`_build_sunbeam` beam motes) | beam `motes` | 0.04 | 0.08 | `Scenery.material("#fff2b4", 1.8)` | 24 | unchanged (`lifetime 1.5`, sphere r 0.42, up 75°, 0.12–0.55, (0,0.12,0), 0.35–1.0, `#ffe9a8`) |
| `opening_quest.gd:_build_spark` (FirstSpark) | `motes` | 0.032 | 0.064 | `Scenery.material("#fff2b4", 1.8)` | 18 | unchanged |
| `meadow.gd:_build_gate_bloom` (GateBloom) | `gate_bloom` | 0.055 | 0.11 | `Scenery.material("#fff0b4", 1.7)` | 42 | unchanged (`lifetime`/one-shot, up 80°, 1.4–3.8, (0,-1.2,0), 0.3–0.8, `#ffd884`) |

No change to amount, lifetime, emission shape, velocity, gravity, scale,
colour, material, radius, height, node position, parent node, quest hook, save
key, voice clip or quality setting. The diff has no deletions.

**Match with the motes it copied:** the edited sites now use
`radial_segments = 5`, `rings = 3` — identical to the other particle motes:
`fun_pass.gd` GuideSparkles (241/292), `meadow.gd` restore/nest (1751/2740),
`honey.gd` trail/spark (161/308), `island_hour.gd` fireflies (297),
`island_quest.gd` spray (300), `lesson_station.gd` (810), `zone_lantern.gd`
(177), `wind_puff.gd` (94), `explorer.gd` whisk/hit (327/1220), `zap_target.gd`
(47), `opening_quest.gd` warm burst (442).

**Notes (not defects):**
- 481's list also names `character_beat.gd` as a 5×3 mote; that file actually
  uses 6×3 (`puff_mesh`, 48 triangles). Other particle spheres in the game use
  4×2 (`inventor.gd` 24 tris), 6×3 (`storybook_scenery.gd` flies 48,
  `character_beat.gd` steam 48), 6×4 (`explorer.gd` dust 60) and 8×5
  (`fun_pass.gd` flash is a mesh, not a particle). So "every other mote uses
  40 triangles" is slightly too strong; "most motes, and all motes near these
  three sites" is right.
- The comment at `_build_sunbeam` calls the mote "3 cm"; its radius is 0.04 m
  (4 cm radius, 8 cm tall). Comment text only.

## 3. Triangle arithmetic — PASS

Measured in the project's own engine (Godot 4.7.2, headless,
`build/qa/482-work/tri482.gd`, `SphereMesh.get_mesh_arrays()`):

| Mesh | index entries | vertices | triangles |
|---|---|---|---|
| default (64×32) | 12,672 | 2,210 | **4,224** |
| 5×3 | 120 | 30 | **40** |
| 6×3 | 144 | 35 | 48 |
| 4×2 | 72 | 20 | 24 |
| 6×4 | 180 | 42 | 60 |
| 8×5 | 288 | 63 | 96 |

- 4,224 → 40 per particle: right. 4,224 / 40 = 105.6× fewer: right.
- Delta per replaced particle: 4,184 triangles.
- The 175,724 claimed drop in the Meadow pickup window is 42 particles × 4,184
  = 175,728, less 4 primitives of frame noise: right arithmetic. It matches the
  diagnostic that 42 particles of these meshes are drawn in that view (24-mote
  beam emitter + 18-mote FirstSpark; the third beam is out of view).
- -20.5%: 175,724 / 856,096 = 20.53% (idle 175,728 / 857,020 = 20.51%):
  right. First person: 100,136 / 764,210 = 13.10% (24 particles × 4,184 =
  100,416, within noise): right.

## 4. Full gate on this tree — PASS

Ran `powershell -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/482-audit` on HEAD `2a86c58`
(tree clean, no code change). Output: `godot/build/qa/482-audit/suite-summary.txt`:

```
suite run 2026-12-20 14:53:54 UTC
commit=2a86c58ea60d47fbcfefdaae0c9ba39541af5498
tree=clean
entries=91
pass-lines=4455
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Matches the 91 / 4,455 / 0 baseline exactly.
- `flicker.log`: 63 PASS lines, 0 FAIL lines; `flicker` entry ok. Matches 481.
- Nothing red, so no single-check rerun was needed.

## 5. Re-measurement — PASS WITH NOTE

Same probe 481 used (`godot/build/qa/481-work/perf481.gd`, ignored, unmodified),
same runner (`qa.ps1 -Scenario ... -Env QA481_MODE=tp|fp`), same environment:
the probe's own `PERF481_ENV` line printed `adapter=AMD Radeon Graphics
api=12_0 method=forward_plus driver=d3d12 window=1280x720 viewport=1152x648
screen=1920x1080 quality=low vsync=0 window_mode=0 focused=true timer=true
cold=false imported_files=25632 user_shader_cache_files=281` — identical to
481's before and after lines (desktop 1920x1080, warm cache). Host load shown
by the probe: CPU 16–41% across windows, static memory 284→439 MB, window
focused in every sample. Gate ran alone before these runs; no other job of
mine ran during them. Logs: `godot/build/qa/482-work/audit-tp-1/perf481.log`,
`.../audit-fp-1/perf481.log`.

This tree has the fix in place, so my runs are the **after** state. The before
numbers below are the copies in 481's `before-*-1` logs; I read those logs and
they agree with the 481 tables. I did not rebuild the pre-change tree (audit is
read-only on code); the delta is also fixed by the arithmetic in section 3.

**Third person (own run `audit-tp-1`):**

| Window | fps (481 before → after | **mine**) | draws (481 before → after | **mine**) | prims (481 before → after | **mine**) | rgpu ms (481 before → after | **mine**) |
|---|---|---|---|---|
| Grove | 60.5 → 60.3 | **60.2** | 342 → 342 | **342** | 728,461 → 728,515 | **728,544** | 11.11 → 10.66 | **10.82** |
| Falls | 60.5 → 60.4 | **60.4** | 344 → 344 | **346** | 715,895 → 715,895 | **715,959** | 10.96 → 10.55 | **10.17** |
| Words | 60.6 → 60.5 | **60.5** | 98 → 98 | **98** | 689,783 → 689,782 | **689,787** | 9.32 → 8.43 | **8.15** |
| Peaks | 60.5 → 60.5 | **60.5** | 298 → 298 | **298** | 723,363 → 723,363 | **723,363** | 9.85 → 10.72 | **10.52** |
| Meadow pickup idle | 61.1 → 61.0 | **61.1** | 392 → 392 | **392** | 857,020 → 681,292 | **681,276** | 11.07 → 11.61 | **10.74** |
| Meadow pickup window | 59.9 → 59.9 | **59.9** | 393 → 393 | **393** | 856,096 → 680,372 | **680,361** | 10.94 → 10.80 | **10.92** |

Meadow window details (mine): 204 frames, ms mean 16.70, p99 17.57, max
21.72, over22=0, rcpu 1.39 ms, takes = 3 at frames 0 / 23 / 45.

**First person (own run `audit-fp-1`):**

| Window | fps (481 before → after | **mine**) | draws (481 before → after | **mine**) | prims (481 before → after | **mine**) | rgpu ms (481 before → after | **mine**) |
|---|---|---|---|---|
| Grove | 80.3 → 81.6 | **86.3** | 488 → 488 | **488** | 788,704 → 788,707 | **788,687** | 9.62 → 9.40 | **9.81** |
| Falls | 60.4 → 60.0 | **92.9** | 466 → 466 | **466** | 781,827 → 781,827 | **781,862** | 10.11 → 10.53 | **8.03** |
| Words | 60.5 → 60.5 | **60.5** | 108 → 108 | **108** | 693,193 → 693,193 | **693,193** | 7.83 → 8.43 | **7.87** |
| Peaks | 60.5 → 60.5 | **60.5** | 331 → 331 | **331** | 763,460 → 763,460 | **763,460** | 10.05 → 10.50 | **10.70** |
| Meadow pickup idle | 61.1 → 61.2 | **61.1** | 347 → 348 | **347** | 763,961 → 663,833 | **663,597** | 10.35 → 10.47 | **10.46** |
| Meadow pickup window | 60.0 → 59.9 | **59.9** | 350 → 351 | **350** | 764,210 → 664,074 | **663,786** | 10.61 → 10.54 | **10.62** |

Meadow window details (mine, FP): 204 frames, ms mean 16.68, p99 17.29, max
17.84, over22=0, rcpu 1.25 ms, takes 3 at 0 / 23 / 46.

**Reading:**

- **The primitive drop is really there.** Meadow pickup window TP: 680,361
  (mine) vs 856,096 (481 before) = **−175,735 primitives (-20.5%)**; idle
  681,276 vs 857,020 = −175,744 (-20.5%). FP window: 663,786 vs 764,210 =
  **−100,424 (-13.1%)**; idle −100,364 (-13.1%). All four fixed stands are the
  same as 481's after numbers within ±64 primitives (Falls +64, Grove +29,
  Words +5, Peaks 0): the change does not touch those stands.
- **Frame rate did not move.** Pickup window 59.9 fps in every run (481 before,
  481 after, mine). Mean ms 16.69 / 16.69 / 16.70. rgpu 10.94 / 10.80 / **10.92**
  TP and 10.61 / 10.54 / **10.62** FP — no gain across the change. I claim no
  fps gain.
- **Notes:** (a) Falls TP showed 346 draws in my run vs 344 in 481's two runs
  (+2, with +64 primitives); I saw the same kind of small per-run draw drift
  elsewhere in 481 (FP pickup draws 350 vs 351). (b) The first-person Grove and
  Falls fps numbers are **not stable run to run**: 481 got 80–82 fps in Grove
  and 60 fps in Falls; I got 86.3 and 92.9 fps with the same probe, same stands
  (camera prints match) and slightly different rgpu (9.81 vs 9.40, 8.03 vs
  10.53). Those two windows are not pinned to the 60 Hz present cadence; that
  makes 481's exact fp fps figures observations, not constants, and supports
  its "no fps change" reading.
- Desktop state: fast host state (same as 481); the slow host state of piece
  343 was not tested.

## 6. Claims in 481-perf.md not supported or not reproducible — PASS WITH CORRECTION

| Claim in 481-perf.md | Audit result |
|---|---|
| 4,224 → 40 triangles per particle, 105.6× fewer | Supported — engine mesh arrays: 4,224 and 40 |
| 175,724 fewer primitives (-20.5%) TP Meadow pickup window; 100,136 (-13.1%) FP | Supported — mine reproduces the after state (680,361 / 663,786) within noise of 481's after (680,372 / 664,074), and the before logs exist and match the tables. Note: I did not rerun the pre-change tree; the delta also follows from 42 × 4,184 |
| Frame rate and GPU render time did not move measurably on ErrorAlly | Supported — my after runs agree (59.9 fps, rgpu 10.92 TP / 10.62 FP in the window) |
| "every other mote in the game uses this 40-triangle form" and the list ending `character_beat.gd` | **Correction:** `character_beat.gd` uses 6×3 (48 tris); `inventor.gd` 4×2 (24), `storybook_scenery.gd` flies 6×3 (48), `explorer.gd` dust 6×4 (60). The edited sites do match the 5×3 motes (list in section 2) |
| `_build_sunbeam` comment "a 3 cm mote" | **Correction:** radius 0.04 m (4 cm radius, 8 cm tall); the 481 record's "6-11 cm" and "0.032-0.055 m" are right |
| Fixed stands: "0 draws change"; Falls TP 344 draws | Note: my after run had Falls TP 346 draws (+2). The other seven stand/window rows match exactly or within ±1 draw |
| FP Grove 80.3 → 81.6 fps, FP Falls 60.4 → 60.0 fps | **Not reproducible run to run:** mine gave 86.3 and 92.9 fps on the same stands and probe. These are observed values only; no conclusion should be drawn from them |
| §3 diagnostic numbers (1,132 visible mesh nodes, 384 in frustum, 16 MultiMesh / 14,516 instances, 602 meshes, 468 materials, 44 lights, hide-one-group and DIAG481B table: 177,731 emitters, 463,795 MultiMesh prims, 5.56 ms all-meshes-off, etc.) | **Not re-measured in this audit.** I verified only the source lines they point to (three SphereMesh sites, amounts 24/18/42) and the arithmetic 42 × 4,184. The §3 numbers stand on 481's logs only |
| "No measurement on a real ROG Ally, and no measurement in the slow host state" | Honest; I also have no Ally or slow-state measurement |

## 7. Any 64×32 particle sphere left — PASS

I checked every `SphereMesh.new()` call in `godot/world`, `godot/player` and
`godot/world/adventure` (38 sites) and every particle node (`CPUParticles3D`,
28 in the project). **No particle system uses the default 64×32 sphere any
more.** Every particle sphere sets `radial_segments`/`rings` explicitly:
5×3 (edited sites and most motes), 6×3 (`storybook_scenery.gd` flies,
`character_beat.gd` steam), 6×4 (`explorer.gd` dust), 4×2 (`inventor.gd`
burst); `bounce_pad.gd` and `wind_column.gd` use `BoxMesh`,
`meadow_world.gd` uses `PrismMesh`. Non-particle spheres (MultiMesh pebbles
10×5, lamp 12×6, `Scenery.orb` 16×8, storybook props 8×4–12×6, etc.) already
had their own explicit sizes and did not change. The cut therefore leaves the
edited motes at 5×3 beside the neighbouring 5×3 motes (opening-quest burst at
line 442, meadow restore/nest motes); no site shows a new sphere-detail
mismatch from 481.

## 8. Untouched items — PASS

- Desktop: `StarlightHollow-11.78\` has 20 files, 211,381,322 bytes, unchanged;
  `StarlightHollow.exe` SHA-256 `3703c5297d2e3854f68d77475cbace8cb109ad98a1537b995b2c381d2300e647`
  (same as the 479 record). `StarlightHollow-ally-11.78.zip` SHA-256
  `795c7becd8cdb060e6e856f6b15577f5cf6c20120eab2777008e206894b898c2` (same as
  479). Desktop has 25 entries, only the 11.78 folder and zip.
- Clone `starlight-build-11.78`: HEAD `534fdad30ffa7932cea97c7e4aa24ab465298786`
  (the 11.78 stamp), `git status --porcelain` empty.
- Main `godot/VERSION` = `godot-alpha.11.75`, `godot/project.godot`
  `config/version="godot-alpha.11.75"`.
- Working tree after this audit: only this record is new; all evidence is under
  ignored `godot/build/qa/`.

## What a human or the Ally still has to check

- Real ROG Ally frame time, and the slow host state (piece 343, 43.8 fps
  pickup window). Neither was measured here, and the primitive cut is not yet
  shown to raise the 45 fps floor there.
- Whether the 5×3 motes look the same as the old 64×32 motes on screen at
  gameplay distance. No stills were compared in this audit; at 4–5.5 cm radius
  and additive glow the shape difference is expected to be invisible, but that
  was not pictured.
- The remaining desktop GPU cost (draws, materials, lights) named in 481 §3 and
  §7 is still unmeasured by an independent run.
