# Iteration 72 — Alpha 11.1: every island has an hour

**Date:** 5 December 2026
**Milestone:** 11.1 Every Island Has an Hour — **in progress**
**Code checkpoints:** `3f0c65a` (seven-hour island ring, opening timeline, private caption hold), `0220650` (one owner for the island default hour), `b1986dd` (removes the no-op passable layer; explicit body/ray split and a hint-signal test), `4d9a4e5` (final campaign-green code: deterministic QA yaw/pitch fallback, hint-queue assertion, and one-owner hour validity across save, island and tests)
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

- `island_hours_smoke`: **74 checks, 0 failures**. It verifies all seven
  distinct moods (sky colour, fog, stars, sun, lamp visibility), an hourglass on
  every island, zapping, the saved choice, a reload, invalid-hour rejection and
  every shipped hour line, plus the hint clip and the hint-queue assertion.
- `opening_smoke`: **53 checks, 0 failures**, including the new single-owner
  `OpeningTimeline` checks.
- `cinematic_smoke` with a display: **17 checks, 0 failures**, including the
  private caption hold.
- `progression_smoke`: **23 checks, 0 failures**, including unknown hour keys
  discarded on load, an old save's authored default, and `set_hour()` rejecting
  an invented hour.
- Final headless suite (`build/qa/alpha11.1-suite-final6`, code `4d9a4e5`):
  **32 scripts, 0 failures**, including `opening` 53/53, `island_hours`
  **74/74** (the new hint-queue assertion passes) and `progression` 23/23;
  `voice_library` reports **767 files, 578 referenced ids, shortest 1.15 s**.
- Native `qa_hours` (`build/qa/hours-111-final2`): **30 checks, 0 failures,
  89 s**; final rerun after removing the no-op passable layer
  (`build/qa/hours-111-final4`): **30 checks, 0 failures, 67 s**. A current-code
  rerun on `4d9a4e5` is **30 checks, 0 failures, 74 s**. It travels every
  island, checks its authored hour and cycles all seven hours on Meadow with
  real zaps.
- Native captures inspected at 700×368: Meadow dawn, Grove green noon, Falls
  mist, Peaks golden, Words dusk, Cove low tide, Hollow/cycle night. The
  hourglass reads as a glass with amber sand, the three lamps are visible, and
  the night has a fuller star field, moon and fireflies. These are visual
  inspections only, not a child or human playtest.
- Windows export `build/qa/windows-alpha11.1-final6/StarlightHollow.exe`:
  **192,915,720 bytes**, version `godot-alpha.11.1`, BUILD.txt 11:49 UTC.
- Packaged smoke (two runs): **exit 0 both**, version `godot-alpha.11.1`.
  Run A: **117.2 FPS mean / 8.53 ms mean / 8.33 ms median / 8.33 ms p95**,
  741 mean / 958 max draw calls. Run B: **117.5 FPS mean / 8.51 ms mean /
  8.33 ms median / 8.33 ms p95**, 742 mean / 958 max draw calls. Both 129.6 MB
  video memory at 1920×1010 on the development Radeon. The 10.8 baseline was
  740 mean draw calls; +10% is 814, so 741–742 is inside the envelope. Median
  frame time is 8.33 ms in both runs.
- Native `qa_complete_campaign` on the final code: **PASS — 103 checks, 0
  failures, 392 s** (`build/qa/alpha11.1-gate-final/`). It opens the campaign,
  walks all arches, solves every chapter, finds both optional discoveries,
  reloads every completion and finishes through the postgame lantern.
- Campaign history: the five pre-fix runs failed at the Words arch (**70/1,
  331 s**), Words `hat` (**64/1, 329 s**), an aborted Grove Star Seed walk, Cove
  `shell-three` (**80/1, 338 s**) and Grove `letter-u` (**16/2, 122 s**). The
  measured mechanism behind the variation is a harness look-state failure: an
  unfocused native window leaves the mouse visible, so injected yaw and pitch
  are ignored and whichever turn-dependent target comes next fails. `WALK_DIAG`
  measured `mouse=2`, `active=true`, fixed yaw and a 56.6 m gap; the five
  historical points were not each separately re-instrumented. Runs after the yaw fallback passed
  **103/0 in 388 s** and **373 s** with the mouse captured; the forced-unfocused
  diagnostic reached **100/103 in 393 s** with `TURN_FALLBACKS=123` and
  `PITCH_FALLBACKS=32`, missing only the optional Ferny nook chain. The normal
  final run is the green 103/0 above.

## What the probe showed

The first attempt at explaining the Words stop was wrong. The hourglass target
was assumed to be solid to the player and was moved to a new layer 8. A focused
native probe then measured the truth: the explorer's body masks only layer 1
(terrain and world structure), so the layer-2 `ZapTarget` was already outside
its collision mask and had never blocked the capsule. The probe walked from the
dog page through `(5, 22.4)` to the story approach at `(0, 21.6)` without a
collision; the only nearby body was the walkable terrain (layer 5). The layer-8
change was therefore a no-op and has been removed. `island_hours_smoke` now
asserts the actual split: the target is layer 2, the walking body does not mask
it, and the aim ray does.

## What the campaign probe showed

The five failures were not one collider. When the native QA window runs
unfocused, Godot leaves `Input.mouse_mode` visible and `Explorer` ignores
injected look motion. `_walk_to` then keeps its old yaw and `_pitch_to` keeps
its old pitch. A diagnostic logged `mouse=2`, `active=true`, `yaw=0.000` versus
`want_yaw=0.559`, and a 56.6 m gap. The harness now sets the same yaw a focused
player's look would produce only while the mouse is not captured, and the same
for pitch, counting both fallbacks. A forced-unfocused run exercised them
(`TURN_FALLBACKS=123`, `PITCH_FALLBACKS=32`); its opening passed, and only the
optional Ferny nook chain still missed. The normal final campaign passed
**103/0 in 392 s**. The direct measurement establishes the mechanism; the five
historical points were not separately re-instrumented. The forced mode is a
diagnostic, not a replacement gate.

## What is still open

- No human listening/loudness pass for the eight new lines.
- No child-paced play session, no controller pass and no touch pass.
- No human visual review of the seven moods; the captures above were inspected
  by the agent, not a child.
- Forced-unfocused mode still misses the optional Ferny nook chain (3 checks),
  even though the normal final campaign passes it. That mode is diagnostic, not
  a gate; the limitation is recorded rather than hidden.
- `quest` and `quest_campaign` each log two `det == 0` invert warnings at
  teardown from `sun_clock.gd:111` and `sky_writer.gd:92`; the nodes are being
  freed while their basis is singular. No check fails and the suite exits 0, but
  the teardown order remains unresolved engine-cleanliness work. The earlier
  `island_hours` 10-Object leak did not appear in the final log.
- The final package's two smoke runs are 117.2 and 117.5 FPS mean, with a
  8.33 ms median and p95; median frame time stayed flat.
- No 11.1 tag, GitHub Release, or stable publication has been created. Version
  `godot-alpha.11.1` is a working prerelease string in the tree, even though the
  campaign gate is now green.

## Next

The campaign gate is green, so the next gameplay milestone is 11.2 Secrets Worth Telling:
second-layer finds, a collection ledger and three reasons to revisit each
island without repeating the ending ceremony. The physical-education queue
(Falls and Peaks, W-04) stays next in line behind the milestone.
