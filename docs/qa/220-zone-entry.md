# 220 — every zone's entry stops the picture, and the stop is the first draw

Piece 220, 12 December 2026. Branch `godot-development`, start
`c0a1eee5cded6cc1365e652d69205a2e58d03036` (HEAD = origin, tree clean). Piece
219 measured one Words entry and put the stop behind a dark veil. This piece
measured **all five zones**, opened the stop with the engine's own clock, tried
the one fix that the cause allowed, and measured that fix fail.

## The result in one paragraph

**Words is not special.** Every island stops the picture for **5.8–7.2 s on the
first entry of a session** and **3.8–4.8 s on every entry after it**, and the
Grove — not the Words glade — is the slowest of the five. **The cause is the
first draw, not the build.** A phase log puts the whole Words build at **205.6
ms**, and with the built island hidden the same entry falls from **8.12 s to
2.94 s**. Slicing that first draw over 16 frames (one render layer per frame,
behind the veil) made the entry **worse — 15.26 s against 8.12 s** — because each
slice still pays the whole per-frame pass. So **no change was kept beyond the
probe**: the numbers are the result, the veil from 219 stays, and the one fix
that can remove the cost for re-entries (keeping a built zone in memory instead
of freeing and rebuilding it five or more times an hour) is named, priced and
handed off.

## 0. How it was measured, and the machine

- **Probe:** `godot/world/qa_219_entry.gd` from piece 219, extended with
  `--qa-zone=<id>`, so the same instrumentation now enters any of the five
  zones. `--qa-via=portal` uses the call a child's walk into an arch makes
  (veil and all); `--qa-rounds=2` makes a first entry and then a re-entry.
  `STARLIGHT_QA_ENTRY_LOG=1` writes every frame's own delta, its wall-clock
  offset from the travel call, its draw calls and whether the child had control.
- **Why the frame table:** a blocked main loop runs no `_process`, so the engine's
  own delta cannot see the stop. It appears as the **gap between two rows'
  wall-clock offsets**. "Stop" below is that gap; "moving" is the wall clock at
  the first frame that begins three consecutive frames at or under 45 ms.
- **Build phases:** temporary, environment-gated marks (`STARLIGHT_QA_BUILD_LOG=1`)
  inside `IslandRuntime._ready` and `meadow._load_island`, printing
  `B220_PHASE zone=… phase=… ms=…`. They were removed before the commit; the logs
  are `godot/build/220-zones/profile-words.log`.
- **The no-draw control:** `STARLIGHT_QA_SKIP_DRAW=1` builds the zone exactly as
  always and then sets the island invisible before the frame that would draw it,
  so the same entry can be timed with and without its geometry in the frame.
  Also removed before the commit.
- **Machine state before the sweep:** AMD pipeline cache **5 files,
  21,237,760 B**; Godot shader cache **40 files, 13,207,564 B**; 265–268
  processes, top CPU Freebuff 28,266 s, Freebuff 12,949 s, RadeonSoftware
  10,832 s, bun 1,850 s, syncthing 1,648 s. Windowed **1920×1050**, fresh
  `--data-root` per run, one run at a time, no other heavy job.
- **The measurement EXE:** a scratch export in `godot/build/219-turn/` (reused
  from 219), cut from the working tree with `godot/VERSION` still
  `godot-alpha.11.52`. **No version was bumped, and `godot/build/windows-11.52-turn/`
  and `StarlightHollow-ally-11.52.zip` were not touched**: the zip still reads
  `495acb5441f44d082a91c77618cdf634e949c7d9a139625d63bf5d70c566b3f3` and the
  pack's `SHA256SUMS` still verifies 18 of 18.

## 1. The five zones — is Words uniquely slow?

Two runs per zone per entry type, all on one EXE, `--qa-via=portal`, the veil of
219 in place. Times in ms.

