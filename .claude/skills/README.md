# Project development skills

These are repo-local Claude Code skills, pinned by upstream commit. They are
development-only and are outside the Godot project directory, so they are not
part of the game export.

| Folder | Upstream | Pinned commit | Upstream install path used as the reference |
|---|---|---|---|
| `godot-performance/` | `glitchless-gg/game-dev-skills` | `bca28f5b52ed65bce6473ec4105dd783b8a53ffc` | `npx skills add glitchless-gg/game-dev-skills --skill godot-performance` |
| `godot-run/` | `hibi/godot-claude-kit` | `a323b0b3c6802d7badef6311ec11e6cd79bdca01` | `/plugin marketplace add hibi/godot-claude-kit`, then `/plugin install godot-kit@godot-claude-kit` |
| `godot-headless-harness/` | `hibi/godot-claude-kit` | `a323b0b3c6802d7badef6311ec11e6cd79bdca01` | same `godot-kit` plugin |
| `export-pipeline/` | `jame581/GodotPrompter` | `b24a33b742887c8001e9f7e35ce7db7c3f65a957` | `claude plugins marketplace add jame581/skillsmith`, then `claude plugins install godot-prompter@skillsmith` |
| `assets-pipeline/` | `jame581/GodotPrompter` | `b24a33b742887c8001e9f7e35ce7db7c3f65a957` | same `godot-prompter` plugin |
| `godot-optimization/` | `jame581/GodotPrompter` | `b24a33b742887c8001e9f7e35ce7db7c3f65a957` | same `godot-prompter` plugin |
| `level-design/` | `gamedev-skills/awesome-gamedev-agent-skills` | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | `npx skills add gamedev-skills/awesome-gamedev-agent-skills --skill level-design`, copied from `skills/disciplines/level-design/` |
| `onboarding-and-teaching/` | `rondorkerin/gamestack` | `0419358df31455e63820bdd89f3c5b446665f604` | `/plugin marketplace add rondorkerin/gamestack`, then `/plugin install gamestack@gamestack`; copied from `plugins/gamestack/skills/onboarding-and-teaching/` |
| `game-feel/` | `gamedev-skills/awesome-gamedev-agent-skills` | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | `npx skills add gamedev-skills/awesome-gamedev-agent-skills --skill game-feel`, copied from `skills/disciplines/game-feel/` |
| `juice-principles/` | `m4bwav/game-juice` | `e04b99fd97783dcfd628d387a7e8161d5ff09cfa` | `claude plugin marketplace add m4bwav/game-juice`, then `claude plugin install game-juice@game-juice`; copied from `skills/juice-principles/` |
| `juice-scan/` | `m4bwav/game-juice` | `e04b99fd97783dcfd628d387a7e8161d5ff09cfa` | same `game-juice` plugin; copied from `skills/juice-scan/` |
| `juice-apply/` | `m4bwav/game-juice` | `e04b99fd97783dcfd628d387a7e8161d5ff09cfa` | same `game-juice` plugin; copied from `skills/juice-apply/` |
| `art-craft/` | `twglhk/gamedev-agent-skills` | `1a6de03b29c204bb4244d023800b48285cc8394d` | `git clone https://github.com/twglhk/gamedev-agent-skills`, then `cp -r gamedev-agent-skills/skills/art-craft .claude/skills/` |
| `blender-anim/` | `twglhk/gamedev-agent-skills` | `1a6de03b29c204bb4244d023800b48285cc8394d` | same clone, then `cp -r gamedev-agent-skills/skills/blender-anim .claude/skills/` |
| `ui-craft/` | `twglhk/gamedev-agent-skills` | `1a6de03b29c204bb4244d023800b48285cc8394d` | same clone, then `cp -r gamedev-agent-skills/skills/ui-craft .claude/skills/` |
| `fx-craft/` | `twglhk/gamedev-agent-skills` | `1a6de03b29c204bb4244d023800b48285cc8394d` | same clone, then `cp -r gamedev-agent-skills/skills/fx-craft .claude/skills/` |
| `gamedev-game-testing/` | `sekaikx/ForgeSkills` | `cefbba0720b58b110a2e8ab36e71e46246ea1e29` | `git clone https://github.com/sekaikx/ForgeSkills`, then `cp -r ../ForgeSkills/skills/gamedev-game-testing .claude/skills/` |
| `game-qa/` | `fagemx/gstack-game` | `7259ab9782fa9c17e45c16f1fb8347823ddb4379` | `git clone https://github.com/fagemx/gstack-game`, then `cp -r /path/to/gstack-game/skills/game-qa <project>/.claude/skills/` (upstream "Option C: Manual install") |
| `save-systems/` | `gamedev-skills/awesome-gamedev-agent-skills` | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | `npx skills add gamedev-skills/awesome-gamedev-agent-skills --skill save-systems`, copied from `skills/disciplines/save-systems/` |
| `dialogue-systems/` | `gamedev-skills/awesome-gamedev-agent-skills` | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | same `--skill dialogue-systems`, copied from `skills/disciplines/dialogue-systems/` |
| `audio-design/` | `gamedev-skills/awesome-gamedev-agent-skills` | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | same `--skill audio-design`, copied from `skills/disciplines/audio-design/` |
| `game-ui-ux/` | `gamedev-skills/awesome-gamedev-agent-skills` | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | same `--skill game-ui-ux`, copied from `skills/disciplines/game-ui-ux/` |
| `input-systems/` | `gamedev-skills/awesome-gamedev-agent-skills` | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | same `--skill input-systems`, copied from `skills/disciplines/input-systems/` |
| `godot-audio/` | `gamedev-skills/awesome-gamedev-agent-skills` | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | same `--skill godot-audio`, copied from `skills/godot/godot-audio/` |
| `godot-shaders/` | `gamedev-skills/awesome-gamedev-agent-skills` | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | same `--skill godot-shaders`, copied from `skills/godot/godot-shaders/` |
| `godot-resources/` | `gamedev-skills/awesome-gamedev-agent-skills` | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | same `--skill godot-resources`, copied from `skills/godot/godot-resources/` |
| `godot-ui-control/` | `gamedev-skills/awesome-gamedev-agent-skills` | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | same `--skill godot-ui-control`, copied from `skills/godot/godot-ui-control/` |
| `particles-vfx/` | `jame581/GodotPrompter` | `b24a33b742887c8001e9f7e35ce7db7c3f65a957` | same `godot-prompter` plugin; copied from `skills/particles-vfx/` |
| `playtest/` | `fagemx/gstack-game` | `7259ab9782fa9c17e45c16f1fb8347823ddb4379` | `git clone https://github.com/fagemx/gstack-game`, then `cp -r /path/to/gstack-game/skills/playtest <project>/.claude/skills/` (upstream "Option C: Manual install") |

