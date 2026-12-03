# Starlight Hollow — Alpha 7 progress

Updated: 3 December 2026
Branch: `godot-development`
Current published prerelease: `godot-alpha.6`
Next target: `godot-alpha.7`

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
- Most stations still use the same "zap the right card" interaction. The puzzle
  art differs, but the verb does not differ enough yet.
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

## Verification already run

- `slice_smoke.gd`: 20 pass.
- `movement_smoke.gd`: 12 pass.
- `collision_smoke.gd`: 103 pass.
- `adventure_smoke.gd`: 140 pass.
- `cinematic_smoke.gd`: 9 pass under Xvfb.
- `art_style_smoke.gd`: 35 pass (five baseline checks on seven zones).
- `moving_targets_smoke.gd`: 6 pass.
- `voice_library_smoke.gd`: 5 pass; 571 clips.
- Fresh 1280×720 captures are in `godot/docs/screenshots/alpha7/`.

## Next concrete action

The baseline, aiming feedback and first moving-target puzzles are in place.
Commit and push this milestone, then give every island a genuinely different
traversal or interaction verb (wind, tide, lift, tracing, rhythm) before adding
another coat of lighting. The Windows and Android CI build is the next release
gate, not a local success.
