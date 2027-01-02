# Credits - Starlight Hollow godot-alpha.11.130 (piece 746)

This folder ships the same third-party game content as 11.129: no new model,
texture, sound, voice clip, font or library was added in 11.130. The game is
the 11.129 tree plus piece 742 (solid collision for the Grove stand, the Falls
perch rail and vane, and the Hollow orb seats and stems; collision only, same
look), the 744 Grove hoop base-ring cage fix (collision only, same look) and
the 746 version bump and record fixes:

- 742: `StandRing` under the Grove stand's `Ring` (2 posts, base band, 24 + 24
  hoop boxes); `PerchRailBody` on the Falls wind perch (4 posts, north / south /
  east bars, vane pole; west top bar open); `HollowOrbSolids742` (6 court orb
  seats + 6 stems, 12 shapes). No visible mesh changed.
- 744: `StandRing` keeps 7 of its 12 base-band boxes (`BASE_BOX_OPEN = [4, 5, 6,
  7, 8]`, the west half toward the nook); the 2 post boxes and the 24 + 24 hoop
  boxes are unchanged. The visible base ring, posts and hoop are untouched.
- 746: `godot/VERSION` and the single `config/version` line of
  `godot/project.godot` (`godot-alpha.11.129` -> `godot-alpha.11.130`), the
  opening-angle figure (108.14 to 251.86 deg, 143.72 deg) corrected in the 742
  and 744 records and the `roll_stand.gd` comment, and the 744/745 records
  completed (known findings, inside = 0 decision, suite note).

Product files changed since 11.129: `godot/world/roll_stand.gd` (742 + 744,
collision shapes and comments only), `godot/world/adventure/island_runtime.gd`
(742, two new collision-only bodies), `godot/VERSION` and
`godot/project.godot` (version only), and the test files
`godot/tools/qa/qa_742_solid_props.gd`, `godot/tools/qa/qa_roll_stand.gd` and
`godot/tools/qa/run_suite.sh` (not in the pack). All are original project content
made in GDScript by the project (MIT, project). The full, itemised credit files
are in this folder:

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
| Grove root-ball stand: trough, stone, nook (awning, lintel, walls, colliders), gold floor ring, gate and pedestal, raised lit hoop with base ring and two posts (`godot/world/roll_stand.gd`, pieces 688/690a-690d/695/695b/698/703/742/744) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art. 744: 5 of 12 base-band collision boxes removed (collision only, same look) |
| Grove guardian, `GuardianBody` collider and the `StopTufts` rings around the 7 Grove stops (`godot/world/adventure/grove_story.gd`, pieces 719/721) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Sunbeam Meadow world, painted arrival sign, split-rail fences, flower barrels, Sun Gate, market dress, garden-trail lanterns (`godot/world/meadow_world.gd`, `godot/world/meadow_lanterns.gd`, pieces 441/709/717) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Pattern Peaks spire, star crystals, outer shards, boulders, grass drifts, blooms, Snow Puff hearth (`godot/world/adventure/island_runtime.gd` and `godot/world/storybook_scenery.gd`, pieces 444/706) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| The Whispering Words arch, storysong stage, bunting, trails, straw, pebbles, boulders, blooms, lanterns (`godot/world/adventure/island_runtime.gd` and `godot/world/storybook_scenery.gd`, pieces 441/709) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| The Singing Falls twin cascade, counting wheel, falls dress, spray plumes and wind perch with landing rail, timber X braces, weather vane and stone tone (`godot/world/adventure/island_runtime.gd` and `godot/world/storybook_scenery.gd`, pieces 441/713) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Pebblecount Cove harbour vignette `CoveHarbour725`: path lantern, harbour rock and beached driftwood log from the existing project models (`meadow-path-lantern.glb`, `cove-sea-rock.glb`, `cove-driftwood.glb`) plus one `OmniLight3D` lamp and two footprint colliders (`godot/world/adventure/island_runtime.gd`, piece 725) | this repository (existing project assets) and Godot primitives and code | Starlight Hollow project | MIT (project) | placed/reused in scene only; no mesh edit recorded |
| Lantern Hollow dress `HollowDress727`: 8 apron slabs, 6 moon columns with 6 orb caps, 3 flag slabs, 9 court kerb slabs and 6 glow orbs, Godot boxes and spheres with flat materials, merged into 3 draws (`godot/world/adventure/island_runtime.gd`, piece 727) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Lantern Hollow moon feet `MoonFoot0..5` (low 7-sided collar cylinders merged into the existing `HollowDressBatch1` base batch) and solid bodies `MoonSolid0..5` (737: two `CylinderShape3D` shapes each, `StoneShape` and `FootShape`, in `HollowMoonSolids731`), Godot cylinders (`godot/world/adventure/island_runtime.gd`, pieces 731/737) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art |
| Lantern Hollow court orb seats `GlowSeat0..5` and stems `GlowStem0..5` (8-sided and 6-sided columns merged into the existing court stone batch), Godot cylinders (`godot/world/adventure/island_runtime.gd`, piece 735); 742: solid body `HollowOrbSolids742` (12 shapes) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art; collision shapes only |
| Falls wind perch rail and vane pole (`PerchRailBody`, 742: 4 posts, north / south / east bars, pole; west top bar open), Godot boxes and cylinder (`godot/world/adventure/island_runtime.gd`) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; no third-party art; collision shapes only |
| Project-generated models (GLBs under `godot/assets/models/`, e.g. `meadow-pond-bridge.glb`, `lantern-moon-observatory.glb`, `island-arch.glb`, Cove jetty, Falls test flight, Cove review stand, path lanterns, village stalls) | this repository's `tools/blender/build_*.py` (Blender 4.5.3 headless) | Starlight Hollow project / Freebuff agent | MIT (project) | authored for the project; per-file hashes, triangles and sizes are in `RUNTIME_CREDITS.md` |
| Project-generated textures and scene art (plinth ring and hoops, hero tools, Puffs, set pieces) | this repository, Godot primitives and code | Starlight Hollow project | MIT (project) | authored for the project; entries and hashes in `RUNTIME_CREDITS.md` |