The upstream installers target a user-level Claude Code installation. Because
this project needs the skills committed with the repository, the skill folders
were copied intact (including `SKILL.md`, scripts, templates and references),
with the upstream `LICENSE` beside each skill. Source and licence rows are in
`docs/ASSET_CREDITS.md`.

`level-design` is Apache-2.0, so its folder carries both the upstream `LICENSE`
and `NOTICE`. `onboarding-and-teaching` is MIT. Both were installed on 9 December
2026 with no local edits beyond adding the licence files, and both keep only the
front matter fields `name` and `description`.

The second batch was installed on 9 December 2026 from the same rule: `game-feel`
(Apache-2.0, so it carries `LICENSE` and `NOTICE`), `juice-principles`,
`juice-scan`, `juice-apply`, `art-craft`, `blender-anim`, `ui-craft`, `fx-craft`,
`gamedev-game-testing` and `game-qa`. Every upstream file is byte for byte
identical to the pinned commit (`cmp` on all 71 files); the only added files are
the licence texts.

Upstream front matter is kept exactly as published. `game-feel` and the three
`juice-*` skills carry only `name` and `description`. Seven skills carry extra
keys and keep them on purpose, because the folders are byte-identical copies and
trimming the front matter would break the `cmp` check that proves it:
`art-craft`, `blender-anim`, `ui-craft` and `fx-craft` also carry `license: MIT`;
`gamedev-game-testing` also carries `license`, `compatibility` and `metadata`;
`game-qa` and `playtest` also carry `user_invocable` and `preamble-tier`. If the
strict two-key rule ever matters more than the byte-for-byte copy, those seven
are the files to trim.

`blender-anim` refers to a sibling `char-anim` skill that is not installed, so
`../char-anim/references/game-ready.md` does not resolve in this repository.
`playtest` (and `game-qa`) open with a shell preamble that writes local usage
logs under `~/.gstack/`; it makes no network call, and it runs only when a
skill is invoked by a developer, never during play.

Not installed from the agreed list: `game-audio` and `playtesting`
(`poorvith-mp/skills-gamedev`) and `game-accessibility`
(`mane23-ai/game-dev-agent-skills`). Both repositories return 404 on every
endpoint, so no licence could be checked and nothing was copied.

The third batch was installed on 9 December 2026: `save-systems`,
`dialogue-systems` and `audio-design` from
`gamedev-skills/awesome-gamedev-agent-skills`, plus `game-ui-ux`, `input-systems`,
`godot-audio`, `godot-shaders`, `godot-resources` and `godot-ui-control` from the
same repository, taken because they are Godot 4 specific or cover a need the
engine-neutral skills name and leave open; `particles-vfx` from
`jame581/GodotPrompter`; and `playtest` from `fagemx/gstack-game`, which replaces
the unavailable `poorvith-mp/skills-gamedev` playtesting skill. All 32 upstream
files are byte-identical (`cmp`).

None of the three live repositories ships a dedicated accessibility skill. The
four coverage needs are met by what is here: text size at TV distance and
projector contrast by `game-ui-ux` and `godot-ui-control`, remappable controls
by `input-systems`, and reduce-motion by `juice-principles` and `game-feel`.

Left out on purpose: `shader-programming` (engine-neutral; `godot-shaders` is the
Godot 4.7 one), and `godot-ui`, `responsive-ui`, `shader-basics`, `save-load` and
`audio-system` from `GodotPrompter` (they overlap the skills above).
`workflows/game-docs` was left out because this repository already keeps its own
docs regime (`MISSION_STATE.md`, `PLAN.md`, `docs/`). The `unity`, `unreal`,
`web-engines`, `other-engines`, `ebitengine` and `genres` groups were not taken:
no part of them fits a Godot 4 3D game for young children.

`godot-headless-harness` expects its sibling `godot-run` folder; both are kept
side by side here. The scripts use `${CLAUDE_SKILL_DIR}` and can also be run
directly with `bash`.

## Verification commands

```bash
# hibi parse gate + real PASS/FAIL verdict (set GODOT_BIN to the console build)
GODOT_BIN="$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe" \
  bash .claude/skills/godot-headless-harness/gate.sh --path godot --min 30

# Run an existing harness scene through the same runner
GODOT_BIN="$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe" \
  bash .claude/skills/godot-run/godot_run.sh --path godot \
  --banner '^PARSE-GATE: PASS' res://tools/ci/parse_gate.tscn
```
