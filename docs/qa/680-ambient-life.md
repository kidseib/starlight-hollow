# 680 — Ambient life (Grove, Falls)

Branch `godot-development`, start HEAD `b8a5ca3` (678). No build, no export, `godot/VERSION` untouched, no gameplay rule, threshold, count, budget or timeout changed.

## 1. What already existed

- `godot/world/storybook_scenery.gd` — static MultiMesh grass, flowers, petals, shrubs and **fireflies** (`CPUParticles3D`, 16–20 per zone, floating near the arrival area). Fireflies drift; they do not react to the child.
- `godot/world/character_beat.gd` / `meadow_garden.gd` — authored firefly sway near the Meadow hub; static.
- `godot/world/wind_uses.gd` — one paper-bird prop used by a Words wind puzzle. A prop with a condition, not a flock, and it does not react to the child's proximity.
- `godot/world/creature.gd` — the Letterling friends (Bea, Wick and others) that hop and nod when the child talks to or pets them. Authored characters placed one per zone, driven by interaction, not scenery.
- No flock, no ground critter, and **nothing in the world reacted to the child coming near her**.

## 2. What was added, and where

One new scenery file: `godot/world/ambient_life.gd` (`class_name AmbientLife extends Node3D`), hooked in `godot/world/adventure/island_runtime.gd`:

- member `ambient_life`, package nodes `AmbientHares` and `AmbientFlock` per zone
- `_add_ambient_life()` called from `_build_island` after `_add_sparkles()`
- `ambient_life.tick(delta, explorer)` called from `IslandRuntime.tick` right after `wind.tick`

Zones touched: **grove** and **falls** (the two early zones the child walks first).

Two kinds, one MultiMesh each per zone:

| kind | node | shape | count / zone | colour |
|---|---|---|---|---|
| hares | `AmbientHares` (`MultiMeshInstance3D`) | rounded cream body, two ear puffs, tail, eyes, nose; one ArrayMesh, vertex colours | 6 | `#fff0cf` tinted 12 % toward the zone leaf colour (green-cream in Grove, teal-cream in Falls) |
| paper birds | `AmbientFlock` (`MultiMeshInstance3D`) | paper body, head, orange beak, two wings, tail, eyes; one ArrayMesh, vertex colours | 4 | warm paper white `#fffaf0`, wings in the zone leaf colour mixed 30 % with the accent (`#1d3f28`-blend in Grove, teal in Falls), orange beak |

- No `PhysicsBody`, no collision layer, no collider, no shape on either node. Only a one-off shape query at build time to refuse spots inside solid props.
- No audio added.

### Placement

Both zones spawn at (0, 32) and centre at (0, 0), so the path frame is shared. Life stays on the strip **left of the path** that is free of scenery bubbles, quest targets, hour stands, item bubbles and the wind plaza; the landmark 12 m camera bubble is exempt (it holds tall scenery only) and solid props are rejected by a 0.45 m sphere query. `PATH_MARGIN 2.1 m` off the walk line, `PLACE_GAP 0.7 m` between animals. `AMBIENT680 zone=<z> hares=6 birds=4 draw_nodes=2` printed at build in both zones; no `AMBIENT680_SKIP` in either.

## 3. Reaction radius and numbers

| constant | value |
|---|---|
| `HARE_RADIUS` | **3.2 m** (nearest hare to the child) |
| `HARE_REARM` | 4.3 m |
| `FLOCK_RADIUS` | **4.2 m** (child to flock centre) |
| `FLOCK_REARM` | 5.6 m |
| `HARE_NEAR` / `FLOCK_NEAR` | 13.0 m / 18.0 m (inside: breathe / sway idle; outside: one squared-distance test, no animation work) |
| hare hop | 3 hops × 0.24 s, 0.42 m per hop, lift 0.24 m, pushed directly away from the child, total clamped to `HARE_MAX_LEAVE` 1.25 m from home |
| flock lift | staggered 0.035 s per bird, lift 0.5 s to `FLOCK_LIFT` 2.3 m above perch, hover 0.9 s circling 0.5 m, settle 0.7 s back to perch; wing beat is a wing x-scale sweep |
| burst length | ≈ 2.1 s (hares 0.72 s) |
| reduced motion | `explorer.reduced_motion` holds hares and birds at rest; the reaction does not fire |

After the burst the animal is calm; it does not re-fire until the child leaves past the rearm distance. No pathfinding, no raycasts per frame, no audio.

## 4. Cost, before and after

Windowed D3D12, 1200×690, `STARLIGHT_QA_GRABBER=0`, 240 frames per sample, two control pairs per view (`life=on` then `life=off` in the same run, node hidden and tick skipped for `off`), all on the same stands. Two runs each side: `before`/`before2` at HEAD `b8a5ca3` runtime (no AmbientLife node), `after`/`after2` with the new code.

**Frame time is vsync-bound at 60 Hz on this 60 Hz desktop** even with `VSYNC_DISABLED` requested, so ms_mean cannot resolve a sub-millisecond change; the honest cost numbers are the draw/primitive delta and the direct tick timing.

