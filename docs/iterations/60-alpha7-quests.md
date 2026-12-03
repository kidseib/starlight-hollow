# Alpha 7 — five island quests and a composed score

Date: 3 December 2026
Branch: `godot-development`
Base: `5a02a7b` (Alpha 7 fundamentals pass)

## What changed

The islands had 27 signs and a shared zap-the-card verb. Alpha 7 now gives each
of the five Starberry islands one optional, spoken adventure with a different
physical verb:

| Island | Quest | What the child does |
|---|---|---|
| Letterleaf Grove | The Lost Letters | Zap caged letterlings, carry them to the Sun Arch |
| Tallybrook Falls | The Counting Wheel | Carry paddles 1, 2, 3 to the wheel in order |
| Pattern Peaks | The Remembering Stones | Step on rune stones in the order the board shows |
| Storysong Glade | The Missing Story | Find pages and stage them at the story backdrop |
| Pebblecount Cove | The Tidewreck Chest | Use the Leafwhisk to free shells, then fill the chest |

Quest content is data in `godot/world/adventure/quests.json`. `QuestRules`
holds the pure order and completion rules; `IslandQuest` builds the 3D pieces
and owns the interactions. Each quest pays six sparkles, speaks its steps,
updates the HUD and Pip guidance, makes Honey cheer, and plays rescue, place and
win cues.

Six new GLBs were authored by `godot/tools/build_quest_models.py`: letterling,
wheel paddle, rune stone, story page, treasure chest and cove shell. The script
uses Blender's bundled Python with the system NumPy path; the invocation is
documented in the script header.

Every island theme now has its own root, scale, tempo, motif and chord movement.
The old generator was a shared random arpeggio.

## Save compatibility

`AdventureSave` adds `quests` and `quest_items`. Both are sanitised against the
known quest ids and item ids on load. Old saves default to empty. A completed
quest pays its sparkles through `sparkles()`, so a reload cannot pay twice.
Hostile ids are rejected.

## Failure and soft-lock rules

- A wrong wheel paddle is returned to its hiding place, not consumed. The child
  can pick up the correct next number.
- A wrong pattern step does not reset earned steps.
- A wrong place or wrong letter is a spoken hint, never a loss.
- Quest completion is optional; the sign path and Starberry still work without
  it.

## Verification run

Headless, Godot 4.7.2, this tree:

- `slice_smoke.gd`: 20 pass.
- `movement_smoke.gd`: 12 pass.
- `collision_smoke.gd`: 103 pass.
- `voice_library_smoke.gd`: 5 pass.
- `narration_smoke.gd`: 6 pass.
- `opening_smoke.gd`: 22 pass.
- `progression_smoke.gd`: 18 pass.
- `art_style_smoke.gd`: 35 pass.
- `moving_targets_smoke.gd`: 6 pass.
- `music_smoke.gd`: 9 pass.
- `quest_smoke.gd`: 58 pass, including a real zap ray, placement, all five
  quests, wrong-order recovery, reload and hostile ids.
- `quest_campaign_smoke.gd`: 133 pass through the normal arches and signs, all
  five Starberries, real zap rays, the Leafwhisk switch, stepping, spoken
  guidance, Honey reactions, rewards and reload.
- `adventure_smoke.gd`: 140 pass.

`quest_tour.gd` produced five 1280×720 Xvfb/OpenGL captures with the quest HUD.

## Published

`godot-alpha.7` was published from commit `7cd1b3c` by workflow run
`47035749659`. The release carries Windows x64 and Android arm64 builds,
thirteen screenshots, `SHA256SUMS.txt` and `ASSET_CREDITS.md`; the pipeline
re-downloaded and verified every asset. Runtime packs exclude tests, docs,
tools, releases and build output.

## Not tested

- No Windows or Android hardware playtest.
- No child playtest.
- The cove shells were verified with the Leafwhisk in the headless control test,
  not by hand on a device.
