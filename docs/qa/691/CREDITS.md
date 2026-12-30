# Credits - Starlight Hollow godot-alpha.11.122 (piece 691)

This folder ships the same third-party game content as 11.121: no new model,
texture, sound, voice clip, font or library was added in 11.122. The code is the
11.121 tree (`0b42c8b`, build 681) plus five pieces:
683 (`ea3b7db`, carry-lesson reach in `godot/world/adventure/lesson_station.gd`),
686 (`8be22d7`, Wind Glide, `godot/world/glide_gap.gd`, `godot/player/explorer.gd`,
`godot/world/adventure/island_runtime.gd`),
688 (`798d54e`, push-roll stand, `godot/world/roll_stand.gd`) with its fixes
689a (`f6cef80`, rebuilt Grove climb, lantern landing and leaf), 690a-690d
(`b209d4b`..`a64b594`, nook, ring, seat bar, save write moved off the lit frame),
and the QA probes `godot/tools/qa/qa_glide.gd` and
`godot/tools/qa/qa_roll_stand.gd` (not shipped in the pack). The glide gap set,
the stone table stand, the nook, the gold ring and the glide leaf with its motes
are original procedural meshes made in GDScript by the project (MIT, project).
The full, itemised credit files are in this folder:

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
| Grove glide gap: four treads, take-off ledge, landing terrace, bark columns and wind lantern (`godot/world/glide_gap.gd`, pieces 686/689a) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Grove root-ball stand: trough, stone, nook (awning, lintel, walls, colliders), gold floor ring, gate and pedestal (`godot/world/roll_stand.gd`, pieces 688/690a-690d) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Glide leaf, rib, stem and motes (`godot/player/explorer.gd`, piece 686) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Project-generated models (GLBs under `godot/assets/models/`, e.g. `meadow-pond-bridge.glb`, `lantern-moon-observatory.glb`, `island-arch.glb`, Cove jetty, Falls test flight, Cove review stand, path lanterns, village stalls) | this repository's `tools/blender/build_*.py` (Blender 4.5.3 headless) | Starlight Hollow project / Freebuff agent | MIT (project) | authored for the project; per-file hashes, triangles and sizes are in `RUNTIME_CREDITS.md` |
| Project-generated textures and scene art (plinth ring and hoops, hero tools, Puffs, set pieces) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; entries and hashes in `RUNTIME_CREDITS.md` |

No third-party mesh, texture or reference image was added in 11.122.

## Sounds and voice

| Item | Source | Author | Licence | Changes |
|---|---|---|---|---|
| Synthesised sound effects (`adventure_sound.gd` clips: zap, zap_hit, pickup, rustle, place, milestone and others) | this repository, generated in GDScript | Starlight Hollow project | MIT (project) | generated; 628/634 softened clips unchanged this piece |
| Voice clips (baked Ogg Vorbis, 48 kHz mono, e.g. `opening-lantern-words`, `chapter93-story-guide`, ending lines) | Kokoro-82M v1.0 (`hexgrad/Kokoro-82M`) run by the project's own bake script | hexgrad / Kokoro-82M authors | Apache-2.0 | model audio resampled 24 kHz to 48 kHz and encoded Ogg Vorbis; no wording change |

No new sound or voice clip was added in 11.122. The push-roll stand uses the
existing `rustle` and `place` clips; the glide hint and the "Hands full — put it
down to glide" hint are on-screen text only (no baked clip).

## Fonts and engine

| Item | Source | Author | Licence | Changes |
|---|---|---|---|---|
| Fredoka | Google Fonts | Google Fonts / Fredoka authors | SIL OFL 1.1 | none |
| Nunito | Google Fonts | Nunito authors | SIL OFL 1.1 | none |
| DejaVu Sans (HUD symbol fallback only) | dejavu-fonts.github.io | DejaVu authors | Bitstream Vera | none |
| Godot Engine 4.7.2 | godotengine.org | Godot Engine contributors | MIT | none |

## Skills used to build this piece

| Skill | Source | Author | Licence | Use in 11.122 |
|---|---|---|---|---|
| `build-verification` | Freebuff account skill | Freebuff | Freebuff account terms | checklist for the stamped build: source, evidence, bars, boot, performance, seal, notes, faces, credits, reach |
| Vendored dev skills under `.claude/skills/` (`godot-performance`, `godot-run`, `godot-headless-harness`, `export-pipeline`, `assets-pipeline`, `godot-optimization`, `level-design`, `onboarding-and-teaching`, `game-feel`, `juice-principles`, `juice-scan`, `juice-apply`, `art-craft`, `blender-anim`, `ui-craft`, `fx-craft`, `gamedev-game-testing`, `game-qa`, `save-systems`, `dialogue-systems`, `audio-design`, `game-ui-ux`, `input-systems`, `godot-audio`, `godot-shaders`, `godot-resources`, `godot-ui-control`, `particles-vfx`, `playtest`) | see `ASSET_CREDITS.md` table | see `ASSET_CREDITS.md` table | MIT or Apache-2.0 as listed | not changed; shipped credits table unchanged |

QA probe scripts under `docs/qa/691/scripts/` (pack/export/seal/boot runners) and
the piece probes under `godot/tools/qa/` are project work by the Freebuff agent
and are not part of the exported game (the `tools/` folder is excluded from the
pack by the export preset and the pack allowlist).