Run 1 (`life-after.log`), mean ms / draws / prims:

| zone | view | on | off | Δdraws | Δprims |
|---|---|---|---|---|---|
| grove | arrival | 16.62 ms · 535 draws · 637 348 prims | 16.62 ms · 533 · 633 283 | **+2** | +4 065 |
| grove | walk | 16.65 ms · 509 · 627 178 | 16.65 ms · 507 · 623 177 | **+2** | +4 001 |
| falls | arrival | 16.66 ms · 552 · 620 695 | 16.61 ms · 550 · 616 684 | **+2** | +4 011 |
| falls | walk | 16.62 ms · 528 · 611 096 | 16.62 ms · 526 · 606 920 | **+2** | +4 176 |

(Falls arrival on pair 0 shows one 41 ms outlier, a hitches from the still capture; p95 is 17.0 ms on both sides.)

Run 2 (`life-after2.log`), same stands: grove arrival on 16.64 / off 16.64 ms, 535 / 533 draws, 637 339 / 633 288 prims; grove walk 16.66 / 16.65 ms, 509 / 507; falls arrival 16.63 / 16.61 ms, 552 / 550, 620 685 / 616 669; falls walk 16.62 / 16.62 ms, 528 / 526. Same +2 draws everywhere. Tick (`life-after2.log`): grove far 10.0 / near 9.1 µs, falls far 8.6 / near 10.4 µs, worst 61–78 µs.

Before (`life-before.log`, `life=absent`): grove arrival 16.61 ms · 533 draws · 633 335 prims; grove walk 16.62 ms · 507 · 623 174; falls arrival 16.61 ms · 550 · 616 717; falls walk 16.62 ms · 527 · 607 748. `life-before2.log` matches (same draw counts, ms within 0.01 ms).

Direct tick cost (`QA680_TICK`, 360 calls at 1/60 s): grove far 9.1 µs mean / 245 µs worst, near (burst) 8.8 µs mean / 67 µs worst; falls far 9.5 µs / 169 µs, near 9.5 µs / 172 µs. That is about **0.01 ms per frame** (0.05 % of a 16.6 ms frame), including the frames that rewrite 10 transforms. Nothing to cut: 10 instances and 2 draw nodes per zone, 20 instances and 4 draw nodes across both zones; only one zone is live at once, so at most 10 instances and 2 draw calls in view.

## 5. Stills

`docs/qa/680/stills-before/` (8) and `docs/qa/680/stills-after/` (8): per zone `far-arrival`, `far-walk`, `near-arrival`, `near-walk`. Far = child on the arrival stand (0, 32) or the walk stand 3.6 m in, calm. Near = child at (−0.8, 25.4), inside both radii, snapped 0.26 s after the teleport (mid-burst). Same stands, angles and pitch before and after.

After stills, one line each:

- **grove-far-arrival** — calm: the cream hares and folded birds sit on the grass left of the path, clearly small animals, path clear, child reads; alive without clutter.
- **grove-far-walk** — calm from 3.6 m closer: three or four hares read as little cream rabbits left of the path, nothing on the walk line, no pink/magenta.
- **grove-near-arrival** — reacting: hares at bottom-left are airborne mid-hop (ears and belly off the ground, close and readable); **the lifted flock is hidden behind the large lamp-orb silhouette from this camera**; path and child clear.
- **grove-near-walk** — reacting: a hare is mid-hop close to the camera at bottom-left; flock again behind the orb; foreground readable, no clutter on the path.
- **falls-far-arrival** — calm: small cream hares among the white step stones at left; nothing on the stairs; child and path read.
- **falls-far-walk** — calm: folded teal-winged birds and hares on the grass left of the stairs, small but readable on the turquoise ground.
- **falls-near-arrival** — reacting: the four-bird flock is airborne over the pond with wings out, white bodies, orange beaks, teal wings — clearly a small flock lifting; one hare bottom-left among the white stones; stairs clear.
- **falls-near-walk** — reacting: flock mid-burst over the pond and a hare at the left edge, path and child untouched.

Before stills show no hares and no birds at the same stands (checked grove-near-arrival and falls-near-walk: empty grass where the life now is).

Defects: none pink or magenta, no overlap with the child, no life on the walk line. One presentation limit: from the Grove arrival camera the flock's flight sits directly behind the lamp orb in both Grove near stills, so the flock's lift is seen in the probe numbers and in the far still (folded) but not in the Grove near pictures; the hares carry the Grove near stills and the flock carries the Falls near stills.

## 6. Probe

`godot/tools/qa/qa_680_ambient_life.gd` (extends `qa_base.gd`, ends with `_complete()`). Windowed D3D12 (needs the rendered frame for stills and perf).

