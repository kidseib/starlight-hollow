# Iteration 72 — Alpha 11.1: every island has an hour

**Date:** 5 December 2026
**Milestone:** 11.1 Every Island Has an Hour — **released**; 11.2 Secrets Worth Telling — first slice
**Code checkpoints:** `3f0c65a` (seven-hour island ring, opening timeline, private caption hold), `0220650` (one owner for the island default hour), `b1986dd` (explicit body/ray split and a hint-signal test), `4d9a4e5` (pre-tag campaign-green code), `73b3276` (Moon Kettle, guarded look chain, raycast guards), `245eb8d` (zero-scale tween and singular-basis fix), `f7dbaf1` (**tagged release code**: forced-unfocused look through the real input chain)
**Version:** `godot-alpha.11.1`
**Published:** **released as annotated tag `godot-alpha.11.1` (tag object `4664f41`) at `f7dbaf1`; release records commit `138eaf8`.** The release gate passed SUITE PASSED + CAMPAIGN PASSED, **32/0 suite and 103/0 campaign in 382 s** (`godot/build/qa/alpha11.1-release-gate/`). The follow-up pointer `ea18357` is docs-only and was not regated. `godot-alpha.11.0` remains at `c4a263e`; no existing tag was moved.

## Release evidence (tagged `f7dbaf1`)

- Full headless suite: **32 scripts, 0 failures**; `opening` 53/53, `island_hours` **80/80**, progression 23/23.
- Native full campaign: **103 checks, 0 failures, 382 s**; gate command `qa.ps1 -Campaign`.
- Forced-unfocused campaign: **103/0 in 374 s** with **504 turn and 49 pitch injections**; the engine still reported the mouse captured, so the run proves Explorer's injected `_look` chain independently of the window manager.
- `det == 0`: **zero lines across the release-gate logs.** The real source was a Grove letter flee tween ending at exactly zero scale; it now ends at `0.01`, and the creature look and both raycast inverses are guarded before `to_local`. Focused `quest`/`quest_campaign` both finish 0 failures with no det lines. Pre-existing ObjectDB leak warnings remain separate cleanup noise.
- Packaged Windows export: **192,954,392 bytes**; two smoke runs report **116.4/116.7 FPS mean**, **8.59/8.57 ms mean**, **8.33 ms median**, **8.34/8.33 ms p95**, **634 mean / 958 max draw calls**, **129.7 MB** video memory.
- Moon Kettle fault injection: removing `hour: "night"` fails two `island_hours` checks and exits 1; the content was restored before commit.
- Human/child listening, child-paced play, controller, touch and human visual review remain **unproven**.

## Alpha 11.2 first slice (ships in the 11.1 tag)

The first 11.2 find is the **Moon Kettle**, a night-only secret in the Meadow at
`(-6.0, -1.27, 18.0)`. It uses a purpose-built amber kettle (body, spout, loop
handle, lid knob and three steam puffs), the baked line
`secret-meadow-kettle`, and the existing proximity discovery path. The new
`hour` field is checked at runtime: the kettle is hidden and skipped outside
night, then reappears and can be found at night. Six `island_hours` checks cover
night authoring, existence, daytime hiding, night visibility, discovery and
removal. Removing the authoring fails two checks and exits 1; the native frame
is `godot/build/qa/kettle-112m/meadow-moon-kettle.png` (3/0 in 29 s, player
camera). This is a real playable slice, not scaffolding.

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

- `island_hours_smoke`: **80 checks, 0 failures**. It verifies all seven
  distinct moods (sky colour, fog, stars, sun, lamp visibility), an hourglass on
  every island, zapping, the saved choice, a reload, invalid-hour rejection and
  every shipped hour line, plus the hint clip, the hint-queue assertion and the
  six Moon Kettle checks.
- `opening_smoke`: **53 checks, 0 failures**, including the new single-owner
  `OpeningTimeline` checks.
- `cinematic_smoke` with a display: **17 checks, 0 failures**, including the
  private caption hold.
- `progression_smoke`: **23 checks, 0 failures**, including unknown hour keys
  discarded on load, an old save's authored default, and `set_hour()` rejecting
  an invented hour.
- Release headless suite (`build/qa/alpha11.1-release-gate/`, code `f7dbaf1`):
  **32 scripts, 0 failures**, including `opening` 53/53, `island_hours`
  **80/80** and `progression` 23/23; `voice_library` reports **767 files,
  578 referenced ids, shortest 1.15 s**. No `det == 0` lines appear in any gate
  log.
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
- Tagged Windows export `build/qa/windows-alpha11.1-tagged/StarlightHollow.exe`:
  **192,954,392 bytes**, version `godot-alpha.11.1`, BUILD.txt written.
