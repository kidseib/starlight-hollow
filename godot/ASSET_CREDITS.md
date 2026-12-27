# Starlight Hollow — asset credits

Alpha 7 ships the following third-party assets and tools. Project-generated
work is listed separately so a parent, teacher or distributor can audit the
build without opening the source tree.

## Project-generated W-09 set pieces

- `assets/models/lantern-moon-observatory.glb` — original project work, Blender
  4.5.3, 7 joined material surfaces, 5,500 triangles, 399,872 bytes, SHA-256
  `aa8b4b5f33e7a2de001e562d61099b649de70bf7a9a1967ede2f96874ec88f6c`.
  (462 moved the MoonButtress back 4 mm to clear the MoonRing plane.)
- `assets/models/island-arch.glb` — original project work, Blender 4.5.3, 6
  joined material surfaces, 3,040 triangles, 224,768 bytes, SHA-256
  `2c34323f319b4ac8dd66d9d7b21eff16a7da7feae2e27a8b1af1460715b1bf7a`.
  (462 alternated the voussoir depth 4 mm, lifted the moss shelves 4 mm, the
  keystone 6 mm and the lamp chains 4 mm to clear coplanar faces.)
- Source: `tools/blender/build_w09_setpieces.py`, SHA-256
  `6f14387eb6d207602ee3a73105677e988d0401fbdc125e48f777020c706ceff2`.
- No third-party mesh, texture or reference image is included.

## Project-generated Hollow chapter lessons

- Lantern Hollow's four station lessons (`hollow-lantern-pattern`,
  `hollow-wish-count`, `hollow-moon-word`, `hollow-lantern-count`) and two
  staged puzzles (`hollow-bell-sequence`, `hollow-moth-word`) are built from
  the project's own `LessonStation` scenery primitives (columns, rings, orbs,
  glyph pictures and step stones). No third-party mesh, texture or reference
  image is included. The Hollow starwell (`hollow-starwell`) uses an authored
  code shape (a stone well), not the existing treasure vocabulary. The two
  Paper Boat finds (`words-paper-boat`, `hollow-paper-boat`) were rebuilt as
  the authored GLB in the piece 470 section below. The moon landmark's new
  wonder line is code-owned, not a new model.
- Voice: nineteen new Hollow station/puzzle/find/wonder lines are baked
  locally with Kokoro-82M; see `docs/VOICE.md` and the
  Kokoro credit below. They ship as audio assets, not as a linked engine.

## Project-generated Moss keeper presence (piece 474)

- `assets/models/moss-keeper.glb` — original project work, Blender 4.5.3, built
  from `tools/build_moss_keeper.py` (10,772 bytes, SHA-256
  `4b823e6dd19c203ab8c55b8b3113ff901fba9d54ad860c18dc160826e82179d2`). No CC0
  pack piece is used; no third-party mesh, texture or reference image is
  included. It may be redistributed with the release (MIT, copyright 2026
  kidseib2).
- One root `MossKeeper` with one mesh `Body`, 1 surface, 1 material
  (`MossKeeper atlas`), one 128x128 atlas, 2,470 triangles / 1,430 Blender
  source vertices (1,423 GLB position vertices); whole GLB: 2 nodes, 1 mesh, 1
  primitive, 1 material, 1 image, 0 animations, 0 skins, 0 cameras, 0 lights;
  63,240 bytes; SHA-256
  `54c3440c60c93924b8c7a17b923994f9fd8ae137bfaf6a40013b491f4b23312d`.
- Atlas extracted by Godot on import: `assets/models/moss-keeper_MossKeeper.png`
  (1,450 bytes, SHA-256
  `0d6a3eeb647dd5727e5d6b3a2f100d31207930b482c1c969e6759a4c7dab492d`).
- Modelled parts (one mesh): a 1.15 m tall moss-cloaked lantern-keeper sprite,
  origin at the feet, front +Z, 0.75 x 0.69 m footprint: bell skirt and torso
  in moss greens with eight ragged hem leaves and six shoulder moss scales, a
  cream front robe panel with a gold sun-star and five rays, a pale head with
  a brighter cream face plate, two long moss strands with gold end beads, an
  open teal leaf hood with a drooping return tip and gold bead, a gold face
  rim and a gold brow star; two large ink eyes with cream whites and glints,
  gentle brows, rosy cheeks and a soft smile; two moss sleeves and cream
  mitten hands holding a small warm paper lantern at the chest (bright painted
  atlas glass, gold cap, base, rings, ribs and star cut-out); two moss feet
  with gold toes. No Light3D is added (the lantern is paint only).
- Presence (piece 474, extended in piece 476): a visual child named
  `MossKeeper` of the `ZoneLantern` in Meadow, Grove and Hollow, placed beside
  the lantern on the far side from the worn trail and facing the arrival
  (`world/adventure/island_runtime.gd` `_add_zone_lantern`, `MOSS_KEEPER_SPOTS`).
  `world/adventure/zone_lantern.gd` `tick()` gives each one a slow side sway
  (0.035 rad at 1.15 rad/s) and a small breath rise (0.012 m at 1.8 rad/s),
  both held still under reduced motion. Visual only: no collider, ZapTarget,
  prompt, glyph target, save key, voice trigger or light; every Moss clip id,
  caption and speaker is unchanged. Piece 476 did not change any model file:
  `moss-keeper.glb` and its extracted atlas keep the hash, tri count and
  import rows recorded above; only the runtime placement and zone list
  changed (numbers in `docs/qa/476-keeper-placement.md`).

## Project-generated Paper Boat finds (piece 470)

- `assets/models/paper-boat.glb` — original project work, Blender 4.5.3, built
  from `tools/build_paper_boat.py` (11,487 bytes, SHA-256
  `70c8d51bf12cb84e760a0512c35edfeb4533132e17a0a2ec328f3866b94e306a`). No CC0
  pack piece is used; no third-party mesh, texture or reference image is
  included. It may be redistributed with the release (MIT, copyright 2026
  kidseib2).
- Two roots of the same shape: `PaperBoat` (the ordinary Words find,
  `words-paper-boat`) and `MoonPaperBoat` (the moonlit Hollow find,
  `hollow-paper-boat`, cooler paper tones with a soft pale rim). Each root:
  one mesh `Body`, 1 surface, 1 material (`PaperBoat atlas` /
  `MoonPaperBoat atlas`), one 128x128 atlas, 1,618 triangles / 1,567 Blender
  source vertices (3,236 triangles for both roots). Whole GLB: 4 nodes, 2
  meshes, 2 primitives, 2 materials, 2 images, 8,124 GLB position vertices, 0
  animations, 0 skins, 0 cameras, 0 lights; 274,936 bytes; SHA-256
  `e5caea44e26a2bd0c504a866855e91b6de7ad013534e439141ddc75e0959143d`.
- Atlases extracted by Godot on import: `assets/models/paper-boat_PaperBoat.png`
  (1,401 bytes, SHA-256 `20c5e0735b393c0d72cd838167eb85ce9486de65de3945c1ddc43db04a506535`)
  and `assets/models/paper-boat_MoonPaperBoat.png` (1,388 bytes, SHA-256
  `e4fe03ce6080a9de3960545ad05db5c02e3781cc2e304d8c1ba897b75eb373a0`).
- Modelled parts (one body mesh per root): folded paper hull with pointed bow
  and stern, rolled pale gunwale, keel and chine crease tubes, V-folded
  triangle sail with a pale centre ridge and edge crease, three ink wish
  strokes and one gold wish star, short mast stub with a gold bead, a side arm
  and a small hanging lantern (gold frame, bright glass). No Light3D is added
  and no collider is added; the find keeps its existing proximity pickup, root
  position, spin and save key.
- Replaces the 5 runtime primitives (3 boxes, 1 mast column, 1 PrismMesh sail;
  3 materials) that `world/adventure/island_runtime.gd` `_add_discovery` built
  for both finds before piece 470.

## Third-party assets

### Quaternius Nature Pack

- Used for: trees, shrubs, plants, flowers, rocks and logs in the meadow and
  island scenes.
- Source: <https://github.com/trebeljahr/quaternius-showcase>
- License: CC0 1.0 Universal (public domain dedication).
- Files live in `godot/assets/nature/`; see that folder's `README.md`.

### Quaternius Animals Pack — Honeybee

- Used for: the reference/fallback honeybee model; Honey's playable character is
  built procedurally in `godot/world/honey.gd`.
- Source: <https://github.com/trebeljahr/quaternius-showcase>
- License: CC0 1.0 Universal.
- Files live in `godot/assets/characters/`; see that folder's `README.md`.

### Fonts

- **Fredoka** — SIL Open Font License 1.1. Google Fonts; the web project uses
  `@fontsource-variable/fredoka` and the native build bundles
  `godot/assets/fonts/Fredoka.ttf`.
- **Nunito** — SIL Open Font License 1.1. Google Fonts; bundled as
  `godot/assets/fonts/Nunito.ttf`.
- **DejaVu Sans** — Bitstream Vera Fonts license (free to use, modify and
  redistribute, with the reserved font name). Bundled as
  `godot/assets/fonts/DejaVuSans.ttf` and used only as the HUD symbol fallback
  for arrows, hearts and controller glyphs that Fredoka/Nunito do not contain.
  Source: <https://dejavu-fonts.github.io/>.
- Fredoka and Nunito ship under the SIL Open Font License 1.1
  (`licenses/OFL-Fredoka.txt`, `licenses/OFL-Nunito.txt`); DejaVu Sans ships
  under the Bitstream Vera licence (`licenses/LICENSE-DejaVu.txt`). None of the
  three is relicensed by this project.
  Checked against this pack in piece 180: each licence file's header names the
  same family as its font, and the three families are the only fonts under
  `godot/assets/fonts/`.

### Voice synthesis

- **Kokoro-82M v1.0** — Apache License 2.0. Author: Hexgrad. Source:
  <https://huggingface.co/hexgrad/Kokoro-82M>. Used to bake the authored voice
  clips in `godot/assets/adventure_voice/` and `godot/assets/voice/`.
- The clips are project dialogue; the model is not shipped as a runtime
  dependency and the game makes no network calls.
- The `chapter92-*`, `chapter93-*`, `chapter94-*`, and `chapter95-*` clips use the `af_heart` voice, Kokoro-82M v1.0 ONNX
  revision `1939ad2a8e416c0acfeecc08a694d14ef25f2231`, q8 CPU, encoded with
  FFmpeg as Ogg Vorbis. Regional lines are in `world/adventure/quests.json` and finale lines are in `world/adventure/content.json`.

#### Kokoro-82M clips — notice

- **What they are:** 853 synthetic speech clips, Ogg Vorbis, mono 48 kHz, in
  `godot/assets/adventure_voice/`. They are the game's spoken lines. The model
  is not shipped and the game makes no network call at run time.
- **Where they came from:** Kokoro-82M by Hexgrad,
  <https://huggingface.co/hexgrad/Kokoro-82M>, through its ONNX build
  <https://huggingface.co/onnx-community/Kokoro-82M-v1.0-ONNX> revision
  `1939ad2a8e416c0acfeecc08a694d14ef25f2231`, run q8 on CPU by `kokoro-js`
  1.2.1 from `scripts/bake-godot-voice.mjs`, offline.
- **Licence:** Apache License 2.0. The full text ships with the game at
  `licenses/Apache-2.0.txt`.
- **Quoted as written:** the Kokoro-82M model card reads "**Kokoro** is an
  open-weight TTS model with 82 million parameters." and its licence metadata is
  `license: apache-2.0`; the ONNX card records `base_model:` —
  `- hexgrad/Kokoro-82M`.
- **Our changes to the audio:** the model returns 24 kHz audio, and the bake
  script resamples it to 48 kHz mono and encodes it to Ogg Vorbis
  (`libvorbis -q:a 4`). It does not trim, splice or re-order a clip, and no word
  is added or removed.

### Licence texts shipped with the game

Every licence text the credits name ships as a plain file in `licenses/` beside
the EXE (and inside the embedded pack). The build script copies the whole
folder verbatim and `SHA256SUMS` covers each file.

