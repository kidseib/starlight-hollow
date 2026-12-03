# Starlight Hollow — Alpha 7 progress

Updated: 3 December 2026
Branch: `godot-development`
Current published prerelease: `godot-alpha.7`
Next target: playtest checkpoint, then the production art and character pass

This file is the resume point for Alpha 7. It supersedes the Alpha 5/6
production order. Read this before changing the game.

## The corrected production order

We are building a complete children's adventure, not a rendering demo. The
order is deliberate:

1. **Fundamentals.** Movement, camera, jumping, aiming, collision, controls,
   tools, interaction feedback and genuinely different island mechanics.
2. **Art foundations.** Cohesive cartoon models, textures, materials,
   characters, animation, architecture, terrain and handcrafted layouts. The
   game must look appealing with basic lighting and no advanced effects.
3. **Simplified rendering.** One clean baseline on every island: soft ambient
   light, gentle directional shading, matte materials, harmonious colour and
   simple contact shadows. No harsh real-time shadows, bloom, heavy fog,
   reflections, volumetric effects or elaborate shaders as a crutch.
4. **Complete game.** Every island, the full story, distinct adventures,
   educational play, character personality, soundtrack, secrets, rewards,
   progression and a satisfying ending.
5. **Future polish.** Reintroduce carefully controlled lighting, fog, magical
   effects and cinematic presentation only when the underlying art and gameplay
   already stand on their own.

Advanced effects stay modular so they can return later without restructuring
the game.

## Non-negotiables

- Offline. No network calls during play.
- No monetisation, accounts, analytics or personal data.
- No failure, timers, loss, ads or purchases.
- Everything spoken; text mirrors speech.
- Keyboard, mouse, touch and gamepad reach every core action.
- Old saves keep loading; `AdventureSave` remains the only save writer.
- Windows and Android stay supported; keep the future PS4 path feasible.
- Free tools and legally redistributable assets only.
- Commit and push each validated milestone.
- Do not spend a whole session on lighting or another meadow redesign.

## Current Alpha 7 state

Alpha 6 is published: `godot-alpha.6` from `3e968b4`. It has a complete
five-island story, spoken chapter lines, five Starberries, return lanterns, the
Star Tree finale, 27 signs, friends, curios, secrets, the Sun Clock, garden,
market, workshop, Windows and Android builds, and a broad smoke suite.

### What is working

- Movement: walk, stop, jump arc, touch jump hold, coyote time, jump buffer,
  floor snapping, camera pitch clamps and reduced-motion suction.
- Aiming: raycast reticle, forgiving aim assist and four input paths.
- Collision: island boundaries, pond rim, scenery solids, signs, landmarks,
  curios, gates and return lanterns.
- Content: stations and puzzles are data in `godot/world/adventure/content.json`.
- Variety: Tallybrook Falls and Pebblecount Cove now move their answer stones, so the child tracks and zaps a drifting target instead of a fixed card.
- Voice: 571 clips, 566 referenced, 0 missing.
- Release: GitHub Actions builds Windows and Android, verifies the packs and
  publishes a prerelease.

### What is still weak

- The islands are still visually carried by bright ambient light and pastel
  post-processing. The underlying sign, landmark and prop art needs to stand up
  with a simpler baseline.
- Most stations still use the same "zap the right card" interaction. Five new
  island quests now add rescue, order, stepping and staging verbs, but the sign
  stations themselves still need more variety.
- Characters are charming GLB friends with code-driven hops, but they do not yet
  have authored idle/turn/react animation.
- The ending bloom is still subtler than the story deserves.
- No physical Windows/Android playtest and no child playtest.

## Alpha 7 work in progress

- Shared rendering baseline in `godot/world/render_style.gd`: soft ambient
  light, gentle sun shadows, matte material helper, blob contact shadows and
  modular effect switches.
- Aiming feedback: a lock-on pulse around the reticle and a short hit marker
  when a zap connects.