- Tagged packaged smoke (two runs): **exit 0 both**, version
  `godot-alpha.11.1`. Run A: **116.4 FPS mean / 8.59 ms mean / 8.33 ms median /
  8.34 ms p95**, 634 mean / 958 max draw calls. Run B: **116.7 FPS mean /
  8.57 ms mean / 8.33 ms median / 8.33 ms p95**, 634 mean / 958 max draw calls.
  Both 129.7 MB video memory at 1920×1010 on the development Radeon. The 10.8
  baseline was 740 mean draw calls; +10% is 814, so 634 is inside the envelope.
- Native `qa_complete_campaign` on tagged code: **PASS — 103 checks, 0
  failures, 382 s** (`build/qa/alpha11.1-release-gate/campaign/`). It opens the
  campaign, walks all arches, solves every chapter, finds both optional
  discoveries, reloads every completion and finishes through the postgame
  lantern.
- Forced-unfocused campaign: **PASS — 103 checks, 0 failures, 374 s**, with
  **504 turn and 49 pitch injections** and `mouse=0` (the engine still reported
  it captured). Every turn went through Explorer's real `_look` chain; no direct
  rotation write remains (`build/qa/alpha11.1-forced-campaign-final5/`).
- Campaign history: the five pre-fix runs failed at the Words arch (**70/1,
  331 s**), Words `hat` (**64/1, 329 s**), an aborted Grove Star Seed walk, Cove
  `shell-three` (**80/1, 338 s**) and Grove `letter-u` (**16/2, 122 s**). The
  measured mechanism behind the variation was the native-window look state: an
  unfocused window left the mouse visible, so injected yaw and pitch were
  ignored. `WALK_DIAG` measured `mouse=2`, `active=true`, fixed yaw and a 56.6 m
  gap. The final harness routes every turn and pitch through the same `_look`
  chain, and the tagged normal and forced campaigns both pass 103/0.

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
`want_yaw=0.559`, and a 56.6 m gap. The harness now sends every turn and pitch
through the same injected `_mouse_move` path and `Explorer._look`; the old
direct yaw/pitch write is gone. A forced-unfocused run exercises this even when
the window still reports `CAPTURED` (`mouse=0`), and passed **103/0 in 374 s**
with **504 turn / 49 pitch injections**. The tagged normal campaign passed
**103/0 in 382 s**. The direct measurement establishes the mechanism; the five
historical points were not separately re-instrumented. Both runs are recorded,
and the forced mode is a diagnostic rather than a replacement gate.

## What is still open

- No human listening/loudness pass for the eight new lines.
- No child-paced play session, no controller pass and no touch pass.
- No human visual review of the seven moods; the captures above were inspected
  by the agent, not a child.
- Forced-unfocused mode now reaches **103/0**; the earlier 100/103 Ferny nook
  miss is historical and no longer a limitation.
- `det == 0` is fixed at its real source: `island_oddities.gd` tweened the
  fleeing Grove letter through an exact zero scale. The tween now ends at
  `0.01`; the creature look inverse and both raycast transforms guard singular
  bases before `to_local`. The release gate has **zero det lines**, and focused
  `quest`/`quest_campaign` are clean. Pre-existing `ObjectDB instances leaked at
  exit` warnings remain separate cleanup noise.
- The tagged package's two smoke runs are 116.4 and 116.7 FPS mean, both with
  an 8.33 ms median; draw calls fell from the pre-tag 741–742 to 634 mean.
- The release is public as annotated tag `godot-alpha.11.1` at `f7dbaf1`. No
  GitHub Release page or stable publication was generated by this pass.

## Post-tag hardening and the next 11.2 slice

The tag is immutable; work after it landed in two separate commits:

- **`a69fc3a`** — the Moon Kettle scenario now proves walk-in discovery, its
  authored line and shipped clip, the caption, save/reload and found-state
  removal in one booted world (**10/0 in 27 s**). Found treasures hide before
  their deferred free, the last live bolt tween ends above zero, authored secret
  hours are validated, and injected look always arms Explorer's chain. The
  post-tag gate on this tree is **32/0 suite and 103/0 campaign in 381 s** with
  504 turn / 49 pitch injections (`godot/build/qa/alpha11.1-posttag-gate2/`).
- **`d42baf7`** — the Sun Teacup (dawn/green-noon), the Between Bell
  (dawn/dusk), shared `HourRules` windows and the corrected Codex ledger. See
  `docs/iterations/73-alpha11.2-secrets-worth-telling.md`.

Neither commit is in the tag or the tagged package.

## Next

11.2 Secrets Worth Telling is open with two playable slices. Continue with a
return reason on each of the five adventure islands, then the physical-education
queue (Falls and Peaks, W-04).
