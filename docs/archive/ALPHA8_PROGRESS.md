> **Archived milestone record — Alpha 8 is closed.** Alpha 8.5
> (`godot-alpha.8.5`, tag `960aa64`) was the final Alpha 8 release. This file is
> kept as history only: the live tracker is `ALPHA9_PROGRESS.md` and the active
> production phase is Alpha 9.1, *The Sleeping Star Tree*. Do not resume Alpha
> 8.3/8.4/8.5 assignments from this document.

# ALPHA8_PROGRESS

## Authority and reading order

The Master Agent Pack in `agent_pack/starlight_agent_pack/` is the owner
directive for the complete AA-quality game. Read, in order:

1. `START_HERE.md`
2. `MASTER_MISSION.md`
3. `specs/01_ENGINEERING.md`
4. `specs/02_GAME_DESIGN.md`
5. `specs/03_ART_PIPELINE.md`
6. `specs/04_TEST_RELEASE.md`
7. `reference/GAME_REFERENCES.md`
8. `reference/FREE_RESOURCES.md`
9. `playtest/ISSUES.md` and the playtest images

The pack is committed in this repository so a fresh agent can resume without
the original ZIP. Preserve the complete campaign objective, simplified
rendering, Windows-first delivery and internal Alpha 8 checkpoints. Do not
repeat obsolete capability evaluations. Do not reset or discard useful work.

## Current checkpoint

- Branch: `godot-development`
- Published baseline before this checkpoint: `godot-alpha.7` (`7cd1b3c`)
- Published release: `godot-alpha.8.1`, Windows-only developer preview
- Release commit: `120c156` (`120c1566c22f8d48bb0c4e51a9a955f74e722189`)
- Earlier local checkpoints: `85a4582` (code) and `feefeb7` (docs)
- Publication status: published; workflow run `47064881123` succeeded on
  3 December 2026. The release job re-downloaded and verified every asset.
- Latest checkpoint: Alpha 8.4 quest-feedback and companion pass (see the
  Alpha 8.4 section below); `godot/VERSION` is `godot-alpha.8.4`.
- Active task: publish and verify the 8.4 Windows QA preview, then continue the
  8.3 scatter-generator work that QA-008 needs.

## Completed in this checkpoint

### 8.1 Portable Windows data

- Exported Windows uses the executable directory, never the current working
  directory: `data/saves/{normal,dev}`, `data/settings`, `data/logs`,
  `data/screenshots`, `data/cache`.
- `StoragePaths.prepare()` returns a status; `Meadow` shows a grown-up warning
  when the folder cannot be written instead of silently using `user://`.
- Two extracted installs are independent. Moving the whole folder preserves
  progress. Settings are per profile.
- Old saves are **not auto-imported**. `legacyimport` in the developer console
  explicitly copies compatible Alpha 7 `user://` saves into the normal portable
  profile only when the target slot is empty. The Grown-ups corner still accepts
  an SH1 beta code.
- Tests cover test roots, A/B installs, relocation, read-only folders, corrupt
  slots, hostile data, profile isolation and explicit legacy adoption.

### 8.1 Developer console

- Hidden from normal play; enabled by `--dev`, `--developer`, or
  `data/developer.enabled`.
- Opens with F10 or backtick/tilde. Uses a separate `dev` save. Opening releases
  player input; closing restores mouse capture and gameplay.
- Commands: `help`, `status`/`position`, `savepath`, `teleport`, `respawn`,
  `noclip`, `collision`, `triggers`, `inspect`, `audio`, `audiostop`,
  `audioreplay`, `legacyimport`, `quests`, `questreset`, `lighting`, `shadows`,
  `fog`, `fps`, `screenshot`, `report`, `unlockall`, `newgame`, `reload`, `quit`.
- `report` writes a local diagnostic file under the portable data root.
- Full command reference: `godot/releases/DEVELOPER-CONSOLE.md`.

### 8.2 World integrity and lifecycle

