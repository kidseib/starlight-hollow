# Iteration 78 — Alpha 11.3 fifth slice: The Storysong Stage and Curtain Call

**Date:** 5 December 2026
**Branch:** `godot-development`
**Code:** `a5c9320` (initial `04074be`; hardening and measurement `dbf5d21`); records checkpoint `53bd926` at **61 min 7 s**; final evidence `6cd9185` at **71 min 1 s**; docs-only pointer is HEAD at **72 min** (rounded)
**Tag:** none new; `godot-alpha.11.3` remains at `00a640e`

## What shipped

Letterleaf Grove's Words landmark is now an authored puppet theatre instead of
the procedural curtain box. `storysong-stage.glb` is built through the existing
`landmark_art.gd` `KINDS` registry at the same `[0, 0, 14]` footprint: a red
proscenium and gold arch, two curtain panels, a dark indigo backdrop, a painted
triptych of sun, moon and leaf medallions, four footlights, an apron and step,
and a small pennant that turns in the landmark's art-owned wind tick. The old
procedural curtain box, posts and marquee are gone; the station signs remain in
front of the stage, exactly where the Words lesson already puts them.

The new **Curtain Call** is a dusk/night secret at `[3.3, 0.35, 16.6]`, beside
the stage's right footlight. Walking into it through the ordinary proximity
path plays `secret-words-curtaincall`, captions the exact authored line (“A
Curtain Call! The stage saved you a bow. Take it. You have absolutely earned
it.”), removes the mask, raises the Codex treasure count to **23**, and survives
a real island rebuild and reload. The trophy is a pale porcelain theatre face
with a gold plate rim, dark almond eyes, a gold brow and red side ribbons. It is
held front-on toward the path rather than spinning edge-on like a coin, so the
rim reads at collectible size.

The stage and mask use the established seams: typed `Parts` for the wind and
target, art-owned `tick_wind`, named `StagePlinth` / `StagePostL` /
`StagePostR` / `StageBackdrop` collision, one baked voice line and one caption.
`island_runtime.gd` gained no landmark branch. Its only new code is the existing
trophy-art switch's `"mask"` presentation and the tiny fixed-front rule for that
trophy. The rotor seam is unchanged: a missing `rotor_rest` declaration still
returns a sentinel, refuses to configure the rotor, and is regression-tested.
A new required-part helper also makes a missing `StagePennant` loud rather than
silently losing the stage's wind.

## Verification

### Full gate

`godot/build/qa/alpha11.3-stage-gate3/`:

- **SUITE PASSED: 32 scripts, 0 failures**, suite **215 s**.
- **CAMPAIGN PASSED: 108 checks, 0 failures, 396 s**, native route, exit 0.
- **505 turn / 51 pitch injections, 0 look / 0 move fallbacks**.
- Gate total **614 s** from first suite log to campaign exit.

The campaign drove the real Meadow → Grove → Falls → Peaks → Words → Cove →
Hollow route, including both optional discoveries, all five stars, the postgame
lantern and reload. The new optional mask is not forced into the campaign; the
capture owns that proof.

### Focused evidence

- `godot/build/qa/alpha11.3-stage-focus7/island_hours.log`: **193 checks,
  0 failures, exit 0**. Adds the authored stage's 11 meshes, `StagePennant`
  wind and reduced-motion hold, the missing-part loud failure, a capsule sweep
  into `StageBackdrop`, the dusk/night mask window, walk-in discovery, reload
  and ledger, and the rotor guard regression with its expected loud ERROR
  lines.
- `godot/build/qa/alpha11.3-stage-capture8/`: **32 checks, 0 failures in
  58 s**, native, one world. Walked in from the Words arrival path to the
  ordinary stage target, zapped the wonder through the normal ray, checked the
  exact caption and voice, exercised the pennant and reduced-motion hold, saw
  the mask hidden in the day and present at dusk/night, walked into it on the
  continuous path **before** any beauty staging, waited for the exact queued
  clip and caption, then checked removal, Codex `1 / 23`, a real rebuild with
  no respawn/double pay, and reload. The five PNGs were opened and inspected:
  the dusk proscenium, the clean night stage, the mask at dusk, the exact
  Curtain Call caption and the `1 / 23` ledger with **22 still hidden**.
- Post-audit, after the test-only collision-height repair: `focus8` **193/0**;
  full suite **32/0 in 241 s** (`godot/build/qa/alpha11.3-stage-suite4/`).
  The campaign was not rerun because the product code did not change; gate3
  remains the native campaign evidence.
- Performance at actual **1920×1010**, VSync off: **373.0 mean / 373 max draw
  calls**, **5.89 ms mean / 7.31 ms p95**; hidden-stage baseline **362.0
  calls**; authored delta **11.0 calls / +0.2 ms mean**. The Words scene is
  below the 11.7 **450-call** target. The separate Pebblecount Cove scene
  remains at **688.0** calls against **681.0**, so the absolute Cove 450-call
  pass is still an open W-13 scene-density item and was not opened here.

### Artifact

- `godot/assets/models/storysong-stage.glb`: **11 MeshInstance3D nodes** (10
  merged static surfaces plus `StagePennant`), **14,804 triangles**, **7,550
  Blender source vertices**, **701,284 bytes**, SHA-256
  `93158af024adb68fcc499c17639e4bfcb4378d8fbfadcdde7c708b926a0eaeb5`.
- Source: `godot/tools/build_storysong_stage.py` (Blender 4.5.3, asserted by
  the build).
- Voice: **170 current clips**; `secret-words-curtaincall.ogg` is 42,306 bytes
  and 5,250 ms. Baked, not runtime TTS.
- Credits: `godot/ASSET_CREDITS.md` records the source, hash, size and original
  licence position.

## Audits

The first independent audit of the actual diff and evidence found four
actionable gaps: the stage's missing-pennant path was silent, collision was
asserted only by ownership rather than a capsule sweep, the new asset had no
performance sample, and the gold rim read as a side handle. The fixes are in
`dbf5d21`: `find_required_part()` reports a missing authored wind part and is
regression-tested; `island_hours` sweeps the explorer capsule into the backdrop;
`qa_storysong_stage_capture` measures hot versus hidden-stage draw calls and p95;
and the mask rim moved in front of the face. The second audit found the records
still absent and the mask still reading as a side handle at some spins. The mask
now uses a flat gold plate behind a front-held face (`a5c9320`), and the records
are this file plus the five checkpoint files. The third audit found stale §6
counts, the pre-fix 4,801 ms clip duration, an overclaiming collision probe and
unclosed lineage; all were corrected here, the capsule now starts above the
plinth at backdrop height, and the focused check plus the suite were rerun. The
final evidence commit is HEAD.

The composition note is real and left visible rather than staged away: the
existing Words lesson boards sit in front of the new proscenium because that is
where the lesson already places them. The stage's upper arch, curtains,
triptych and footlights are visible above and around them, and the clean night
still shows the authored theatre without the daytime sign clutter. No lesson
board was moved for a screenshot.

## Still open

- Human listening, child-paced play, controller, touch and a human visual review
  are still unproven.
- The absolute Pebblecount Cove 450-call gap (688.0 vs 681.0 baseline) remains
  W-13 work; this slice did not touch Cove density.
- Five W-09 placeholder targets remain after this fifth slice, plus the
  character-idle pass.
- `godot-alpha.11.3` was not moved. 11.0–11.2 remain at `c4a263e`, `f7dbaf1`
  and `fea35f6`.
