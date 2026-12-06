# Iteration 84 — Alpha 11.5: the Starbolt stays in hand, repeated lessons replay

**Date:** 6 December 2026
**Branch:** `godot-development`
**Code:** `ca33d8a` (Starbolt, remixes, practice replay, sound and landing dust).
**Tag:** none new; `godot-alpha.11.0`–`11.3` stay at `c4a263e` / `f7dbaf1` /
`fea35f6` / `00a640e`.

## What shipped

### 1. The blaster was genuinely invisible, and now it is not

This was not a child misreading the screen. The Starbolt was forced hidden in
three separate places:

- `godot/player/explorer.tscn` had `visible = false` on the `Blaster` instance;
- `Explorer.set_active()` wrote `blaster.visible = value and not using_whisk`;
- `_switch_tool()` wrote `blaster.visible = active and not using_whisk`.

The scene is now visible by default and both activation paths agree. The model
sits in the lower right, keeps the authored cream/teal/gold paint, and gets a
generated aqua emitter ring and a warm charge spark just past the muzzle. It
sways with the look, kicks on a zap (FOV and recoil), breathes while idle and
selects the correct surface footsteps. The model costs **10 draw calls** in the
held-tool sample; the p95 frame stays inside the 60 fps budget.

A native probe confirmed the parts were in the tree, on layer 1, opaque and in
front of the camera before the fix; the missing pixels were the explicit hide,
not a culling or material problem. The first capture then still photographed a
paused world: `qa_base._capture()` waited 0.5 s for a background window, focus
loss paused the game and stowed the tool, and the pixels were read afterwards.
The capture helper now calls `_ensure_playing()` after the wait and before the
read, so a still can no longer prove a false negative.

### 2. Repeated puzzles are remixed, and the answer cannot be spam-tapped

`PuzzleVariety` is a pure, testable remix layer for the numeric and shape cards
that already ship. The spoken question and the correct picture never change;
wrong pictures and card order do. Custom group-art stations
(`cove-match`, `cove-more`) and the semantic `words-sound` trap keep their
authored art. Pages are remixed one page at a time. Comparing questions
(“which group has more?”) never receive a larger wrong group.

A wrong tap now also swaps the pictures **in place** after a 0.9 s thinking
beat. The card colliders do not move, so the next tap cannot simply repeat the
last slot; old hint dims are cleared before the swap so a dimmed slot can never
land on the new correct answer. Memory and rhythm keep their demonstrated
order, and physical lessons keep their loose-stone layout.

### 3. Every solved lesson is replayable, with no second reward

The station's own board is the replay button. Zapping a solved board starts a
fresh practice round: the row is re-armed with a new seed, old choice visuals
reset, the beacon comes back on, and the question is asked again. The round
never emits `completed`, so it cannot pay a second page, star, berry or Codex
entry. Both `LessonStation` and the Meadow `ShapeStation` follow this rule.

The sign was also physically hard to hit: its 1.6 m-tall target overlapped the
middle answer card, so a ray aimed at the board could hit a solved card and
nothing happened. The board now sits at 3.30 m with a 0.92 m target and the
answer cards use 1.04 m targets, leaving a clean gap. A gold ring around the
board marks the replay affordance; it hides during practice and returns on the
next solve.

### 4. Startup and first-use voice hitch

The first packaged 30 s smoke measured **112.3 fps mean, 9.09 ms p95** but a
**146.85 ms** maximum. A new worst-frame timeline in `qa_benchmark.gd` showed
the 118–142 ms spikes landing on opening-cinematic line cues, not on the open
play view. The benchmark now finishes the cinematic, begins play, warms for 4 s
and samples actual gameplay; `qa_first_fifteen` remains the cinematic evidence.

The gameplay probe then exposed a smaller but real floor break: a **23.07 ms**
frame (43.3 fps) when Honey's first idle guide line was loaded on demand. The
cold open and Honey are the first voice a child hears, so `AdventureContent`
now preloads the 118 `opening-*` and `honey-*` clips at boot (about 4 MB). The
same probe now reports **81.47 fps mean, 13.33 ms p95, 14.19 ms p99 and
14.91 ms worst (67 fps instantaneous)** with 118 clips cached. This is
measured in the editor at 1920×1010.

The first stamped export found the catch: exported PCKs do not expose their
imported audio folder to `DirAccess`, so the scan cached only **3** clips in
the packaged build. A custom `.tres` manifest was packed but arrived with an
empty id array, so the list is now the plain text manifest
`assets/adventure_voice/preload.txt` (118 ids), included explicitly by both
export presets. `voice_preload_smoke` fails if a shipped `opening-*` or
`honey-*` clip is missing from it. The packaged smoke below reports
`voice_cached: 118`, proving the manifest is in the PCK and applied at boot.

### 5. Sound and landing polish

- `jump`, `land`, `tool`, `zap_hit` and `step-grass` / `step-stone` /
  `step-sand` / `step-wood` / `step-cave` are generated and shipped.
- Footstep cadence follows speed; alternate steps change pitch.
- Bird chirps, cave drips and a deeper water bed sit under the existing
  ambience.
- A landing puff appears at the feet under normal motion; calm mode skips it.
- Every solved row and the Meadow shape lesson play a rising three-note bell.

## Verification