- With life present: **60 checks, 0 failures**, 8 stills, ~155 s (`docs/qa/680/logs/life-after.log`, `life-after2.log`).
- At HEAD runtime (life absent): **12 checks, 0 failures** (layout/stills/perf only; life checks are skipped), ~65 s (`life-before.log`, `life-before2.log`).
- What it proves per zone: 6 hares + 4 birds, 2 draw nodes, both MultiMesh nodes valid; every animal ≥ 2.1 m off the walk line, outside every scenery bubble, outside every solid prop; arrival stand calm (hare ≥ 7.28 m, flock ≥ 7.93 m, reacting=false); walk stand calm (hare 4.56 m, flock ≥ 4.72 m, not reacting, moved 0.000 m); near stand inside the radius: hare 2.81 m, flock 2.10–2.23 m, both reacting, hop move 0.49–0.52 m and lift 0.13–0.17 m at 0.30 s, bird lift 1.92–1.94 m; by 2.0 s the hares have hopped 1.25 m away (min = max = 1.25 m, 0 past the 1.25 m leave cap, 6/6 away from the child) and the birds are back on the perch (0.000 m); then calm while she stands inside (moved 0.0000 m over 1.2 s); fires again after she leaves and returns; reduced motion holds everything still (0.0000 m).
- Suite entry: **not added**. The probe is windowed-only and takes ~2.5 min per run; it is run on demand through `docs/qa/680/scripts/run-680.sh after`.

Runner: `docs/qa/680/scripts/run-680.sh` (copied from 677; tasks `before`, `before2`, `after`, `after2`, `boot-headless`, `boot-window`, `first_five`, `third-headless`, `third-window`, `island_hours`, `stills-guard`, `look-guard`).

## 7. Smoke

Runner `docs/qa/680/scripts/run-680.sh` on the 680 tree (logs in `docs/qa/680/logs/`):

| task | result |
|---|---|
| `boot-headless` | ok=true, **37 checks / 0 failures** (`boot-headless.log`) |
| `boot-window` (D3D12) | ok=true, **38 checks / 0 failures** (`boot-window.log`) |
| `island_hours` | **290 PASS / 0 failures**, exit 0 |
| `qa_third_person` headless | **54 checks / 0 failures** |
| `qa_third_person` windowed | **56 checks / 0 failures** |
| `qa_489_look_flicker` (`look-guard`) | **15 checks / 0 failures** |
| stills guard `qa_581_hud_legibility` (`stills-guard`) | **19 checks / 0 failures** |
| `qa_first_five` | exit 1 — see below |

`qa_first_five` is **red on the route, and not because of 680**: the route reaches the Meadow colour lesson, walks to it and to the answer stone, picks the answer up and carries it to the hollow (all PASS), then fails `The physical lesson is solved on foot` and its five dependents (save flag, gold ring, practice zap, disk reload, reloaded board). The performance beat gate also fails (`beat_gate_pass=false`, `beat_max_ms` 132–146 ms, 2–4 frames over budget), as it already did in 677.

It failed in **3 of 3 runs with the 680 tree** and **1 of 2 runs with `godot/world/adventure/island_runtime.gd` reverted to `b8a5ca3`** (`first_five-control.log` passed the lesson with 0 FAIL lines, exit 1 on the beat gate only; `first_five-control2.log` failed the same six checks). The `qa_first_five` log never contains an `AMBIENT680` line: the route stays in the Meadow and `AmbientLife` is never built there (`_add_ambient_life` returns unless the zone is Grove or Falls), so no 680 code runs in that probe. The six red checks are a flaky pre-existing route on this machine today; `first_five` run 1, 2, 3 and both controls are kept in `docs/qa/680/logs/first_five-*.log`. Open item for whoever owns the Meadow lesson route.

No full 125-entry gate was run.

## 8. Commits

- `8adfbca` 680: ambient life for Grove and Falls (6 hares + 4 paper birds per zone) — code, probe, runner, after stills and logs.
- docs commit at the end of this piece: this record, `MISSION_STATE.md` checkpoint, before stills (`docs/qa/680/stills-before/`, 8), before/before2/after2/smoke logs, `qa_first_five` control logs.

No change to `godot/VERSION`, no export, no build. Nothing is pushed by this piece's record commit beyond the branch.

## 9. Not proven

- No human eyes on it: verdicts above are mine from stills and numbers.
- One screen (1200×690 D3D12 windowed). No handheld, no other aspect ratio, no other GPU.
- Single frames only: the hop arc, the wing beat, the lift and the settle are seen as positions/numbers, not as motion; the timing read (does it feel natural, does 2.1 s feel long) is unverified.
- Frame time is vsync-capped at 60 Hz here, so the ms columns show no measurable difference; the cost claim rests on +2 draws, +~4 000 primitives and ~9 µs tick.
- Only the arrival, walk and near stands were viewed; other approaches (from the side, behind the flock, running past at speed) were not pictured.
- Reduced motion is checked by positions (0.0000 m), not by picture.
- Grove near stills do not show the lifted flock (behind the lamp orb from that camera).
- Nothing is rendered on other zones (Meadow, Peak, Words, Market, Cove, Hollow); the new life exists only in Grove and Falls and ships in the next build, not the 11.120 build.
