# Starlight Hollow — Alpha 3 progress

Updated: 2026-12-02
Branch: `godot-development`
Base: `godot-alpha.2` (`afaac5e`)
Target: `godot-alpha.3` prerelease

## Mission

Turn the opening of Sunbeam Meadow into the first complete adventure: meet
Honey, free Mossy Puff, gather three sunbeams, wake the first Star Tree branch,
then follow the Grove Arch into the existing sign lessons.

## Milestone 1 — first adventure

- `world/adventure/opening_quest.gd` is the pure opening quest: three authored
  sunbeam positions, ray-targets for the trail and bud, proximity collection for
  jump beams, a Mossy Puff rescue, the three-vine Leafwhisk rescue, the Star
  Tree branch state, and the finished state.
- `world/meadow.gd` owns the opening presentation: Honey's intro, the floating
  golden marker, sunbeam columns and motes, the Mossy Puff rescue, tree sockets,
  the first-branch reward, the goal speaker, and the HUD prompt.
- Honey is the visible guide. The old imported `Pip` prop is hidden so the child
  sees one companion; Honey's new procedural model follows the player and flies
  toward the current opening target while the guide timer is active.
- The first goal is spoken and shown: `Tickle the vines with the Leafwhisk ·
  0 / 3 sunbeams`. It then advances through Mossy, the jumping sunbeam and the
  golden bud before naming the Grove Arch.
- The Leafwhisk prompt (`Q Leafwhisk · hold ✦ near a vine`) is wired into the
  HUD. It is contextual only; there is no fail state, timer, or lost progress.
- Shape-station answer cards are raised (`0.17 × 1.88` columns, pad centre at
  `y = 2.36`) and the station is moved to `(-16, -0.7465, 22)` so the opening
  glade stays readable and the smile tutorial is not triggered from Mossy's
  clearing.
- The opening intro, rescue, jump, bud, starling, guide, and Honey lines have
  recorded clips. The new guide clip is `opening-guide-4f1d8a2c.ogg`; captions
  match the clip. Old `Pip` wording in the opening data is now Honey.
- The Star Tree now shows three golden branch lights and a large crown star as
  the first branch wakes.

## Verification

- `opening_smoke.gd`: 0 failures — starts at the title, enters, follows the
  opening, rescues Mossy, collects all three sunbeams, asserts the tree branch,
  and checks the shape lesson still works.
- `slice_smoke.gd`: 0 failures — the shape lesson is playable and its answer
  cards are visible/targetable from the local front approach.
- `facing_smoke.gd`: 0 failures.
- `lesson_retry_smoke.gd`, `narration_smoke.gd`, `parent_gate_smoke.gd`,
  `progression_smoke.gd`, `music_smoke.gd`: 0 failures.
- `voice_library_smoke.gd`: 548 files, 547 referenced ids, all decode; the new
  guide clip is extra because it is a GDScript constant, not a content id.
- `adventure_smoke.gd`: **0 failures** to completion (135 PASS lines; full log
  kept in the development container).
- Screenshots from Xvfb + Mesa software OpenGL: `/tmp/c6-prompt.png`,
  `/tmp/c8-reward.png`, `/tmp/c8-shape.png`; these are development evidence,
  not a platform playtest.

## Honest gaps

- No child playtest has been done. The screenshots show the rendered scene, not
  that a five-to-seven-year-old can finish it alone.
- The Windows build (`161,862,216` bytes) and Android arm64 APK
  (`79,398,955` bytes) both exported in GitHub Actions and are attached to the
  `godot-alpha.3` prerelease. The Windows pack is Godot 4.7.2 at offset
  `109,175,808`; the APK has 1,340 entries and an arm64 `libgodot_android.so`.
  Neither was run on Windows or Android hardware.
- The Mossy rescue and the Star Tree reward are visually simple procedural
  shapes. They are readable in the screenshots but are not final art.
- `Parameter "material" is null` and "resources still in use at exit" warnings
  remain non-fatal in headless runs.

## Next

1. Run an actual Windows and Android playtest and a child playtest.
2. Replace the simple tree and tangle art with authored models in a later art
   pass.
3. Keep the `godot-alpha.3` tag immutable; the next prerelease is Alpha 4.
