# Starlight Hollow — asset and tool credits

This file records third-party material used to develop the game. Runtime asset
credits remain in `godot/ASSET_CREDITS.md`; the entries below are development
skills and are not included in the Godot export (the export path is `godot/`).

## Development skills (vendored under `.claude/skills/`)

Installed 7 December 2026 from the upstream repositories below. Each skill keeps
its upstream `LICENSE` file. The installed copies are pinned to the recorded
commit; upstream changes are not pulled automatically.

| Installed skill | Source repository | Author / copyright | Licence | Source commit | Upstream link |
|---|---|---|---|---|---|
| `godot-performance` | `glitchless-gg/game-dev-skills` | The Glitchless authors | MIT | `bca28f5b52ed65bce6473ec4105dd783b8a53ffc` | <https://github.com/glitchless-gg/game-dev-skills> |
| `godot-run` | `hibi/godot-claude-kit` | Jakub Hübner | MIT | `a323b0b3c6802d7badef6311ec11e6cd79bdca01` | <https://github.com/hibi/godot-claude-kit> |
| `godot-headless-harness` | `hibi/godot-claude-kit` | Jakub Hübner | MIT | `a323b0b3c6802d7badef6311ec11e6cd79bdca01` | <https://github.com/hibi/godot-claude-kit> |
| `export-pipeline` | `jame581/GodotPrompter` | GodotPrompter Contributors | MIT | `b24a33b742887c8001e9f7e35ce7db7c3f65a957` | <https://github.com/jame581/GodotPrompter> |
| `assets-pipeline` | `jame581/GodotPrompter` | GodotPrompter Contributors | MIT | `b24a33b742887c8001e9f7e35ce7db7c3f65a957` | <https://github.com/jame581/GodotPrompter> |
| `godot-optimization` | `jame581/GodotPrompter` | GodotPrompter Contributors | MIT | `b24a33b742887c8001e9f7e35ce7db7c3f65a957` | <https://github.com/jame581/GodotPrompter> |

Licence texts are copied verbatim into each installed skill directory as
`LICENSE`. The source repositories' plugin/marketplace installers target a
user-level Claude Code installation; these copies are vendored into the project
so the skill text, scripts and references travel with the repository. The
upstream install commands are recorded in `.claude/skills/README.md`.

## 11.15 authored return props

The Falls test flight (`godot/assets/models/falls-test-flight.glb`, 24 meshes /
554 triangles / 78,680 bytes, SHA-256 `f9e6af33…b32fce5c`) and the Cove review
stand (`godot/assets/models/cove-review-stand.glb`, 35 meshes / 1,346 triangles /
170,268 bytes, SHA-256 `751a61b3…471e7a09`) are original project work made in
Blender 4.5.3 from `tools/blender/build_zone_keepsakes.py` (SHA-256
`ca1b5ade…ece6e588b`). They are released with the game; no third-party mesh,
texture or reference image is included. Full runtime credit entries are in
`godot/ASSET_CREDITS.md`.

## 11.15 W-09 authored set pieces

The Lantern Hollow moon observatory (`godot/assets/models/lantern-moon-observatory.glb`,
1 joined mesh / 6 material surfaces / 3,932 triangles / 281,920 bytes, SHA-256
`1f172fcc…66a34cf6`) and the repeated island arch
(`godot/assets/models/island-arch.glb`, 1 joined mesh / 6 material surfaces /
3,040 triangles / 224,768 bytes, SHA-256 `dc8c6923…1ebb587c`) are original
project work made in Blender 4.5.3 from `tools/blender/build_w09_setpieces.py`
(SHA-256 `25ce1b58…5992884`). They are released with the game; no third-party
mesh, texture or reference image is included. The six material surfaces per
model are deliberate joins so each instance costs six draws, not one per block.

## Runtime assets

See `godot/ASSET_CREDITS.md` for the Quaternius packs, fonts, Kokoro voice
model, Godot engine and the project-generated models, textures and audio.