- Art foundations: wooden sign posts and frames, warmer stone, cream sign faces,
  a readable upright storybook, a wooden counting wheel and a subtle ground
  detail texture instead of relying on lighting.
- Tallybrook Falls and Pebblecount Cove move their answer stones gently, giving
  the same zap verb a tracking challenge on two islands.
- `art_style_smoke.gd` checks that every island uses the baseline and that
  contact shadows exist; `moving_targets_smoke.gd` checks that drifting targets
  move and stay zappable.

## Alpha 7 island quests

Five optional, data-driven adventures now sit on top of the sign curriculum.
They are optional so a child can always finish the main path, but each one pays
six sparkles, speaks every step, and saves its pieces and completion.

| Island | Quest | Verb |
|---|---|---|
| Letterleaf Grove | The Lost Letters | Zap three caged letterlings, then place them at the Sun Arch |
| Tallybrook Falls | The Counting Wheel | Carry paddles 1, 2 and 3 to the wheel in order |
| Pattern Peaks | The Remembering Stones | Step on three rune stones in the shown order |
| Storysong Glade | The Missing Story | Find three pages and stage them at the story backdrop |
| Pebblecount Cove | The Tidewreck Chest | Use the Leafwhisk to free three shells, then fill the chest |

- Data lives in `godot/world/adventure/quests.json`; `QuestRules` is pure and
  `IslandQuest` is the 3D node. `AdventureSave` adds sanitised `quests` and
  `quest_items` keys; old saves default empty and hostile ids are rejected.
- The wrong paddle is returned to its hiding place, not lost, so a child cannot
  soft-lock the counting wheel. Pattern steps are forgiving in the same way.
- HUD, Pip guidance, Honey reactions and four sound cues follow the quest state.
- Six hand-authored GLBs were generated by `godot/tools/build_quest_models.py`:
  letterling, wheel paddle, rune stone, story page, treasure chest and cove shell.
- Every island theme now has its own composed motif and chord movement rather
  than a shared random arpeggio.
- `quest_smoke.gd` exercises all five quests, a real zap ray, wrong-order
  recovery, reload, rewards and hostile save ids.

## Verification already run

- `slice_smoke.gd`: 20 pass.
- `movement_smoke.gd`: 12 pass.
- `collision_smoke.gd`: 103 pass.
- `adventure_smoke.gd`: 140 pass.
- `cinematic_smoke.gd`: 9 pass under Xvfb.
- `quest_smoke.gd`: 58 pass.
- `art_style_smoke.gd`: 35 pass (five baseline checks on seven zones).
- `moving_targets_smoke.gd`: 6 pass.
- `voice_library_smoke.gd`: 5 pass; 571 clips.
- `narration_smoke.gd`: 6 pass; `opening_smoke.gd`: 22 pass; `progression_smoke.gd`: 18 pass.
- `music_smoke.gd`: 9 pass with a composed theme per island.
- Fresh 1280×720 captures are in `godot/docs/screenshots/alpha7/`.
- `quest_campaign_smoke.gd`: 133 pass through the normal arches, signs,
  Starberries, real zap rays, Leafwhisk switch and stepping; reloads every quest
  without paying twice.
- Preview CI run `47035317587` (commit `cd77fe3`) passed Windows and Android;
  the Windows job ran `Quest smoke: 0 failure(s)` and
  `Quest campaign smoke: 0 failure(s)` before export.
- Published `godot-alpha.7` from commit `7cd1b3c` with workflow run
  `47035749659`. The release pipeline re-downloaded and verified every asset.
  Windows ZIP is 107,837,001 bytes; Android APK is 100,660,956 bytes; thirteen
  screenshots, checksums and credits are attached. Runtime packs contain no
  `docs/`, `tools/`, `tests/`, `releases/` or `build/` paths.

## Next concrete action

The five quests, composed themes, screenshots and release pipeline are done.
Stop at the `godot-alpha.7` playtest checkpoint. After the playtest, choose the
next production milestone from `ROADMAP.md`: authored characters and animation,
music and sound polish, or the production-standard island pass. Do not start a
lighting overhaul.
