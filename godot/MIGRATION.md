# Starlight Hollow Godot migration handoff

## Decision

Godot 4 is a viable candidate for the native 3D adventure. The experiment is approved for a separate branch from `5f55037` (beta.48 era). Keep the shipping Vite/Three.js, Electron and Capacitor stack while the experiment is evaluated. ADR-001's Android frame-time, crash-rate and required-mechanic tripwires remain unmeasured here. This milestone evaluates the owner's new art and native-product goals and does not replace that release decision.

## Run the slice

Install the standard Godot 4.7.2 editor, import `godot/project.godot`, then press F5. The Godot project is self-contained and runs offline.

1. Choose **Explore**. Follow the lanterns to the three shapes. Pip voices the question as you approach.
2. Aim at the circle and zap twice to hear the retry and the three-corner hint. Zap the triangle to light the marker, celebrate and earn the Shapes badge.
3. Explore behind the station and zap the Mossy Puff for a voiced fact. Walk off the meadow to test the safe return.

Desktop uses WASD or arrows, mouse look, Space to hop, click or E to zap, R to replay and Esc to pause. Touch uses the left thumb pad, right-side drag and the on-screen buttons. Gamepad uses both sticks, A to hop, X to zap, Y to replay and Start to pause.

Run this from the repository root:

```sh
godot --headless --path godot --editor --import
godot --headless --path godot --script res://tests/slice_smoke.gd
```

For a rendered run, omit `--headless` from the smoke command and append `-- /absolute/existing/folder` to save start, lesson and solved frames. Windows x86-64 and Android arm64 presets are included. Install matching export templates, configure the Android SDK and JDK in Godot for Android, and use **Project → Export**. The Android preview uses its own application ID.

## What migrated

- JavaScript content definitions and procedural Three.js builders feed an offline glTF bake via `node scripts/export-godot-meadow.mjs` after `npm ci`. The slice reuses terrain, foliage, floating islands, the Star Tree, Pip, the Mossy Puff and the Star Blaster. Original terrain, station and spawn coordinates anchor the scene. Small native additions include the lantern trail, directional shadows, distance fog, emissive materials and celebration effects.
- Godot owns runtime behavior. A reusable `CharacterBody3D` scene handles input, movement and targeting. A `ZapTarget` component routes interactions. `ShapeStation` owns lesson state and emits narration and completion signals. The exported `ShapeLesson` resource supplies the original prompt, hint, art colors and answer. The meadow scene wires those pieces to the HUD and voice player.
- Eight recordings come from the checksum-verified beta.48 Android release. Its Ogg files contain Opus. The Godot copies were decoded to 24 kHz mono PCM WAV with the same clip IDs. Original audio and text stay in the legacy release and source pipeline.

## Verification and next milestone

Godot 4.7.2 imported the project and ran the smoke test headlessly and with Mesa OpenGL rendering. The test exercises terrain collision, the voiced approach and retry, aim, solve, HUD, concurrent touch input, pause and fall recovery. A Windows-preset PCK exported and booted with the Linux Godot executable. Windows EXE export was attempted and blocked by missing platform templates. Physical Windows, Android, controller, audible output and child playtesting remain open.

Next, export this slice to Windows and a reference Android device. Measure p95 frame time, frame pacing, thermal behavior, memory and startup, then test touch controls and voice after background/resume. Observe a child completing the lesson by ear. If that gate is met, port one complete island progression loop, including a gate and Starberry, and add a versioned native save with a validated legacy import. The slice currently keeps progress in memory. Remaining migration includes the other islands, curriculum and special puzzles, the full voice and sound pipeline, broader discovery/progression systems and native release automation. Procedural art conversion, save compatibility and device performance are the largest parity risks.
