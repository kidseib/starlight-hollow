# Credits - Starlight Hollow godot-alpha.11.129 (piece 739)

This folder ships the same third-party game content as 11.128: no new model,
texture, sound, voice clip, font or library was added in 11.129. The game is
the 11.128 tree plus the 735 Hollow read fixes and the 737 Hollow moon aim and
camera fixes:

- 735: six Wishing court glow orbs get a low stone seat on the kerb
  (`GlowSeat0..5`) and a thin stem into the orb bottom (`GlowStem0..5`), reusing
  the dress stone material and district batch; the six moon stones join
  `camera_ignored_solids`; the inside-box moon aim gets a 20 degree facing
  test; the first-person per-frame point query is measured and left alone.
- 737: the inside-box moon aim gate tests the visible moon face (metadata
  `wonder_face_centre`, `wonder_face_radius`, `wonder_face_orbs` on the moon
  landmark) instead of the box-centre cone; the chase camera stops the boom on
  the near side of a moon stone (`chase_camera_stone_fraction`); each
  `MoonSolid0..5` body has two exact shapes (`StoneShape`, `FootShape`).

Product files changed since 11.128: `godot/player/explorer.gd`,
`godot/world/adventure/island_runtime.gd` and
`godot/world/adventure/landmark_art.gd` (735 + 737). All are original project
content made in GDScript by the project (MIT, project). The full, itemised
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
| Grove root-ball stand: trough, stone, nook (awning, lintel, walls, colliders), gold floor ring, gate and pedestal, raised lit hoop with base ring and two posts (`godot/world/roll_stand.gd`, pieces 688/690a-690d/695/695b/698/703) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Grove guardian, `GuardianBody` collider and the `StopTufts` rings around the 7 Grove stops (`godot/world/adventure/grove_story.gd`, pieces 719/721) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Sunbeam Meadow world, painted arrival sign, split-rail fences, flower barrels, Sun Gate, market dress, garden-trail lanterns (`godot/world/meadow_world.gd`, `godot/world/meadow_lanterns.gd`, pieces 441/709/717) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Pattern Peaks spire, star crystals, outer shards, boulders, grass drifts, blooms, Snow Puff hearth (`godot/world/adventure/island_runtime.gd` and `godot/world/storybook_scenery.gd`, pieces 444/706) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| The Whispering Words arch, storysong stage, bunting, trails, straw, pebbles, boulders, blooms, lanterns (`godot/world/adventure/island_runtime.gd` and `godot/world/storybook_scenery.gd`, pieces 441/709) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| The Singing Falls twin cascade, counting wheel, falls dress, spray plumes and wind perch with landing rail, timber X braces, weather vane and stone tone (`godot/world/adventure/island_runtime.gd` and `godot/world/storybook_scenery.gd`, pieces 441/713) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Pebblecount Cove harbour vignette `CoveHarbour725`: path lantern, harbour rock and beached driftwood log from the existing project models (`meadow-path-lantern.glb`, `cove-sea-rock.glb`, `cove-driftwood.glb`) plus one `OmniLight3D` lamp and two footprint colliders (`godot/world/adventure/island_runtime.gd`, piece 725) | this repository (existing project assets) and Godot primitives and code | Starlight Hollow project | MIT (project) | placed/reused in scene only; no mesh edit recorded |
| Lantern Hollow dress `HollowDress727`: 8 apron slabs, 6 moon columns with 6 orb caps, 3 flag slabs, 9 court kerb slabs and 6 glow orbs, Godot boxes and spheres with flat materials, merged into 3 draws (`godot/world/adventure/island_runtime.gd`, piece 727) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Lantern Hollow moon feet `MoonFoot0..5` (low 7-sided collar cylinders merged into the existing `HollowDressBatch1` base batch) and solid bodies `MoonSolid0..5` (737: two `CylinderShape3D` shapes each, `StoneShape` and `FootShape`, in `HollowMoonSolids731`), Godot cylinders (`godot/world/adventure/island_runtime.gd`, pieces 731/737) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Lantern Hollow court orb seats `GlowSeat0..5` and stems `GlowStem0..5` (8-sided and 6-sided columns merged into the existing court stone batch), Godot cylinders (`godot/world/adventure/island_runtime.gd`, piece 735) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Project-generated models (GLBs under `godot/assets/models/`, e.g. `meadow-pond-bridge.glb`, `lantern-moon-observatory.glb`, `island-arch.glb`, Cove jetty, Falls test flight, Cove review stand, path lanterns, village stalls) | this repository's `tools/blender/build_*.py` (Blender 4.5.3 headless) | Starlight Hollow project / Freebuff agent | MIT (project) | authored for the project; per-file hashes, triangles and sizes are in `RUNTIME_CREDITS.md` |
| Project-generated textures and scene art (plinth ring and hoops, hero tools, Puffs, set pieces) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; entries and hashes in `RUNTIME_CREDITS.md` |

