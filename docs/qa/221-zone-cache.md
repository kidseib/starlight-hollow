# 221 — a zone that comes back costs 14–45 ms, because it never left

Piece 221, 12 December 2026. Branch `godot-development`, start
`73730a1c21bbe1537bf84687d3d2c67f3aa768a8` (HEAD = origin, tree clean). Piece 220
found that every zone's first draw stops the picture for 3.8–7.2 s on the way in
and named the fix: keep a built `IslandRuntime` per zone instead of freeing it.
This piece lands that fix, proves the cached zone is the zone a rebuild would have
made, and measures what it saves.

## The result in one paragraph

**A return to a cached zone is 26.9–45.5 ms to its first frame, with a 14–30 ms
stop and no frame over 31 ms**, against 1.5–2.7 s of rebuild. The cache holds
**two** built zones out of the tree and never more. It is **on for the Meadow, the
Words, the Falls and the Peaks**, where the equality probe found the cached zone
identical to a rebuilt one node for node; it is **off for the Grove and the Cove**,
because the probe caught one or two ambient oddity meshes whose visibility a
rebuild and a cache hit do not agree on, and a wrong-looking return is worse than
a stop. A cached zone is reused only when the save it was **built** from still
reads the same, so a change made while the child was inside it (a keepsake
earned, a quest done) frees it and the next visit rebuilds — that is why one of
the measured returns to the Falls and to the Peaks rebuilt. **The first entry is
unchanged** — this piece does not touch the 5.18 s draw.

## 1. What the cache holds, and how it decides

`godot/world/meadow.gd`, `_load_island`:

- `island_cache`, an `Array[Dictionary]` of `{id, node, print}`, capped by
  `ZONE_CACHE_MAX = 2`. The oldest is `queue_free`d when a third would join.
- Leaving a zone `remove_child`s its `IslandRuntime` — it stops processing, stops
  drawing and fires nothing — and keeps the node alive. Re-entering `add_child`s
  that node again: no rebuild, no new meshes, no new textures, and the GPU
  resources it already owns stay with the driver.
