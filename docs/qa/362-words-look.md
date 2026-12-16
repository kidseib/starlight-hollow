# 362 — Words zone look pass

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `72a8633` (clean), version `godot-alpha.11.67`.  
Earlier records: `docs/qa/346-world-read.md` (rank: Grove, Cove, **Words**, …),
`docs/qa/353-grove-fix.md`, `docs/qa/356-cove.md`,
`docs/qa/360-guard-and-sea-look.md`, `docs/qa/361-audit.md`.  
No version bump, export, seal, art-style ceiling, fog, exposure, pin, pickups,
finds, story line, text, portal, trail, walk line or collider moved. No other
zone changed. The Cove sea shader and the QA guard were not touched.

## Verdicts

| Item | Result |
| --- | --- |
| One aimable landmark from the walking line | **In.** `words-storysong-arch.glb`: a storybook theatre arch framing the existing stage at (0, 14), 8.36 m wide × 8.60 m tall measured at scale 0.80 (8.66 m is the nominal `CREST_TOP` 10.82 × 0.8), real crest top unprojects to y = 12.9 px in the 1152×648 arrival frame (nominal top y = 11.0 px), inside the camera frustum. (363 correction/measurement.) |
| One Words-only prop/surface family | **In.** Bunting: 6 poles, 75 rope segments, 68 prism pennants, 6 gold glowing knobs, in four MultiMeshes, no collider, light or script. |
| One duplicated signature removed | **Gone.** The shared pale cream cube kerb (30 arrival + 175 trail boxes, the edge-block family Grove also had) is replaced by 205 round vertex-coloured song pebbles in two MultiMeshes, on the same lines and the same RNG draw sequence. |
| Look measure before/after | Structure flat (within ±0.007 on 7 of 8 stands), colours up where the new art is in frame (arrival +15, gate +22, C-stones +11, west +2) and down slightly where the pale cube scatter was removed (east −4, far −3). Stills opened: the zone reads. |
| Cost before/after | Paired 6 + 6 windowed runs on the same probe: new minus old **+0.35 ms** arrival [95% CI −0.04, +0.74], **+0.23 ms** arch [−0.23, +0.69]; 5/6 pairs slower on both stands. 45 fps floor held in all 12 runs (min 58.9 fps); 75 fps aim **not met** in this session on either tree (0/6 each). Draws +5, primitives +31,392. |
| Clean-tree suite | See "Clean-tree suite" at the end. |
| Other zones / pins / ceilings / version | Untouched: only `island_runtime.gd` Words blocks changed, plus new art, builder, probes and records. |

## 1. What changed

- `godot/assets/models/words-storysong-arch.glb` — new GLB built from our own
  `tools/blender/build_words_theatre.py` (Blender 4.5.3, primitives only),
  3,152 triangles, 1 surface, 1 vertex-colour layer, 272,000 bytes, SHA-256
  `7e3329a2dadda3f567613a6bf086814cc2c31ac1e3260f250fa8f2e17f77182b`;
  builder SHA-256
  `d843a78e036bba30520f17d1eeafaaca5a790999900bbe5c6c0b45d8d051fcd9`.
  (363: rebuilding with that builder reproduces the 3,152 triangles, 1 surface,
  1 colour layer, 272,000 bytes and every POSITION/NORMAL/TEXCOORD/COLOR value,
  but the triangle index order differs, so the rebuilt GLB SHA-256 is
  `1b7c50fe…`; the hash is not byte-reproducible.)
  Twin coral-and-cream towers with cream pilasters and coral/gold diamonds,
  stepped teal and coral roofs, gold finials and pole pennants, coral beam with
  gold and cream trims, nine-scoop cream-and-coral scalloped valance with gold
  dots, two teal hanging banners, and a gold sun with twelve alternating gold
  and coral rays plus a cream crescent moon on the crest, **front and back**.
- `godot/world/adventure/island_runtime.gd` (`_add_words_read_362`, called from
  the Words block of `_ready()`): arch at `(0, ground, 14)`, centred on and
  under the stage landmark, scale 0.80, one shared vertex-colour material,
  `cast_shadow` off. Prints `WORDS_READ_362 arch=true poles=6 ropes=75 flags=68
  pebbles=205`.