No third-party mesh, texture or reference image was added in 11.129.

## Sounds and voice

| Item | Source | Author | Licence | Changes |
|---|---|---|---|---|
| Synthesised sound effects (`adventure_sound.gd` clips: zap, zap_hit, pickup, rustle, place, milestone and others) | this repository, generated in GDScript | Starlight Hollow project | MIT (project) | generated; clips unchanged this piece |
| Voice clips (baked Ogg Vorbis, 48 kHz mono, e.g. `opening-lantern-words`, `chapter93-story-guide`, ending lines) | Kokoro-82M v1.0 (`hexgrad/Kokoro-82M`) run by the project's own bake script | hexgrad / Kokoro-82M authors | Apache-2.0 | model audio resampled 24 kHz to 48 kHz and encoded Ogg Vorbis; no wording change |

No new sound or voice clip was added in 11.129.

## Fonts and engine

| Item | Source | Author | Licence | Changes |
|---|---|---|---|---|
| Fredoka | Google Fonts | Google Fonts / Fredoka authors | SIL OFL 1.1 | none |
| Nunito | Google Fonts | Nunito authors | SIL OFL 1.1 | none |
| DejaVu Sans (HUD symbol fallback only) | dejavu-fonts.github.io | DejaVu authors | Bitstream Vera | none |
| Godot Engine 4.7.2 | godotengine.org | Godot Engine contributors | MIT | none |

## Skills used to build this piece

| Skill | Source | Author | Licence | Use in 11.129 |
|---|---|---|---|---|
| `build-verification` | Freebuff account skill | Freebuff | Freebuff account terms | checklist for the stamped build: source, evidence, bars, boot, performance, seal, notes, faces, credits, reach |
| `handoff-audit` | Freebuff account skill | Freebuff | Freebuff account terms | checked the notes and logs against the files before the stamp |
| Vendored dev skills under `.claude/skills/` (`godot-performance`, `godot-run`, `godot-headless-harness`, `export-pipeline`, `assets-pipeline`, `godot-optimization`, `level-design`, `onboarding-and-teaching`, `game-feel`, `juice-principles`, `juice-scan`, `juice-apply`, `art-craft`, `blender-anim`, `ui-craft`, `fx-craft`, `gamedev-game-testing`, `game-qa`, `save-systems`, `dialogue-systems`, `audio-design`, `game-ui-ux`, `input-systems`, `godot-audio`, `godot-shaders`, `godot-resources`, `godot-ui-control`, `particles-vfx`, `playtest`) | see `ASSET_CREDITS.md` table | see `ASSET_CREDITS.md` table | MIT or Apache-2.0 as listed | not changed; shipped credits table unchanged |

QA probe scripts under `docs/qa/739/scripts/` (pack/export/seal/boot/stills
runners) and the piece probes under `godot/tools/qa/` are project work by the
Freebuff agent and are not part of the exported game (the `tools/` folder is
excluded from the pack by the export preset and the pack allowlist).