- `_set_hub_object_active` now synchronises visibility, process mode,
  `StaticBody3D` collision layers, `Area3D` monitoring/monitorable state and
  audio players. Hiding a hub object stops its `AudioStreamPlayer` and
  `AudioStreamPlayer3D` children.
- Original collision layers are restored, not guessed. `ZapTarget` answer tiles
  keep layer 2.
- The opening-first meadow hides the station, market, workshop, garden, Sun
  Clock and grove trail until the three sunbeams are gathered. Meadow lessons
  remain active through `set_focus()`.
- `_add_tree_collision` and `_add_rock_collision` divide the authored radius by
  the visual node scale, fixing the oversized invisible tree collider and the
  meadow jump regression.
- Narration lifecycle logging and stale-cue cancellation remain covered by
  `narration_lifecycle_smoke`.

### 8.3 Initial art foundation

- `mossy_alpha8.glb` and `star_tree_alpha8.glb` are committed project-authored
  models with reproducible Blender scripts in `godot/tools/`.
- Mossy is a softer, rounder companion; the Star Tree has a layered canopy,
  lanterns, face, root flare and a warmer crown. Existing glow, rune ring,
  canopy lights, save sockets and ending path are preserved.
- The simple rendering default remains: no directional shadow, fog, glow or
  screen adjustment in the normal view. Ambient fill and exposure are tuned for
  the authored models.
- Current screenshots: `godot/docs/screenshots/alpha8/{title,lesson,solved}.png`
  at 1152×648. They are cloud software-rendered captures, not a quality verdict.

## Verification

- Headless full suite, 15 scripts, all exit 0; 14 print `0 failure(s)` (voice library exits 0 without a summary line):
  `slice`, `movement`, `collision`, `narration`, `progression`,
  `voice_library`, `hub_lifecycle`, `narration_lifecycle`,
  `developer_console`, `storage_paths`, `adventure` (140 checks),
  `quest`, `quest_campaign` (133 checks) and `parent_gate`.
- `hub_lifecycle_smoke` now also proves that hiding a hub object stops an audio
  player, disables collision and areas, and restores the saved layer.
- Windows x64 release export: native PE32+ executable, 176 MB, embedded GDPC
  pack. The exported pack contains `world/adventure/content.json`,
  `star_tree_alpha8` and `mossy_alpha8`.
- The Windows-only release ZIP contains the executable, `START-HERE.txt`,
  `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md` and `ASSET_CREDITS.md`.
- The release workflow re-runs the smoke suite, exports Windows, runs the
  adventure test against the exported pack, writes SHA-256 checksums, publishes
  the prerelease, re-downloads every asset and verifies checksums, tag target,
  archive contents and screenshot count.
- Android is not built for this preview. The Android preset and optional CI job
  remain in the repository.

## Known defects and limits

- **No Windows hardware run, gamepad/touch test, child test or listening test.**
  The build machine is Linux; a green export is not a Windows playtest.
- The title card still covers part of the Star Tree at some 1280×720
  compositions. A dedicated title camera or card shift is still required.
- Some ground areas still read flat; the turquoise stripe/ripple cause is not
  fully isolated. Follow the isolation procedure in the Master Pack.
- Blender 4.3.2 segfaults headless here (`Segmentation fault`). The committed
  GLBs are usable, but live mesh iteration needs Blender 4.5+ or another
  reproducible mesh tool.
- The five island adventures and character animation are not yet at the
  Master Pack's complete-campaign or AA-quality bar.
- Voice, music and mixing have not had a human listening pass.
- Alpha 7 native saves require the explicit `legacyimport` step; there is no
  automatic adoption.

## Exact next production task

1. Owner extracts the published Windows ZIP into a new writable folder, runs
   the console checklist in `DEVELOPER-CONSOLE.md`, and records the exact hub
   stuck point with `status`, `collision`, `triggers`, `inspect` and `report`.
2. Fix that reproduced collider or trigger, then repeat the ordinary walking
   route and the five island routes.
3. Run the matching before/after screenshots at 1280×720 for the title, hub and
   each island, then start the 8.3 world-composition and ground-art pass.
