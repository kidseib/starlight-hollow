# Licence audit — free release

Date: 10 December 2026, updated the same day for the font licence files and the
Kokoro decision. Checked on `godot-development`. Scope: the code licence, asset
redistribution and the voice/audio record. This is a paper audit: it reads the
credits files and the tree. It is not legal advice.

**Clear to release, with one accepted risk.** The code has a licence, every
credited asset has one, the three font licences now ship with the game, and the
Apache-2.0 text now ships for the Kokoro clips. The Kokoro voice provenance is
an accepted risk, recorded in section 2 (note 3).

Updated 14 December 2026 (piece 293): `godot/licenses/Apache-2.0.txt` is the
Apache Software Foundation's canonical Apache-2.0 text, fetched from
<https://www.apache.org/licenses/LICENSE-2.0.txt>, 11,358 bytes, SHA-256
`cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30`. Both export
presets name it in `include_filter`, and `godot/ASSET_CREDITS.md` carries the
notice line for the clips. No build was cut.

## 1. Code licence — fixed this pass

- Before: no `LICENSE` file at the repository root, and `README.md` said nothing
  about the terms the code is released under.
- Added `LICENSE`: MIT, copyright 2026 kidseib2.
- Added a short **Licence** section to `README.md`. It names MIT for the code,
  points at `docs/ASSET_CREDITS.md` and `godot/ASSET_CREDITS.md`, and says some
  assets carry their own terms.
- Verdict: **done**.

Two side effects worth knowing:

- Rows in `docs/ASSET_CREDITS.md` that said "same licence as the project" (the
  Meadow path lantern, the village stall and the stall props) had no defined
  licence before this file existed. They now resolve to MIT.
- `.claude/skills/` holds 29 vendored skills. All 29 have a `LICENSE` file on
  disk (checked by listing each directory). Twelve are Apache-2.0 and carry 11
  `NOTICE` files between them; MIT covers the other 17. These are development
  material and are not in the Godot export, but they are committed to the
  repository, so their licences matter to anyone who clones it.

## 2. Asset redistribution