| zone | first entry: first frame | first entry: the stop | first entry: **moving** | re-entry: first frame | re-entry: the stop | re-entry: **moving** |
| --- | --- | --- | --- | --- | --- | --- |
| words | 832.4 / 833.0 | **3,739.0 / 3,793.1** | **6,528.5 / 6,597.2** | 207.8 / 215.0 | 1,906.0 / 1,893.6 | 3,912.1 / 3,908.9 |
| falls | 901.5 / 893.1 | 3,388.3 / 3,398.9 | 6,296.6 / 6,299.1 | 311.7 / 306.5 | 1,874.1 / 1,846.7 | 3,955.0 / 3,935.5 |
| grove | 811.5 / 800.0 | 3,271.3 / 2,960.5 | **7,155.8 / 6,658.9** | 209.9 / 213.0 | **2,638.9 / 2,616.0** | **4,818.5 / 4,826.8** |
| peaks | 807.3 / 815.8 | 3,064.6 / 2,976.9 | 5,849.4 / 5,776.7 | 198.3 / 199.0 | 1,854.5 / 1,948.6 | 3,831.2 / 4,060.9 |
| cove | 1,536.0 / 1,536.4 | 3,358.9 / 2,994.0 | 6,888.8 / 6,573.8 | 947.1 / 929.4 | 1,843.2 / 1,846.2 | 4,622.0 / 4,574.3 |

**Read plainly:**

- **Every zone stops the picture.** The first entry of a session is **5.78–7.16 s**
  to a moving picture; a re-entry is **3.83–4.83 s**. Nobody had measured this
  before; 215 and 219 both looked at the Words glade because a route probe had
  found a stall there.
