# Starlight Hollow — Godot Adventure Alpha 6

Alpha 6 is the first checkpoint after the five-island story was complete. It
makes every island landmark speak, deepens the island light and keeps the HUD in
the screenshots a grown-up uses to check the build.

## What a child will notice

- Walk up to the big storybook, wheel, spire, stage or lighthouse on an island
  and zap it. Each one answers with its own short spoken wonder.
- The islands are a little easier to see in bright sun: flowers, signs and
  landmarks keep their colour instead of washing out.
- The Star Tree ending is a little more centred in the meadow, with the
  five-island bloom in front of the trunk.

## What changed in the build

- Five new recorded lines: `landmark-grove`, `landmark-falls`,
  `landmark-peaks`, `landmark-words` and `landmark-cove`.
- Landmark targets use the existing `ZapTarget` path, so keyboard, mouse, touch
  and gamepad all reach them. A target repeats no sooner than eight seconds and
  never blocks movement, signs or tools.
- Island ambient light, exposure, contrast, saturation, glow and sun energy were
  reduced slightly. Sunbeam Meadow keeps its warmer values.
- The screenshot tour now enters play before capture, keeps the HUD visible and
  captures the ending after the island shots.
- The smoke suite adds a 210-frame ground-level meadow walk and a real grove
  landmark zap.

## Verified in the cloud build

- `slice_smoke.gd`: 20 pass, 0 failures.
- `movement_smoke.gd`: 12 pass, 0 failures.
- `collision_smoke.gd`: 103 pass, 0 failures.
- `adventure_smoke.gd`: 140 pass, 0 failures.
- `cinematic_smoke.gd`: 9 pass under Xvfb.
- `voice_library_smoke.gd`: 5 pass; 571 clips, 566 referenced, 0 missing.
- Windows x64 export: native PE32+ executable with the embedded resource pack;
  the new landmark clips are inside the pack.
- Eight 1280×720 HUD screenshots are attached to this release.

## Not tested

- No physical Windows or Android playtest.
- No child playtest.
- Android is built by the GitHub Actions `android-preview` job; this machine has
  no Android SDK.
- The five new lines were baked with the project's Kokoro model outside
  `bake-voice.mjs`. They ship as Godot assets but are not in the web voice
  library.