- Bunting family in the same function: `WordsBuntingPoles` (6), `WordsBuntingKnobs`
  (6), `WordsBuntingRopes` (75 segments), `WordsBuntingFlags` (68 prism flags).
  Poles at (±4.4, 23), (±7.6, 27.4/27.6), (±6.2, 16.6). No collider, light,
  script or ZapTarget.
- Duplicated signature removed: `_add_words_dress` and `_add_words_trails` no
  longer build `WordsDressKerb` (30) and `WordsTrailKerb` (175) pale cream
  boxes. They build `WordsDressPebbles` (30) and `WordsTrailPebbles` (175)
  round stones (SphereMesh 10×5, per-instance colours coral/cream/gold/sage/
  teal) on the same lines with the same RNG draw sequence.
- Untouched: `StorysongStage` and its `storysong-stage.glb` (still 11 meshes),
  `StagePennant`, the four stage colliders, the landmark at (0, 14), its ray
  target and wonder line, the gate, lanterns, pickups, find, friends, portal,
  spawn and walk lines.
- Credits: `godot/ASSET_CREDITS.md` new section "Project-generated Words read
  pass (piece 362)"; `docs/licence-audit.md` new row next to the Grove and Cove
  rows.

## 2. Look measure (32×18 structure / colour metric)

The metric is the one `qa_look_play` / `qa_185_words_look` used: a 32×18 grid
of sampled points over the saved 1280×720 still — **mean** luminance,
**structure** (spread of those points), **colours** (distinct 4-bit colours),
**near** (near-band share). Both probes were written for this piece and call
`_complete()` on their last line; neither is a suite entry.

### Five fixed stands (`godot/tools/qa/qa_362_words_views.gd`, `AUD362_*`)

Run windowed before the art on `72a8633` (`godot/build/qa/362-before-views/`)
and after on the same stands (`godot/build/qa/362-after-views/`); both 11
checks / 0 failures.

| Stand | Before mean / structure / colours / near | After mean / structure / colours / near | Δ colours |
| --- | --- | --- | ---: |
| arrival (0, 30) | 0.412 / 0.176 / 102 / 0.301 | 0.401 / 0.172 / 117 / 0.301 | +15 |
| gate (0, 21) | 0.446 / 0.135 / 73 / 0.388 | 0.441 / 0.131 / 95 / 0.388 | +22 |
| far (0, −18) | 0.398 / 0.137 / 48 / 0.346 | 0.395 / 0.135 / 45 / 0.346 | −3 |
| east (18, 4) | 0.435 / 0.157 / 88 / 0.430 | 0.427 / 0.152 / 84 / 0.430 | −4 |
| west (−16, 6) | 0.454 / 0.142 / 96 / 0.373 | 0.447 / 0.140 / 98 / 0.373 | +2 |

Renderer counts at the same stands (`AUD362_STILL`): arrival 570 draws /
853,037 prims → 575 / 884,429; gate 485 / 832,611 → 490 / 860,763; far 526 /
837,636 → 531 / 869,028; east 530 / 835,619 → 535 / 867,011; west 506 /
829,004 → 511 / 860,396. `AUD362_DRESS` nodes/pieces: 16 / 1,317 → 20 / 1,472.

### Three 185/188 stands (`godot/tools/qa/qa_362_words_look.gd`, `AUD362_LOOK`)

At the zone's own hour (dusk), before (`godot/build/qa/362-before-look/`) and
after (`godot/build/qa/362-after-look/`); both 4 checks / 0 failures.

| Stand | Before mean / structure / colours / near | After mean / structure / colours / near |
| --- | --- | --- |
| A-arrival | 0.351 / 0.170 / 90 / 0.314 | 0.345 / 0.164 / 94 / 0.292 |
| B-flank | 0.392 / 0.207 / 87 / 0.284 | 0.382 / 0.206 / 90 / 0.244 |
| C-stones | 0.445 / 0.226 / 101 / 0.370 | 0.442 / 0.226 / 112 / 0.351 |

