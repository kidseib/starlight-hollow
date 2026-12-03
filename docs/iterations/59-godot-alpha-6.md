# Iteration 59 — Godot Alpha 6: spoken landmark wonders

**Date:** 3 December 2026
**Branch:** `godot-development`
**Base:** `9fbc07e` (`godot-alpha.5`)
**Status:** published as `godot-alpha.6` from commit `3e968b4` on 3 December 2026

## What changed

- Every non-meadow island landmark is now a zappable `ZapTarget`. A zap emits
  one authored line and the existing spark burst. The target is 4.6 m and sits
  over the landmark, so the landmark itself is the aim cue. The same line can
  play again after eight seconds; it never blocks movement, signs or tools.
- Five new Kokoro-82M recordings ship in `godot/assets/adventure_voice/`:
  `landmark-grove`, `landmark-falls`, `landmark-peaks`, `landmark-words` and
  `landmark-cove`. Their captions live in `content.json` beside each landmark.
- Island lighting was tuned down slightly: ambient 0.30, exposure 0.80,
  contrast 1.16, saturation 1.08, glow 0.26, sun 0.95. Sunbeam Meadow keeps its
  warmer values (0.38 ambient, 0.92 exposure, 1.12 sun).
- The screenshot tour now enters play before capture, keeps the HUD visible and
  captures the ending after the island shots. It is evidence only.
- `movement_smoke.gd` adds a 210-frame ground-level walk on the meadow.
- `collision_smoke.gd` checks a spoken wonder target on every island and zaps
  the grove landmark to prove `landmark-grove` is emitted.

## Verified

- `slice_smoke.gd`: 20 pass, 0 failures.
- `movement_smoke.gd`: 12 pass, 0 failures.
- `collision_smoke.gd`: 103 pass, 0 failures.
- `adventure_smoke.gd`: 140 pass, 0 failures.
- `cinematic_smoke.gd`: 9 pass under Xvfb.
- `voice_library_smoke.gd`: 5 pass; 571 clips, 566 referenced, 0 missing.
- Windows x64 export: 184 MB PE32+ executable, embedded `GDPC` pack; the pack
  contains `landmark-grove` and `landmark-cove` and the storybook caption.
- New 1280×720 HUD screenshots captured under Xvfb; eight are in
  `godot/docs/screenshots/alpha6/` and attached to the release.
- Workflow run `47008075249` passed prepare, windows-preview, android-preview
  and adventure-alpha-release. The release job re-downloaded and verified every
  asset and checksum.

## Not tested

- No physical Windows or Android playtest.
- No child playtest.
- Android export was not run locally; the existing GitHub Actions Android job is
  the supported path.
- The five new lines were baked with the project's Kokoro model outside
  `bake-voice.mjs`; they are not yet in the web `src/dialogue.js` library, so a
  future web voice bake will not produce them. The Godot clips are committed and
  the voice library test covers them.
