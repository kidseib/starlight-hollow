# Iteration 72 — Alpha 11.1: every island has an hour

**Date:** 5 December 2026
**Milestone:** 11.1 Every Island Has an Hour — **in progress**
**Code checkpoints:** `3f0c65a` (seven-hour island ring, opening timeline, private caption hold), `0220650` (one owner for the island default hour), `cfb0ccc` (removes the no-op passable layer; explicit body/ray split and a hint-signal test)
**Version:** `godot-alpha.11.1`
**Published:** **not released and not tagged.** Existing tags were not moved; `godot-alpha.11.0` remains at `c4a263e`.

## Why this slice

The islands already had a palette each, but every visit settled into one
lighting state. Alpha 11.1 makes time itself a small, findable toy: each island
has one authored hour and one hourglass, and a child can zap the glass to walk
the whole seven-hour ring. The result changes the sky, sun, fog, stars,
fireflies and lamps together, so the same landmark and the same learning station
can be read in several moods.

This is deliberately not a lesson, a timer or a failure state. Every hour is a
valid way to see the island; the glass only stores which one the child chose.

## What changed

### The hour ring

`world/adventure/hour_rules.gd` owns the order and validation:

```text
dawn → green-noon → mist → golden → dusk → low-tide → night → dawn
```

`HourRules.default_for()` is the one place that resolves a zone's authored
`hour_start`. The seven defaults are:

| Island | Authored hour |
|---|---|
| Sunbeam Meadow | dawn |
| Letterleaf Grove | green noon |
| Tallybrook Falls | mist |
| Pattern Peaks | golden |
| Storysong Glade | dusk |
| Pebblecount Cove | low tide |
| Lantern Hollow | night |

### The hourglass

`world/island_hour.gd` builds a wooden and brass hourglass at
`spawn + toward-center 8.5 m + side 5.8 m`, standing on the terrain with a
`ZapTarget` at its waist. It has a visible top bowl, falling sand, bottom bowl,
double-sided glass, three lamp posts and a warm point light. The scenery
exclusion bubble keeps trees and props out of the arrival view; the stand has no
collision of its own, so it cannot block a path.

Each island also gets:

- a single 150-instance star `MultiMesh`, hidden except at night;
- 24 fireflies, visible at night;
- two soft fog cards near the stand, visible only in mist;
- lamp emission and an omni light that follow the hour's `lamp` value.

The hour application changes the procedural sky, ambient colour/energy,
background energy, fog, sun angle/colour/size/energy, stars, fireflies, lamps
and fog cards. Exposure deliberately stays on the shared
`RenderStyle.EXPOSURE` (0.86); an earlier per-hour exposure field was removed
because it broke the art-style gate's assertion that every environment uses the
same exposure. There is no second exposure source in `content.json`.

The first time the child comes within 5.4 m of the glass, `IslandHour` emits a
hint through a **separate** signal. `IslandRuntime.hour_hinted` is connected to
the Meadow's FIFO queue, so the hint waits behind a chapter or cinematic line
instead of cutting it off. Zapping the glass advances the ring, saves the choice,
speaks the authored hour line and makes Honey cheer.

### Saving and old saves

`AdventureSave` stores a sanitized `hours` dictionary. On load it accepts only
real zone ids and authored hour keys; unknown keys are dropped. `hour_for()`
falls back to the island's authored hour. `set_hour()` rejects unknown zones or
hours. An old save with no `hours` loads at the authored defaults, and a hostile
save cannot invent an hour.

### Opening and caption follow-ups

`world/opening_timeline.gd` is now the single owner of the opening schedule:
cinematic line times are read from `content.json`, the cold-open start comes
from `ColdOpen`, and the finish is derived from `cold_open.end_at() + 0.4`.
`IntroCinematic` no longer hardcodes `13.4` or `[0.35, 4.8, 9.2]`. `ColdOpen`'s
member fallback is neutral, so a future duration edit has one owner.

`HUD` no longer has a public `force_captions` flag. The caption hold is private
behind `hold_captions()`, `release_captions()` and `captions_held()`; the
cinematic holds and releases it in `finish()`. `cinematic_smoke` asserts the
visible-caption behaviour while the explorer is inactive.

### Voice

Eight new clips:

- `hour-dawn`, `hour-green-noon`, `hour-mist`, `hour-golden`, `hour-dusk`,
  `hour-low-tide`, `hour-night`, `hour-hint`.

The manifest now has **162/162 clips available**. The two island-specific lines
were rewritten to read correctly on every island, and the bake was incremental:
2 baked, 160 cached.

## Verification

- `island_hours_smoke`: **72 checks, 0 failures**. It verifies all seven
  distinct moods (sky colour, fog, stars, sun, lamp visibility), an hourglass on
  every island, zapping, the saved choice, a reload, invalid-hour rejection and
  every shipped hour line, plus the hint clip.