No third-party mesh, texture or reference image was added in 11.130.

## Sounds and voice

| Item | Source | Author | Licence | Changes |
|---|---|---|---|---|
| Synthesised sound effects (`adventure_sound.gd` clips: zap, zap_hit, pickup, rustle, place, milestone and others) | this repository, generated in GDScript | Starlight Hollow project | MIT (project) | generated; clips unchanged this piece |
| Voice clips (baked Ogg Vorbis, 48 kHz mono, e.g. `opening-lantern-words`, `chapter93-story-guide`, ending lines) | Kokoro-82M v1.0 (`hexgrad/Kokoro-82M`) run by the project's own bake script | hexgrad / Kokoro-82M authors | Apache-2.0 | model audio resampled 24 kHz to 48 kHz and encoded Ogg Vorbis; no wording change |

No new sound or voice clip was added in 11.130.

## Fonts and engine

| Item | Source | Author | Licence | Changes |
|---|---|---|---|---|
| Fredoka | Google Fonts | Google Fonts / Fredoka authors | SIL OFL 1.1 | none |
| Nunito | Google Fonts | Nunito authors | SIL OFL 1.1 | none |
| DejaVu Sans (HUD symbol fallback only) | dejavu-fonts.github.io | DejaVu authors | Bitstream Vera | none |
| Godot Engine 4.7.2 | godotengine.org | Godot Engine contributors | MIT | none |

## Skills used to build this piece

| Skill | Source | Author | Licence | Use in 11.130 |
|---|---|---|---|---|
| `build-verification` | Freebuff account skill | Freebuff | Freebuff account terms | checklist for the stamped build: source, evidence, bars, boot, performance, seal, notes, faces, credits, reach |
| `handoff-audit` | Freebuff account skill | Freebuff | Freebuff account terms | checked the notes and logs against the files before the stamp |
| Vendored dev skills under `.claude/skills/` (`godot-performance`, `godot-run`, `godot-headless-harness`, `export-pipeline`, `assets-pipeline`, `godot-optimization`, `level-design`, `onboarding-and-teaching`, `game-feel`, `juice-principles`, `juice-scan`, `juice-apply`, `art-craft`, `blender-anim`, `ui-craft`, `fx-craft`, `gamedev-game-testing`, `game-qa`, `save-systems`, `dialogue-systems`, `audio-design`, `game-ui-ux`, `input-systems`, `godot-audio`, `godot-shaders`, `godot-resources`, `godot-ui-control`, `particles-vfx`, `playtest`) | see `ASSET_CREDITS.md` table | see `ASSET_CREDITS.md` table | MIT or Apache-2.0 as listed | not changed; shipped credits table unchanged |

QA probe scripts under `docs/qa/746/scripts/` (pack/export/seal/boot/stills
runners) and the piece probes under `godot/tools/qa/` are project work by the
Freebuff agent and are not part of the exported game (the `tools/` folder is
excluded from the pack by the export preset and the pack allowlist).