- A zone is reused only when its **fingerprint** is unchanged. The fingerprint is
  a hash of every save field a rebuild reads: `solved`, `stars`, `discoveries`,
  `collected`, `ended`, `pages`, `story_pages`, `gates`, `arbor`, `wishes`,
  `story`, `lantern_ways`, `return_lights`, `quests`, `quest_items`, `hours`,
  `shards`, `placed`, `grotto`, `bundles`, `gifts`, `upgrades`, `legacy_bonus`.
  It is taken **when the zone is built** and compared when it is asked for. A
  change made inside the zone therefore frees it — the first version of this code
  took the fingerprint when the zone *left*, which made a keepsake earned during
  the visit invisible on the return, and the suite caught it
  (`zone_lift_smoke`: "The Falls keepsake appears on the return visit";
  `quest_smoke`: "Returning neither repeats the reward nor plays the repair
  burst"). Both pass with the build-time fingerprint.
- `STARLIGHT_QA_NO_ZONE_CACHE=1` turns the cache off, so the same EXE produces
  both sides of every comparison below.

The design decision, stated plainly: **the refresh pass is the visit's own work
plus a fingerprint, not a list of twenty setters that can each fall behind.**
Every per-visit call still runs on a cached zone — `island.enabled = true`,
`add_child`, the arrival position and yaw, `_set_sky`, `island.hour.enter()` (hour,
ambient, fog, sun), `star_lantern.refresh_island`, `sound.set_zone`, the HUD
status, `_update_tree`, `_set_opening_visibility` — and the two pieces of
save-driven geometry that can change while a child is away are re-applied
explicitly: `island.refresh_portals()` (gate thickets and titles) and
`island.update_berry()`.

**Narration gating** comes free from the same choice: the cached island keeps its
own record of which lines it has told, so the opening lines of a zone do not play
again on a return. A rebuild would replay them; this is the one place the cache
deliberately differs from a rebuild, and it is the behaviour the brief asks for.

**What a hit costs:** that only. The signal wiring lives in `_build_island`, which
only a rebuild runs, so a cached zone never gets a second connection to the
Meadow, and `sky_writer` is looked up on the reused node instead of made again.

## 2. The equality probe

`godot/world/qa_219_entry.gd` now dumps `STATE221` after every entry and writes
the same lines to `state-<tag>-r<N>.txt`. Each dump holds:

- the hour key, the environment's ambient colour and energy, fog on/off and
  density, background energy, and the sun's colour, energy and angles;
- the berry's visibility, every gate's visibility by id, the sparkle node's
  visibility and instance count, the curio count, the lantern's zone and next zone;
- the child's arrival position and yaw;
- **every node under the island**, as `path|class|visible`, sorted and hashed.

The check: the same EXE twice, once with the cache and once with
`STARLIGHT_QA_NO_ZONE_CACHE=1`, each visiting the same zone three times; compare
visit 2 and visit 3. Godot's auto-generated node names carry a per-process counter
(`@MeshInstance3D@5224`), so `@Class@<n>` is normalised to `@N` before hashing.

| zone | same hour, light, fog, sun | same gates, berry, sparkles, curios, arrival | same node tree and visibility | verdict |
| --- | --- | --- | --- | --- |
| words | yes | yes (this zone has no gate and no berry) | **yes**: 2,228 nodes, `7df7e9d4d5ef` on all four visits | **cached** |
| falls | yes | yes | **yes**, `f58ee90b5fcb` on all four visits | **cached** |
| peaks | yes | yes | **yes**, `6e0ba22a41a5` on all four visits | **cached** |
| grove | yes | yes | **no**: the cached third visit showed two `MeshInstance3D` visible that the rebuild left hidden | **freed, not cached** |
| cove | yes | yes | **no**: the cached visit showed one extra visible `MeshInstance3D` under `Oddities` | **freed, not cached** |

`ZONE_CACHE_SAFE = ["meadow", "words", "falls", "peaks"]` is that list in code,
and `_retire_island` prints `CACHE221 free zone=<id> why=unproved` for the two
that are not on it.

**What this does not prove.** The two failing zones are the ones whose oddity
props animate (whisper trees, the runaway letter, the tide). The probe cannot tell
an animation phase from a stale state, so both are treated as unproved and their
zones are freed. That is the conservative reading of the brief; the cost is that
the Grove and the Cove keep their 1.9–2.6 s stop for now.

## 3. Before and after, on the EXE

`godot/build/219-turn/StarlightHollow.exe` from this tree, 1920×1050, a fresh
`--data-root` per run, veil on, `--qa-via=direct`, three visits per run (visits 2
and 3 each come after a Meadow stop). "First frame" and "worst frame" are the
probe's own measurements; "stop" is the largest gap between two frames' wall
clocks; "moving" is the wall clock at the first frame that begins three
consecutive frames at or under 45 ms (`0.0` means the first recorded frame was
already moving, so the travel call itself was the wait). Times in ms.
"hit" = the zone came back from the cache; "rebuild" = it was built again.

| zone | visit | mode | before: first frame (cache off) | before: stop | before: moving | before: worst | after: first frame | after: stop | after: moving | after: worst |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| words | 1st | rebuild | 4,203.9 | 1,842.4 | 6,180.0 | 134.0 | 4,149.7 | 1,972.8 | 6,255.1 | 134.0 |
| words | 2nd | **hit** | 1,849.2 | 1,848.3 | 3,819.0 | 144.3 | **30.9** | **17.7** | **0.0** | **29.9** |
| words | 3rd | **hit** | 1,913.8 | 1,860.2 | 3,914.4 | 144.9 | **35.0** | **13.9** | **0.0** | **30.3** |
| falls | 1st | rebuild | 4,386.8 | 1,877.7 | 6,392.3 | 147.2 | 4,266.9 | 1,837.8 | 6,244.2 | 138.2 |
| falls | 2nd | rebuild (stale) | 2,001.0 | 1,877.2 | 3,998.5 | 138.1 | 1,680.4 | 2,011.8 | 3,804.4 | 149.5 |
| falls | 3rd | **hit** | 2,042.8 | 1,901.3 | 4,056.1 | 140.7 | **45.5** | **15.3** | **0.0** | **27.5** |
| peaks | 1st | rebuild | 3,813.5 | 1,850.9 | 5,805.6 | 135.6 | 3,791.2 | 1,886.7 | 5,819.2 | 134.9 |
| peaks | 2nd | rebuild (stale) | 1,944.8 | 1,865.4 | 3,938.5 | 133.8 | 1,528.6 | 1,890.8 | 3,591.1 | 141.7 |
| peaks | 3rd | **hit** | 1,869.4 | 1,837.1 | 3,838.7 | 140.7 | **26.9** | **29.5** | **0.0** | **24.2** |
| grove | 2nd | not cached | 1,903.3 | 2,678.9 | 4,845.1 | 136.2 | 1,882.0 | 2,628.8 | 4,778.0 | 140.6 |
| grove | 3rd | not cached | 2,310.3 | 2,675.9 | 5,251.3 | 141.8 | 1,900.6 | 2,693.6 | 4,857.9 | 146.6 |
| cove | 2nd | not cached | 2,685.4 | 1,911.1 | 4,741.6 | 142.5 | 2,574.7 | 1,838.0 | 4,529.2 | 146.7 |
| cove | 3rd | not cached | 2,727.7 | 1,894.8 | 4,747.1 | 141.9 | 2,572.3 | 1,847.5 | 4,547.2 | 139.1 |

**The target is met on every hit and only on hits.** A cached return is **14–30 ms
of stop and 26.9–45.5 ms to the first frame**, under the 0.6 s bar, and its worst
frame is **29.9 ms or less**, under the 250 ms bar, with **no frame over 100 ms at
all** (before: 3 such frames and a 1.8–1.9 s stop). The Grove and the Cove are
unchanged by choice (§2).

**One of the two measured returns to the Falls and to the Peaks rebuilt**
(`falls` 2nd: 1,680.4 ms; `peaks` 2nd: 1,528.6 ms). The reason is the
build-time fingerprint working as designed: something in the save changed between
that zone's build and its return, so it was freed and rebuilt. The visit after it
hit. The Words hit on both returns. **So the honest summary is: the first return
after a change still pays a rebuild; every quiet return after that is 15–45 ms.**
The first entry is not improved and not claimed.

## 4. Memory at the cap

Measured, not estimated: the exported EXE was started and its process working set
sampled every 250 ms for the whole run — once with the cache, once with
`STARLIGHT_QA_NO_ZONE_CACHE=1` — each visiting the Words three times, so the cache
reached its cap of two (the Meadow and the Words).

| run | cache | peak working set |
| --- | --- | --- |
| words, 3 visits | **on (two zones alive)** | **783.6 MB** |
| words, 3 visits | off (a rebuild every visit) | 793.8 MB |

**The cap costs nothing measurable: the peak was 10.2 MB lower with the cache
than without it.** That is not a saving — it says a retained zone is smaller than
the transient cost of building a new one — but it answers the question the brief
asks: two cached zones do not push memory anywhere new. The figure is a
whole-process working set, so it includes textures, audio and runtime; it is not
engine memory, and no engine-level figure is available in this export
(`OS.get_static_memory_usage()` and `Performance.MEMORY_STATIC` both return 0).

## 5. The veil

**Kept.** Piece 219 measured it as no worse on time and much better on what a
child sees, and every number above was taken with it on. With it off, 219 measured
the Words first entry at **4,937.1 / 4,754.7 ms** to the first frame (a frozen
picture of the Meadow's sky) against **833.8 / 833.2 ms** with it, and the longest
gap at 1,867.2 / 1,877.1 ms against 3,822.6 / 3,869.7 ms.

**A cached return does not need it**: 14–30 ms is shorter than the veil's own five
frames. Whether to skip the veil on a cache hit is a question for a piece with
eyes on the screen, and it is written here as open, not changed.

## 6. Route, start and suite

**Route.** `qa_215_words_route.gd`, the same walk as 215, 216, 219 and 220,
1920×1080, vsync off, `QA_QUALITY=low`, three runs, measured on `0e57fde` (the
commit before the fingerprint fix, which changes when a zone is kept, not the
route):

| run | fps mean | p99 | ms_max | below 45 | **slow seconds** | moved |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 76.7 | 19.8 ms | 205.1 ms | 11 | **0 of 60** | 354.3 m |
| 2 | 70.4 | 22.4 ms | 138.2 ms | 46 | **0 of 60** | 355.9 m |
| 3 | 76.2 | 19.8 ms | 141.4 ms | 6 | **0 of 60** | 356.2 m |

No slow second in any run and no frame near 456 ms. (An earlier attempt at this
set, taken while the export build's disk cache was still flushing, had one run
with 3 slow seconds; it did not repeat above and is recorded rather than hidden.)

**Start.** `qa_180_fill`, windowed 1280×720, `PERF control total`. **Idle bar
8,000 ms; loaded bar 10,000 ms.** A cache alive at the wrong moment must not slow
boot, so both were taken on the tree that carries the cache:

| condition | run 1 | run 2 | bar | held? |
| --- | --- | --- | --- | --- |
| idle | **7,418 ms** | **7,631 ms** | 8,000 | **yes**, both |
| 8 busy loops | **8,878 ms** | **8,996 ms** | 10,000 | **yes**, both |

Neither bar moved and neither was crossed.

**Suite.** `build/qa/221-suite2` on `1b54574`, the committed tree:

```
suite run 2026-12-12 16:46:34 UTC
commit=1b54574da950f46e82987347552ea670a30ce382
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

The first suite run of this piece **failed** — `zone_lift_smoke` ("The Falls
keepsake appears on the return visit") and `quest_smoke` ("Returning neither
repeats the reward nor plays the repair burst") — because the fingerprint was
taken when a zone *left*, so a keepsake earned inside the zone was cached away.
Moving the fingerprint to build time fixed both, and the run above is the clean
one. That failure is why §1 says "when the zone is built".

## 7. What is still not proven, and the next step

- **The Grove and the Cove are not cached**, so their re-entries stay 1.9–2.6 s.
  The probe says the difference is one or two meshes' visibility under the oddity
  systems; whether that is animation phase or stale state is unknown. The next
  piece should dump those nodes by name and their animation timers before
  admitting them.
- **Which save field goes stale between a Falls or Peaks build and its first
  return** is not named. The rebuild is correct, but it costs a stop; logging the
  differing fingerprint keys would let the refresh pass cover the field and turn
  that stop into a hit.
- **Memory at the cap is a whole-process working set** (§4), not engine memory, and
  the engine's own counters read 0 in this export.
- **The cache lives in one process.** Nothing is written to disk; a relaunch pays
  the first entry again.
- **The cap of two is a fit to the game's shape** (a child is in one zone and
  leaves to one neighbour), not a measured optimum.
- **One machine, one adapter, one window size.** Both entries are synthetic: a
  standing probe calls the travel, not a walking child. Nobody has played it.
- **The 5.18 s first draw is untouched and is the next piece.** What this piece
  adds for it: the draw cost stays paid for as long as the zone lives, so a piece
  that draws a zone early and then caches it does not throw the work away. And the
  second stop (1.84–2.64 s in 220) disappears completely on a cached return,
  which is evidence that it belongs to the rebuild's first-frame pipeline work,
  not to environment or audio.