Reading the numbers: structure does not move (the new art adds no clutter
mass; the eight stands differ by at most 0.007, and the tiny drops come from
removing the pale cube scatter that used to ring every trail). Colours rise
where the theatre and bunting fill the frame and dip slightly at the two far
stands that mostly lost the pale cubes. This matches how Grove measured: the
look pass is carried by legibility in the stills, not by a large metric jump.
Mean luminance falls 0.003–0.011 everywhere: the cream cube scatter is gone and
the new pieces are mid-value coral/teal against dusk.

### Stills opened (same stands, before and after)

I opened the before and after previews at each stand. After stills:
`godot/build/qa/362-words/362-after-views/362-words-*.png` (preview copies
`preview-arrival.jpg`).

- **Arrival (0, 30):** the whole theatre arch now sits above the gate on the
  centre line — gold sun crest with rays and crescent, twin coral towers, teal
  banners, coral beam — with bunting strung from the arch out to six poles
  across the sky, and round coral/cream/gold/sage/teal pebbles lining both
  trail edges instead of the old pale cubes. The child sees one clear, aimable
  landmark from the walking line. **Reads.**
- **Gate (0, 21):** the theatre face fills the frame: scalloped valance, two
  teal banners, the stage inside the opening, bunting sweeping across the top
  and sides, pebbles underfoot. **Reads clearly as a storybook theatre.**
- **Far (0, −18):** looking back south, the back of the arch shows its towers,
  roof steps and bunting line above the Sunbeam Meadow sign; the sign hides most
  of the back crest, only the tips of its rays peek above it (363 correction —
  the first wording said the sun crest showed above the sign). Small but
  distinct from the meadow trees. Pebbles mark the trail, no cube scatter.
  **Reads.**
- **East (18, 4):** from the flank, the arch silhouette (towers, crest, roof
  steps) rises above the glade and bunting strings run out to the poles;
  pebbles line the path. **Reads.**
- **West (−16, 6):** (not opened as a preview; measured only) structure 0.140,
  colours 98.

Before stills for comparison: `godot/build/qa/362-words/362-before-views/`
(pale cube kerbs on every trail, bare gate with the small stage behind it).

## 3. Checks (`godot/tools/qa/qa_362_words_check.gd`, not a suite entry)

Run windowed in `godot/build/qa/362-words/362-words-check2/`: **60 checks, 0
failures, 13 s**, calls `_complete()`.

- New nodes exist: arch, 30 + 175 pebbles, 6 poles, 6 knobs, 75 ropes, 68
  flags; pebbles carry per-instance colours; flags are coloured prisms.
- Arch: one mesh node, one surface, vertex colours present, runtime material,
  foot 0.000 m from the stage base, scaled 0.80 (nominal top 8.66 m), measured
  bounds 8.36 m wide × 8.60 m tall.
- `WordsDressKerb` and `WordsTrailKerb` are both gone.
- All 7 new nodes add 0 colliders, 0 ZapTargets, 0 lights; all 7 geometry
  nodes have `cast_shadow` off.
- Stage untouched: landmark at (0, 14), `StorysongStage` 11 meshes,
  `StagePennant` present, four collision bodies still owned by the landmark,
  ray target and wonder line kept; zone keeps 6 stations, 5 puzzles, 5 finds,
  3 friends, 1 portal.
- Bunting poles: all clear of the worn way (|x| ≥ 3.0 m between z 8 and 35),
  nearest pole to any station/puzzle/friend/find/portal 2.39 m (`find:words-paper-boat`,
  needs 2.0 m), no overlap with any collider on 24 sphere probes (radius
  0.38 m at 0.5/1.0/1.7/2.6 m above ground).
- Arrival frame: at the real chase camera (cam ≈ (1, 3, 34), 1152×648),
  crest top unprojects to (663.0, 11.0) — inside the frustum and inside the
  frame with 11 px margin; arch centre (659.7, 76.2).