- **Words is the third of five, not the worst.** The Grove's first entry is the
  slowest (7.16 / 6.66 s) and its re-entry is the slowest by half a second
  (2.64 / 2.62 s of stop against Words' 1.90 / 1.89). The Cove's first entry is
  slow to start (1,536 ms to the first frame) and then stops for 3.0–3.4 s.
- **A re-entry costs about half of a first entry** and never less than 1.85 s of
  stop, which is the point the handoff at the end turns on: the island is freed
  and rebuilt every time, and the price is paid every time.

## 2. Where the stop goes — the named cause, in ms

### 2.1 The build is 0.21 s, not the block

`STARLIGHT_QA_BUILD_LOG=1`, one Words first entry and one re-entry, in the
measurement EXE:

| phase (in `IslandRuntime._ready`, in order) | first entry ms | re-entry ms |
| --- | --- | --- |
| terrain GLB load, vertex colours, pastel repaint | 36.3 | 37.4 |
| terrain collision (`create_trimesh_collision`) | 13.6 | 12.9 |
| scenery and paths | 6.2 | 6.8 |
| **lesson stations and stage dressing** | **101.1** | **74.9** |
| portals and zone lantern | 1.3 | 1.5 |
| zone dress (dress, frame, trails) | 10.9 | 13.1 |
| landmark | 3.1 | 3.8 |
| island hour | 0.9 | 1.0 |
| characters | 5.5 | 5.6 |
| curios | 12.4 | 12.0 |
| secrets and sparkles | 5.1 | 5.0 |
| Honey | 3.3 | 3.6 |
| quest and berry | 5.8 | 6.7 |
| **whole build** | **205.6** | **184.4** |

For comparison, the Meadow — built at boot — reads **58.4 ms**. So the Words
build is 0.21 s of a 6.5 s entry: **3%**. No part of the build is worth a fix on
its own: the biggest is the lesson stations at 101 ms, and that is already
spread over the ten stations the zone carries.

### 2.2 The first draw is the block — proved by taking it out

`STARLIGHT_QA_SKIP_DRAW=1` builds the zone exactly as always, then hides it
before the frame that would draw it. Same EXE, same run shape:

| entry | with the draw | island hidden | difference |
| --- | --- | --- | --- |
| first entry: first frame | 803.7 ms | 1,494.9 ms | — (the veil's frame moves) |
| first entry: **total** | **8,122.1 ms** | **2,938.4 ms** | **−5,183.7 ms** |
| re-entry: **total** | **5,204.0 ms** | **1,628.9 ms** | **−3,575.1 ms** |

Rendering the new island's geometry for the first time is **5.18 s of a 8.12 s
first entry and 3.58 s of a 5.20 s re-entry**. The build is 0.21 s. In the five
zones the stop (3.0–3.8 s cold, 1.85–2.64 s on a re-entry) is that same draw.

### 2.3 What is left after the draw is removed

With no island drawn, a first entry still takes **2.94 s**, of which **1.49 s**
is before the first frame. That remainder is not the zone's geometry: it is the
environment swap (sky, fog, ambient), the zone's theme synthesis, the HUD and the
narration, all on the same blocked frame. **It is not broken down in this piece**
and it is the second item in the handoff.

### 2.4 The second stop

Every entry has a second, shorter stop after the first frame — 1.84–1.95 s in
four zones, **2.62 s in the Grove** on a re-entry. It is not the build (already
finished) and not the warm (Words' warm reads 1.1–3.1 s inside it and the stop
does not change with the warm on or off, measured in 219). It is unnamed; it is
in the handoff.

## 3. What was tried, and what each cost

| attempt | what it was | measured cost |
| --- | --- | --- |
| **slice the first draw over 16 frames** (this piece's fix) | every `VisualInstance3D` of the new island put on one of 16 render layers; the camera's `cull_mask` took one layer a frame behind the veil; the far-view warm drew with the same mask; all layers restored afterwards; `STARLIGHT_QA_NO_ENTRY_SLICES=1` skipped it | **Rejected: it made the entry worse.** Words first entry **15,263.9 ms against 8,122.1 ms**, re-entry **8,832.8 against 5,204.0**; the 16 slices themselves took **12,574 ms** cold and **7,216 ms** warm, and frames over 100 ms rose from **3 to 12**. Each slice still pays a whole per-frame pass over the already-drawn scene, so 16 frames cost more than one |
| cache the built zone (not attempted) | keep each built `IslandRuntime` in memory and re-add it instead of freeing and rebuilding | would remove the rebuild (0.18 s) and, if the GPU resources survive with the nodes, most of the re-entry's 3.6 s draw. **Not attempted in this piece**: it needs a refresh pass for the hour, the lantern state, the save-driven visibility and the quest, and a wrong refresh shows a child the wrong world. Priced by the measurements above; the handoff below is exact |
| move the build off the frame (not attempted) | thread the mesh and texture work | the build is 0.21 s of 6.5 s; threading it would buy 3% and cannot touch the draw, which is the block |
| warm earlier (rejected by 219, re-read here) | draw the view before the transition | 219 measured it: the same work moves into the Meadow's walk, in view. Nothing in this piece's numbers changes that |
| drop the far-view warm (rejected by 219, re-read here) | no entry-side warm | with the warm off the entry is unchanged (4,152 vs 4,162 ms first frame) and 215's 450–457 ms walk frame returns |

**Nothing was kept** from the attempts: the slicing code was reverted and the
temporary phase marks with it. What ships from this piece is the probe's
`--qa-zone` argument and this note.

## 4. The veil

219's veil stays. It cannot shorten the stop — this piece shows the stop is the
draw and nothing in the menu could move it — but it is the difference between a
child looking at a frozen picture of the place she left for 3–4 s and looking at
a held dark frame for the same time. 219 measured both, and the veil measured no
worse on time: first frame 833.8 / 833.2 ms with it against 4,937.1 / 4,754.7 ms
without, longest gap 3,822.6 / 3,869.7 against 1,867.2 / 1,877.1.

**Should it go?** Not until the draw is gone. If a later piece makes the entry
smooth, the veil should come out the same day: it is one `ColorRect` and one
`while` loop in `_travel_behind_veil`, and nothing else depends on it.

## 5. The route, the start and the suite

**Route.** `qa_215_words_route.gd`, the same walk as 215, 216 and 219, 1920×1080,
vsync off, `QA_QUALITY=low`, three runs in `godot/build/qa/215-220-route/`:

| run | fps mean | p99 | ms_max | below 45 | **slow seconds** | moved |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 76.7 | 19.4 ms | 140.5 ms | 11 | **0 of 60** | 355.1 m |
| 2 | 75.5 | 20.2 ms | 142.5 ms | 12 | **0 of 60** | 355.4 m |
| 3 | 75.8 | 19.5 ms | 141.0 ms | 9 | **0 of 60** | 355.3 m |

No slow second in any run and no frame near 456 ms: the 45 floor holds and 215's
walk fix still works. Caches before the set: AMD **5 files, 21,237,760 B**,
Godot **40 files, 13,207,564 B**.

**Start.** `qa_180_fill`, windowed 1280×720, `PERF control total`, the measure
208, 210, 211, 216 and 219 used. **Idle bar 8,000 ms; loaded bar 10,000 ms.**

| condition | run 1 | run 2 | bar | held? |
| --- | --- | --- | --- | --- |
| idle | **7,412 ms** | **7,471 ms** | 8,000 | **yes**, both |
| 8 busy loops | **9,583 ms** | **8,997 ms** | 10,000 | **yes**, both |

Neither bar moved and neither was crossed. This piece added no game code, so the
start is the same code 217 shipped; the numbers are here because the brief asked
for them after a zone-path change, and the only change on the zone path is the
probe's new argument.

**Suite.** `build/qa/220-suite` on `baba14e`:

```
suite run 2026-12-12 15:32:00 UTC
commit=baba14ef6eaeb5300dc58256fe3d4f1c6f7d80df
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

The same 68 entries and the same 3,094 pass-lines as 212's, 213's, 215's, 217's
and 219's green runs: no entry was skipped and no check was weakened. The probe
still has no suite entry, because it needs a real window and a fresh process per
entry.

## 6. What is still not proven, and the handoff

- **The goal was not reached.** No zone came under 2 s to a moving picture and
  no frame came under 250 ms. The stop is 5.78–7.16 s cold and 3.83–4.83 s on a
  re-entry, unchanged from before this piece, because nothing was kept.
- **The drawing cost itself is not explained below "the first draw".** Whether it
  is shader-program compilation, vertex-buffer upload, or both, is not separated
  here; the phase log and the no-draw control bracket it to the draw call, and
  210's earlier measurement (0.3–0.9 s per program on this renderer) points at
  compilation. A driver-level profiler would settle it and is not installed.
- **The 1.49 s that remains with no island drawn is not broken down** (§2.3).
- **The second stop (1.84–2.64 s) is unnamed** (§2.4).
- **One machine, one adapter (AMD Radeon Graphics), one window size, one cache
  state.** No handheld, no console, no second GPU.
- **Both entries are synthetic**: the probe stands still in the Meadow and calls
  the travel, so it is not the frame a walking child loses.
- **Nobody has played any of this.** The veil's dark beat has never been seen by
  a child, and the numbers say nothing about how it reads.

### Handoff: the safe next step

1. **Cache the built zone.** In `meadow._load_island` the old island is
   `remove_child` + `queue_free`d on every travel. Keep a `Dictionary` of built
   islands keyed by id, cap it at two, and re-add instead of rebuilding. Then
   write the refresh pass it needs: `hour.apply_hour(progress.hour)`,
   `apply_zone_light`, the lantern/dark state from the save, gate and secret
   visibility from `checkpoint`, `update_berry()`, and the child's arrival
   position (which `_load_island` already sets). Prove it with this piece's
   probe: a re-entry should fall from **3.8–4.8 s to under 0.6 s**, which is the
   build (0.2 s) plus one settled frame, and the entry's draw should be gone
   because the GPU resources were never freed.
2. **Then re-measure the first entry of a session**, which caching does not help.
   The two candidates are the 3.0–3.8 s first draw and the 1.49 s non-island
   remainder; split that remainder with the same `B220_PHASE` marks against a
   hidden island before choosing.
3. **Do not re-try layer slicing.** It is measured at +7.1 s on the entry.