4. Do not publish another release until the owner's playtest notes are
   consolidated.

## Commands

```bash
E=/workspace/tools/Godot_v4.7.2-stable_linux.x86_64
$E --headless --path godot --audio-driver Dummy --script res://tests/hub_lifecycle_smoke.gd
$E --headless --path godot --audio-driver Dummy --script res://tests/developer_console_smoke.gd
$E --headless --path godot --audio-driver Dummy --script res://tests/storage_paths_smoke.gd
$E --headless --fixed-fps 60 --path godot --script res://tests/adventure_smoke.gd
```

## Release record

- Tag: [`godot-alpha.8.1`](https://github.com/kidseib/starlight-hollow/releases/tag/godot-alpha.8.1)
- Tag target: `120c1566c22f8d48bb0c4e51a9a955f74e722189`
- Workflow: [`47064881123`](https://github.com/kidseib/starlight-hollow/actions/runs/47064881123)
  — `prepare`, `windows-preview` and `adventure-alpha-release` succeeded;
  `android-preview` was intentionally skipped for this Windows-only preview.
- Release notes: `godot/releases/godot-alpha.8.1.md`
- Assets: Windows x64 ZIP (108,424,888 bytes), screenshots ZIP (1,919,639
  bytes), three PNGs, `START-HERE.txt`, `DEVELOPER-CONSOLE.md`,
  `PORTABLE-SAVES.md`, `ASSET_CREDITS.md` and `SHA256SUMS.txt`.
- Independent verification after publication: every SHA-256 entry passed; the
  ZIP contained exactly `StarlightHollow.exe`, `START-HERE.txt`,
  `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md` and `ASSET_CREDITS.md`; the EXE
  began with `MZ` and contained `GDPC`; the screenshots ZIP contained exactly
  three PNGs. CI also ran the exported pack through `adventure_smoke` and got
  0 failures.

## Alpha 8.2 — autonomous QA pass

Performed without owner playtesting. Full detail in `QA_REPORT.md`; the
machine-readable tracker is `qa-defects.json`.

**Fixed this pass**

- QA-001 Arrival view blocked by scenery: `island_runtime._scenery_exclusions()`
  now clears 6.5 m around `definition.spawn` and widens the arch exclusion from
  3.2 m to 6.5 m.
- QA-002 Bald foreground: `storybook_scenery.gd` lets grass grow at 40 % of the
  exclusion radius so the bubble is clear without stripping ground cover.
- QA-003 Companion in the lens: `honey.gd::_keep_clear_of_camera()` holds a
  2.2 m minimum distance from the active camera.
- QA-004 Hidden quest items kept a live `ZapTarget`: `island_quest.gd` toggles
  visibility and collision layer together through `_set_item_shown()`.
- QA-005 Codex input leak: explorer marks the event handled, HUD exposes
  `codex_open()`, meadow closes the codex on Esc/pause/codex.
- QA-006 Console `screenshot` reported success in headless; tab completion now
  fills a unique match.
- QA-007 Stale engine captures under llvmpipe: `qa_base.gd` settles before
  reading the viewport and `qa_run.sh` cross-checks with an X grabber.

**Evidence**

- `godot/tools/qa/run_suite.sh`: 24 scripts, 0 failures.
- `qa_playthrough_b.gd`: 70 checks, 0 failures. `qa_playthrough_c.gd`: 73
  checks, 0 failures over eight full island cycles (nodes 2063 → 2067, static
  memory 91.1 MB → 98.3 MB, 6 orphans).
- `qa_visual_tour.gd`: 25 captures across the title, cinematic, first playable
  moment and all seven islands. Before/after pairs in
  `godot/docs/qa/alpha82/`.
- New `tests/storage_recovery_smoke.gd`: truncated slot recovery, double
  corruption, hostile revisions, tampered legacy codes, settings round trip.

**Still open**

- QA-008 Stacked rock plates at the falls rim read as floating at distance
  (baked into the imported terrain; hiding the candidate meshes did not remove
  it, so it belongs to the Alpha 8.3 terrain-rim work).
- QA-009 Two meadow path lanterns in the spawn sightline.
- QA-010 `Lantern Hollow • Lantern Hollow` duplicate chapter title.
- QA-011 Washed horizon band on every island.

**Limitations.** No Windows executable run, no GPU timing, no human listening
test, no child playtest. All frame times come from llvmpipe software rendering.

## Next production action

1. Begin Alpha 8.3 foundational art and world design: terrain and path language
   per island, a horizon and terrain-rim treatment that keeps the palette and
   fixes QA-008 and QA-011, and the prop-placement rules learned from QA-001 and
   QA-002 baked into the generators. Re-run `qa_visual_tour.gd` and compare the
   `10-*-arrival` captures after each change.

### Release record — godot-alpha.8.5

- Tag: `godot-alpha.8.5` (QA repair checkpoint, Windows-only prerelease)
- Notes: `godot/releases/godot-alpha.8.5.md`
- Build: exported with Godot 4.7.2 stable, `embed_pck`, preset "Windows Desktop"
- Assets: Windows x64 ZIP, screenshots ZIP, `START-HERE.txt`,
  `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md`, `ASSET_CREDITS.md`,
  `SHA256SUMS.txt`
- Not verified: the EXE was never launched on Windows or under Wine; there is no
  Wine in the build container.

### Release record — godot-alpha.8.2

- Tag: [`godot-alpha.8.2`](https://github.com/kidseib/starlight-hollow/releases/tag/godot-alpha.8.2)
- Tag target: `2c9967cf90226277cd1aba3f349b9fd67afbcb63`
- Workflow: [`47090011141`](https://github.com/kidseib/starlight-hollow/actions/runs/47090011141)
  — `Read Godot version`, `windows-preview` and `adventure-alpha-release`
  succeeded; `android-preview` was intentionally skipped for this Windows-only
  preview.
- Release notes: `godot/releases/godot-alpha.8.2.md`
- Assets: Windows x64 ZIP (108,424,775 bytes), screenshots ZIP (1,704,945
  bytes), three PNGs (`title`, `lesson`, `grove`), `START-HERE.txt`,
  `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md`, `ASSET_CREDITS.md` and
  `SHA256SUMS.txt`.
- CI verification inside the release job re-downloaded every asset, checked
  every SHA-256 entry, confirmed the EXE starts with `MZ` and contains `GDPC`,
  confirmed the screenshots ZIP holds exactly three PNGs, and ran
  `adventure_smoke` against the exported pack.
- Not verified: real Windows hardware, real GPU frame times, human listening,
  child playtesting. See `QA_REPORT.md` section 11.

## Alpha 8.3 — foundational art (started)

First change landed after the 8.2 build:

- **Horizon depth.** `storybook_scenery.gd::_build_horizon()` used one ring of
  flat unshaded blobs, which read as a pale band with a hard edge. It now builds
  two rings (a pale far ridge at 78–98 m and a deeper near ridge at 54–72 m),
  each shaded by a small height-fade shader that mixes the ridge tint toward
  the sky at the crown. No fog, bloom or post-processing was added; this is
  still simplified rendering.
- Before/after: `godot/docs/qa/alpha82/horizon-grove-before.png` and
  `horizon-grove-after.png`. Fast suite passes and `qa_visual_tour` reports 7
  checks, 0 failures after the change.

- **Arrival framing.** QA-009 removed the meadow lantern that stood 3 m inside
  the spawn view (`SPAWN_POINT` clearance in `meadow_world.gd`). QA-012 fixed
  Lantern Hollow, whose baked lantern stand sat dead centre on the spawn axis:
  `meadow.gd` now honours an optional per-zone `spawn_yaw`, and the hollow uses
  0.42 rad so the stand frames the right third and the moon is visible.
- **Chapter copy.** QA-010 renamed chapter 6 from the duplicate `Lantern Hollow`
  to `The Wishing Lights`.
- **Regression coverage.** New `tests/arrival_view_smoke.gd` (registered in
  `tools/qa/run_suite.sh` as `arrival_view`) asserts every zone loads facing its
  landmark within 65° and that the spawn has ground under it. Hollow measures
  24°, every other zone 1° or less.

### 8.3 ground cover and path language (this pass)

- **Meadow ground cover (QA-013).** `assets/nature/Grass.glb` is authored in
  millimetres, so the old 0.55-1.3 scale produced 2 cm tufts and the meadow
  floor rendered as a bare plane. The meadow now instances
  `Scenery.grass_clump_mesh()` (metre-scale, 11 blades) at 16 000 clumps biased
  toward the playable heart, and flowers use the matching procedural mesh.
- **Ground map repaint.** `tools/art/paint_meadow_ground.py` bakes
  `assets/nature/meadow_ground.png` (2048², seamless) from the meadow's `PATHS`
  and pond data: organic tone variation, soft path shoulders, worn tread. The
  matching `meadow_detail.png` is now multi-octave noise sampled at two scales
  in `meadow_ground.gdshader`, so close-up ground has texture instead of flat
  colour.
- **Island trails (QA-014).** New `world/adventure/island_paths.gd` builds a
  terrain-following ribbon from the arrival point to the landmark and from the
  landmark to every station and portal, with a soft alpha edge and a
  deterministic bow. Ribbons raycast only against collision layer 4, which the
  walkable terrain now also occupies, so they cannot climb trees or stations
  (QA-016).
- **Island turf (QA-015).** 16 000 clumps at 0.26-0.52 scale, and the island
  terrain shader gains a second detail octave so ground reads as grass rather
  than a flat plane.
- **Verification.** Full headless suite (25 scripts) passes;
  `qa_playthrough_b` 70 checks, `qa_playthrough_c` 73 checks and
  `qa_visual_tour` 7 checks all pass. Captures:
  `godot/docs/qa/alpha83/{meadow-ground,island-trails}-*.png`.

Still to do for 8.3: the rim-cliff treatment (QA-008), landmark silhouettes
that read from the arrival point, reducing signboard clutter, and baking the
prop-placement rules from QA-001/QA-002 into every generator. 8.4 then covers
character models and animation.

## Alpha 8.4 — quests explain themselves (this pass)

- **Ordered letters (grove).** `world/adventure/quest_rules.gd` honours an
  `ordered` flag: a letter is only accepted when it is the next one in the
  word. `quests.json` marks the grove quest ordered and gives S/U/N order 1-3.
  An early letter is refused, stays in the player's hands, and the socket ring
  pulses so the refusal is visible without text.
- **Quest feedback.** `island_quest.gd` builds socket rings for the target,
  lights each one as it fills, shows a carried-item icon, raises a framed word
  banner when the last item lands, and shivers the waterwheel rotor on a wrong
  number (`jam`). `signal fumbled` drives the "try once more" line.
- **Companion reactions.** `honey.gd` gains an emote set (`greet`, `excited`,
  `curious`, `sad`, `celebrate`) with a squash-and-bob, and a three-piece
  curved mouth so each state reads at gameplay distance.
  `island_runtime.gd` wires it to friend greetings, lesson completion, quest
  changes, quest completion and refused answers.
- **Floating stage art (QA-017).** Every island showed all the mechanisms in
  its `*-puzzles.glb`, including the ones it never attaches. `_hide_unused_stages()`
  hides every `Puzzle*` node that no puzzle registered.
- **Harness fix (QA-018).** `qa_base._capture()` deleted nothing, so a repeated
  run into the same directory returned the earlier frame. It now removes the
  target first; the CI release capture rejects byte-identical or undersized
  shots and ships `CAPTURE.txt` naming the commit.
- **New reusable scenarios.** `tools/qa/qa_mechanics.gd` (13 checks, 12
  captures: sockets, refusal, banner, wheel jam, repaired wheel, Honey guide
  and emotes) and `tools/qa/qa_honey_emotes.gd` (9 checks, 6 closeups), plus
  `tools/qa/qa_probe_island_meshes.gd` for isolating merged island meshes.
- **Evidence.** `godot/docs/qa/alpha84/{grove-arch,stage-art}-before-after.png`
  and `honey-emotes.png`.
- **Still open.** QA-008 (grey slabs at the falls horizon) is baked into
  `falls.glb`; hiding `Mesh` and `Mesh2` did not remove it, so it needs the
  scatter generator rather than a runtime fix.

## Alpha 8.5 — autonomous QA pass, campaign restored (this pass)

- **QA-021 (P1, campaign blocker).** `GroveStory._on_word_complete()` was
  connected to `IslandQuest.completed(quest)` with a zero-argument signature.
  Godot logged "Error calling from signal 'completed'..." and aborted the emit
  chain, so the grove Starberry never spawned, the falls arch stayed asleep and
  the campaign stalled on island two. The handler now takes the quest. Proof:
  `tests/quest_campaign_smoke.gd` went from 4 failures plus null-quest cascade
  to 143 checks, 0 failures.
- **QA-022 (P1, world integrity).** The grove storybook landmark had no
  collision: the player could stand inside the pages and the camera went blank.
  Giving it a box collider then blocked the `grove-f` station approach ray and
  made that lesson unsolvable, which is the same campaign stall by another
  route. Fixed by collider + moving the landmark to `(14, 0, -2)`, clear of
  every station approach.
- **QA-023 (P2).** Honey's follow offset moved from `(1.45,1.58,-4.25)` to
  `(1.85,1.74,-5.1)` with a 3.1 m camera-clearance sphere. She no longer covers
  a third of the frame when the player turns toward her.
- **QA-024/025 (P2/P3).** Letter rescuers now prompt "tickle the sleepy letter
  free" instead of the shell wording, and the carried glyph shrank to 0.22 m so
  it clears the narration panel.
- **QA-026 (P2, tooling).** `qa_base._walk_to()` gained stuck detection with
  alternating sidestep and jump dodges. Consecutive grove runs previously
  failed different letters (a props collision, not a game defect); the scenario
  is now deterministic at 13/13 in 79 s.
- **Verified this pass.** `tools/qa/run_suite.sh` 25/25 scripts, 0 failures;
  `tests/quest_campaign_smoke.gd` 143 checks, 0 failures; `qa_visual_grove.gd`
  13 checks, 0 failures; 7 fresh captures reviewed
  (`godot/docs/qa/alpha85/`).
- **Investigated, not a defect.** The completed word banner looked mirrored in
  the 8.4 capture. The atlas cell and the sibling socket glyphs are correct;
  falling confetti occluded the letters. A forced `flip_h` made it worse, so no
  change shipped.
- **QA-027 (P2, tooling).** The fresh-player scenario aimed at `game.mossy`,
  the marker left at the old beam point after Mossy flies home, so the first
  sunbeam was unreachable and four checks failed from the opening on. It now
  aims at `mossy_creature`, and `_walk_to()` takes an optional `stop_when`
  callable so a walk can end the moment an arch has moved the player.
- **Playthroughs after the fixes.** A (fresh player, normal walking and zapping
  through the opening into the grove) 12/12; B (exploratory, islands out of
  order, every optional interaction) 70/70; C (stress: repeated travel, save,
  reload, quest resets) 73/73. `tools/qa/run_playthroughs.sh` runs all three.
- **Export check.** The Windows build was exported from this commit and the
  embedded pack was booted on the Linux 4.7.2 engine: title renders, Enter
  starts the opening cinematic, no script errors. Windows itself is unverified.
- **Still open.** QA-008 (baked falls rim slabs), QA-020 (pale stone discs),
  and the wide light/dark ground banding, which is baked into the merged island
  meshes and needs the scatter generator rather than a runtime patch.

## Next production action

Fix the baked terrain banding and the falls rim slabs in the island scatter
generator (QA-008, QA-020), adding the rule that no solid landmark may sit
within 8 m of a lesson approach point. Then resume Alpha 8.3 landmark
silhouettes and signboard decluttering ahead of 8.4 character animation.
