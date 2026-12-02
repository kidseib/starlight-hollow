# Starlight Hollow — Alpha 4 progress

Updated: 2026-12-02
Branch: `godot-development`
Base: `43f7503`
Release commit: `cfa77eb`
Target: `godot-alpha.4` prerelease

## Mission

Move Sunbeam Meadow from a working prototype to a cohesive first adventure:
a professional title screen, a skippable voiced opening, a readable guide,
authored nature dressing and a child-clear path into the existing lessons.

## What changed

- The title screen now uses Fredoka and Nunito, a warmer card, one large
  **Play** button, a short tagline and a picture-clear footer. Honey appears in
  the meadow behind the card.
- The opening is a skippable 11-second camera move from the title framing to
  Honey and the Star Tree. Three authored clips tell the Star Tree story; the
  captions mirror each clip. Any zap, start, pause or mouse press skips it.
- Honey's procedural model gained readable antennae, wing veins, a stinger and
  a heart reaction; the opening and cinematic stage Honey away from the lantern
  and the camera.
- The meadow uses authored nature assets for the tree line, rocks, shrubs and
  flowers, with warmer lighting, a bark texture, lanterns and a decorated Star
  Tree. Vine blossoms and the tree rune make the landmark legible from spawn.
- Mossy Puff is larger and turns toward the child, so the first rescue reads as
  a character rather than a distant prop.
- The opening goal remains spoken and mirrored in the HUD; the first action is
  still the Leafwhisk vine tickle, then Mossy, the jumping sunbeam and the bud.

## Verification

- Headless editor import: exit 0, no script or parse errors.
- `slice_smoke.gd`: **20 PASS, 0 failures**.
- `adventure_smoke.gd`: **135 PASS, 0 failures** to completion. The full run
  needs roughly seven minutes; a 240-second timeout is too short.
- Windows x64 export: **174 MB** `StarlightHollow.exe` with an embedded `GDPC`
  pack; standalone PCK **70 MB**. `slice_smoke.gd` run through
  `--main-pack StarlightHollow.exe` passed **20/20**.
- Eight 1280×720 screenshots were rendered with Xvfb and Mesa `llvmpipe`:
  title, two cinematic frames, spawn, meadow, station, tree and Honey.
- `cinematic_smoke.gd`: **9 PASS** — start, skip, automatic completion and the
  empty-line fallback all reach play with the player active.
- `opening_smoke.gd`, `progression_smoke.gd`, `parent_gate_smoke.gd` and
  `lesson_retry_smoke.gd` all report **0 failures**, covering reload and
  old-save paths.
- GitHub Actions run
  [46953194878](https://github.com/kidseib/starlight-hollow/actions/runs/46953194878)
  on `cfa77eb` passed **prepare, windows-preview, android-preview and the release
  job**. The release job downloaded both preview artifacts, re-ran the adventure
  smoke through the Windows pack, published, re-downloaded every asset and
  verified `SHA256SUMS.txt`.
- Published prerelease:
  <https://github.com/kidseib/starlight-hollow/releases/tag/godot-alpha.4>.
  Windows ZIP **111,902,112 B**, Android APK **104,694,673 B**, screenshots ZIP
  **8,227,104 B**. A fresh local `gh release download` plus `sha256sum -c`
  reported every file OK; the tag points at `cfa77eb`.

## Honest gaps

- No Windows or Android hardware playtest has been run. The Windows executable
  was verified as a PE/PCK and exercised through the Linux Godot engine, not on
  Windows.
- No child playtest has been run. The screenshots show composition, not that a
  five-to-seven-year-old can finish the opening alone.
- The Android SDK, Java and `adb` are not installed locally. Android remains a
  GitHub Actions build.
- Mossy and the vine tangles are still simple procedural shapes; authored
  models and bespoke animation remain future art work.
- The opening cinematic uses fixed line timings. A missing clip falls back to a
  caption, but a very long replacement clip could overlap the next line.
- Xvfb, Mesa and the Godot export templates live outside `/workspace`; a resumed
  cloud session may need `xvfb`/`mesa-utils` reinstalled and the template archive
  extracted again before screenshots or exports can run.

## Next

1. Run a Windows and Android hardware playtest and a child playtest.
2. Improve movement quality: acceleration, turn response, camera comfort and
   collision against the authored meadow.
3. Replace Mossy, the vines, Honey and the first tree reward with authored
   character models and animation.
4. Add music, exploration rewards and story development beyond the opening.
5. Apply the Alpha 4 production standard — title, spoken objective, authored
   dressing, verified save path and CI release — to every remaining island.
6. Cut the next checkpoint through the version-aware workflow: bump
   `godot/VERSION`, add `godot/releases/<tag>.md`, and push `[release]`.
