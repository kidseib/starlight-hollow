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

The upstream installers target a user-level Claude Code installation. Because
this project needs the skills committed with the repository, the skill folders
were copied intact (including `SKILL.md`, scripts, templates and references),
with the upstream `LICENSE` beside each skill. Source and licence rows are in
`docs/ASSET_CREDITS.md`.

`level-design` is Apache-2.0, so its folder carries both the upstream `LICENSE`
and `NOTICE`. `onboarding-and-teaching` is MIT. Both were installed on 9 December
2026 with no local edits beyond adding the licence files, and both keep only the
front matter fields `name` and `description`.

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
