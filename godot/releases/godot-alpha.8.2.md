# Starlight Hollow — Godot Alpha 8.2 QA Preview

Alpha 8.2 is a **Windows-only QA preview**. Nothing in the campaign content was
rewritten. This build exists so the next round of work starts from a cleaner
first impression and a tested save layer.

This is not the finished game. It is an internal checkpoint on the way to the
complete Alpha 8 campaign.

## What changed

- **Clear arrival views.** The first frame after travelling to an island is no
  longer filled by a tree, boulder or lamp standing in front of the camera.
  Ground clutter still grows into the foreground, so the view is not a bald
  patch either.
- **The guide stays out of the lens.** Honey used to fly through the camera
  after a fast turn or a teleport and could cover a quarter of the screen. She
  now keeps a minimum distance from the camera.
- **Hidden quest items are really hidden.** A carried item used to keep a live
  `ZapTarget` even while invisible. It now drops its interaction layer and
  picks it back up when it returns.
- **Codex closes properly.** Esc closes the codex and the codex key no longer
  leaks through to the pause menu or the explorer.
- **Developer console.** `screenshot` says so when the headless renderer cannot
  draw a frame, and tab completion fills a unique command instead of only
  listing matches.
- **New save-recovery coverage.** Truncated slots, two corrupt slots, hostile
  revision values, tampered legacy codes and settings round trips are now
  regression tested.

## What to look at

1. Travel between islands a few times and look at the first frame you get.
2. Turn the camera quickly while Honey follows you.
3. Pick up a quest item and try to zap the spot it came from.
4. Open the codex and press Esc.
5. If you have an old Alpha 7 save, try `legacyimport` and confirm it does not
   touch existing progress.

## Known issues in this build

- A cluster of grey slabs floats above the horizon on the Tallybrook Falls
  approach. It is imported scenery geometry and is not fixed yet.
- Two meadow path lanterns still sit in the spawn sightline.
- The Lantern Hollow chapter title repeats the zone name.
- The far horizon washes out to a pale band on every island.

Full detail, reproduction steps and before/after images are in `QA_REPORT.md`
and `qa-defects.json` in the repository.

## Install

1. Download `Starlight-Hollow-godot-alpha.8.2-Windows-x64.zip`.
2. Extract it to a writable folder. Do not run it from inside the ZIP.
3. Run `StarlightHollow.exe`.
4. Read `START-HERE.txt` inside the ZIP.

## What this build was tested on

- Godot 4.7.2 stable source runs on Linux with the OpenGL Compatibility
  renderer under Mesa llvmpipe, inside Xvfb at 1280×720.
- 24 headless regression scripts, three graphical playthrough harnesses and a
  screenshot tour, all passing.
- The exported Windows pack was smoke tested by CI with `adventure_smoke`.

**Not tested:** real Windows hardware, real GPU frame times, human listening,
a real child playtest. Frame times quoted anywhere in the QA report come from
software rendering and are not a prediction of what you will see.
