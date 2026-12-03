# Starlight Hollow — Godot Adventure Alpha 5

Alpha 5 is a production checkpoint on the way to the finished game. It makes
movement and collisions dependable, gives every island a chapter and a
landmark, and wakes the Star Tree at the end of the five-Starberry journey.

## What is new for the child

- Every island has a chapter title, a spoken arrival, a spoken completion and a
  spoken tease of the next island, so the five chapters feel like one journey.
- Letterleaf Grove, Tallybrook Falls, Pattern Peaks, Storysong Glade,
  Pebblecount Cove and Lantern Hollow each have a distinct landmark visible from
  the landing: a storybook, a counting wheel, a pattern spire, a story stage and
  a lighthouse.
- The Star Tree blooms with five island lights when the last Starberry comes
  home, and Honey speaks the finale.
- After the ending, each island leaves a return lantern. Lighting all five
  brings the meadow festival lights back and gives the story a warm postgame.
- Walking and jumping are steadier: the explorer keeps contact with slopes,
  touch jumps can be held for height, and camera pitch is clamped on every
  device.
- Trees, rocks, signs, landmarks, curios, the pond edge, hidden gates, the
  return lantern and every island boundary are solid. The Falls leaf drift moved
  out from under the wheel so it can be found and gathered.
- Every successful zap, the Leafwhisk and every jump and landing now have
  clearer sound and light feedback. Island ambience ducks under speech.

## Downloads

- **Windows x64** — extract the ZIP and run `StarlightHollow.exe`. The build is
  unsigned, so Windows SmartScreen may warn.
- **Android arm64** — install the debug-signed APK on Android 7.0 or later. It
  uses the separate preview package `org.starlighthollow.godotpreview`.
- **Screenshots** — eight 1280×720 captures from the meadow, the ending, all
  five islands and the postgame lantern.
- **Checksums** — `SHA256SUMS.txt` covers every attached package, screenshot and
  the credits file.
- **Asset credits** — `ASSET_CREDITS.md` lists the CC0, OFL and Apache-2.0
  components and the project-generated work.

## Verification performed

- Godot 4.7.2 headless import completed without script or parse errors.
- `slice_smoke.gd`: 20 PASS, 0 failures.
- `movement_smoke.gd`: 11 PASS, 0 failures; walking, stopping, jump arc, touch
  jump hold, camera clamps, tool switching and reduced-motion suction.
- `collision_smoke.gd`: 97 PASS, 0 failures; pond rim, scenery solids, curios,
  landmarks, signs, hidden gates, island boundaries and the return lantern on
  all five islands.
- `adventure_smoke.gd`: 140 PASS, 0 failures, including the next-chapter teaser,
  the Star Tree ending bloom and save/reload.
- `cinematic_smoke.gd`: 9 PASS under Xvfb.
- `voice_library_smoke.gd`: 566 clips, 0 missing, 0 silent.
- The Windows release exports to a 187.7 MB PE32+ executable with an embedded
  `GDPC` pack at offset 45,867,547 and `project.binary` at 90,041,398.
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

- Mossy, Honey and the island friends are still procedural or imported
  placeholder art; final character models and turn/react animation remain.
- The island landmarks are readable staging pieces, not yet a second
  interaction each.
- Island music is an ambient bed, not a layered authored score.
- The five chapters share lesson grammar; the next pass should give each island
  one unique interaction that is not a reskinned sign.

## Save compatibility

The native save remains version 1 and the same slot format used by Alpha 1–4.
Loading an older save keeps its solved lessons, discoveries, stars, sunbeams,
garden, wishes, upgrades, learning records, return lanterns and difficulty;
unknown or unearned ids are still discarded. The new chapter and collision work
adds no save key and does not change the storage key.