| File beside the EXE | Licence | Covers | Source URL | SHA-256 |
|---|---|---|---|---|
| `licenses/OFL-Fredoka.txt` | SIL Open Font License 1.1 | Fredoka | <https://raw.githubusercontent.com/google/fonts/main/ofl/fredoka/OFL.txt> | `5c9e7eee5c6b25f4b05b8d53b2e470ea4962f9ced742d044a98f7d95d1375bab` |
| `licenses/OFL-Nunito.txt` | SIL Open Font License 1.1 | Nunito | <https://raw.githubusercontent.com/google/fonts/main/ofl/nunito/OFL.txt> | `580df76c95a1ec5ab878ceb25bb3d85c6a076804e9c970c8c6972aea775fdf65` |
| `licenses/LICENSE-DejaVu.txt` | Bitstream Vera Fonts licence | DejaVu Sans | <https://raw.githubusercontent.com/dejavu-fonts/dejavu-fonts/master/LICENSE> | `7a083b136e64d064794c3419751e5c7dd10d2f64c108fe5ba161eae5e5958a93` |
| `licenses/Apache-2.0.txt` | Apache License 2.0 | Kokoro-82M voice clips | <https://www.apache.org/licenses/LICENSE-2.0.txt> | `cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30` |
| `licenses/MIT-Godot.txt` | MIT License | Godot Engine 4.7.2 | <https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/LICENSE.txt> | `b0435e3b3e4e55238f05f4b306f30524a1b2e20147810d436eaa554fa6855c80` |
| `licenses/MIT-StarlightHollow.txt` | MIT License | project-generated work | <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE> | `87692dba6485fd435a66809f7c032484f45b477433d191e8d8a661c266a773a9` |
| `licenses/CC0-1.0.txt` | CC0 1.0 Universal | Quaternius Nature Pack and Animals Pack | <https://creativecommons.org/publicdomain/zero/1.0/legalcode.txt> | `a2010f343487d3f7618affe54f789f5487602331c0a8d03f49e9a7c547cf0499` |

The three font texts (4,388 / 4,385 / 8,816 bytes) were fetched on 15 December
2026 from the URLs above and are byte-identical to the copies in
`godot/assets/fonts/`, which they replace as the on-disk delivery. The Apache
text was fetched from the Apache Software Foundation on 14 December 2026
(11,358 bytes). The Godot MIT text was fetched from the `4.7.2-stable` tag of
the engine repository (1,149 bytes); the project MIT text is the repository's
own root `LICENSE` (1,065 bytes); the CC0 text is the Creative Commons legal
code (7,048 bytes). The old credits paths `assets/fonts/OFL-Fredoka.txt`,
`assets/fonts/OFL-Nunito.txt` and `assets/fonts/LICENSE-DejaVu.txt` were inside
the embedded pack, not on disk beside the EXE; `licenses/` is where all seven
are readable beside the EXE now. All seven files are named in both export
presets' `include_filter`, so every build also carries them inside the
embedded pack.

### Engine

- **Godot Engine 4.7.2** — MIT License. <https://godotengine.org/license>

## Hero tools (piece 450) — Starbolt and Leafwhisk

Both held props are rebuilt from approved CC0 packs and reshaped to the
Starlight Hollow style with Blender 4.5.3 (`godot/tools/build_hero_tools_450.py`).
Neither ships as it comes; only the edited, reshaped result is in the tree.

