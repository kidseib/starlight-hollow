# Starlight Hollow — Godot Adventure Alpha 4

Alpha 4 is a development checkpoint, not the finished game. It turns the first
opening into a cohesive, skippable storybook adventure and makes the native
build pipeline version-aware.

## What is new for the child

- A fully voiced, skippable opening: the Star Tree lost its glow, Honey has been
  looking for an explorer, and the first sunbeams are waiting in Sunbeam Meadow.
- A warmer title screen with the storybook typefaces, one large **Play** button,
  and Grown-ups and Comfort settings kept below it.
- Honey has a clearer face and wings, a heart reaction and a calmer place beside
  the child during the opening.
- Mossy Puff is larger and turns to greet the child, so the first rescue is
  easier to see and understand.
- Sunbeam Meadow now uses authored trees, shrubs, rocks and flowers, warmer
  light, path lanterns and a decorated Star Tree.
- Every opening step remains spoken and picture-led. Nothing can be lost, and
  the whole opening can be skipped with any zap, start, pause or mouse press.

## Downloads

- **Windows x64** — extract the ZIP and run `StarlightHollow.exe`. The build is
  unsigned, so Windows SmartScreen may warn.
- **Android arm64** — install the debug-signed APK on Android 7.0 or later. It
  uses the separate preview package `org.starlighthollow.godotpreview`.
- **Screenshots** — the ZIP contains the eight Alpha 4 captures at 1280×720.
- **Checksums** — `SHA256SUMS.txt` covers every attached package, screenshot and
  the credits file.
- **Asset credits** — `ASSET_CREDITS.md` lists the CC0, OFL and Apache-2.0
  components and the project-generated work.

## Verification performed

- Godot 4.7.2 headless import completed without script or parse errors.
- `slice_smoke.gd`: 20 PASS, 0 failures.
- `adventure_smoke.gd`: 135 PASS, 0 failures.
- `voice_library_smoke.gd`: 551 shipped clips, 0 missing, 0 silent.
- `opening_smoke.gd`, `progression_smoke.gd`, `parent_gate_smoke.gd` and
  `lesson_retry_smoke.gd`: 0 failures; old-save and reload paths remain covered.
- `cinematic_smoke.gd`: 9 PASS — the cinematic starts, skips, completes on its
  timer, and falls through to play when its lines are missing.
- The Windows EXE embeds its PCK and the pack passed the adventure smoke test
  through `--main-pack`.
- The Android APK is built and signature/arm64 checked by the GitHub Actions
  Android job.
- The release job re-downloads every attached asset and verifies the checksum
  file against the published release.

## Not checked

- No physical Windows machine has run this build.
- No physical Android device has launched this APK.
- No child playtest has been done, and the synthetic voice library has not had
  a human listening pass.
- The Windows executable is unsigned. The Android APK is debug-signed.

## Known limitations

- Some distant low-poly trees remain; Mossy, the vine tangles and the first tree
  reward are still simple procedural shapes rather than final character art.
- The opening cinematic uses fixed line timings; a missing clip falls back to a
  caption, but a very long replacement clip could overlap the next line.
- Movement quality, environmental collisions, authored character animation,
  music, story depth and the remaining islands still need the production pass
  planned for later checkpoints.

## Save compatibility

The native save remains version 1 and the same slot format used by Alpha 1–3.
Loading an older save keeps its solved lessons, discoveries, stars, sunbeams,
garden, wishes, upgrades, learning records and difficulty; unknown or
unearned ids are still discarded. The new cinematic adds no save key and does
not change the storage key.