- Real input: holding W from (0, 30) walks the child through the gate
  z 30.00 → 24.90 (5.1 m) with no new obstruction.

## 4. Cost: Words frame time before/after (paired probe)

Probe: `godot/tools/qa/qa_362_words_cycle.gd` (same file copied into the old
tree; not a suite entry; calls `_complete()`). Analyzer:
`godot/tools/qa/362/analyze_pairs.cjs`.

Protocol: old tree = clean extract of `72a8633` under the temp folder
(`git archive 72a8633 godot`) with its own `--headless --import`, one discarded
warm-up run; new tree = this working tree. One fresh windowed process per run,
Low preset, 1920×1080, HUD hidden, Words at its own hour (dusk), third-person
chase camera at two stands on the arrival walking line (`arrival` child at
(0, 32), `arch` at (0, 21), both looking at the stage), 150 frames per sample
after a discarded warm-up sample, `Engine.max_fps = 0` and vsync disabled
re-asserted before each sample. Order interleaved:
old-1, new-1, new-2, old-2, old-3, new-3, new-4, old-4, old-5, new-5, new-6,
old-6. A sample is valid only if uncapped, `vsync=0`, `max_fps=0`, 150 frames
recorded and focused; the cap signature is the 361-documented 60.5 Hz one
(fps 60.0–61.0, ms 16.20–17.00, max ≤ 18.0 ms) and is retried in the same slot
up to 6 attempts. **0 retries were needed; all 12 runs valid.**

Host state recorded per sample: Windows host CPU load 15–41% (`host_cpu`,
before/after each sample), process static memory 347–349 MB, window focused
`true`, screen refresh 120 Hz. Cache (printed once per run,
`AUD362_CYCLE_CACHE cold=false`): `user_shader_cache_files=279` on both trees
(same `user://` shader cache); `imported_files=2120` on the old extract (fresh
clean import of `72a8633`) and `imported_files=17552` on the workspace tree
(accumulated cache, which holds many stale imports from earlier pieces). The
old tree ran warm too (one discarded warm-up run before old-1). This differs
only in workspace clutter, not in content; noting it plainly.

### Results (6 pairs per stand; logs `godot/build/qa/362-words/cycle-*.log`)

| Stand | Tree | fps mean (range) | ms mean (range) | p95 range ms | max max ms | draws / prims |
| --- | --- | --- | --- | --- | --- | --- |
| arrival (0, 32) | old | 62.05 (61.7–62.5) | 16.122 (15.99–16.22) | 17.82–18.54 | 24.49 | 571 / 858,411 |
| arrival (0, 32) | new | 60.70 (58.9–62.0) | 16.475 (16.13–16.98) | 18.02–19.90 | 24.99 | 576 / 889,803 |
| arch (0, 21) | old | 62.38 (60.5–64.1) | 16.032 (15.60–16.52) | 17.88–19.56 | 28.44 | 464–465 / 829,815–830,215 |
| arch (0, 21) | new | 61.52 (59.9–62.7) | 16.263 (15.95–16.70) | 17.54–19.46 | 27.04 | 470 / 858,367 |

Paired differences (new − old, ms; positive = new slower):

| Stand | Blocks (ms) | Mean | SD | 95% CI (t₅) | 80% floor | New slower |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| arrival | +0.530, +0.970, +0.390, +0.100, −0.090, +0.220 | **+0.353** | 0.372 | [−0.037, +0.744] | 0.530 | 5/6 |
| arch | +0.350, +0.110, −0.390, +0.390, +0.920, +0.010 | **+0.232** | 0.439 | [−0.229, +0.692] | 0.625 | 5/6 |

**What the cost is.** The new art adds 5 draw calls and 31,392 triangles in
the arrival frame (4 MultiMeshes on top of the 16 existing Words dress nodes,
plus the one-surface arch) and reads **+0.35 ms arrival / +0.23 ms arch** by
paired mean, **5 of 6 pairs slower on both stands**. Both 95% intervals include
zero, so the penalty is **at or below the measurable resolution of this
session** at 80% power (floor 0.53 ms arrival, 0.63 ms arch): I can state the
sign (a small real cost, consistent with the 31k extra primitives) but not a
firm magnitude. It is not "free"; it is about a quarter of one frame percent
band and well inside the floor.