- `assets/models/blaster.glb` (the Starbolt, held and first-person view model).
  Base geometry: KayKit Adventurers Character Pack 2.0 (FREE) `mug_empty.gltf`
  (teal-lacquered housing and its brass hoops, reshaped into the body) and
  `smokebomb.gltf` (round chamber reshaped into the glass starlight core on
  top). Author: Kay Lousberg, <https://www.kaylousberg.com/>,
  <https://kaylousberg.itch.io/kaykit-adventurers>. Licence: CC0 1.0
  (`License.txt` in the pack, creation date 22 October 2025). Source path in
  the approved pack:
  `C:\Users\error\freebuff\tools\cc0\kaykit-character-pack-adventurers\KayKit_Adventurers_2.0_FREE\Assets\gltf\`.
  Edits: both base meshes triangulated, vertex colours dropped, UVs remapped
  into one new 512x512 atlas and repainted in the game palette (teal lacquer,
  brass, dark wood, cream, aqua starlight); body and core reshaped to gun
  proportions; modelled from scratch: brass muzzle bell with dark bore and
  aqua glow ring, lantern-style brass cage and bail ring around the glass
  core, gold star finial and star badges, teal leaf fins, wooden grip with
  leather wrap, trigger guard and rear cap. Combined into one mesh
  (`StarBlaster`), one surface, one material (`Starbolt atlas`), one atlas.
  3,442 triangles, 2,194 vertices, 100,540 bytes, SHA-256
  `3aa36a715a335026df727acc220735677f20463573a40c96e7718470d6e70cf2`.
  The runtime muzzle spark and ring are procedural project geometry, unchanged;
  the modelled bore sits at the shot axis (glTF z -0.656, axis y 0.005).
  The pre-450 in-repo original (SHA-256 `fd2dc6b7...`, no third-party mesh) is
  replaced by this rebuild.
- `assets/models/blaster_450_atlas.png` — the 512x512 atlas Godot extracts from
  the GLB on import (`450_atlas`); 8,253 bytes, SHA-256 `8ed04241...`.
- `assets/models/leafwhisk.glb` (Leafwhisk, the creature the child carries).
  Base geometry: Quaternius Stylized Nature MegaKit (Standard FREE tier)
  `Mushroom_Common.gltf` (one cap reshaped into the leaf hat) and `Fern_1.gltf`
  (fronds reshaped into two leaf ears and the five-blade intake fan). Author:
  Quaternius (@Quaternius, <https://quaternius.com/>),
  <https://quaternius.itch.io/stylized-nature-megakit>. Licence: CC0 1.0
  Universal. Source path in the approved pack:
  `C:\Users\error\freebuff\tools\cc0\quaternius-stylized-nature-megakit\glTF\`.
  Edits: both base meshes triangulated and vertex colours dropped; cap scaled,
  rotated and cut into the leaf hat; fronds reshaped into two leaf ears and a
  five-blade fan; UVs remapped into one new 512x512 atlas and repainted in the
  game palette; modelled from scratch: round teal body, cream face mask and
  belly, big dark eyes with aqua iris, white glints and brows, gold beak and
  smile, rosy cheeks, cream/teal fur ruff, tail tufts, paws with gold toes,
  twig stem grip with teal wrap and gold bead, gold forehead star, cap gold
  rim and spots, chest aqua starlight bead. Root `Leafwhisk` plus child
  `IntakeFan` (the fan keeps a separate node so `explorer.gd` can spin it),
  one material (`Leafwhisk atlas`), one atlas. 4,306 triangles (body 3,766 +
  fan 540), 2,421 vertices, 113,980 bytes, SHA-256
  `cc4ed09e25dcda0a1c65348879b0eb6b6c2b239c7c3132d549b0daca76041319`.
  The brush point stays at the fan mouth (glTF z -0.493, particles emit at
  -0.55); the grip point sits inside the twig stem.
- `assets/models/leafwhisk_450_atlas.png` — the 512x512 atlas Godot extracts
  from the GLB on import (`450_atlas`); 8,430 bytes, SHA-256 `ac5f52f4...`.

## Hero friend (piece 453) — Mossy Puff

- `assets/models/mossy_alpha10.glb` (Mossy Puff, the Meadow's first friend and
  the visible body shared by the FunPass BonkBuddy). Base geometry: Quaternius
  Stylized Nature MegaKit (Standard FREE tier) `Mushroom_Common.gltf` (one cap
  reshaped into the leaf hat), `Plant_7.gltf` (two leaf blades reshaped into
  the unequal two-leaf sprout) and `Bush_Common_Flowers.gltf` (the bush's leaf
  cards reshaped into overlapping moss scales on the back). Author: Quaternius
  (@Quaternius, <https://quaternius.com/>),
  <https://quaternius.itch.io/stylized-nature-megakit>. Licence: CC0 1.0
  Universal. Source path in the approved pack:
  `C:\Users\error\freebuff\tools\cc0\quaternius-stylized-nature-megakit\glTF\`.
  Edits: pack pieces triangulated, UVs remapped into one new 256x256 atlas and
  repainted in the Leafwhisk/child palette (teal-green moss, cream, leaf green,
  gold trim, aqua starlight); cap scaled, tilted and cut into the hat; leaves
  flattened and placed as the two-leaf sprout; bush cards laid as moss scales.
  Modelled from scratch with Blender 4.5.3 (`tools/build_mossy_453.py`): round
  pear body, cream belly panel with the gold sun-seed star and rays, cream face
  mask, rose cheek pads, fur ruff, tiny rounded arms, stubby feet with gold
  toes, gold hat rim and inner band, gold hat star, cap spots and a small
  aqua starlight bead on the ruff. One mesh (`Body`), one surface, one material
  (`MossyPuff atlas`), one atlas, 4,906 triangles, 119,180 bytes, SHA-256
  `213db3af37ac626400de5ac711b5d2c1c645350cf3cabde14b89741c784014e9`.
  The runtime face rig (`world/adventure/creature.gd`: eyes, aqua iris ring,
  pupils, glints, brows, cheeks and five-segment mouth) is project code and is
  not baked into the atlas. This replaces the 42,232-triangle, 8-mesh,
  untextured `mossy_alpha10.glb` sculpt; the hidden `mossy_alpha8.glb` and
  `tools/build_mossy.py` are retired.
- `assets/models/mossy_alpha10_atlas.png` — the 256x256 atlas Godot extracts
  from the GLB on import (`atlas`); 2,858 bytes, SHA-256
  `d25748291101e155634cd835b2556915ebfdf5e20f69838c505ed18701e60b8a`.

## Zone Puffs (piece 454) — Letterleaf Grove and Pebblecount Cove

The four Grove Puffs (`assets/models/grove-friends.glb`) and the four Cove Puffs
(`assets/models/cove-friends.glb`) are rebuilt from approved CC0 packs and
reshaped to the Starlight Hollow family style with Blender 4.5.3
(`tools/puffs_454_lib.py` plus `tools/build_grove_puffs_454.py` and
`tools/build_cove_puffs_454.py`). No pack piece ships as it comes; each pack
mesh is triangulated, its UVs are remapped to one flat palette cell, and it is
scaled, rotated, decimated where noted and joined with modelled geometry (round
body, cream belly, face, brows, cheeks, arms, shoes and trim) into one mesh.
Each Puff keeps its species hue plus teal, cream and gold trim, and carries one
pack-based species feature.

- **Quaternius Stylized Nature MegaKit** (Standard FREE tier). Author:
  Quaternius (@Quaternius, <https://quaternius.com/>),
  <https://quaternius.itch.io/stylized-nature-megakit>. Licence: CC0 1.0
  Universal. Source path in the approved pack:
  `C:\Users\error\freebuff\tools\cc0\quaternius-stylized-nature-megakit\glTF\`.
  Pieces used: `Flower_4_Single.gltf` (Leaf Puff petal hood, squashed into a
  rosette behind the head), `Fern_1.gltf` (Leaf Puff belly leaf fold, Violet
  Puff tail frond), `Petal_1.gltf` (Fuzzle Puff listening ears), `Petal_4.gltf`
  (Fuzzle Puff tail tuft, Shell Puff fin tail), `Petal_3.gltf` (Violet Puff
  petal ears), `Plant_7.gltf` (Bramble Puff leaf collar), `Bush_Common.gltf`
  (Pebble Puff fluff, decimated to 0.25), `Pebble_Round_1.gltf`,
  `Pebble_Round_3.gltf`, `Pebble_Square_1.gltf` (Pebble Puff stacked hat),
  `Pebble_Round_2.gltf` (Bubble Puff cheek bubbles), `Pebble_Round_3.gltf`
  again (Tidepool Puff rim stones), `Mushroom_Laetiporus.gltf` (Tidepool Puff
  shelf, decimated to 0.16).
- **KayKit Forest Nature Pack 1.0 (FREE)**. Author: Kay Lousberg,
  <https://www.kaylousberg.com/>, <https://kaylousberg.itch.io/kaykit-forest>.
  Licence: CC0 1.0 (`License.txt` in the pack). Source path in the approved
  pack:
  `C:\Users\error\freebuff\tools\cc0\kaykit-forest-nature-pack\KayKit_Forest_Nature_Pack_1.0_FREE\`.
  Piece used: `Assets/fbx/Tree_Bare_1_A_Color1.fbx` (Bramble Puff twig crown, two
  splayed copies, recoloured to the lighter wood swatch).
- **KayKit Adventurers Character Pack 2.0 (FREE)**. Author: Kay Lousberg,
  <https://www.kaylousberg.com/>, <https://kaylousberg.itch.io/kaykit-adventurers>.
  Licence: CC0 1.0 (`License.txt` in the pack, creation date 22 October 2025).
  Source path in the approved pack:
  `C:\Users\error\freebuff\tools\cc0\kaykit-character-pack-adventurers\KayKit_Adventurers_2.0_FREE\Assets\gltf\`.
  Pieces used: `shield_round.gltf` (Shell Puff domed scallop shell on its back)
  and `smokebomb.gltf` (Bubble Puff large bubble above the right hand).
- Puff list (each: one mesh `Body`, one surface, one material `<Name> atlas`,
  one 128x128 atlas, no animations; 3,200-triangle ceiling, 1,800-triangle
  floor):
  - Grove `Friend0` Leaf Puff — leaf-green sleeper, closed eyes, pink petal
    hood (`Flower_4_Single`), fern fold (`Fern_1`), gold crown bead.
  - Grove `Friend1` Fuzzle Puff — cream-yellow, open eyes, oversized
    `Petal_1` ears with teal inner ear and gold rim rings, `Petal_4` tail tuft.
  - Grove `Friend2` Violet Puff — tall violet, `Petal_3` petal ears, teal leaf
    collar, gold spring-coil tail with `Fern_1` frond, gold chest star.
  - Grove `Friend3` Bramble Puff — olive sleeper with brows, nose and freckles,
    `Tree_Bare_1_A_Color1` twig crown, `Plant_7` shoulder leaf collar.
  - Cove `Friend0` Pebble Puff — sand Puff with three stacked pebbles
    (`Pebble_Round_1`, `Pebble_Round_3`, `Pebble_Square_1`), `Bush_Common`
    fluff and a teal belly band.
  - Cove `Friend1` Shell Puff — mint-aqua listener, `shield_round` scallop
    shell dome with teal ridges and gold hinge bead, modelled teal-lined ears,
    `Petal_4` fin tail, teal belly swirl.
  - Cove `Friend2` Bubble Puff — pale-blue, `smokebomb` bubble, `Pebble_Round_2`
    cheek bubbles, three floating bubbles with 1-2-3 ink dots, teal collar ring.
  - Cove `Friend3` Tidepool Puff — sleepy mint, `Mushroom_Laetiporus` shelf cap
    holding a teal pool, starlight pearl and gold rim star, `Pebble_Round_3`
    rim stones.
- `assets/models/grove-friends.glb`: 4 meshes / 4 materials / 4 images / 0
  animations; Leaf Puff 2,582 tris, Fuzzle Puff 2,394 tris, Violet Puff 2,468
  tris, Bramble Puff 2,890 tris; 261,556 bytes, SHA-256
  `2e89d82fe04c7775da2ac1bfdf396051c80dbc9dad11d0ad9cfab32f1da9db2c`.
- `assets/models/cove-friends.glb`: 4 meshes / 4 materials / 4 images / 0
  animations; Pebble Puff 2,459 tris, Shell Puff 3,138 tris, Bubble Puff 2,868
  tris, Tidepool Puff 3,168 tris; 348,196 bytes, SHA-256
  `b1c293495b38c8a98c02b7a39b2643455735d16fdfcb40455bcc7439151717f5`.
- The eight 128x128 atlases are project-painted in the shared palette and
  extracted from the GLBs on import (one `<Name>` image per Puff, flat cell
  colours for the pack pieces and modelled trim): `grove-friends_LeafPuff.png`
  (1,345 B), `grove-friends_FuzzlePuff.png` (1,385 B),
  `grove-friends_VioletPuff.png` (1,428 B), `grove-friends_BramblePuff.png`
  (1,371 B), `cove-friends_PebblePuff.png` (1,375 B),
  `cove-friends_ShellPuff.png` (1,386 B), `cove-friends_BubblePuff.png`
  (1,301 B), `cove-friends_TidepoolPuff.png` (1,423 B).
- Builders: `tools/puffs_454_lib.py` (23,249 B), `tools/build_grove_puffs_454.py`
  (6,843 B), `tools/build_cove_puffs_454.py`, all project-owned (MIT). The old
  15-mesh, 15-material untextured Puffs in these two GLBs are retired; the other
  five zone friend GLBs are untouched.

## Zone Puffs (piece 456) — Tallybrook Falls and Pattern Peaks

The three Falls Puffs (`assets/models/falls-friends.glb`) and the three Peaks
Puffs (`assets/models/peaks-friends.glb`) are rebuilt from Quaternius Stylized
Nature MegaKit pieces and reshaped to the Starlight Hollow family style with
Blender 4.5.3 (`tools/puffs_454_lib.py` plus `tools/build_falls_puffs_456.py`
and `tools/build_peaks_puffs_456.py`). No pack piece ships as it comes; each
pack mesh is triangulated, its UVs are remapped to one flat palette cell, and
it is scaled, rotated and joined with modelled geometry (round body, cream
belly, face, brows, cheeks, arms, shoes and trim) into one mesh. Each Puff
keeps its species hue plus teal, cream and gold trim, and carries one
pack-based species feature.

- **Quaternius Stylized Nature MegaKit** (Standard FREE tier). Author:
  Quaternius (@Quaternius, <https://quaternius.com/>),
  <https://quaternius.itch.io/stylized-nature-megakit>. Licence: CC0 1.0
  Universal. Source path in the approved pack:
  `C:\Users\error\freebuff\tools\cc0\quaternius-stylized-nature-megakit\glTF\`.
  Pieces used: `Plant_1.gltf` (Splash Puff water-splash rosette crown),
  `Pebble_Round_1.gltf`, `Pebble_Round_4.gltf` (twice) and
  `Pebble_Square_2.gltf` (Falls Pebble Puff four-stone counting cairn hat),
  `Clover_1.gltf` (Mint Puff mint sprigs, twice), `Pine_1.gltf` (Snow Puff
  frosted pine; `Leaves_Pine` material only, trunk dropped), `Petal_5.gltf`
  (Star Puff gold star-petal hood) and `Flower_3_Single.gltf` (Dream Puff
  dream bell-flowers, twice). No KayKit pack piece is used in this build.
- Puff list (each: one mesh `Body`, one surface, one material `<Name> atlas`,
  one 128x128 atlas, no animations; 3,200-triangle ceiling, 1,800-triangle
  floor):
  - Falls `Friend0` Splash Puff — sky-blue, open eyes and mouth, `Plant_1`
    splash crown with three flung water droplets, white foam collar ring, two
    small sneeze bubbles by the mouth, gold chest star.
  - Falls `Friend1` Pebble Puff — warm grey-beige, four-stone pebble cairn
    (`Pebble_Round_1`, `Pebble_Round_4` twice, `Pebble_Square_2`), three teal
    belly pebbles counting one, two, three, gold star.
  - Falls `Friend2` Mint Puff — mint green, two `Clover_1` mint sprigs under a
    gold band, white peppermint swirl on the belly, gold star.
  - Peaks `Friend0` Snow Puff — ice-white, frosted `Pine_1` needles on a
    modelled snow cap with scalloped blobs, three falling snow beads, teal
    collar ring, gold chest star.
  - Peaks `Friend1` Star Puff — gold, half-lidded eyes, big `Petal_5`
    star-petal hood behind the head with a gold crown bead, three floating
    gold stars, gold belly star, teal collar ring.
  - Peaks `Friend2` Dream Puff — violet, closed eyes, two drooping
    `Flower_3_Single` dream bell-flowers with gold base beads, three floating
    dream bubbles, gold chest star, teal collar ring.
- `assets/models/falls-friends.glb`: 3 meshes / 3 materials / 3 images / 0
  animations; Splash Puff 2,578 tris, Pebble Puff 2,384 tris, Mint Puff 2,804
  tris; 216,656 bytes, SHA-256
  `08b884adc38c72e2844198af380c73e79605a204cf2b0e13ee2a9fa66eb85068`.
- `assets/models/peaks-friends.glb`: 3 meshes / 3 materials / 3 images / 0
  animations; Snow Puff 3,072 tris, Star Puff 2,209 tris, Dream Puff 2,660
  tris; 221,180 bytes, SHA-256
  `da44c46400b2b62e9b78870ecd47fcae221c0d67700c88dedc866d802ed8c55a`.
- The six 128x128 atlases are project-painted in the shared palette and
  extracted from the GLBs on import (one `<Name>` image per Puff, flat cell
  colours for the pack pieces and modelled trim): `falls-friends_SplashPuff.png`
  (1,378 B), `falls-friends_PebblePuff.png` (1,398 B),
  `falls-friends_MintPuff.png` (1,409 B), `peaks-friends_SnowPuff.png`
  (1,390 B), `peaks-friends_StarPuff.png` (1,360 B),
  `peaks-friends_DreamPuff.png` (1,398 B).
- Builders: `tools/build_falls_puffs_456.py` (6,131 B) and
  `tools/build_peaks_puffs_456.py` (5,408 B), project-owned (MIT). The old
  15-mesh, 15-material untextured Puffs in these two GLBs are retired; the
  Meadow, Words and Hollow friend GLBs are untouched.

## Zone Puffs (piece 460) — Sunbeam Meadow, Storysong Words and Lantern Hollow

The remaining six zone friends (`assets/models/meadow-friends.glb`,
`assets/models/words-friends.glb`, `assets/models/hollow-friends.glb`) are
rebuilt from Quaternius Stylized Nature MegaKit and KayKit Adventurers 2.0
pieces and reshaped to the Starlight Hollow family style with Blender 4.5.3
(`tools/puffs_454_lib.py` plus `tools/build_meadow_puffs_460.py`,
`tools/build_words_puffs_460.py` and `tools/build_hollow_puffs_460.py`). No
pack piece ships as it comes; each pack mesh is triangulated, its UVs are
remapped to one flat palette cell, and it is scaled, rotated and joined with
modelled geometry (round body, cream belly, face, brows, cheeks, arms, shoes
and trim) into one mesh. Each Puff keeps its species hue plus teal, cream and
gold trim, and carries one pack-based species feature.

- **Quaternius Stylized Nature MegaKit** (Standard FREE tier). Author:
  Quaternius (@Quaternius, <https://quaternius.com/>),
  <https://quaternius.itch.io/stylized-nature-megakit>. Licence: CC0 1.0
  Universal. Source path in the approved pack:
  `C:\Users\error\freebuff\tools\cc0\quaternius-stylized-nature-megakit\glTF\`.
  Pieces used in this build: `Petal_2.gltf` (Bumble Puff petal wings, two
  copies), `Mushroom_Common.gltf` (Song Puff singing mushroom cap, decimated to
  0.9), `Clover_2.gltf` (Comma Puff sleeper sprigs, two copies, decimated to
  0.66), `Petal_1.gltf` (Lantern Moth petal wings, four copies) and
  `Plant_1_Big.gltf` (Dewdrop Puff drooping leaf cap).
- **KayKit Adventurers Character Pack 2.0 (FREE)**. Author: Kay Lousberg,
  <https://www.kaylousberg.com/>, <https://kaylousberg.itch.io/kaykit-adventurers>.
  Licence: CC0 1.0 (`License.txt` in the pack, creation date 22 October 2025).
  Source path in the approved pack:
  `C:\Users\error\freebuff\tools\cc0\kaykit-character-pack-adventurers\KayKit_Adventurers_2.0_FREE\Assets\gltf\`.
  Piece used in this build: `spellbook_open.gltf` (Page Puff storybook on its
  head). No KayKit Forest piece is used in this build.
- Puff list (each: one mesh `Body`, one surface, one material `<Name> atlas`,
  one 128x128 atlas, no animations; 3,200-triangle ceiling, 1,800-triangle
  floor):
  - Meadow `Friend1` Bumble Puff — golden yellow, two `Petal_2` petal wings on
    its back, curled antennae with gold bead tips, two teal bee bands, gold
    chest star.
  - Words `Friend0` Song Puff — warm amber, `Mushroom_Common` singing cap, three
    floating teal music notes, teal collar ring, gold chest star.
  - Words `Friend1` Page Puff — cream, `spellbook_open` storybook on its head,
    modelled cream page fans, gold bookmark ribbon, teal collar ring, gold
    chest star.
  - Words `Friend2` Comma Puff — warm brown sleeper, two `Clover_2` sprigs on
    the crown, modelled belly comma mark, teal collar ring, gold chest star.
  - Hollow `Friend0` Lantern Moth — warm amber, four `Petal_1` petal wings,
    feathery antennae with gold bead tips, little hand lantern (starlight glow
    in a gold ring frame), teal collar ring, gold chest star.
  - Hollow `Friend1` Dewdrop Puff — teal-mint, `Plant_1_Big` drooping leaf cap
    under a gold band, hanging dewdrop beads on the cap and belly, teal collar
    ring, gold chest star.
- `assets/models/meadow-friends.glb`: 1 mesh / 1 material / 1 image / 0
  animations; Bumble Puff 2,396 tris; 58,352 bytes, SHA-256
  `a15269aa53143b42dd2820e0c8aef70dea2fc0e5d66456383567557176b99fe0`.
- `assets/models/words-friends.glb`: 3 meshes / 3 materials / 3 images / 0
  animations; Song Puff 3,124 tris, Page Puff 2,434 tris, Comma Puff 3,136
  tris; 225,176 bytes, SHA-256
  `44953e188ece1810b4a1b047e50443d6995a9fdb0665b5b0414a1ada8ac41795`.
- `assets/models/hollow-friends.glb`: 2 meshes / 2 materials / 2 images / 0
  animations; Lantern Moth 2,650 tris, Dewdrop Puff 2,778 tris; 136,884 bytes,
  SHA-256 `f163ffc9e0809d1ab24f31893605d647357415a4a3d00216e4b602f63d3d23c4`.
- The six 128x128 atlases are project-painted in the shared palette and
  extracted from the GLBs on import (one `<Name>` image per Puff, flat cell
  colours for the pack pieces and modelled trim):
  `meadow-friends_BumblePuff.png` (1,407 B), `words-friends_SongPuff.png`
  (1,369 B), `words-friends_PagePuff.png` (1,364 B),
  `words-friends_CommaPuff.png` (1,373 B), `hollow-friends_LanternMoth.png`
  (1,416 B), `hollow-friends_DewdropPuff.png` (1,370 B).
- Builders: `tools/build_meadow_puffs_460.py` (2,267 B),
  `tools/build_words_puffs_460.py` (6,076 B) and
  `tools/build_hollow_puffs_460.py` (5,416 B), project-owned (MIT). The old
  15-mesh, 15-material untextured Puffs in these three GLBs are retired; with
  them all 20 zone Puffs are one-mesh atlas models.

## Project-generated work

- `assets/models/player.glb` (the third-person hero child body, its 18 clips —
  idle, run, jump_up, fall, land, glide, grab, pull_up, interact and their nine
  `*_hold` twins — and a 22-bone rig with two cape bones, `cape_a` and
  `cape_b`) is built with Blender 4.5.3 from `tools/build_player_448.py`
  (piece 448; the earlier original model and `tools/build_player.py` remain in
  history). The rig and clips are the original project rig and clips. The body
  geometry and texture are reshaped and recoloured from one CC0 base:
  - **Base**: KayKit Adventurers Character Pack 2.0 (FREE), `Rogue.glb` and
    `rogue_texture.png` (`Characters/gltf/`), by Kay Lousberg
    (<https://www.kaylousberg.com/>, <https://kaylousberg.itch.io/kaykit-adventurers>),
    licence CC0 1.0 (<http://creativecommons.org/publicdomain/zero/1.0/>;
    pack `License.txt`, creation date 22 October 2025). The base is not
    redistributed as it comes and the pack files are not committed.
  - **Edits** (all in `tools/build_player_448.py`): base turned 180° to face
    forward; T-pose arms rotated down to the game's arm-down rest pose
    (81° each side); proportions remapped onto the 22-bone rig (overall height
    2.18 m → body 1.65 m, 1.81 m with the cap pom; head scaled 0.40; torso,
    arms, legs and cape rescaled to the game's limbs); pack skeleton and skin
    weights discarded and the mesh weighted analytically to the game's bones
    with the old builder's exact weight thresholds; all 1024×1024 pack swatches
    remapped to the Starlight Hollow palette (sea teal, cream, sun gold, warm
    leather, auburn hair, warm skin) and downsampled into one 512×512 atlas
    with 16 new custom swatches; added modelled pieces: cream knitted
    lantern-keeper cap with teal folded band, ear flaps, gold pom and front
    star; hanging cream scarf tail with gold tip; leather satchel with dark
    flap, diagonal strap and gold buckle on the right hip; buttoned belt
    purse; hanging brass lantern charm with glowing glass and four cage bars
    on the left hip; two-bead gold cape clasp with chain; gold hem trim on the
    cape; gold star badge on the back of the cape. One mesh, one surface, one
    material, one atlas, 10,420 triangles, 7,965 exported/in-engine vertices
    (8,083 in the Blender build mesh before export).
  - GLB: 891,496 B, SHA-256
    `c6c783d333d8dfe4453d1e4557fd796b30d5efed96af30eaed2c98a82972d7cd`.
    Builder: `tools/build_player_448.py`, SHA-256
    `3a6ed04d764344724da6b1bf27eb422676d197ba65925aa8435a1a251149257d`.
  - **639** re-proportioned and recoloured the body again from the same CC0
    base with `tools/build_player_639.py` (SHA-256
    `4bf6fa89adaa44e96c5938301318bf51d5d7dd369642a4efdaa7af762afbe190`):
    bigger head (0.45), wider torso, thicker legs and arms, wider cape, wider
    cream cap with gold rim and ear flaps, thick cream scarf wrap with a
    back-left tail, chunky cream mittens, wide rounded boots with gold toe
    bands, wide gold-buckled belt, bigger satchel and lantern charm, bigger
    gold cape star and hem trim, warmer/saturated 512x512 atlas. Rig (22
    bones), 18 clips, height range and `explorer.tscn` collision unchanged.
    14,284 triangles, 9,942 exported vertices, 1.838 m. GLB 1,017,388 B,
    SHA-256
    `1ee23de44e988872e3922de9590314bb20583be0b8fc6bbe02c01c9e184afaec`.
  - The old original model at the 448 parent (`d2cbd1b`, built at `e3fbd3f`) was
    580,160 B, GLB SHA-256
    `73d2174a32a846215a35f76ec274a7b26b619c8068e0e0e238faf5e76497e48e`
    (5,326-triangle PlayerBody, 64×64 palette, 22-bone rig, same 18 clips).
    The earlier `b4931808b9bb1ce555abf381b02915311deaf7c004061daeacb3215543a67392`
    hash belongs to the older 485,152 B revision at `79c3df1`.

- `assets/models/wishing_lantern.glb` is original project artwork, made with
  Blender 4.3.2 from `tools/build_wishing_lantern.py`. The GLB SHA-256 is
  `0afb83a0f00a50999257e66dbf0a25a5ee27bc671f4ae91cac8df923bd014d11`
  (462 dropped the Foot's hidden top cap; 199,176 bytes).

- These original Alpha 10 GLBs were made in Blender 4.3.2 with the included
  source scripts:
  - `assets/models/honey_sculpt.glb` from `tools/build_honey.py`. SHA-256
    `0482d6b320a4fa575290e16ae6b146bfb85902cc2cddef5879771b4412737712`.
  - `assets/models/meadow_welcome_arch.glb` from `tools/build_meadow_arch.py`.
    SHA-256 `3db6a0b23441244d3f2c4f73cad28c143fd289ae74d70c5541f6270de02864a6`.

- The Sun, Star and Leaf symbols in `assets/glyphs/trail/` are original vector
  artwork for the Pattern Peaks songboard and stones.
- The Dog and Hat symbols in `assets/glyphs/story/` are original vector artwork
  for the Storysong Glade pages and stage. The cast, lens stand and lantern
  route are built from procedural meshes in `world/adventure/regional_ending.gd`.

- The Sunbeam Meadow composition, path layout, lighting, lanterns, Star Tree
  dressing, UI, title card, cinematic camera, procedural Honey model and
  Mossy presentation are original Starlight Hollow work.
- `meadow_ground.png`, `meadow_detail.png`, `cloud_soft.png` and
  `bark.png` are generated project textures, not part of the Quaternius kit.
- The island GLB exports in `godot/assets/models/`, the glyph sheets and the
  adventure code are project work.
- Alpha 7 adds six project-generated quest GLBs in
  `godot/assets/models/quest/`: letterling, wheel paddle, rune stone, story page,
  treasure chest and cove shell. They were modelled for this project in Blender
  and may be redistributed with the release. (462 moved the treasure chest lock
  6 mm proud of the body front face; 120,068 bytes.)
- Alpha 7 adds composed per-island themes generated in `adventure_sound.gd` from
  project-authored note data. No third-party music recording is shipped.
- Alpha 8 adds `star_tree_alpha8.glb`, a project-authored model for the Star
  Tree landmark. Its reproducible Blender source script is in `godot/tools/`.
  **639** rebuilt it with `tools/build_star_tree_639.py` (SHA-256
  `69c246b687d299ac588c72d88d0544fc2534572ccd84f53a6a9740cae11dae63`) from
  the Quaternius Stylized Nature MegaKit (Standard FREE, CC0 1.0, Quaternius,
  <https://quaternius.itch.io/stylized-nature-megakit>) `glTF/CommonTree_1.gltf`
  bark primitive: lower trunk only (pack z < 2.20), xy x0.55, z mapped to
  0..2.25 model, radius clamped to 0.315 model, pack leaf cards dropped; new
  root buttresses, branch forks, 20 rounded leaf clumps, 15 leaf tufts and 8
  gold star pods; colours converted from sRGB to linear (bark 7A4A2B, bark
  light 96602F, leaf greens 1B7046 / 279247 / 52B544 / A2D244, lantern FFC24A
  emissive FF9A1F). 2 mesh nodes (`trunk`, `canopy`), 7 materials, 9,544
  triangles, 183,612 B, SHA-256
  `5484bc32526b09e66d3d523f11a05099a5a234c8b8dbc08620f5642627af6174`. The
  runtime face, flare, roots, vines, leaf clusters and lights in
  `meadow_world.gd` are unchanged.
  (The Alpha 8 `mossy_alpha8.glb` sculpt and `tools/build_mossy.py` were
  retired in piece 453; see the Mossy Puff entry below.)
- Alpha 11.3's second slice adds `assets/models/falls-wheel.glb`, the authored
  mill wheel for Tallybrook Falls, built with Blender 4.5.3 from
  `tools/build_falls_wheel.py`. (462/464 narrowed the paddle dividers by 4 mm
  per face; 466 added the cream tally dial, its twelve ink marks and the fixed
  head-beam notch.) It now merges to 14 meshes (8 static, 6 rotor; 31,568
  triangles / 50,933 GLB position vertices, 9 materials) and is 1,819,212
  bytes; SHA-256
  `af3249bb990c97cc2eac43269716d11ddfc1a13d108f83390ee8bac5ce95efde`.
  This is an original project-generated asset; it may be redistributed with
  the release. No third-party mesh, texture or reference image is included.
- Alpha 11.3's third slice adds `assets/models/peaks-spire.glb`, the authored
  pattern tower for Pattern Peaks, built with Blender 4.5.3 from
  `tools/build_peaks_spire.py`. It merges to 12 MeshInstance3D nodes (11
  material-merged static surfaces plus one three-material vane pivot), 20,376
  triangles, 10,396 Blender source vertices / 28,789 GLB position vertices, and
  is 1,058,440 bytes; SHA-256
  `e755216a93d18d21181b3f2c8159c5dfab5d1d704dfffd0e54eab3ec4da3cd43`.
  This is original project-generated artwork; it may be redistributed with the
  release. No third-party mesh, texture or reference image is included.
- Alpha 11.3's fourth slice adds `assets/models/cove-lighthouse.glb`, the
  authored whitewashed lighthouse for Pebblecount Cove, built with Blender
  4.5.3 from `tools/build_cove_lighthouse.py`. It merges to 7 MeshInstance3D
  nodes (7 material surfaces), 8,112 triangles, 4,150 Blender source vertices,
  and is 516,320 bytes; SHA-256
  `431a0504cd13735062dc0f322745d7942042d6a4d71eefe5c7a7771af8537365`.
  (462 widened the door lintel 4 cm and set the window glass 4 mm into the
  sill to clear coplanar faces with the door recess and sills.)
  This is original project-generated artwork; it may be redistributed with the
  release. No third-party mesh, texture or reference image is included.
- Alpha 11.3's fifth slice adds `assets/models/storysong-stage.glb`, the
  authored puppet theatre for Storysong Glade, built with Blender 4.5.3 from
  `tools/build_storysong_stage.py`. (464 moved the PostCap trim 6 mm into the
  stage beam.) It merges to 11 MeshInstance3D nodes (10 material-merged static
  surfaces plus one wind pennant), 12,112 triangles, 19,255 GLB position
  vertices (7,550 Blender source vertices), and is 701,300 bytes; SHA-256
  `2b4d5c540f2dc358d460a14d61218c3456bd0ab4385579eb7c51b7b31dfe4973`.
  This is original project-generated artwork; it may be redistributed with the
  release. No third-party mesh, texture or reference image is included.
- Alpha 11.3's puzzle stage art `assets/models/peaks-puzzles.glb` is built from
  `src/world/puzzleArt.js` (464 moved the measure-bridge rim). It has 211
  nodes, 169 meshes, 8,974 triangles, 147 materials and is 831,236 bytes;
  SHA-256
  `4e8182cc6ba3f6dbd0be8bec041897148e13abed4069c45a4d5b2cda5864d555`.
  Original project-generated artwork; it may be redistributed with the release.
  The adventure quest GLB `assets/models/quest/story_page.glb` (464 moved the
  left page and cover half 2 mm into the other half) has 12 nodes, 12 meshes,
  2,580 triangles, 3 materials and is 160,684 bytes; SHA-256
  `acebe71260a04c8b41ed50512aa6cf74408c06e1edb1755e1a4fc4a86cd69a98`.
  The other quest GLBs listed above keep their Alpha 7 sizes and are unchanged.
- The Alpha 4 through Alpha 8 screenshots in `godot/docs/screenshots/` were
  captured from the project itself and may be redistributed with the release.

### Alpha 11.15 — Falls test flight and Cove review stand

- `assets/models/falls-test-flight.glb` is the authored post-star test-flight
gantry for Tallybrook Falls, built with Blender 4.5.3 from
`tools/blender/build_zone_keepsakes.py`. It contains 24 MeshInstance3D nodes
(554 triangles) and is **78,680 bytes**; SHA-256
`f9e6af339f46616fc7f21e974c29e1f2ebb97075ad376c2fc0e6aa3ab32fce5c`.
- `assets/models/cove-review-stand.glb` is the authored post-star review booth
for Pebblecount Cove, built with the same Blender 4.5.3 source script. It
contains 35 MeshInstance3D nodes (1,346 triangles) and is **170,268 bytes**;
SHA-256 `751a61b3f32d2fe6e1cb56ebd5a8d7284edc22a4e93c938c7874b0a8471e7a09`.
- Both are original project-generated low-poly artwork, using the existing flat
pastel palette. They may be redistributed with the release. No third-party
mesh, texture or reference image is included. The reproducible source is
`tools/blender/build_zone_keepsakes.py` (10,263 bytes; SHA-256
`ca1b5ade0582b863158dbad8a3fd2ab3add4c2829993b053cebb990ece6e588b`).

### Alpha 11.16 — Bramble Puff and Snow Puff character props

- `world/adventure/character_beat.gd` is the original source for both new props.
  Bramble Puff's Quiet Dell and Snow Puff's Warm Spot are built at runtime from
  Godot primitive meshes, with no imported third-party mesh, texture or
  reference image. The file is **13,437 bytes**; SHA-256
  `d921492c2e0fc73e7d40e1ca71fc219de355c7dacdcc3f762360930c87ca8f86`.
  Both props may be redistributed with the release.
- Four new Kokoro-82M voice clips are shipped in `assets/adventure_voice/`:
  `story-grove-bramble-nap.ogg` (42,767 bytes, SHA-256
  `87e458e27127c15e25ac92a82751be636e195f37a37d52c03fbe4b3d479e59bc`),
  `story-grove-bramble-nap-repeat.ogg` (28,867 bytes, SHA-256
  `0e6e7a4d3f21c8f1bc1e0e168253d3edf5eb3b11bbd9ecc722c5f4ddef595bb7`),
  `story-peaks-warm-inside.ogg` (37,852 bytes, SHA-256
  `111f20945cdd9c66f0b04a9d97ea4c591b5d552557a67e5c54d8522d089b1f66`),
  and `story-peaks-warm-inside-repeat.ogg` (32,544 bytes, SHA-256
  `a4c5a4241ec7eaeb11cceef5a4fabe3418f1bc8dd276a026b79707f3b4b4bc03`).
  They are generated by the project's Apache-2.0 Kokoro-82M pipeline and may be
  redistributed with the release.


- Six Kokoro-82M voice clips are shipped in `assets/adventure_voice/` for the
  three opening returns (Meadow bell, Grove paper star, Words pebble, and the
  three small lanterns):
  `secret-crate-2f9a1c40.ogg` (36,873 bytes, SHA-256
  `da0fa7140ee249ed1d07209fc6badf31b87c195110cd704fb928c2232aceb194`),
  `return-meadow-3d1f8a55.ogg` (33,127 bytes, SHA-256
  `cc8895155ed42b4630858682bb779a46d3df7655d0f42cd7bbeefecc7c1fa781`),
  `secret-arch-6b3d7e21.ogg` (29,695 bytes, SHA-256
  `42cf45682320be5b9f9aaea44022e3c7371361c71387d59afb36115e51182610`),
  `secret-post-9c4e5a12.ogg` (47,199 bytes, SHA-256
  `461db46120a408312f7ca1d53bef324bf036ed64270e46d9ffbbdcd153e9127c`; text and
  clip re-baked by piece 443 after the 441 Words look cut),
  `return-grove-7e2b4c11.ogg` (34,614 bytes, SHA-256
  `d154da9e0516de07d1fc4accc665a9d74bdc35738265e277b1b325c9a4d4402d`),
  `return-words-5a9f2d33.ogg` (41,325 bytes, SHA-256
  `e5261df88b23f8e469696c839ffcb43181bc330102569dcc6d3677811f775c98`; text and
  clip re-baked by piece 443 after the 441 Words look cut),
  `secret-ledge-4b7e2a19.ogg` (29,426 bytes, SHA-256
  `b0f814f4e85f08dd2bb22f529e249ef1e3414f122da95cc38ec0ca35cf02fd69`).
  They are generated by the project's Apache-2.0 Kokoro-82M pipeline and may be
  redistributed with the release.

- Piece 443 also re-baked the second-run find clip `secret-words-paper-boat.ogg`
  for its rewritten Words line (45,511 bytes, SHA-256
  `a1ad53df5bf6d8fcdc29e2342b23f0fd95a80a3f92bedadf0112fd3a4ccf7239`), with
  the same project Apache-2.0 Kokoro-82M pipeline.
## Reporting a credit problem

Open an issue at <https://github.com/kidseib/starlight-hollow/issues> with the
file name and the correction. Credit fixes are release-blocking.

## Alpha 9.1 scene assembly

The Grove approach reuses the existing credited nature meshes. Its authored tree placements use the island ground sampler. The treadle, spring cap, glade steps and path-facing tree face are original Godot scene geometry. These use metres, Y-up, and ground-centred origins for interactable props. Station approaches and the central aisle remain clear of the tree placements.

## Project-generated place pass (191)

- The Meadow market's rope, two posts, six cloth pennants, three hanging
  lanterns and one warm light, and the far-bank post on the pond bridge, are all
  built from the project's own `Scenery` primitives in
  `godot/world/meadow_world.gd` (`_build_places_pass`). No third-party mesh,
  texture, audio clip or reference image is added by this pass.
- The pennant tints are the stall awnings' existing palette plus one cream and one
  green, so the credits for the stalls' colours already cover them.
- No new sound was added. The market voice remains open; it needs a baked bell
  clip at -16 LUFS on the game's own bus.

## Project-generated place pass (192)

- The far-bank paper lantern (`meadow.gd::_build_bridge_lantern`) is built from
  the project's own `Scenery` primitives: a wooden post, a brass cage, a paper
  globe and one omni light. No third-party mesh, texture, audio clip or reference
  image is added.
- No sound was added by this pass. The market bell is an open slot and needs a
  baked clip measured at -16 LUFS.

## The market bell (193)

- `godot/assets/audio/bell_market.wav` — **project-generated**, not third-party.
  Made by `godot/tools/audio/make_bell.py` in this repository (plain Python, no
  packages): a synthesised C6 bell with a noise strike, measured at -16.00 LUFS
  and -1.96 dBFS peak by the script's own BS.1770 implementation, then written as
  48 kHz mono 16-bit PCM. SHA-256
  `86f79dec675ea651837cef81b8c0d9f1a210ab6735574e7cd0f68a72b4a1edaf`.
  No sample library, recording or third-party synth was used, so no attribution
  row is owed beyond this one.

## Project-generated wind puff (piece 287)

- `player/wind_puff.gd`, `world/wind_prop.gd`, `world/wind_uses.gd` — original
  project work. The curl of air is a `CPUParticles3D` of 26 `SphereMesh` motes
  and one `TorusMesh` ring; the pinwheel, gate, log, bird, leaves and pennants
  are `BoxMesh`, `CylinderMesh` and `SphereMesh` primitives placed by code.
- No third-party mesh, texture, font, reference image or audio file is added.
  The gust and the lift are synthesised in `AdventureSound` at boot (see
  `docs/VOICE.md`).
- Licence of the project's own work: MIT, copyright 2026 kidseib2.

## Project-generated world-read pass (piece 346)

- All meshes added by piece 346 are built at runtime from the project's own
  `Scenery` primitives and `CylinderMesh`, `QuadMesh` and `Label3D` nodes in
  `godot/world/meadow_world.gd` (`_market_read`, `_market_focal`, `_bell_read`,
  `_build_read_pass`), `godot/world/adventure/island_runtime.gd` (`_add_portal`)
  and `godot/world/adventure/starlight_lantern.gd` (`_build_sky`, `_solid_glow`).
  Covered parts: the market lane patches, striped cloth counter skirts, eave
  fringe, side ribbons, produce trays and piles, ground baskets, hanging lanterns
  and fruit bunches, crate-top produce, the flared market bell body/rim/clapper,
  the wood and cream frame layers behind the arch title plate, and the stepped
  stone/amber/gold lantern column with its bands, ribs, capital, head orb, roof
  cap and finial.
- Author: Starlight Hollow project (kidseib2). Licence: MIT, copyright 2026
  kidseib2, as the project's own work. Licence text:
  <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>.
- No third-party mesh, texture, font, audio clip or reference image is added by
  this pass. The stall GLBs, market flags, pennants, arch title font and lantern
  sky body are existing credited work and are not replaced.

## Project-generated bridge crossing pass (piece 347)

- `godot/assets/models/meadow-pond-bridge.glb` — original project work, Blender
  4.5.3, 7 joined material surfaces, 7,704 triangles, 453,340 bytes, SHA-256
  `d98c522b1b14438c4cf36939647f71c1569db4057a15a2527bf0c0848588abca`.
  Rebuilt from `tools/blender/build_pond_bridge.py`, SHA-256
  `258f4e4bb3cc71b938e481e8a1952352f7bf41bb527a121f2e55254b67bad4f8`.
- Piece 349 trimmed the box bevel modifier from two segments to one in that
  builder (12,568 → 7,704 triangles, 774,376 → 453,340 bytes; same seven
  surfaces and the same read), and the hash above is the rebuilt GLB.
- Covered parts: the open stone balustrade (low curb, seven balusters a side, top
  rail and tall end posts), stone thresholds at both deck ends, the dark soffit
  under the deck, the existing medium-stone arch ring with a light keystone and
  medallions on both faces, and lantern posts on all four corners with stone
  brackets.
- Runtime dressing in `godot/world/meadow_world.gd` (`_bridge_read`): the near-bank
  threshold posts, warm lanterns, sagging rope and seven cloth flags, the stone
  threshold slab, and the taller far gate posts, beam, banner, crest mast, flags,
  streamers, orb, halo and finial. All are built from the project's own `Scenery`
  primitives and existing project materials.
- Author: Starlight Hollow project (kidseib2). Licence: MIT, copyright 2026
  kidseib2, as the project's own work. Licence text:
  <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>.
- No third-party mesh, texture, font, audio clip or reference image is added by
  this pass. The bridge's existing stone, timber, copper, moss and glow materials
  and the stall cloth palette are existing project work and are not replaced.

## Project-generated Grove read pass (piece 351)

- `godot/assets/models/grove-storybook-shrine.glb` — original project work,
  Blender 4.5.3, 1 surface, 1 vertex-colour layer, 2,240 triangles, 190,796
  bytes, SHA-256
  `194dd5fc95bcc92981a41039919d7ed8ea9c04a014f1f7db63ee952419bb086c`.
  Built from `tools/blender/build_grove_shrine.py`, SHA-256
  `376a6be2aa1ed4fc29f7d4b68fbe67aed6505afb1ce809843fe6d9bfb1844588`.
- `godot/assets/models/grove-storycap.glb` — original project work, Blender
  4.5.3, 1 surface, 1 vertex-colour layer, 860 triangles, 80,244 bytes, SHA-256
  `2ae8bf3c18d840af549ba494ab50f3828f817c9ee84e603a5cf9df3f78c2d009`.
  Built by the same script.
- Covered parts: the giant open storybook on its mossy dais (sun page, moon
  page, cream pages, dark-green cover and edge, ribbon bookmark), the tall cream
  quill with green rib and nib, and the indigo inkpot; the family model is the
  violet-indigo storycap with cream spots and pale stem. Each GLB has one
  surface, one vertex-colour layer and one shared runtime material, and neither
  adds a collider, light or script.
- Runtime dressing in `godot/world/adventure/island_runtime.gd`
  (`_add_grove_read_351`): the shrine at `(-5, ground, 1)` scaled 1.28 facing
  the arrival, 11 storycaps in one MultiMesh, and the re-tone of the existing
  18 `GroveEdges` kerb blocks from pale cream to deep mossy green stone.
  `godot/world/storybook_scenery.gd` skips the repeated tiny generic mushroom
  layer and petal scatter in the Grove only; all other zones keep them.
- Author: Starlight Hollow project (kidseib2). Licence: MIT, copyright 2026
  kidseib2, as the project's own work. Licence text:
  <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>.
- No third-party mesh, texture, font, audio clip or reference image is added by
  this pass. The Grove's existing trees, flowers, red toadstool, old book stage,
  arch, pickups and frames are existing credited work and are not replaced.

## Project-generated Cove read pass (piece 356)

All nine models are original project work, built in Blender 4.5.3 from
primitives by `tools/blender/build_cove_coast.py` (SHA-256
`e1fb6f685d42439474670ce3d55ec4a141c93780842bb390bcef84792fdfc107`). Each GLB
has 1 surface, 1 vertex-colour layer and 1 shared runtime material, and none
adds a collider, light, script or story line.

- `godot/assets/models/cove-sea.glb` — 672 triangles, 26,624 bytes, SHA-256
  `736d285811ff1f7fcfd4fd2174477c8f608fbee0bdb57860b35add042b3a3993`.
  Wide flat sea ring, radius 44..250 m, with radial colour bands: pale foam at
  the shore, bright shallow turquoise, teal, deep blue to the horizon.
- `godot/assets/models/cove-rock-shelf.glb` — 502 triangles, 48,576 bytes,
  SHA-256 `b439f1c2f9a884af504a7ba488d1d51b05c12e9efeda21c900016fa613bb61cc`.
  Low layered rock shelf with moss cushions, a tide pool and barnacles.
- `godot/assets/models/cove-sea-rock.glb` — 396 triangles, 39,872 bytes,
  SHA-256 `c6dc23f8f1625efa16c6d1e8e859ae90660e0fa7cfc743050b1c5197499fa00e`.
  Rounded sea stack with a wet foot, weed and barnacles.
- `godot/assets/models/cove-driftwood.glb` — 218 triangles, 19,528 bytes,
  SHA-256 `914dfa454f970c58ce9ebef7f7b5f2e95b84ea7ce7b54607a4d8b26e30748a88`.
  Weathered log with a branch stub, crack and weed strand.
- `godot/assets/models/cove-weed.glb` — 428 triangles, 42,460 bytes, SHA-256
  `13506f8357b9dfab08c3c9b3a04bf7d1d6d88cc237e209477e3f9b426c0cb96a`.
  Clump of kelp blades with air bladders.
- `godot/assets/models/cove-shell.glb` — 384 triangles, 36,820 bytes, SHA-256
  `4a5e2f0613a492aca016546291da44fe3ee84b77f36ed83e034e05ac2bd943bd`.
  Scallop shell with a small spiral shell beside it.
- `godot/assets/models/cove-jetty.glb` — 2,160 triangles, 185,544 bytes,
  SHA-256 `e6bcfe26737f41aadba7cba864e10db55347df9a51c4c1f23314f53b85f2634e`.
  Low timber jetty: deck planks, posts, braces, mooring posts with rope,
  ladder, crate and a small lamp.
- `godot/assets/models/cove-rowboat.glb` — 612 triangles, 56,132 bytes,
  SHA-256 `db98a6af487f7315bd9ed49adae3170c75b3d02bdb60654aae13f870b9b1ef22`.
  Rowboat pulled up: cream hull, coral stripe, teal bottom, thwarts and oars.
- `godot/assets/models/cove-net-pole.glb` — 442 triangles, 41,352 bytes,
  SHA-256 `3440a2e86453de0ce3c821fe97fba2d041ae1171f020ccfdc15c0ef1e4f6924d`.
  Timber net pole with crossbar, hanging net, coral floats, rope and basket.
- Total: 5,814 triangles, 496,908 bytes across the nine GLBs.
- Runtime dressing in `godot/world/adventure/island_runtime.gd`
  (`_add_cove_read_356`): `CoveSea` at y = -1.5 with
  `godot/world/cove_sea.gdshader` (SHA-256
  `f4ef6600166cab65244ee91ba044a4703ce49c2c891bc5a484a2f004631b5a9c`; the
  356 hash was `669463e1…`, changed in 358 to an unshaded one-ripple shader
  (`3ebda8b6…`), then in 360 to an unshaded crossed-ripple shader with
  per-channel gains and a grazing-angle sky tint that matches the 356 lit
  look; same vertex-colour bands), 22
  rock shelves and 29 sea rocks in two MultiMeshes, 11 driftwood logs, 11 weed
  clumps and 11 shells in three MultiMeshes along the plateau rim, the rowboat
  at `(7.5, ground, 21)`, four net poles east of the lighthouse, and the jetty
  at `(4, 0.45, -50)` on the north shore. No fog or exposure ceiling changed.
- Author: Starlight Hollow project (kidseib2). Licence: MIT, copyright 2026
  kidseib2, as the project's own work. Licence text:
  <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>.
- No third-party mesh, texture, font, audio clip or reference image is added by
  this pass. The Cove's existing lighthouse, station and puzzle frames, ground,
  trails, pickups, find, lantern, portal, friends and sky-static hills are
  existing credited work and are not replaced.

## Project-generated Words read pass (piece 362)

- `godot/assets/models/words-storysong-arch.glb` — original project work,
  Blender 4.5.3, 1 surface, 1 vertex-colour layer, 3,152 triangles, 272,000
  bytes, SHA-256
  `7e3329a2dadda3f567613a6bf086814cc2c31ac1e3260f250fa8f2e17f77182b`.
  Built from `tools/blender/build_words_theatre.py`, SHA-256
  `d843a78e036bba30520f17d1eeafaaca5a790999900bbe5c6c0b45d8d051fcd9`.
- Covered parts: a grand storybook theatre front that frames the existing
  Storysong Glade puppet stage — twin coral-and-cream towers with cream
  pilasters, inset panels with coral and gold diamonds, stepped teal and coral
  roofs, gold finials and pole pennants, a coral beam with gold and cream
  trims, a nine-scoop cream-and-coral scalloped valance with gold dots, two
  teal hanging banners with gold bars and tassels, a gold sun with twelve
  alternating gold and coral rays and a cream crescent moon on the crest (front
  and back, so it reads from the south trail and from the north), and gold
  stars on the beam. One surface, one vertex-colour layer, one shared runtime
  material; it adds no collider, light or script.
- Runtime dressing in `godot/world/adventure/island_runtime.gd`
  (`_add_words_dress`, `_add_words_trails`, `_add_words_read_362`): the arch is
  placed at `(0, ground, 14)`, scaled 0.80, centred on and under the existing
  stage landmark (8.36 m wide, 8.60 m tall including the crest; 8.66 m is the
  nominal crest height), with `cast_shadow` off. The Words-only bunting family is 6 poles, 75 rope
  segments, 68 prism flag pennants and 6 gold glowing knobs in four MultiMeshes
  (no collider, light or script). The shared pale cream cube kerb is removed
  from the arrival and trails (30 + 175 boxes, the edge-block family Grove also
  had) and replaced by 205 round vertex-coloured song pebbles in two MultiMeshes
  (30 dress, 175 trail; `SphereMesh` 10×5; coral, cream, gold, sage and teal;
  same lines and the same RNG draw sequence).
- Author: Starlight Hollow project (kidseib2). Licence: MIT, copyright 2026
  kidseib2, as the project's own work. Licence text:
  <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>.
- No third-party mesh, texture, font, audio clip or reference image is added by
  this pass. The Words zone's existing stage (`storysong-stage.glb`, 11 meshes),
  stage pennant, gate, lanterns, pickups, find, friends, portal and ground are
  existing credited work and are not replaced.

## Project-generated Peaks read pass (piece 364)

- `godot/assets/models/peaks-star-crystal.glb` — original project work, Blender
  4.5.3, 1 surface, 1 vertex-colour layer, 336 triangles, 27,836 bytes, SHA-256
  `bb6f42da7bec92787fd9f2d077dfac90fd03928514f84969fe2e6dbf8f4ec2d9`.
  Measured bounds 1.34 m wide × 1.84 m tall × 1.32 m deep (top 1.77 m above
  the origin). One faceted five-crystal cluster (pink, lilac, ice-blue and
  cream) on a snow and stone collar.
- Built from `tools/blender/build_peaks_summit.py` (Blender 4.5.3, primitives
  only), SHA-256
  `c1f951316c4cb3f45325c92a6fac7fe227694aa4682b04cdc240e33ac09ffa99`.
  The builder's docstring gives the cluster as about 1.8 m tall and 1.4 m wide;
  a 365 rebuild reproduced the star-crystal GLB byte for byte, while the crown
  GLB matched every vertex but differed in index order.
- Covered parts: a twin snow-capped slate mountain-pass crown that frames the
  existing pattern spire — six slate peaks (two main, two outer shoulders, two
  rear spurs) with snow caps and snow drifts at the outer feet, pink crystal
  veins and pairs of gold pattern diamonds on the main front faces, and an open
  central corridor for the north way. Front faces +z, origin at ground centre.
  One surface, one vertex-colour layer, one shared runtime material; it adds no
  collider, light, script or shadow.
- Runtime dressing in `godot/world/adventure/island_runtime.gd`
  (`_add_peaks_read_364`, called from the Peaks block of `_ready()`): the crown
  sits at `(0, ground_at(0, 14), 14)` = `(0, -0.4588, 14)`, scaled 0.90
  (measured 20.72 m wide × 10.76 m tall × 7.70 m deep), with `cast_shadow` off.
  The Peaks-only family is `PeaksStarCrystals`: one MultiMesh of 16 faceted
  star-crystal clusters (336 triangles each, 5,376 authored triangles across
  the instances) on the flanks, placed from its own RNG seed `0x3641`, 16 fixed
  spots clear of the worn way and at least 2.33 m from any beat, pad, find or
  portal; no collider, light, script, shadow or ZapTarget.
- The shared pale cream cube kerb is removed from Peaks (`PeaksDressKerb`,
  29 box instances, 348 authored triangles); the RNG draw loop that placed it
  is kept, so later Peaks dress pieces draw identically.
- Author: Starlight Hollow project (kidseib2). Licence: MIT, copyright 2026
  kidseib2, as the project's own work. Licence text:
  <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>.
- No third-party mesh, texture, font, audio clip or reference image is added by
  this pass. The Peaks zone's existing `PeaksSpire` (12 meshes), `SpireVane`,
  `SpireHead`, `SpirePlinth`, `SpireShaft`, landmark at (0, 14), ray target and
  wonder line, ground, dress families, stations, puzzle frames, pickups, tin
  bell cairn find at (-14, -14), friends, portal and walk lines are existing
  credited work and are not replaced.

## Project-generated Falls read pass (piece 366, fixed piece 368)

- `godot/assets/models/falls-twin-cascade.glb` — original project work, Blender
  4.5.3, 1 surface, 1 vertex-colour layer, 1,952 triangles, 167,212 bytes,
  SHA-256
  `466c98307cae97bbde58e387544179596f6d2a3032b71fe242737bea61fdc4d0`
  (piece 368 fix; the original 366 file was
  `9ffa04eb93b1d72b9eed1d3c4f06b0a1631e747b1533595d56a4e3b90b9453fa`).
  Measured bounds x -11.347..11.297, y -0.350..11.625, z -3.647..3.047
  (22.644 m wide × 11.975 m tall × 6.693 m deep at scale 1.0). At the runtime
  scale 0.92 it measures 20.83 × 11.02 × 6.16 m (world AABB x -10.439..10.394,
  y -0.113..10.904, z 8.245..14.403), top 10.695 m above the origin/ground.
  A tall twin waterfall gateway: two faceted slate-teal cliffs with pale
  mill-stone ledges and moss caps, a high stone bridge linking them with a
  brass trough and pale water crest on top, two white-teal water ribbons
  falling into foam pools with spray lumps and droplets, and pairs of gold and
  cream tally diamonds on the front faces. Front faces +z, origin at ground
  centre, centre open under the bridge for the trail and wheel. Piece 368
  pulled the world +x (east) cliff depth north and pulled its pool, foam and
  spray in clear of the bowed east trail and the wheel plinth, and narrowed
  the world -x (west) pool clear of the bowed west trail; the right pool still
  reads as a pool on the east side.
- `godot/assets/models/falls-spray-plume.glb` — original project work, Blender
  4.5.3, 1 surface, 1 vertex-colour layer, 454 triangles, 42,788 bytes,
  SHA-256
  `aadac285be189d7ee9b9f1d3f7154fa60622bb5ca7f766e50804eb42e5780efd`
  (piece 368 rebuild; the original 366 file was
  `40a9b6e265b5be7c783c0fe9a1c66095a67df40ebd0cfbf3d1e7acee8db5c334`;
  the plume geometry did not change in 368, only the index order differed on
  rebuild). Measured bounds x -0.867..0.827, y -0.020..1.545, z -0.829..0.840
  (1.694 m wide × 1.565 m tall × 1.669 m deep), exact max horizontal radius
  0.887 m. One Falls-only splash family: a faceted white and cyan spray plume
  rising from a wet slate ring and teal puddle. Origin at ground centre.
- Built from `tools/blender/build_falls_cascade.py` (Blender 4.5.3, primitives
  only), 19,739 bytes, SHA-256
  `5e5fd32940ecbde7dc5b010d0564480793c89c477e5002acf1430677dc04df15`
  (piece 368 builder: real geometry docstring, depth-fit cliff and
  parameterised pool/foam/spray; the original 366 builder was 15,956 bytes,
  `17a4981a01cefea6ba18b7629ede6b8e9c63fa2da0ff4eb7016e499e518fb139`).
  A rebuild with the committed builder gives the same vertices (position,
  colour, normal, UV) in the same order and the same triangle set, but the
  exported index order varies from run to run; neither GLB rebuilds byte for
  byte (367 audit; confirmed again by the 368 rebuilds).
- Runtime dressing in `godot/world/adventure/island_runtime.gd`
  (`_add_falls_read_366`, called from the Falls block of `_ready()` after
  `_add_perch_dress`): the cascade sits at `(0, ground_at(0, 11.6), 11.6)` =
  `(0, 0.2091, 11.6)`, scaled 0.92, rotation 0, one shared vertex-colour
  material, `cast_shadow` off. The Falls-only family is `FallsSprayPlumes`:
  one MultiMesh of 16 faceted spray plumes (454 triangles each, 7,264 authored
  triangles across the instances) on the flanks, placed from its own RNG seed
  `0x3661`, 16 fixed spots clear of the pads and their 1.6 m beds, the shelf,
  the wind ring and perch, the ridge, apron, the real bowed worn trail
  centrelines, the cascade's own footprint, stations, friends, finds, secrets,
  lantern, puff log, portal and spawn. Piece 368 moved the west spot from
  `(-12.8, 19.4)` to `(-12.0, 21.6)`: nearest plume centre to any bowed trail
  centre is 3.561 m at `(18.8, 12.8)` on the east route, nearest plume
  footprint edge is 2.674 m from a bowed centreline (needs 1.25 m), and
  nearest to either shelf pad is 3.046 m (`pad-shelf-north`, needs 3.0 m);
  no collider, light, script, shadow or ZapTarget. Piece 368 also pulled the
  cascade's east pool, foam and spray in: every water/foam/spray vertex is at
  least 1.455 m from the bowed east trail centreline and 1.510 m from the
  bowed west one, 0 cascade vertices lie inside the `WheelPlinth` collision
  box, the nearest water/foam vertex to the wheel frame is 0.217 m (needs
  0.15 m), and the Last Drop secret at (3, 13.2) has nearest low geometry
  1.551 m (ground 1.605 m; was 0.153/0.325 m). Audited in piece 367
  (`docs/qa/367-audit.md`) and fixed in piece 368
  (`docs/qa/368-falls-fix.md`).
- The shared pale cream cube kerb is removed from Falls (`FallsDressKerb`,
  23 box instances, 276 authored triangles); the RNG draw loops that placed it
  are kept, so every later Falls dress piece keeps its exact place and tint.
  `FallsDress` now keeps 8 MultiMesh families (514 pieces) plus the apron body
  and mill pool.
- Author: Starlight Hollow project (kidseib2). Licence: MIT, copyright 2026
  kidseib2, as the project's own work. Licence text:
  <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>.
- No third-party mesh, texture, font, audio clip or reference image is added by
  this pass. The Falls zone's existing `FallsWheel` counting-wheel landmark at
  (0, 14), its rotor and six named collision bodies, ray target and wonder
  line, stone lip, mill-stone posts, worn flag apron and its body, grass ridge,
  WindPerch tower, pads, sluice, rim wall, stations, puzzles, friends, pickups,
  wind-shell find at (24, 36.2), ground and walk lines are existing credited
  work and are not replaced.

## Project-generated Meadow hub read pass (piece 370)

- `godot/assets/models/meadow-sun-gate.glb` — original project work, Blender
  4.5.3, 1 surface, 1 vertex-colour layer, 1,440 triangles, 115,588 bytes,
  SHA-256
  `9323f7e1942a3bfe4a8fda5b285c17c5b53c3789b2153f6fcd19a08c8750981e`.
  Measured local bounds x -3.505..3.415, y -0.100..9.170, z -0.420..0.600
  (6.920 m wide × 9.270 m tall × 1.020 m deep at scale 1.0). At runtime origin
  `(0.55, -0.8523, 14.2)`, scale 1.0: world AABB x -2.955..3.965, y
  -0.952..8.318, z 13.780..14.800; top 9.170 m above the origin/ground; pillar
  bases sink 0.10 m into the terrain. A storybook Sun Gate that frames the
  existing Star Tree on the Meadow hub's main walking line: two slim pale
  stone pillars (r 0.33 base, r 0.27→0.21 eight-sided shaft) with slate bands
  and rings, teal/gold diamond medallions, a straight pale stone beam (lintel)
  with slate cap
  and cream/gold ends, three teal/gold diamonds, two hanging teal banners with
  gold hems and cream sun dots, and a gold sun crest with twelve alternating
  gold and cream rays and teal boss over the beam. Front faces +z, origin at
  ground centre, open centre for the bowed walk. World left pillar faces x
  -2.87..-2.21 and right pillar faces x 3.22..3.88.
- `godot/assets/models/meadow-sun-daisy.glb` — original project work, Blender
  4.5.3, 1 surface, 1 vertex-colour layer, 344 triangles, 30,044 bytes,
  SHA-256
  `59106f00241ac5b41cd541a0d27bdea374afbb61bae6078cc4cecae6cef6ef3e`.
  Measured bounds: top 1.255 m above origin (mesh y −0.011..1.255, 1.266 m
  full extent), exact max horizontal radius 0.468 m at
  scale 1.0. One Meadow-hub-only decoration family: a faceted golden sun
  daisy with eight gold/gold-deep front petals, six back petals, a cream
  centre on a teal stem with two leaves, standing in a pale stone collar with
  a slate pebble and a moss tuft. Origin at ground centre.
- Built from `tools/blender/build_meadow_sun_gate.py` (Blender 4.5.3,
  primitives only), 14,529 bytes, SHA-256
  `a52aa7017ea478a214e8a5909c9325e1af75b447eec176450e3bc6de9f29e2b2`.
  Rebuild note: a rebuild of the committed builder in a clean temp copy on
  this host (17 Dec 2026) reproduced both GLBs byte for byte (gate
  `9323f7e1...0981e`, daisy `59106f00...f3e`). Earlier rebuilds during shaping
  differed only because the geometry was edited. Other Blender builds may
  still vary in index order, as recorded for Falls and Peaks; no cross-host
  byte-identity is claimed. The builder docstring calls the lintel an
  "arched" beam, but the geometry is a straight horizontal box
  (`Beam` 6.79 × 0.56 × 0.72 m at y 6.28 m); the builder was not edited so
  its SHA-256 stays valid.
- Runtime dressing in `godot/world/meadow_world.gd` (`_build_meadow_read_370`,
  called at the end of `MeadowWorld._ready()` after `_batch_static_art()`):
  the gate sits at `(0.55, height_at(0.55, 14.2), 14.2)` =
  `(0.55, -0.8523, 14.2)`, scale 1.0, yaw 0, one shared vertex-colour
  material, `cast_shadow` off. The Meadow-only family is `MeadowSunDaisies`:
  one MultiMesh of 16 sun daisies (344 triangles each, 5,504 authored
  triangles across the instances) from its own RNG seed `0x3701`, 16 fixed
  spots off the real `MeadowWorld.PATHS` lanes and outside every 1.6 m pad
  bed, the pickups, finds, pots, puffs, colliders, stone circle, dark lantern,
  bell, portal, spawn, pond and Sun Gate footprint. No collider, Area3D,
  light, script, shadow or ZapTarget is added. Shared Meadow hub dress was
  left untouched: no duplicated shared decoration signature was removed.
- Author: Starlight Hollow project (kidseib2). Licence: MIT, copyright 2026
  kidseib2, as the project's own work. Licence text:
  <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>.
- No third-party mesh, texture, font, audio clip or reference image is added
  by this pass. The Meadow hub's existing Star Tree, stone circle, dark
  lantern (`ReturnLantern`), zone lantern, market bell/portal, welcome arch,
  pickups (40), pads (3), pots (3), puffs (2), finds (`MeadowFoundStone`,
  `MarketFoundDrop`), paths, colliders and scripts are existing credited work
  and are not replaced or moved.

## Project-generated Market look pass (piece 372)

- `godot/assets/models/market-lantern-spire.glb` — original project work,
  Blender 4.5.3, 1 surface, 1 vertex-colour layer, 2,068 triangles, 177,844
  bytes, SHA-256
  `947afdde81f96d9a27185cd1035743d36d20eaeecf2b719b08eaa8d0bd1f3c59`.
  Measured local bounds x -1.331..1.331, y -0.140..9.255, z -1.342..1.342
  (2.663 m wide × 9.395 m tall × 2.685 m deep at scale 1.0). At runtime origin
  `(5.05, -0.5010, 0.25)`, scale 1.0, yaw 0: world AABB x 3.719..6.381, y
  -0.641..8.754, z -1.092..1.592; top 9.255 m above the origin; base bottom
  0.140 m below the origin. A storybook Market Lantern Spire on the south-west
  shoulder of the worked-earth aisle entry: an octagonal pale stone base
  (radius 0.55 m) with a slate band and teal/gold diamonds, a slim tapered
  pale stone shaft with slate rings, gold collars and teal/gold diamond
  medallions, a four-post teal lantern house on a slate frame holding one warm
  gold faceted lantern, a three-band teal/cream/teal square pyramidal awning
  roof (eave half-width 1.30 m) with gold corner beads and hanging cream
  drops, four teal banners with gold hems and cream dots under the eaves, and
  a gold, cream and teal eight-ray star medallion above the roof. Front and
  back carry the same star, banners and diamonds. No arch or opening is built.
  Origin at ground centre.
- `godot/assets/models/market-spice-jar.glb` — original project work, Blender
  4.5.3, 1 surface, 1 vertex-colour layer, 520 triangles, 41,904 bytes,
  SHA-256
  `2fc251adfd8a8971103948c41769e8f11d0f2fe58e0941543ef9108d2459bdaf`.
  Measured mesh y -0.020..1.119 (1.119 m tall at scale 1.0), footprint radius
  0.394 m, pale stone collar radius 0.36 m. One Market-only decoration
  family: a faceted teal spice jar with a cream belly band, slate neck, gold
  lid and knob, gold star medallions front and back, a cream tag with a teal
  diamond, standing in a pale stone collar beside two small gold coins and a
  slate pebble. Origin at ground centre.
- Built from `tools/blender/build_market_lantern.py` (Blender 4.5.3,
  primitives only), 17,365 bytes, SHA-256
  `6c6b46b61e1cbe2fc7861e85df2ec316463f764444e1ef33eda4de2a55beb7c2`.
  Rebuild note: two consecutive rebuilds of the committed builder on this
  host (17 Dec 2026) produced the jar GLB byte for byte (`2fc251ad...bdaf`,
  41,904 B, 520 tris) but the spire GLB differed in bytes/index order
  (`0dff17ba...0361` vs `947afdde...3c59`; both 177,844 B, 2,068 tris, same
  bounds). No byte-identical claim is made for the spire, and no cross-host
  byte-identity is claimed. The committed spire is `947afdde...3c59`.
- Runtime dressing in `godot/world/meadow_world.gd` (`_build_market_read_372`,
  called at the end of `MeadowWorld._ready()` after `_build_meadow_read_370()`):
  the spire sits at `(5.05, height_at(5.05, 0.25), 0.25)` =
  `(5.05, -0.5010, 0.25)`, scale 1.0, yaw 0, one shared vertex-colour
  material (`roughness 0.88`, `metallic_specular 0.10`, rim 0.10/0.40),
  `cast_shadow` off. The Market-only family is `MarketSpiceJars`: one
  MultiMesh of 16 spice jars (520 triangles each, 8,320 authored triangles
  across the instances) from its own RNG seed `0x3721` (yaw then Y scale
  0.92–1.08), 16 fixed spots at scale 0.60–0.66 (about 0.67–0.74 m tall),
  ground `height_at(x, z) - 0.02`, off the real `MeadowWorld.PATHS` lanes and
  the worked-earth lane, outside every 1.6 m pad bed, and clear of pickups,
  finds, pots, puffs, colliders, stalls, canopy, MoonMarket, Sun Gate and the
  spire. No collider, Area3D, light, script, shadow or ZapTarget is added.
  Shared Market dress was left untouched: no duplicated shared decoration
  signature was removed, and the four swaying MultiMeshes
  (`MarketHangingLanterns`, `MarketHangingFruit`, `MarketHangingStrips`,
  `MarketPennants`) were not edited (frozen windowed dump matches old).
- Author: Starlight Hollow project (kidseib2). Licence: MIT, copyright 2026
  kidseib2, as the project's own work. Licence text:
  <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>.
- No third-party mesh, texture, font, audio clip or reference image is added
  by this pass. The Market's existing stalls, worked-earth lane, focal canopy,
  bell, bunting, hanging lanterns/fruit/strips/pennants, MoonMarket shop,
  Curio, dark lantern (`ReturnLantern`), Sun Gate, Star Tree, pickups (40),
  pads (3), pots (3), puffs (2), finds (`MeadowFoundStone`, `MarketFoundDrop`),
  paths, colliders and scripts are existing credited work and are not
  replaced or moved.

## Project-generated Pond bridge look pass (piece 374)

- `godot/assets/models/pond-moon-lily.glb` — original project work, Blender
  4.5.3, 1 surface, 1 vertex-colour layer, 980 triangles, 2,124 vertices,
  92,168 bytes, SHA-256
  `7f01334e887419503e864f7473b82d3f4d39e490e9c07847319ba570a4cef8e5`.
  Measured local bounds x -0.4989..0.4989, y 0.0000..0.4004, z
  -0.5007..0.4937 (0.998 m wide × 0.400 m tall × 0.994 m deep at scale 1.0);
  bbox half-extents 0.4989–0.5007 m (bbox corner radius 0.7068 m; outermost
  vertex radius 0.5323 m, the footprint radius the checks use); origin at the
  pad underside / water-surface plane. A floating golden moon-lily: a 12-sided
  deep-teal lily pad of radius 0.48 m and 0.05 m thickness with a lighter teal
  centre, 8 gold rim beads and 4 teal pad lobes; 8 broad cream/pale-gold outer
  petals tilted 0.56 rad with tip beads; 8 gold/deep-gold inner petals tilted
  0.98 rad; a teal/gold/warm/cream centre boss with 6 crown pins. No stem,
  base or arch is built.
- Built from `tools/blender/build_pond_lily.py` (Blender 4.5.3, primitives
  only), 9,266 bytes, SHA-256
  `1445219c98096ffa06136da8770dc7502e2234e9655e7f92ea4eb18c1e89d21a`.
  Rebuild note: clean rebuilds of the committed builder on this host
  (17 Dec 2026) are not byte-identical; observed hashes include
  `b0049930...`, `7005092e...`, `0042992b...` and the shipped
  `7f01334e...` (all 92,168 B, 2,124 vertices, 980 triangles). A comparison
  of two rebuilds showed identical positions, normals, UVs and vertex colours
  and the same triangle multiset; only the triangle index order differed. No
  byte-identical claim is made, and no cross-host byte-identity is claimed.
  The committed file is `7f01334e...8e5`.
- Runtime dressing in `godot/world/meadow_world.gd` (`_build_pond_read_374`,
  called at the end of `MeadowWorld._ready()` after `_build_market_read_372()`):
  the one new Pond-only family is `PondMoonLilies`, one MultiMesh of 14
  floating moon-lilies (980 triangles each, 13,720 authored triangles across
  the instances) from its own RNG seed `0x3741` (yaw first, then Y scale
  0.92–1.08), 14 fixed spots on the pond water north-west of the bridge:
  `(-18.7, 8.9)` 0.96, `(-19.6, 7.1)` 0.98, `(-17.8, 8.0)` 1.04,
  `(-16.9, 8.9)` 0.94, `(-17.8, 9.8)` 1.02, `(-19.6, 9.8)` 1.10,
  `(-16.0, 9.8)` 1.12, `(-16.9, 10.7)` 0.96, `(-15.1, 10.7)` 1.08,
  `(-17.8, 11.6)` 1.00, `(-16.0, 11.6)` 0.92, `(-14.2, 11.6)` 1.04,
  `(-16.9, 12.5)` 0.96, `(-15.1, 12.5)` 1.02 (overall scale before yaw and Y
  scale). Origin y = `WATER_LEVEL + 0.03` = `-1.690` (visible water top; the
  pond bed is 0.298–0.832 m below). One shared vertex-colour material
  (`roughness 0.88`, `metallic_specular 0.10`, rim 0.10/0.40), `cast_shadow`
  off. No collider, Area3D, light, script, shadow or ZapTarget is added.
  The existing bridge model (`meadow-pond-bridge.glb`, piece 347/349) and the
  far gate were left untouched and unchanged; no new landmark was added because
  the bridge plus far gate already read as the crossing landmark. No existing
  Pond node, pickup, find, portal, story trigger, pad, collider, light, script
  or path was moved or edited. Shared Pond dress was left untouched: the four
  swaying hanging MultiMeshes were not edited (frozen windowed dump matches
  old), and no duplicated shared decoration signature was removed.
- Author: Starlight Hollow project (kidseib2). Licence: MIT, copyright 2026
  kidseib2, as the project's own work. Licence text:
  <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>.
- No third-party mesh, texture, font, audio clip or reference image is added
  by this pass. The Pond bridge, far gate, thresholds, lantern posts, pond
  water, reeds and lilypads, paths, colliders and scripts are existing
  credited work and are not replaced or moved.

## Project-generated Far gate look pass (piece 376)

- `godot/assets/models/far-gate-waystar.glb` — original project work, Blender
  4.5.3, 1 surface, 1 vertex-colour layer, 520 triangles, 1,020 exported
  vertices, 45,268 bytes, SHA-256
  `6510287540f274a5e320d8779d9eeb057e31119d088e7f7df99fafbeafa5793f`.
  Measured local bounds x -0.270..0.270, y -0.060..1.647, z -0.270..0.270
  (0.540 m wide × 1.707 m tall × 0.540 m deep at scale 1.0); origin at ground
  centre, foot bottom 0.06 m below origin; foot radius 0.270 m; 1.647 m tall
  above the origin. A small storybook waystar marker: octagonal pale stone
  foot (base radius 0.27 m), slate band, upper pale step, slim tapered pale
  stone shaft with teal band and gold collar, slate neck, gold eight-point
  star head (outer radius 0.25 m, inner 0.13 m, 0.075 m thick) with cream
  inner disc, teal boss, warm centre bead and four small point beads, two
  short front ribbon tails (teal and ochre like the gate banner) with gold
  tips, and a small gold orb finial. No light, lantern, collider or arch is
  built.
- Built from `tools/blender/build_far_gate_waystar.py` (Blender 4.5.3,
  primitives plus one extruded star prism), 9,548 bytes, SHA-256
  `2ee2ce4a1d20a21027753071ae9bfbe821ecd64d41cc57f52931a07b092c99f1`.
  Rebuild note: two clean rebuilds of the committed builder on this host
  (17 Dec 2026) produced byte-identical GLBs (same SHA-256
  `6510287540f274a5e320d8779d9eeb057e31119d088e7f7df99fafbeafa5793f`,
  45,268 bytes, 520 triangles; `cmp` clean). No cross-host byte-identity is
  claimed; the committed file is `65102875...93f`.
- Runtime dressing in `godot/world/meadow_world.gd` (`_build_far_read_376`,
  called at the end of `MeadowWorld._ready()` after `_build_pond_read_374()`):
  the one new Far-gate-only family is `FarGateWaystars`, one MultiMesh of 10
  star-topped way-marker posts (520 triangles each, 5,200 authored triangles
  across the instances) from its own RNG seed `0x3761` (yaw first, then Y
  scale 0.94–1.06), at 10 fixed spots on the shoulders of the far-bank path
  beyond the gate: `(-18.45, -1.96)` 1.00, `(-21.83, 0.45)` 0.96,
  `(-19.11, -2.97)` 1.04, `(-22.59, -0.48)` 1.00, `(-19.85, -3.92)` 1.00,
  `(-23.35, -1.42)` 1.03, `(-20.59, -4.86)` 1.05, `(-24.00, -2.42)` 0.97,
  `(-21.28, -5.84)` 0.95, `(-24.66, -3.43)` 0.98. Origin y = `height_at(x, z)
  - 0.015`; bottom vertex terrain gap -0.0894..-0.0619 m (sunk, no float).
  One shared vertex-colour material (`roughness 0.88`, `metallic_specular
  0.10`, rim 0.10/0.40), `cast_shadow` off. No collider, Area3D, light,
  script, shadow or ZapTarget is added. Measured clearances: real bowed PATHS
  all-vertex min 1.494 m (0/10,200 under 1.25), 0–3 m band min 1.508 m;
  gateway 2.15 m corridor nearest across 1.403 m over 8,385 vertices (0
  inside); gate post feet 2D 3.116 m; 230 colliders 0 vertices inside, nearest
  1.081 m (`FunPickup35` box); pad bed 18.722 m; pickup 2D 1.316 m / 3D
  1.789 m (`FunPickup35`); find 34.511 m; portal 13.132 m; `ZoneLantern` box
  2.390 m; `BridgeLantern` box 4.378 m; puff box 1.489 m; bridge lamp
  4.565 m; PathLantern5/6 4.221 m; spacing between centres 1.193 m.
- No new landmark was added: the existing far gate (pale posts with warm orb
  heads, 4.25 m beam, ochre banner with cream band, crest mast with flags and
  streamers, orb with halo and finial, hanging lantern and warm ground pool)
  already reads well, and the waystar family adds the onward-path cue without
  competing with it. The existing far gate, `BRIDGE_LAMP`, five far-bank slabs,
  bridge, pickups (40), pads (3), pots (3), puffs (2), finds, portals (6),
  story cues, paths and colliders were not moved or edited; shared hub/pond
  dress is untouched (no duplicated signature removed).
- Author: Starlight Hollow project (kidseib2). Licence: MIT, copyright 2026
  kidseib2, as the project's own work. Licence text:
  <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE>.
- No third-party mesh, texture, font, audio clip or reference image is added
  by this pass. The far gate, bridge, thresholds, lantern posts, pond water,
  portal stones, ZoneLantern, paths, colliders and scripts are existing
  credited work and are not replaced or moved.