| Check | Result |
|---|---|
| `movement_smoke` (`build/qa/movement-11.5c.log`) | **PASS — 17 checks, 0 failures**; boot visibility, full model, switch, pause/resume |
| `lesson_retry_smoke` (`build/qa/lesson-retry-11.5b.log`) | **PASS — 18 checks, 0 failures**; practice re-arm, ring/beacon, no second completion |
| `puzzle_variety_smoke` (`build/qa/puzzle-variety-2.log`) | **PASS — 465 checks, 0 failures** |
| `physical_lessons_smoke` (`build/qa/physical-11.5.log`) | **PASS — 23 checks, 0 failures** |
| `adventure_smoke` (`build/qa/adventure-11.5b.log`) | **PASS — 149 checks, 0 failures**; live library row fix |
| `island_hours_smoke` (`build/qa/island-hours-11.5.log`) | **PASS — 288 checks, 0 failures** |
| Native `qa_alpha11_5_capture` (`godot/build/qa/alpha11.5-capture-5/`) | **PASS — 38 checks, 0 failures, 38 s**; includes the relit practice lantern |
| Native held-tool sample, 1920×1010, HUD hidden, VSync off | **447.0 mean draws / 8.38 ms mean / 9.70 ms p95**, baseline 437.0, **10.0-call delta** |
| Gameplay QA benchmark, editor, 1920×1010, before voice preload | 80.05 fps mean, p95 13.64 ms, p99 13.89 ms, **max 23.07 ms** (43.3 fps) on a first-use Honey clip |
| Gameplay QA benchmark, editor, 1920×1010, after voice preload | **81.47 fps mean / 12.27 ms mean / 13.33 ms p95 / 14.19 ms p99 / 14.91 ms max** (67.1 fps instantaneous), 118 clips cached |
| `falls-count` row remix note | authored `4:43,6:44,5:45` → current `5:45,3:55,2:53` |
| Practice replay | solved row → sign → practice re-armed → practice solved; solved/page/star counts unchanged |
| Full suite (`build/qa/alpha11.5-final-suite4.log`) | **PASS — 34 scripts, 0 failures** (includes the `voice_preload` guard) |
| Native `qa_complete_campaign` (`build/qa/alpha11.5-campaign.log`, `godot/build/qa/alpha11.5-campaign/`) | **PASS — 108 checks, 0 failures, 489 s**, exit 0; 505 turn / 49 pitch, 0 look / 0 move fallbacks |
| Windows export (`build/qa/alpha11.5-export.log`) | **PASS — 212,145,688 bytes**, `godot-alpha.11.3`, `BUILD.txt` 2026-12-06 10:34 UTC |
| Final packaged boot smoke (`builds/2026-12-06_1848_0fdad48/`) | **PASS — 76.0 fps mean / 13.16 ms mean / 14.29 ms p95 / 23.99 ms worst (41.7 fps)**, 976 mean draws, 124.5 MB video, `voice_cached: 118`; 45 fps worst floor open |
| Packaged Dummy-audio diagnostic | 80.6 fps mean / 12.41 ms mean / 13.33 ms p95 / **22.75 ms worst (44.0 fps)**, 118 cached |

## Final packaged handoff

The final build is `builds/2026-12-06_1848_0fdad48/StarlightHollow.exe`
(**212,152,320 bytes**, SHA-256
`ea3311119176183bfec1dc44827deca997da957e7a6a13c318b8efbf13d3e9cd`), built
18:48 UTC from `0fdad48` (test follow-up `eb8bd63`) with `godot-alpha.11.3`.
The packaged gameplay run at 1920×1010 measures **76.0 fps mean / 13.16 ms
mean / 12.96 ms median / 14.29 ms p95 / 15.28 ms p99 / 23.99 ms worst
(41.7 fps instantaneous)** with 976 mean / 979 max draws, 1,115,633 primitives
and 124.5 MB video. It reports `voice_cached: 118`, so the startup manifest is
in the PCK and applied. A Dummy-audio diagnostic is 80.6 fps mean and 22.75 ms
worst, confirming the remaining spike is not file I/O or one audio driver.
**The 45 fps worst-frame floor is not fully met**; one frame at 41.7 fps
remains open, not hidden.

Focused `voice_preload_smoke`, `opening_smoke`, `music_smoke`,
`movement_smoke` and `lesson_retry_smoke` are 0-failure on this tree. The full
suite for the handoff tree is **34 scripts, 0 failures** in
`build/qa/alpha11.5-final-suite4.log`; it includes the `voice_preload` guard
(596 assertions, every cached stream non-null) and the stabilized physical
campaign route. The native campaign **108/0 in 489 s** was measured on gameplay
feature `ca33d8a`; the later diff is the startup cache, its guard, test
robustness and QA instrumentation.

The full suite grew from 32 to 33 scripts by adding `puzzle_variety`. The
native capture is the visual proof: the solved row shows its gold replay ring,
practice hides it, the row re-arms, and the ring returns after the practice
round. It is not human play, child pacing, controller or touch evidence.

## What is still open

- Human listening of the new generated clips and the bell.
- Child/playtest review of the remix difficulty and the replay ring.
- Controller, touch and reduced-motion visual review.
- The absolute 450-draw-call target on the busiest scenes remains W-13 work;
  this pass added 10 calls only to the held-tool sample and did not re-measure
  the Cove.
- This is a playable polish slice, not a claim that the whole game is AAA.
  Environment/model replacement, per-island audio loudness mapping, controller
  UX, camera collision and the remaining character beats stay on the roadmap.

## Files

- `godot/player/explorer.gd`, `godot/player/explorer.tscn`
- `godot/world/adventure/puzzle_variety.gd`
- `godot/world/adventure/lesson_station.gd`
- `godot/world/shape_station.gd`
- `godot/world/meadow.gd`
- `godot/world/adventure/adventure_sound.gd`
- `godot/tests/puzzle_variety_smoke.gd`
- `godot/tests/movement_smoke.gd`, `godot/tests/lesson_retry_smoke.gd`
- `godot/tests/adventure_smoke.gd`
- `godot/tools/qa/qa_alpha11_5_capture.gd`, `godot/tools/qa/qa_base.gd`
- `godot/tools/qa/run_suite.sh`