- `opening_smoke`: **53 checks, 0 failures**, including the new single-owner
  `OpeningTimeline` checks.
- `cinematic_smoke` with a display: **17 checks, 0 failures**, including the
  private caption hold.
- `progression_smoke`: **23 checks, 0 failures**, including unknown hour keys
  discarded on load, an old save's authored default, and `set_hour()` rejecting
  an invented hour.
- Final headless suite (`build/qa/alpha11.1-suite-final3`): **32 scripts, 0
  failures**, including `opening` 53/53 and `island_hours` 72/72;
  `voice_library` reports **767 files, 578 referenced ids, shortest 1.15 s**.
- Native `qa_hours` (`build/qa/hours-111-final2`): **30 checks, 0 failures,
  89 s**; final rerun after removing the no-op passable layer
  (`build/qa/hours-111-final4`): **30 checks, 0 failures, 67 s**. It travels
  every island, checks its authored hour and cycles all seven hours on Meadow
  with real zaps.
- Native captures inspected at 700×368: Meadow dawn, Grove green noon, Falls
  mist, Peaks golden, Words dusk, Cove low tide, Hollow/cycle night. The
  hourglass reads as a glass with amber sand, the three lamps are visible, and
  the night has a fuller star field, moon and fireflies. These are visual
  inspections only, not a child or human playtest.
- Windows export `build/qa/windows-alpha11.1-final3/StarlightHollow.exe`:
  **192,915,656 bytes**, version `godot-alpha.11.1`, BUILD.txt 10:18 UTC.
- Packaged smoke (three runs): **exit 0 all**, version `godot-alpha.11.1`.
  Run A: **109.1 FPS mean / 9.17 ms mean / 8.33 ms median / 10.61 ms p95**,
  726 mean / 958 max draw calls. Run B: **117.3 FPS mean / 8.52 ms mean /
  8.33 ms median / 8.33 ms p95**, 741 mean / 958 max draw calls. Run C: **116.7
  FPS mean / 8.57 ms mean / 8.33 ms median / 9.09 ms p95**, 740 mean / 958 max.
  All 129.6 MB video memory at 1920×1010 on the development Radeon. The 10.8
  baseline was 740 mean draw calls; +10% is 814, so 726–741 is inside the
  envelope. Median frame time is 8.33 ms in every run; the 109.1/10.61 run is
  reported rather than discarded.
- Native `qa_complete_campaign`: **not green**. Attempt 1 was **70 checks / 1
  failure / 331 s**, stopping at the Words→Meadow arch. Attempt 2 was **64
  checks / 1 failure / 329 s**, stopping at the Words `hat` approach. Attempt 3
  reached the Grove Star Seed approach, stopped 5.1 m short after 50 dodges, and
  was aborted after it did not finish; it has no completed check count. Attempt
  4 was **80 checks / 1 failure / 338 s**: it passed the entire Words chapter,
  including `hat`, with the standard layer-2 target, then stopped at
  `cove-shell-three`. These are open evidence, not a pass.

## What the probe showed

The first attempt at explaining the Words stop was wrong. The hourglass target
was assumed to be solid to the player and was moved to a new layer 8. A focused
native probe then measured the truth: the explorer's body masks only layer 1
(terrain and world structure), so the layer-2 `ZapTarget` was already outside
its collision mask and had never blocked the capsule. The probe walked from the
dog page through `(5, 22.4)` to the story approach at `(0, 21.6)` without a
collision; the only nearby body was the walkable terrain (layer 5). The layer-8
change was therefore a no-op and has been removed. The real Words stop is not
reproduced by a direct walk and remains a campaign-route failure, not an
explained hourglass defect. `island_hours_smoke` now asserts the actual split:
the target is layer 2, the walking body does not mask it, and the aim ray does.

## What is still open

- No human listening/loudness pass for the eight new lines.
- No child-paced play session, no controller pass and no touch pass.
- No human visual review of the seven moods; the captures above were inspected
  by the agent, not a child.
- The native full campaign is still not green: three measured route failures
  (Words arch, Words `hat`, Cove `shell-three`) and one aborted Grove run. The
  fourth run passed Words including `hat`, so the hourglass was cleared, but no
  completed full campaign yet proves the whole route.
- The final package's three smoke runs are 109.1, 117.3 and 116.7 FPS mean.
  The first run's 10.61 ms p95 is reported, not hidden; median frame time stayed
  8.33 ms in all three.
- No 11.1 tag, GitHub Release, or stable publication has been created. Version
  `godot-alpha.11.1` is a working prerelease string in the tree.

## Next

Finish the native campaign evidence, then move to 11.2 Secrets Worth Telling:
second-layer finds, a collection ledger and three reasons to revisit each
island without repeating the ending ceremony. The physical-education queue
(Falls and Peaks, W-04) stays next in line behind the milestone.