Two files were read: `docs/ASSET_CREDITS.md` (development material and the
project's own props) and `godot/ASSET_CREDITS.md` (what the export carries).
Every row in both was checked against its stated licence. The link column is the
source the credits file records; the vendored skills were checked on disk, the
external assets were checked against the licence named in the credits, not
re-downloaded this pass.

### 2a. Vendored development skills (`docs/ASSET_CREDITS.md`)

29 rows, one per installed skill. Each keeps its upstream licence file, checked
on disk this pass.

| Asset | Author | Licence | Verdict | Link checked |
| --- | --- | --- | --- | --- |
| `godot-performance` | The Glitchless authors | MIT | fine | <https://github.com/glitchless-gg/game-dev-skills> |
| `godot-run`, `godot-headless-harness` | Jakub Hübner | MIT | fine | <https://github.com/hibi/godot-claude-kit> |
| `export-pipeline`, `assets-pipeline`, `godot-optimization`, `particles-vfx` | GodotPrompter Contributors | MIT | fine | <https://github.com/jame581/GodotPrompter> |
| `level-design`, `game-feel`, `save-systems`, `dialogue-systems`, `audio-design`, `game-ui-ux`, `input-systems`, `godot-audio`, `godot-shaders`, `godot-resources`, `godot-ui-control` | Abhishek Barali and contributors | Apache-2.0 | fine | <https://github.com/gamedev-skills/awesome-gamedev-agent-skills> |
| `onboarding-and-teaching` | Arcos Labs | MIT | fine | <https://github.com/rondorkerin/gamestack> |
| `juice-principles`, `juice-scan`, `juice-apply` | Mark Rogers | MIT | fine | <https://github.com/m4bwav/game-juice> |
| `art-craft`, `blender-anim`, `ui-craft`, `fx-craft` | John Shin | MIT | fine | <https://github.com/twglhk/gamedev-agent-skills> |
| `gamedev-game-testing` | sekaikx and contributors | Apache-2.0 | fine (note 1) | <https://github.com/sekaikx/ForgeSkills> |
| `game-qa`, `playtest` | fagemx | MIT | fine | <https://github.com/fagemx/gstack-game> |

Both licences allow redistribution inside an open-source release. Apache-2.0
also requires its `NOTICE` to travel, and it does (11 files).

Note 1: `gamedev-game-testing` ships the Apache-2.0 text with the `[yyyy] [name of
copyright owner]` placeholder still unfilled. The licence is Apache-2.0 either
way; only the attribution line is blank. The author is named in the credits row.

### 2b. Asset rows that ship with the game

| Asset | Author | Licence | Verdict | Link checked |
| --- | --- | --- | --- | --- |
| Quaternius Nature Pack (trees, plants, rocks) | Quaternius | CC0 1.0 | fine | <https://github.com/trebeljahr/quaternius-showcase> |
| Quaternius Animals Pack — Honeybee | Quaternius | CC0 1.0 | fine | <https://github.com/trebeljahr/quaternius-showcase> |
| Fredoka (`godot/assets/fonts/Fredoka.ttf`) | The Fredoka Project, Google Fonts | SIL OFL 1.1 | fine — fixed 10 Dec 2026 (note 2) | <https://fonts.google.com/specimen/Fredoka> |
| Nunito (`godot/assets/fonts/Nunito.ttf`) | The Nunito Project, Google Fonts | SIL OFL 1.1 | fine — fixed 10 Dec 2026 (note 2) | <https://fonts.google.com/specimen/Nunito> |
| DejaVu Sans (`godot/assets/fonts/DejaVuSans.ttf`) | DejaVu authors, Bitstream Vera derived | Bitstream Vera Fonts licence | fine — fixed 10 Dec 2026 (note 2) | <https://dejavu-fonts.github.io/> |
| Kokoro-82M voice clips (`godot/assets/adventure_voice/`, `godot/assets/voice/`) | Hexgrad | Apache-2.0 | accepted 10 Dec 2026 (note 3) | <https://huggingface.co/hexgrad/Kokoro-82M> |
| Godot Engine 4.7.2 | Godot contributors | MIT | fine | <https://godotengine.org/license> |
| Hero child body, piece 448: `godot/assets/models/player.glb` — reshaped and recoloured from KayKit Adventurers 2.0 (FREE) `Rogue.glb` + `rogue_texture.png`; pack skeleton, weights and textures replaced, 22-bone game rig and 18 clips kept; edits logged in `godot/ASSET_CREDITS.md` | Kay Lousberg (base, <https://www.kaylousberg.com/>) and Starlight Hollow project (edits, rig, clips, added pieces) | Base CC0 1.0 (<http://creativecommons.org/publicdomain/zero/1.0/>); output project-owned, MIT | fine — CC0 needs no attribution; credit logged | <https://kaylousberg.itch.io/kaykit-adventurers>, pack `License.txt` |
| Project-generated models, textures, glyphs, code props and screenshots (the `11.15`, `11.16`, W-09, pond bridge, lantern, stall and quest rows in both credits files) | Starlight Hollow project | project-owned, now MIT | fine | `godot/ASSET_CREDITS.md`, `tools/blender/` |
| Project-generated world-read pass, piece 346 (market lane, cloth skirts/fringe, produce trays/baskets, bell body, arch sign frame layers, lantern column) | Starlight Hollow project (kidseib2) | project-owned, MIT | fine | `godot/ASSET_CREDITS.md`, `godot/world/meadow_world.gd`, `godot/world/adventure/island_runtime.gd`, `godot/world/adventure/starlight_lantern.gd` |
| Project-generated bridge crossing pass, piece 347 (open balustrade, thresholds, dark soffit, light keystone over the existing stone arch ring, four lantern posts, near-bank threshold flags, taller far gate crest) | Starlight Hollow project (kidseib2) | project-owned, MIT | fine | `godot/ASSET_CREDITS.md`, `godot/assets/models/meadow-pond-bridge.glb`, `tools/blender/build_pond_bridge.py`, `godot/world/meadow_world.gd` |
| Project-generated Grove read pass, piece 351 (storybook-and-quill shrine on a mossy dais, violet storycap family, deep-green re-tone of the 18 Grove edge stones, Grove-only removal of repeated tiny mushroom and petal scatter) | Starlight Hollow project (kidseib2) | project-owned, MIT | fine | `godot/ASSET_CREDITS.md`, `godot/assets/models/grove-storybook-shrine.glb`, `godot/assets/models/grove-storycap.glb`, `tools/blender/build_grove_shrine.py`, `godot/world/adventure/island_runtime.gd`, `godot/world/storybook_scenery.gd` |
| Project-generated Cove read pass, piece 356 (sea ring with shallow-water colour bands, low rock shelves and sea rocks, strand line of driftwood, weed and shells, rowboat, net poles and jetty) | Starlight Hollow project (kidseib2) | project-owned, MIT | fine | `godot/ASSET_CREDITS.md`, `godot/assets/models/cove-sea.glb`, `godot/assets/models/cove-rock-shelf.glb`, `godot/assets/models/cove-sea-rock.glb`, `godot/assets/models/cove-driftwood.glb`, `godot/assets/models/cove-weed.glb`, `godot/assets/models/cove-shell.glb`, `godot/assets/models/cove-jetty.glb`, `godot/assets/models/cove-rowboat.glb`, `godot/assets/models/cove-net-pole.glb`, `tools/blender/build_cove_coast.py`, `godot/world/cove_sea.gdshader`, `godot/world/adventure/island_runtime.gd` |
| Project-generated Words read pass, piece 362 (storybook theatre arch framing the existing stage, Words-only bunting family of 6 poles with 75 rope segments and 68 flags, round vertex-colour song pebbles replacing the shared pale cube kerb) | Starlight Hollow project (kidseib2) | project-owned, MIT | fine | `godot/ASSET_CREDITS.md`, `godot/assets/models/words-storysong-arch.glb`, `tools/blender/build_words_theatre.py`, `godot/world/adventure/island_runtime.gd` |
| Project-generated Peaks read pass, piece 364 (twin snow-capped slate summit crown with gold pattern diamonds and pink veins framing the existing pattern spire; Peaks-only family of 16 star-crystal clusters in one MultiMesh; shared pale cube kerb removed) | Starlight Hollow project (kidseib2) | project-owned, MIT | fine | `godot/ASSET_CREDITS.md`, `godot/assets/models/peaks-summit-crown.glb`, `godot/assets/models/peaks-star-crystal.glb`, `tools/blender/build_peaks_summit.py`, `godot/world/adventure/island_runtime.gd` |
| Project-generated Falls read pass, piece 366, fixed piece 368: `falls-twin-cascade.glb` 167,212 B, 1,952 tris, SHA-256 `466c98307cae97bbde58e387544179596f6d2a3032b71fe242737bea61fdc4d0` (366 file was `9ffa04eb93b1d72b9eed1d3c4f06b0a1631e747b1533595d56a4e3b90b9453fa`); `falls-spray-plume.glb` 42,788 B, 454 tris, SHA-256 `aadac285be189d7ee9b9f1d3f7154fa60622bb5ca7f766e50804eb42e5780efd` (366 file was `40a9b6e265b5be7c783c0fe9a1c66095a67df40ebd0cfbf3d1e7acee8db5c334`; same geometry, only index order differed on rebuild); builder `tools/blender/build_falls_cascade.py` 19,739 B, SHA-256 `5e5fd32940ecbde7dc5b010d0564480793c89c477e5002acf1430677dc04df15` (366 builder was 15,956 B, `17a4981a01cefea6ba18b7629ede6b8e9c63fa2da0ff4eb7016e499e518fb139`); twin waterfall gateway with slate cliffs, high stone bridge, brass trough, two water ribbons, foam pools and gold tally diamonds framing the existing counting wheel; Falls-only family of 16 spray plumes in one MultiMesh; shared pale cube kerb removed; 368 pulled the east pool/foam/spray clear of the bowed east trail and wheel base, kept the Last Drop clear, moved the west plume spot to (-12.0, 21.6), and corrected the builder docstring | Starlight Hollow project (kidseib2) | project-owned, MIT, <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE> | fine | `godot/ASSET_CREDITS.md`, `docs/qa/368-falls-fix.md`, `godot/assets/models/falls-twin-cascade.glb`, `godot/assets/models/falls-spray-plume.glb`, `tools/blender/build_falls_cascade.py`, `godot/world/adventure/island_runtime.gd` |
| Project-generated Meadow hub read pass, piece 370: `meadow-sun-gate.glb` 115,588 B, 1,440 tris, SHA-256 `9323f7e1942a3bfe4a8fda5b285c17c5b53c3789b2153f6fcd19a08c8750981e`; `meadow-sun-daisy.glb` 30,044 B, 344 tris, SHA-256 `59106f00241ac5b41cd541a0d27bdea374afbb61bae6078cc4cecae6cef6ef3e`; builder `tools/blender/build_meadow_sun_gate.py` 14,529 B, SHA-256 `a52aa7017ea478a214e8a5909c9325e1af75b447eec176450e3bc6de9f29e2b2`; Sun Gate on the Meadow hub main walk at (0.55, -0.8523, 14.2), scale 1.0, framing the existing Star Tree with slim pale stone pillars, slate bands/rings, teal and gold medallions, pale beam, teal banners and a gold sun crest; Meadow-only family of 16 sun daisies in one MultiMesh (RNG seed 0x3701) off the lanes and outside every pad bed; no collider, shadow, light, script or ZapTarget added; no existing hub piece moved | Starlight Hollow project (kidseib2) | project-owned, MIT, <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE> | fine | `godot/ASSET_CREDITS.md`, `docs/qa/370-meadow-look.md`, `godot/assets/models/meadow-sun-gate.glb`, `godot/assets/models/meadow-sun-daisy.glb`, `tools/blender/build_meadow_sun_gate.py`, `godot/world/meadow_world.gd` |
| Project-generated Market look pass, piece 372: `market-lantern-spire.glb` 177,844 B, 2,068 tris, SHA-256 `947afdde81f96d9a27185cd1035743d36d20eaeecf2b719b08eaa8d0bd1f3c59`; `market-spice-jar.glb` 41,904 B, 520 tris, SHA-256 `2fc251adfd8a8971103948c41769e8f11d0f2fe58e0941543ef9108d2459bdaf`; builder `tools/blender/build_market_lantern.py` 17,365 B, SHA-256 `6c6b46b61e1cbe2fc7861e85df2ec316463f764444e1ef33eda4de2a55beb7c2`; Market Lantern Spire on the worked-earth aisle entry shoulder at (5.05, -0.5010, 0.25), scale 1.0, with pale stone base/shaft, teal lantern house, gold faceted lantern, teal/cream/teal pyramidal roof, teal banners and gold star medallion; Market-only family of 16 spice jars in one MultiMesh (RNG seed 0x3721) off the lanes and outside every pad bed; no collider, shadow, light, script or ZapTarget added; no existing Market piece moved; spire rebuild differs in bytes/index order, jar rebuild byte-identical | Starlight Hollow project (kidseib2) | project-owned, MIT, <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE> | fine | `godot/ASSET_CREDITS.md`, `docs/qa/372-market-look.md`, `godot/assets/models/market-lantern-spire.glb`, `godot/assets/models/market-spice-jar.glb`, `tools/blender/build_market_lantern.py`, `godot/world/meadow_world.gd` |
| Project-generated Pond bridge look pass, piece 374: `pond-moon-lily.glb` 92,168 B, 980 tris, 2,124 verts, SHA-256 `7f01334e887419503e864f7473b82d3f4d39e490e9c07847319ba570a4cef8e5`; builder `tools/blender/build_pond_lily.py` 9,266 B, SHA-256 `1445219c98096ffa06136da8770dc7502e2234e9655e7f92ea4eb18c1e89d21a`; one Pond-only family `PondMoonLilies`, 14 floating golden moon-lilies in one MultiMesh (RNG seed 0x3741, yaw then Y scale 0.92–1.08) on the pond water north-west of the bridge at y -1.690 (water top), clear of the real bowed PATHS centreline (min 2.997 m), bridge body bounds (0.617 m), colliders (0 collider hits, nearest 0.395 m), pad beds (16.784 m), pickups (3.117 m), finds (26.113 m), portals (20.242 m) and the BridgeLantern ZapTarget box (0.596 m); no new landmark added (the existing bridge and far gate already read well), no existing Pond node moved, no collider/shadow/light/script/ZapTarget added, shared Pond dress untouched; GLB rebuild differs in bytes/index order only (no byte-identical claim) | Starlight Hollow project (kidseib2) | project-owned, MIT, <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE> | fine | `godot/ASSET_CREDITS.md`, `docs/qa/374-pond-look.md`, `godot/assets/models/pond-moon-lily.glb`, `tools/blender/build_pond_lily.py`, `godot/world/meadow_world.gd` |
| Project-generated Far gate look pass, piece 376: `far-gate-waystar.glb` 45,268 B, 520 tris, 1,020 verts, 1 surface, SHA-256 `6510287540f274a5e320d8779d9eeb057e31119d088e7f7df99fafbeafa5793f`; builder `tools/blender/build_far_gate_waystar.py` 9,548 B, SHA-256 `2ee2ce4a1d20a21027753071ae9bfbe821ecd64d41cc57f52931a07b092c99f1`; one Far-gate-only family `FarGateWaystars`, 10 star-topped way-marker posts in one MultiMesh (RNG seed 0x3761, yaw then Y scale 0.94–1.06) on the shoulders of the far-bank path beyond the gate, origin `height_at - 0.015`, bottom vertex gap -0.0894..-0.0619 m; real bowed PATHS all-vertex min 1.494 m (0/10,200 under 1.25), 0–3 m band min 1.508 m; gateway corridor nearest across 1.403 m (0 inside); gate post feet 3.116 m; 230 colliders 0 inside nearest 1.081 m; pad bed 18.722 m; pickup 2D 1.316 m / 3D 1.789 m; find 34.511 m; portal 13.132 m; ZoneLantern box 2.390 m; puff box 1.489 m; bridge lamp 4.565 m; spacing 1.193 m; no new landmark added (existing far gate already reads well), existing Far gate pieces and shared dress untouched, no collider/shadow/light/script/ZapTarget added; two own clean rebuilds byte-identical to the shipped GLB | Starlight Hollow project (kidseib2) | project-owned, MIT, <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE> | fine | `godot/ASSET_CREDITS.md`, `docs/qa/376-far-gate-look.md`, `godot/assets/models/far-gate-waystar.glb`, `tools/blender/build_far_gate_waystar.py`, `godot/world/meadow_world.gd` |

Note 2: all three font licences allow redistribution in a free game, so no asset
needed to be swapped. What was wrong is that none of the three licence texts
travelled with the font. OFL 1.1 requires the copyright notice and the licence
to ship with the font, and Bitstream Vera requires its notice to travel too.
Fixed on 10 December 2026:

- `godot/assets/fonts/OFL-Fredoka.txt` — the full OFL 1.1 text with the Fredoka
  copyright line, downloaded from the Google Fonts repository.
- `godot/assets/fonts/OFL-Nunito.txt` — the same, with the Nunito copyright
  line.
- `godot/assets/fonts/LICENSE-DejaVu.txt` — the DejaVu licence, which carries the
  Bitstream Vera text, the Arev notice and the DejaVu public-domain statement.
- Both presets in `godot/export_presets.cfg` now name those three files in
  `include_filter`, so the Windows and Android builds carry them. The filter
  exports them inside the embedded pack, not as loose files beside the EXE.

`godot/ASSET_CREDITS.md` is still not in the export, because the export writes
only recognised resources plus the files listed in `include_filter`. One thing
worth knowing: `DejaVuSans.ttf` is **5,252 bytes**, so it is a subset, not the
stock font. The licence allows a modified copy, and the added name contains
neither "Bitstream" nor "Vera", so the reserved-name rule is met.

Note 3: the model and its weights are Apache-2.0 and the game ships the clips,
not the model, so the licence on the row is clear. What is not clear is
provenance. The model card says the training set is "a few hundred hours" and
includes CC BY audio (Koniwa, CC BY 3.0; SIWIS, CC BY 4.0) and synthetic audio
from closed TTS systems, and it does not say which voice used which source. The
game uses `af_sky` and `af_heart`. This was raised upstream without a
voice-by-voice answer (<https://github.com/hexgrad/kokoro/issues/376>).

### Kokoro decision — accepted, 10 December 2026

kidseib2 accepted the Kokoro clips on 10 December 2026. The weights are
Apache-2.0, and the game ships the generated clips rather than the model, so the
licence side is clear and no clip has to be re-baked. The per-voice training
audio is not published upstream, so this is an accepted risk and not a proven
clean chain from recording to clip. Nothing in the audit contradicts it, and no
further check is planned.

## 3. Voice and audio (`docs/VOICE.md`)

Every spoken line in the specification is baked with Kokoro-82M by
`scripts/bake-godot-voice.mjs` and listed in `godot/tools/voice/manifest.json`.
No recording from a person, a sample pack or a music library is credited
anywhere in the tree, and the music is generated in `adventure_sound.gd` from
project note data, so it is project work.

| Line or sound | Where | Licence on its own row | Verdict |
| --- | --- | --- | --- |
| `secret-ledge-4b7e2a19` (af_sky) | `docs/VOICE.md`, "The ledge line" | none; covered by the Kokoro row | accepted (note 3) |
| `meadow-return-ask`, `meadow-return-hint`, `meadow-return-lit` (af_sky) | `docs/VOICE.md`, 11.22 pass | none; covered by the Kokoro row | accepted (note 3) |
| `secret-crate-2f9a1c40`, `return-meadow-3d1f8a55` (af_sky) | `docs/VOICE.md`, 11.24 pass | none; covered by the Kokoro row | accepted (note 3) |
| `secret-arch-6b3d7e21`, `secret-post-9c4e5a12`, `return-grove-7e2b4c11`, `return-words-5a9f2d33` (af_sky) | `docs/VOICE.md`, 11.24 pass | none; covered by the Kokoro row | accepted (note 3) |
| Four character-beat clips (`story-grove-bramble-nap` and repeats) (Kokoro) | `godot/ASSET_CREDITS.md`, 11.16 | stated: Apache-2.0 pipeline, may be redistributed | accepted (note 3) |
| `chapter92-*` to `chapter95-*` and the nineteen Hollow lines (af_heart) | `godot/ASSET_CREDITS.md` | stated: Apache-2.0, with model revision | accepted (note 3) |
| Music and sound effects | `world/adventure/adventure_sound.gd` | project-authored note data | fine |
| Runtime text-to-speech fallback | `src/engine/voice.js`, Android plugin | the device's own voice, nothing shipped | fine |

No line or sound was found that comes from a source which forbids
redistribution. The Kokoro provenance in note 3 is an accepted risk, and it
applies to every Kokoro clip.

Text fix to make while you are here: the `Status:` line at the top of
`docs/VOICE.md` is corrupted. A clip byte count and three captions are spliced
into the middle of the sentence, and the three return captions appear again
further down the file. Nothing in that file is wrong about licences because of
it, but the line should be repaired before release.

## Status of the three decisions

1. Font licence text — **done** on 10 December 2026. Three files sit next to the
   fonts and both export presets include them.
2. Kokoro voices — **accepted** on 10 December 2026, as an accepted risk. See
   note 3.
3. Nothing needed to be swapped: no credited asset is non-commercial-only or
   forbidden from redistribution.

Still open, and not blocking: the licence text travels inside the embedded pack,
not as a loose file beside the EXE, and `godot/ASSET_CREDITS.md` still does not
reach the player. A copy step in `godot/tools/qa/windows/build.ps1` would put
both beside the EXE.

Re-check this file before the first public build. A new asset row, a new voice
or a font change needs a new row here.

Updated 19 December 2026 (piece 448): the explorer body `godot/assets/models/player.glb`
is now built from the CC0 KayKit Adventurers 2.0 (FREE) `Rogue` base and reshaped
and recoloured by `godot/tools/build_player_448.py`; the base pack is CC0 1.0 and
the output stays project-owned (MIT). Base author, licence link, source pack path
and every edit are logged in `godot/ASSET_CREDITS.md`; no pack file other than
the edited, reshaped result ships, and no third-party reference image is used.

Updated 19 December 2026 (piece 450): the two held hero props are rebuilt from
CC0 bases and reshaped by `godot/tools/build_hero_tools_450.py`. `blaster.glb`
uses KayKit Adventurers 2.0 (FREE) `mug_empty.gltf` and `smokebomb.gltf` (Kay
Lousberg, CC0 1.0); `leafwhisk.glb` uses Quaternius Stylized Nature MegaKit
`Mushroom_Common.gltf` and `Fern_1.gltf` (Quaternius, CC0 1.0 Universal). Both
outputs stay project-owned (MIT); the pack files are not committed and the
models do not ship as they come. Sources, authors, licence links and every edit
are logged in `godot/ASSET_CREDITS.md`; the new 512x512 atlases
(`blaster_450_atlas.png`, `leafwhisk_450_atlas.png`) are project-painted and
extracted from the GLBs. Same pass removed the deleted
`peaks-summit-crown.glb` (piece 445) from the tree, its two pack-allowlist
lines and its credit bullet, retired `godot/tools/build_grove_storybook.py`,
and removed the stale `qa_player_body_still.gd` probe (replaced by
`qa_448_child_model` / `qa_448_views`); no third-party reference image is used.

Updated 19 December 2026 (piece 453): the Mossy Puff friend
`godot/assets/models/mossy_alpha10.glb` is rebuilt from Quaternius Stylized
Nature MegaKit pieces (`Mushroom_Common`, `Plant_7`, `Bush_Common_Flowers`;
Quaternius, CC0 1.0 Universal) by `godot/tools/build_mossy_453.py` into one
painted-atlas mesh; the output stays project-owned (MIT), the pack files are
not committed, and the new 256x256 `mossy_alpha10_atlas.png` is project-painted
and extracted from the GLB. The old hidden `mossy_alpha8.glb` and
`tools/build_mossy.py` are removed with their allowlist and credit lines. Base,
author, licence link and every edit are logged in `godot/ASSET_CREDITS.md`.

Updated 19 December 2026 (piece 454): the eight Letterleaf Grove and
Pebblecount Cove zone Puffs (`godot/assets/models/grove-friends.glb` and
`godot/assets/models/cove-friends.glb`) are rebuilt as one-mesh, one-material,
one-128x128-atlas models from Quaternius Stylized Nature MegaKit
(`Flower_4_Single`, `Fern_1`, `Petal_1`, `Petal_3`, `Petal_4`, `Plant_7`,
`Bush_Common`, `Pebble_Round_1`, `Pebble_Round_2`, `Pebble_Round_3`,
`Pebble_Square_1`, `Mushroom_Laetiporus`; Quaternius, CC0 1.0 Universal),
KayKit Forest Nature Pack 1.0 FREE (`Tree_Bare_1_A_Color1`; Kay Lousberg,
CC0 1.0) and KayKit Adventurers Character Pack 2.0 FREE (`shield_round`,
`smokebomb`; Kay Lousberg, CC0 1.0) by `godot/tools/puffs_454_lib.py`,
`godot/tools/build_grove_puffs_454.py` and `godot/tools/build_cove_puffs_454.py`.
The outputs stay project-owned (MIT), the pack files are not committed and no
pack mesh ships as it comes. The eight extracted 128x128 atlases
(`*-friends_<Name>.png`) are project-painted. Base, author, licence links,
source paths and every edit are logged in `godot/ASSET_CREDITS.md`.

Updated 19 December 2026 (piece 456): the six Tallybrook Falls and Pattern
Peaks zone Puffs (`godot/assets/models/falls-friends.glb` and
`godot/assets/models/peaks-friends.glb`) are rebuilt as one-mesh,
one-material, one-128x128-atlas models from Quaternius Stylized Nature MegaKit
(`Plant_1`, `Pebble_Round_1`, `Pebble_Round_4`, `Pebble_Square_2`, `Clover_1`,
`Pine_1`, `Petal_5`, `Flower_3_Single`; Quaternius, CC0 1.0 Universal) by
`godot/tools/build_falls_puffs_456.py` and
`godot/tools/build_peaks_puffs_456.py` on the shared
`godot/tools/puffs_454_lib.py`. No KayKit pack piece is used in this build.
The outputs stay project-owned (MIT), the pack files are not committed and no
pack mesh ships as it comes. The six extracted 128x128 atlases
(`falls-friends_<Name>.png`, `peaks-friends_<Name>.png`) are project-painted.
Base, author, licence links, source paths and every edit are logged in
`godot/ASSET_CREDITS.md`.

Updated 19 December 2026 (piece 460): the last six zone friends
(`godot/assets/models/meadow-friends.glb`, `words-friends.glb` and
`hollow-friends.glb`) are rebuilt as one-mesh, one-material,
one-128x128-atlas models from Quaternius Stylized Nature MegaKit (`Petal_2`,
`Mushroom_Common`, `Clover_2`, `Petal_1`, `Plant_1_Big`; Quaternius, CC0 1.0
Universal) and KayKit Adventurers Character Pack 2.0 FREE (`spellbook_open`;
Kay Lousberg, CC0 1.0) by `godot/tools/build_meadow_puffs_460.py`,
`godot/tools/build_words_puffs_460.py` and
`godot/tools/build_hollow_puffs_460.py` on the shared
`godot/tools/puffs_454_lib.py`. The outputs stay project-owned (MIT), the pack
files are not committed and no pack mesh ships as it comes. The six extracted
128x128 atlases (`meadow-friends_<Name>.png`, `words-friends_<Name>.png`,
`hollow-friends_<Name>.png`) are project-painted. Base, author, licence links,
source paths and every edit are logged in `godot/ASSET_CREDITS.md`. The same
pass corrects the `godot/ASSET_CREDITS.md` piece 456 builder byte sizes to
6,131 B and 5,408 B and records the piece 460 allowlist at 2,240 entries.