**Floors and aim.** 45 fps floor (22.22 ms): **held in all 12 runs**, lowest
mean 58.9 fps (new arrival, pair 2); `over22` = 1–3 frames per 150 in every
sample (the same hitch profile as the old tree, max 23–28 ms). 75 fps aim
(13.33 ms): **not met on either tree in this session** — old 0/6, new 0/6 on
both stands (best 64.1 fps). Note for honesty: an earlier single run of the
new tree on this same probe read 76.6 fps arrival / 73.6 fps arch, but a later
single re-run of the same tree read 62.0 / 64.9 fps, and the whole 12-run
paired session sat at 59–64 fps with 15–41% host load. I therefore do not
claim the 75 aim; the paired session numbers above are the record. The 45
floor is met with margin in every run on both trees, so the look pass does
not put Words near the floor. None of the 12 runs matched the 60.5 Hz Radeon
Chill cap signature from 361 (all have p95 17.5–19.9 ms and max 23–28 ms, not
the 16.95–17.07 / 17.1–17.8 profile).

Both stands render 58.9–64.1 fps in this session, so the true cost of the pass
in a normal foreground run is **not proven beyond the paired +0.23 to +0.35 ms
reading above**; CI was not run.

## 363 audit note (16 December 2026)

The independent audit is `docs/qa/363-audit.md`. Own fresh runs confirmed the
arch, bunting, pebble origins (identical to the old kerb), untouched stage,
colliders, pickups, finds, story and other zones, and the check/views/look/cycle
counts; measured size is 8.36 m wide × 8.60 m tall (credits said 8.28 m wide —
corrected in 363). The 362 paired session was **not** the 361 Radeon Chill
60.5 Hz cap (p95 17.5–19.9 ms, max 23–28 ms, `over22` 1–3, 58.9–64.1 fps): it sat
in an ordinary ~60–64 fps host/render state, so the 75 fps aim could not be
judged there. An own paired rerun (old extract 72a8633 vs this tree, same probe)
read old 65.92 / 65.37 fps (huge host swing 53.2–83.5 fps) vs new 61.77 / 62.45:
arrival +0.820 ms [CI −0.831, +2.471], floor 2.242; arch +0.492 ms [−1.690,
+2.674], floor 2.963; 5/6 slower, 0 retries, 45 fps floor held in all 12. Cost
sign matches 362; magnitude is below the 80% floor in that noisy session. Ledger:
arch 3,152 + bunting 6,100 + pebble net 22,140 = +31,392 prims and +5 draws.
The check probe's PASS text says "16 probes" while its loop runs 24 (record's
24 is correct).

## 5. Not proven / not touched

- No child or human playtest, no audio listening.
- No CI run (Windows only, as for the earlier look passes).
- No cold-cache timing; both trees were warm.
- 75 fps aim not met in this session (see above).
- The west stand still was measured but not opened as a preview.
- No independent audit of 362 in this chat (by order); earlier audit 361 is
  unchanged.
- No packed/exported build was made; version stays `godot-alpha.11.67`, the
  11.63 seal/zip is untouched.

## 6. Clean-tree suite

Run on the committed clean tree `005d591` with the brief's exact command
(`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1
-Out build/qa/362-words-room`); log and summary copied under
`godot/build/qa/362-words/suite-summary.txt`. This piece added **no suite entry**
(its four probes are non-suite and all call `_complete()`), so the totals are
unchanged:

```
suite run 2026-12-16 18:03:15 UTC
commit=005d591f5154c41e863839227ff9d1c0bf2a9472
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Recounted from the 76 logs: 3,461 `^PASS` lines, 0 `^FAIL` lines,
`SUITE_EXIT=0`. Sub-gates in this run: `third_person` 53/0, `reachability`
128/0 (`REACH327_SUMMARY taken=126/126 failures=0`), `bridge_cross` 8/0,
`ground_sites` 50/0.

