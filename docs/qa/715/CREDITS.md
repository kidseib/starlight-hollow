# Credits - Starlight Hollow godot-alpha.11.125 (piece 715)

This folder ships the same third-party game content as 11.124: no new model,
texture, sound, voice clip, font or library was added in 11.125. The game is
the 11.124 tree plus piece 713 (The Singing Falls opened up):
`godot/world/storybook_scenery.gd` (Falls row of `ZONE_FLOW`: thinner shared
scatter, wider route corridor and low band) and
`godot/world/adventure/island_runtime.gd` (Falls-only `_add_falls_dress()`
moves and frame-shrub seat fix, `_add_wind_perch()` stone tone, `_add_perch_dress()`
rail, timber X braces and weather vane). Original project content made in
GDScript by the project (MIT, project). The full, itemised credit files are in
this folder:

- `ASSET_CREDITS.md` - the development skills vendored under `.claude/skills/`
  (each with source repository, author, licence and pinned commit) and the
  authored set pieces / project props recorded there.
- `RUNTIME_CREDITS.md` - the in-game asset credits: every project-generated
  model, texture and audio clip, and every third-party item below.
- `licenses/` - the seven licence texts (Apache-2.0, CC0-1.0, DejaVu,
  MIT-Godot, MIT-StarlightHollow, OFL-Fredoka, OFL-Nunito).

## Models and textures

| Item | Source | Author | Licence | Changes |
|---|---|---|---|---|
| Quaternius Nature Pack (trees, shrubs, plants, flowers, rocks, logs) | github.com/trebeljahr/quaternius-showcase | Quaternius | CC0 1.0 | placed in scene only; no mesh edit recorded |
| Quaternius Animals Pack - Honeybee (reference/fallback) | github.com/trebeljahr/quaternius-showcase | Quaternius | CC0 1.0 | Honey's playable character is procedural (`godot/world/honey.gd`), not this mesh |
| Grove root-ball stand: trough, stone, nook (awning, lintel, walls, colliders), gold floor ring, gate and pedestal, raised lit hoop with base ring and two posts (`godot/world/roll_stand.gd`, pieces 688/690a-690d/695/695b/698/703) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Pattern Peaks spire, star crystals, outer shards, boulders, grass drifts, blooms, Snow Puff hearth (`godot/world/adventure/island_runtime.gd` and `godot/world/storybook_scenery.gd`, pieces 444/706) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| The Whispering Words arch, storysong stage, bunting, trails, straw, pebbles, boulders, blooms, lanterns (`godot/world/adventure/island_runtime.gd` and `godot/world/storybook_scenery.gd`, pieces 441/709) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| The Singing Falls twin cascade, counting wheel, falls dress, spray plumes and wind perch with landing rail, timber X braces, weather vane and stone tone (`godot/world/adventure/island_runtime.gd` and `godot/world/storybook_scenery.gd`, pieces 441/713) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Project-generated models (GLBs under `godot/assets/models/`, e.g. `meadow-pond-bridge.glb`, `lantern-moon-observatory.glb`, `island-arch.glb`, Cove jetty, Falls test flight, Cove review stand, path lanterns, village stalls) | this repository's `tools/blender/build_*.py` (Blender 4.5.3 headless) | Starlight Hollow project / Freebuff agent | MIT (project) | authored for the project; per-file hashes, triangles and sizes are in `RUNTIME_CREDITS.md` |
| Project-generated textures and scene art (plinth ring and hoops, hero tools, Puffs, set pieces) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; entries and hashes in `RUNTIME_CREDITS.md` |

No third-party mesh, texture or reference image was added in 11.125.

## Sounds and voice

| Item | Source | Author | Licence | Changes |
|---|---|---|---|---|
| Synthesised sound effects (`adventure_sound.gd` clips: zap, zap_hit, pickup, rustle, place, milestone and others) | this repository, generated in GDScript | Starlight Hollow project | MIT (project) | generated; clips unchanged this piece |
| Voice clips (baked Ogg Vorbis, 48 kHz mono, e.g. `opening-lantern-words`, `chapter93-story-guide`, ending lines) | Kokoro-82M v1.0 (`hexgrad/Kokoro-82M`) run by the project's own bake script | hexgrad / Kokoro-82M authors | Apache-2.0 | model audio resampled 24 kHz to 48 kHz and encoded Ogg Vorbis; no wording change |

No new sound or voice clip was added in 11.125. The stand keeps its existing
`rustle` and `place` clips.

## Fonts and engine

| Item | Source | Author | Licence | Changes |
|---|---|---|---|---|
| Fredoka | Google Fonts | Google Fonts / Fredoka authors | SIL OFL 1.1 | none |
| Nunito | Google Fonts | Nunito authors | SIL OFL 1.1 | none |
| DejaVu Sans (HUD symbol fallback only) | dejavu-fonts.github.io | DejaVu authors | Bitstream Vera | none |
| Godot Engine 4.7.2 | godotengine.org | Godot Engine contributors | MIT | none |

## Skills used to build this piece

| Skill | Source | Author | Licence | Use in 11.125 |
|---|---|---|---|---|
| `build-verification` | Freebuff account skill | Freebuff | Freebuff account terms | checklist for the stamped build: source, evidence, bars, boot, performance, seal, notes, faces, credits, reach |
| Vendored dev skills under `.claude/skills/` (`godot-performance`, `godot-run`, `godot-headless-harness`, `export-pipeline`, `assets-pipeline`, `godot-optimization`, `level-design`, `onboarding-and-teaching`, `game-feel`, `juice-principles`, `juice-scan`, `juice-apply`, `art-craft`, `blender-anim`, `ui-craft`, `fx-craft`, `gamedev-game-testing`, `game-qa`, `save-systems`, `dialogue-systems`, `audio-design`, `game-ui-ux`, `input-systems`, `godot-audio`, `godot-shaders`, `godot-resources`, `godot-ui-control`, `particles-vfx`, `playtest`) | see `ASSET_CREDITS.md` table | see `ASSET_CREDITS.md` table | MIT or Apache-2.0 as listed | not changed; shipped credits table unchanged |

QA probe scripts under `docs/qa/715/scripts/` (pack/export/seal/boot runners) and
the piece probes under `godot/tools/qa/` are project work by the Freebuff agent
and are not part of the exported game (the `tools/` folder is excluded from the
pack by the export preset and the pack allowlist).
