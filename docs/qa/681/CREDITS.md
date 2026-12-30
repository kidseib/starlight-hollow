# Credits - Starlight Hollow godot-alpha.11.121 (piece 681)

This folder ships the same third-party game content as 11.120: no new model,
texture, sound, voice clip, font or library was added in 11.121. The code is the
11.120 tree (`581e05c`) plus three pieces: 677 (`75bdbe6`, Hollow arch plate
`sign_shift` in `godot/world/adventure/content.json`), 678 (`d4583c3`, per-hour
zone air `ZONE_LIGHT by_hour` rows in `godot/world/adventure/island_runtime.gd`)
and 680 (`8adfbca`, `godot/world/ambient_life.gd` plus its hook in
`island_runtime.gd`). The ambient hares and paper birds are original procedural
meshes made in GDScript by the project (MIT, project). The full, itemised
credit files are in this folder:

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
| Ambient hares and paper birds (godot/world/ambient_life.gd, piece 680) | this repository, Godot primitives and code (one ArrayMesh each, vertex colours) | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Project-generated models (GLBs under `godot/assets/models/`, e.g. `meadow-pond-bridge.glb`, `lantern-moon-observatory.glb`, `island-arch.glb`, Cove jetty, Falls test flight, Cove review stand, path lanterns, village stalls) | this repository's `tools/blender/build_*.py` (Blender 4.5.3 headless) | Starlight Hollow project / Freebuff agent | MIT (project) | authored for the project; per-file hashes, triangles and sizes are in `RUNTIME_CREDITS.md` |
| Project-generated textures and scene art (plinth ring and hoops, hero tools, Puffs, set pieces) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; entries and hashes in `RUNTIME_CREDITS.md` |

No third-party mesh, texture or reference image was added in 11.121.

## Sounds and voice

| Item | Source | Author | Licence | Changes |
|---|---|---|---|---|
| Synthesised sound effects (`adventure_sound.gd` clips: zap, zap_hit, pickup, milestone and others) | this repository, generated in GDScript | Starlight Hollow project | MIT (project) | generated; 628/634 softened clips unchanged this piece |
| Voice clips (baked Ogg Vorbis, 48 kHz mono, e.g. `opening-lantern-words`, `chapter93-story-guide`, ending lines) | Kokoro-82M v1.0 (`hexgrad/Kokoro-82M`) run by the project's own bake script | hexgrad / Kokoro-82M authors | Apache-2.0 | model audio resampled 24 kHz to 48 kHz and encoded Ogg Vorbis; no wording change |

No new sound or voice clip was added in 11.121.

## Fonts and engine

| Item | Source | Author | Licence | Changes |
|---|---|---|---|---|
| Fredoka | Google Fonts | Google Fonts / Fredoka authors | SIL OFL 1.1 | none |
| Nunito | Google Fonts | Nunito authors | SIL OFL 1.1 | none |
| DejaVu Sans (HUD symbol fallback only) | dejavu-fonts.github.io | DejaVu authors | Bitstream Vera | none |
| Godot Engine 4.7.2 | godotengine.org | Godot Engine contributors | MIT | none |

## Skills used to build this piece

| Skill | Source | Author | Licence | Use in 11.121 |
|---|---|---|---|---|
| `build-verification` | Freebuff account skill | Freebuff | Freebuff account terms | checklist for the stamped build: source, evidence, bars, boot, performance, seal, notes, faces, credits, reach |
| Vendored dev skills under `.claude/skills/` (`godot-performance`, `godot-run`, `godot-headless-harness`, `export-pipeline`, `assets-pipeline`, `godot-optimization`, `level-design`, `onboarding-and-teaching`, `game-feel`, `juice-principles`, `juice-scan`, `juice-apply`, `art-craft`, `blender-anim`, `ui-craft`, `fx-craft`, `gamedev-game-testing`, `game-qa`, `save-systems`, `dialogue-systems`, `audio-design`, `game-ui-ux`, `input-systems`, `godot-audio`, `godot-shaders`, `godot-resources`, `godot-ui-control`, `particles-vfx`, `playtest`) | see `ASSET_CREDITS.md` table | see `ASSET_CREDITS.md` table | MIT or Apache-2.0 as listed | not changed; shipped credits table unchanged |

QA probe scripts under `docs/qa/675/scripts/`, `docs/qa/665/scripts/`,
`docs/qa/671/scripts/` and `docs/qa/674/scripts/` (pack/export/seal runners,
Words arrival stills, plinth lit/unlit pair, ending-gate probe, ending-overlap
probe) are project work by the Freebuff agent and are not part of the exported
game.
