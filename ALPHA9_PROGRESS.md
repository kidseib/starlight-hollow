# Starlight Hollow — Alpha 9/10 checkpoint history

> **Live state moved.** `MISSION_STATE.md` is now the authoritative tracker for
> Mission mode. Keep this file as the detailed Alpha 9–10.8 history; do not
> resume its "Next action" sections as an active plan. Alpha 8 is closed and
> archived at `docs/archive/ALPHA8_PROGRESS.md`.

- Brief: `docs/ALPHA9.1-REFERENCE.md` (transcription of
  `docs/reference/Starlight_Hollow_Alpha_9_1_Agent_Reference.docx`)
- Branch: `godot-development`
- Published baseline: `godot-alpha.9.1`, tag `fe82728`
- Engine: `/workspace/tools/Godot_v4.7.2-stable_linux.x86_64`
- QA findings: `QA_REPORT.md`, `qa-defects.json`
- Working directory for engine commands: `godot/`

## 1. Mission for Alpha 9

One complete 20–30 minute opening adventure that a five-to-seven-year-old can
finish alone, played with normal input from a fresh save: Sunbeam Meadow →
Letterleaf Grove → back to the Meadow. It is a production benchmark, not a
prototype: authored places, expressive characters, storytelling, animation,
sound and visible world transformation. Educational activities are consequences
of the adventure, never a shooting gallery.

## 2. Checkpoints

| Checkpoint | Scope | Status |
| --- | --- | --- |
| 9.1 | The Sleeping Star Tree — Meadow and Grove | published for Windows |
| 9.2 | The River of Numbers — Falls and Peaks | validated Windows development preview |
| 9.3 | Stories and Secrets — Storysong and Cove | automated gate passed, Windows development preview |
| 9.4 | The Wishing Lights — Hollow, finale and postgame | QA passed, release workflow running |
| 9.5 | Connected campaign validation, refinement, balancing | complete fresh-save route verified |

These are production checkpoints, not stopping points. Do not ask for owner
feedback between them.

## 3. Alpha 9.1 beats and acceptance

| Beat | Target | Player outcome | Status |
| --- | --- | --- | --- |
| Opening cinematic | 2 min | Understand why the Star Tree matters | existing, needs staging/voice work |
| Meet Honey | 4 min | Learn movement and interaction | existing, needs a real demonstration route |
| Rescue Mossy | 5 min | Help a friend and discover a secret | working (Alpha 8.5) |
| Restore first branch | 4 min | See the hub change; unlock Grove | working; transformation is thin |
| The Lost Letters | 10 min | Rescue Letterlings, form SUN, find Star Seed | working (Alpha 8.5); pickups too uniform |
| Return of the light | 5 min | Restore tree; celebrate; reveal Falls | works and is visible as of this pass (QA-028/029/030 fixed) |

Acceptance (from the brief, not yet met unless a row below says so):

1. Opening establishes story and motivation; the first meaningful interaction
   is understandable within 60 seconds of gaining control.
2. At least five distinct purposeful interactions.
3. Three recognizable expressive characters (Honey, Mossy, Grove Guardian).
4. Two optional secrets or discoveries.
5. Intentional Meadow and Grove layouts with recognizable landmarks.
6. Natural educational activities and a visible world transformation.
7. Continuous music, narration and interaction sound; forgiving retries.
8. Ordinary-input progression from a fresh save to the next chapter, no
   `unlockall`, no teleport shortcuts, no state mutation.
9. Reliable portable saves, reloads, collision and developer tools.
10. Fresh screenshots and, where practical, short recordings.

## 4. What already works and must not be rebuilt

Verified in the Alpha 8.5 pass (see `docs/archive/ALPHA8_PROGRESS.md`):

- Mossy Puff rescue (Leafwhisk on tangled vines), her homecoming and resident
  behaviour.
- Leafwhisk Letterling rescues, ordered S-U-N arch, socket progress, refusal and
  completion feedback, Starberry reward and grove→falls travel.
- Portable storage, developer console, save/reload, codex, comfort settings.
- Graphical QA harness: `godot/tools/qa/qa_run.sh`, `run_suite.sh`,
  `run_playthroughs.sh` (scenarios A/B/C).

## 5. Alpha 8 defects carried into Alpha 9

Fix these inside the regional work they belong to. They must not consume a
milestone of their own.

| ID | Severity | What | Where it belongs |
| --- | --- | --- | --- |
| QA-008 | P2 | Grey slabs baked into the falls rim mesh | 9.2 (Falls) |
| QA-020 | P3 | Pale stone discs repeat across islands | any regional art pass |
| — | P2 | Wide light/dark wedge banding on island ground | terrain generator pass |
| — | P2 | Dark seam where the island mesh meets the horizon | terrain/horizon pass |
| — | P2 | Landmarks are primitive blockouts | 9.1 Meadow/Grove, then each region |
| — | P2 | Signboard/quiz clutter repeats identical station furniture | 9.1 |

## 6. Validation gates (mandatory, every checkpoint)

1. `godot/tools/qa/run_suite.sh` — full suite, 0 failures.
2. `tests/quest_campaign_smoke.gd` — campaign chain intact.
3. `tools/qa/run_playthroughs.sh` — scenarios A, B and C all 0 failures.
4. A graphical capture of the changed area, inspected by eye.
5. Windows export builds and its resource pack boots (Linux engine check).

A red gate is never reported as green. If the container is recycled, reinstall
the tooling and re-run rather than trusting earlier output.

## 7. Done in the first 9.1 pass (3 December 2026)

- **Return of the light** (QA-028, QA-029): the carried star now waits on the
  path in front of the trunk instead of inside the collider at canopy height,
  flies into the crown when zapped, and unfolds 22 new leaf clusters; the tree
  stays bright through later `_update_tree()` calls. `tree_unfold` is live code
  again instead of a dead variable. Mossy celebrates if she is home.

- **Rendering** (QA-030): linear tonemapping at exposure 0.86 with ambient 0.52
  and sky contribution 0.28. The canopy renders (0.37, 0.55, 0.35) against its
  (0.28, 0.57, 0.34) albedo; it used to render (0.75, 0.98, 0.76). Evidence in
  `godot/docs/qa/alpha9/`.

- **Harness**: `godot/tools/qa/qa_return_of_light.gd` (12 checks, graphical,
  normal input) and `godot/tools/qa/qa_probe_tree_meshes.gd` (mesh/albedo probe
  that traced the "floating white blobs" to the background cloud sprites).

- **Gates**: `SUITE PASSED`, playthroughs A 12/12, B 70/70, C 73/73, grove
  visual 13/13.

## 8. Next action

Continue 9.1 in this order:

1. **Star Tree landmark (partly done).** QA-031: `_style_star_tree()` was dead
   code that recoloured the Alpha 2 placeholder tree, so `wish-tree-static` and
   its `Mesh3`-`Mesh7` canopy were drawn on top of the imported tree. The
   placeholder is now hidden and three tiers of round tapered limbs with leaf
   tips reach into the canopy, which removes the umbrella silhouette from the
   path. Remaining: a small asterisk of imported limb boards still shows at the
   trunk top, and the face sits above a child's eye level. Use
   `tools/qa/qa_probe_tree_meshes.gd` (it prints node paths and bounding boxes
   for every mesh near the tree) before guessing which node owns a mesh again.

2. **Meadow composition.** Move the two lesson stations and the curios onto one
   coherent route from the spawn to the tree, with the honey guide path, so the
   first sixty seconds read as a village rather than a field of stations.

3. **Honey demonstration.** The opening line asks the child to follow; make the
   first 60 seconds a demonstration (walk, jump a small obstacle, greet a
   character) instead of three collectible targets.

4. **Grove arrival.** Replace the bare dirt wedges and the repeated letter
   signboards with authored rescue spaces; the Guardian already introduces the
   Lost Letters.

## Grove rescue and opening checkpoint (3 December 2026)

- Honey leads toward the current Meadow objective and demonstrates a rising hop near the floating sunbeam. Reduced motion keeps the guide direction and skips the animated hop. Sandstone stepping markers lead into the jump clearing.
- The Grove now has a treadle for U and a spring cap for N. S still uses the Leafwhisk. The tool-based rescue remains available. The released Letterling reacts at pickup, and the arch still checks S–U–N and refuses out-of-order letters.
- Established CC0 tree assets frame the Sun Arch. The Seed glade has a visible threshold, grounded steps, and a passage that clears when the word is finished. Returning to a completed Grove restores that state. The Star Tree face is below the crown, facing the Meadow path.
- Focused quest coverage exercises standing on the treadle, standing harmlessly on the spring, landing to free N, placing both letters, and charging the completion reward exactly once. The fresh graphical scenario now continues beyond Grove arrival to test the rescue, return, planting, and Falls reveal.

| Campaign part | Evidence and remaining gate |
| --- | --- |
| 9.1 Meadow opening | Fresh graphical walking, Leafwhisk rescue and jump exercised. Child timing, spoken comprehension and an authored cinematic pass remain open. |
| 9.1 Lost Letters | The normal-input route completed the three rescues and S–U–N. Contextual rescue narration and visual refinement remain open. |
| 9.1 Return of the light | The normal-input route returned the Seed, restored the tree and reached the Falls reveal. Final cinematic staging and human listening remain open. |
| 9.2 Falls and Peaks | Existing playable content. Art and interaction production is pending the 9.1 gate. |
| 9.3–9.5 | Existing playable coverage varies by chapter. Production and campaign acceptance remain open. |

Next, replace the generic Grove rescue guidance with contextual recorded lines, refine the character and cinematic staging, and repeat the complete graphical gate before publishing 9.1.

### Evidence

The fresh headless input route passed 23 checks from the title through the Falls reveal, using injected movement and touch look/use. No teleport or progress override was used on that route. Separately, the diagnostic images under `godot/docs/qa/alpha9/opening-route/` show the grounded tree, framed arch and relocated treadle. The Windows x64 export booted its embedded resource pack with Linux Godot. This is a development checkpoint. The complete final-revision graphical release gate, human listening, and child/device playtesting remain open.

The integrated headless suite passed all 25 scripts, including the campaign
smoke. The expanded graphical A route also passed all 23 checks with
keyboard/mouse and rendering enabled during capture windows. Scenario B passed
70 checks on the first checkpoint. The continuously rendered C retry at
640×360 passed all eight travel cycles and the node, memory, pause and save
checks printed before the software-rendering timeout. The final frame sample
and capture remain open, along with final-revision B. The Windows x64 build is
available as a [GitHub Actions preview](https://github.com/kidseib/starlight-hollow/actions/runs/47186149469/artifacts/15766496241).

## Alpha 9.1 completion pass (3 December 2026)

This pass finished the presentation work Codex's checkpoint left open, then ran the
full gate from the brief. No working system was rebuilt and no Alpha 8 content was
restored.

### Art and feel

- **HUD glyphs.** `godot/assets/fonts/DejaVuSans.ttf` (Bitstream Vera licence,
  credited in `godot/ASSET_CREDITS.md`) is now the fallback face for the HUD, so
  hearts, stars, arrows and control hints draw instead of tofu boxes.
- **Stations.** The floating triangle prism is gone. `lesson_station.gd` builds a
  timber booth with a hanging lantern, garland, moss ring and stepping stones,
  and keeps the approach corridor and aim ray clear.
- **Star Tree.** Three bark limbs with layered leaf boughs replace the glowing
  boulder clusters. The restored state adds foliage, warms the bough material,
  raises a golden star (depth-test off so the crown cannot swallow it) with a
  halo, opens a soft shaft of light and fires a ring of rising motes. The boughs
  unfurl one after another, or appear at once in reduced-motion mode.
- **Meadow village.** Welcome gate, signpost, split-rail fences, barrels, a
  beehive nook, a woodpile and a bench dress the spawn path.
- **Grove clearing.** A terrain-following moss carpet with a soft edge and
  several hundred three-blade tufts covers the bare dirt fan, held off the
  trail, the arch corridor and the letter spots. The arch gains timber plinths,
  ivy, hanging lanterns, bunting and a moss crown. The three rescues sit in a
  vine bower, a log den and a mushroom ring, all non-solid so the answer ray and
  walk routes stay clear.
- **Honey.** Pivoted wing roots with a second under-wing lobe and translucent
  membrane replace two flat white ovals, and brows now carry curious, happy and
  worried expressions. Flap, hover bob and expression are unchanged elsewhere.
- **Characters and voice.** The Grove Guardian wears a bark cloak and leaf
  collar and faces the arrival path. It speaks the Grove intro in person once
  per save; the zone intro no longer plays the same clip from empty air first.
- **Imported dressing.** The translucent `pocket-static*` shell baked into
  `grove-puzzles.glb` is hidden; it used to project as a hard-edged green wedge
  over most of the Grove view.

### Gate

| Requirement | Result | Evidence |
| --- | --- | --- |
| Fresh-save Meadow → Grove → Meadow → Falls with ordinary input, no overrides | **PASS** | `qa_playthrough_a`: 23 checks, 0 failures |
| First meaningful interaction understandable inside 60 s | **PASS (automated)** | Route A reaches the first sunbeam from the title with the on-screen prompt; no human timing test |
| At least five distinct purposeful interactions | **PASS** | Zap, Leafwhisk, jump-catch, treadle, spring landing, word placement, arch travel, star planting |
| Three expressive, recognisable characters | **PASS** | Honey (wings, brows, emotes), Mossy Puff, Grove Guardian (cloak, staff, moods) in the fresh captures |
| Three mechanically distinct Letterling rescues | **PASS** | Vines/Leafwhisk, log/treadle, mushroom/spring; `qa_visual_grove` 13 checks, 0 failures |
| Two functional optional discoveries | **PASS** | Route B inspects every curio and secret: 70 checks, 0 failures |
| Contextual spoken guidance for required objectives | **PASS (structural)** | Recorded lines fire from the owning quest step and the Guardian; no human listening |
| Intentional environments and readable landmarks | **PASS with carried cosmetic notes** | Arch, Star Tree, booths and glade read in the fresh captures; inherited terrain bands remain |
| Visible Star Tree restoration and staged celebration | **PASS** | Route A checks the planted Seed; restored star, halo, light shaft and bough unfurl in `a91-08-star-restored.png` |
| Music, narration and interaction sounds | **PASS (structural)** | `music_smoke`, `voice_library`, `narration` and `narration_lifecycle` inside the suite |
| Save and reload across major story beats | **PASS** | Route C: 73 checks, 0 failures, including save, reload and reset |
| Full regression, campaign and graphical A/B/C | **PASS** | Suite 25/25 scripts; A 23/23, B 70/70, C 73/73 |
| No known reproducible crash, data loss, blocker or major 9.1 defect | **PASS** | `qa-defects.json`: no open P0/P1/P2 gameplay defect; QA-011 carried as cosmetic |
| Fresh inspected screenshots and successful Windows export | **PASS** | `build/qa/a91h/` captures inspected; Windows x64 export and embedded-pack smoke below |

### Evidence

- `tools/qa/run_suite.sh`: 25 scripts, `SUITE PASSED`.
- `qa_playthrough_a`: 23 checks, 0 failures, 266 s.
- `qa_playthrough_b`: 70 checks, 0 failures, 31 s.
- `qa_playthrough_c`: 73 checks, 0 failures, 393 s.
- `qa_visual_grove`: 13 checks, 0 failures, 110 s.
- `qa_alpha91_shots`: title, cinematic, Meadow opening/path, Star Tree before,
  restored star, Grove arrival, Guardian and rescue captures; reviewed by eye.
- Windows x64: `StarlightHollow.exe` exported with the embedded pack and its
  `adventure_smoke.gd` run mounted from the executable.

### Carried and open

- QA-011 (washed horizon band) is cosmetic, inherited from the island mesh, and
  carried into 9.2; QA-008/009/010/020 are P3 cosmetic notes.
- No child playtest, no human listening, no gamepad, no Windows hardware; the
  20–30 minute pacing target is unmeasured.
- The Grove glade curtain is solid until the word completes; the route walker
  needed a held sidestep to round it, which is also how a player would pass it.

### Publication status

The Windows prerelease was published at `fe82728`. The successful release
workflow followed a capture fix that explicitly selects the Leafwhisk for the
Grove. [Release](https://github.com/kidseib/starlight-hollow/releases/tag/godot-alpha.9.1) ·
[Publish run](https://github.com/kidseib/starlight-hollow/actions/runs/47228514551)

## Alpha 9.2 Falls checkpoint (4 December 2026)

- The counting wheel now keeps 1–2–3 visible on fixed plaques, highlights the
  next number, and returns a skipped paddle. Honey's requested guide points
  to the next numbered paddle even when another is closer.
- Accepted paddles attach to the wheel rim. Completing the count sets the
  wheel turning and fills a channel and a downstream flume. Returning to the
  Falls reconstructs partial or completed repair from the existing quest IDs.
  Reduced motion holds the wheel still and keeps the repaired scene visible.
- The [before and after capture](docs/qa/alpha92/falls-counting-wheel.jpg)
  comes from `qa_mechanics.gd` at `8b00a28`. That run passed 29 checks, including
  rays from the normal interaction input for pickup, out-of-order refusal and
  placement. It uses diagnostic positioning and unlocks. The full 25-script
  suite passed, including campaign and partial/completed repair restoration.
  Graphical playthrough B passed 70 checks. A local Windows x64 export passed
  the adventure smoke test from its embedded pack in Linux.
  [Windows preview workflow](https://github.com/kidseib/starlight-hollow/actions/runs/47305688447)
- At this checkpoint the sluice, spoken directions and Peaks trail were still
  open. QA-008 remains visible on the right of the empty-wheel capture.

## The River of Numbers campaign route (4 December 2026)

- Falls has a persistent sluice, a ramped crossing with a working gate, and a
  Starberry on the far bank once the child repairs the wheel and diverts water.
- Peaks has a replayable songboard, original Sun, Star and Leaf symbols, three
  audible notes and a lit trail to the Starberry. Footsteps and island travel
  have explicit chime handling. Mistakes keep the accepted steps.
- There are eleven contextual recorded lines. Falls and Peaks now support
  earning and saving the two Starberries through the adventures. The existing
  signs still qualify for the same rewards, and completed saves remain valid.
- All 25 headless scripts passed. The campaign test walks the crossing, uses
  the songboard and stones, reaches all five Starberries, and reloads both new
  regional outcomes. It also passed from the exported Windows resource pack
  in Linux.
- The rendered mechanics scenario passed 35 checks. Graphical playthroughs A,
  B and C passed 23, 70 and 73 checks, respectively. The
  [regional captures](docs/qa/alpha92/falls-and-peaks-route.jpg) use diagnostic
  camera positions and controlled progress to show both Starberries and the
  songboard. The Windows development preview is built from `925bf16`. Its
  downloaded ZIP passed integrity checks and the campaign test also passed
  from the downloaded executable's embedded pack in Linux.
  [Windows x64 preview](https://github.com/kidseib/starlight-hollow/actions/runs/47311955803/artifacts/15829970440)

Next, tie Storysong Glade's page order to a small staged performance with a
child-driven choice and a visible outcome. Then tackle the Cove lighthouse.
The Falls rim art, child pacing, human listening and physical device QA remain
open. Alpha 9.1 remains the public prerelease.

## Stories and Secrets campaign route (4 December 2026)

- Storysong Glade uses pictured Sun, Dog and Hat pages in order. A legacy
  profile keeps any pages it placed before ordering was introduced. The
  audience chooses the hat or the shade. The cast and scenery act out that
  ending, which stays visible and can be replayed after reload.
- Cove has shell nooks, a counted tidewreck chest, a lens stand, a rotating
  lighthouse beam and a shore path that lights up. Both chapters can earn
  their Starberries through the adventures. The lesson route still works and
  an already-spawned berry follows the new path without duplication.
- Twelve new recorded cues explain the physical actions. First arrival
  explains the current adventure and practice signs leave the regional
  narration clear. The headless campaign reaches all five Starberries and the
  final Star Tree through the adventure routes, then reloads the world, the
  shade ending and the beacon. The save loader also recovers the Grove star
  when an older build omitted it after the player brought home and planted
  the Seed. It verifies the Seed flags and the three placed letters.
- The rendered mechanics scenario passed 41 checks. The
  [regional captures](docs/qa/alpha93/glade-and-cove.jpg) show both stage endings,
  the open chest and the restored beacon at diagnostic camera positions.
  All 25 headless scripts passed. The graphical A, B and C scenarios passed
  23, 70 and 73 checks, respectively. The campaign also passed from the
  exported Windows resource pack in Linux.
  [Windows preview workflow for b15d164](https://github.com/kidseib/starlight-hollow/actions/runs/47383319569)

Next, make the final Star Tree restoration lead into Lantern Hollow's
celebration and postgame. Preserve the existing first-wish path for older
profiles. Hardware playtesting and the human listening pass remain open.

## The Wishing Lights (4 December 2026)

- The last Starberry restores the Tree and lights the moon trail to Lantern
  Hollow. The garden's first wish still opens Hollow early.
- Players light the welcome lantern, walk onto the three bells in any order,
  then wish at the moon lantern to light the court. Bell progress saves
  immediately. The court, cast, credits and music restore without replaying
  the ending. The original Hollow activities and return lanterns still work.
- There are seven contextual voice cues, an original Blender lantern and a
  new musical reprise. The celebration book gives credits and shows earned
  discoveries. It closes back to player control.
- The campaign smoke passes the playable finale and reload. The
  [rendered festival and credits](docs/qa/alpha94/wishing-lights.jpg) were
  inspected from the focused scenario, which passed ten checks.


## Complete Adventure (4 December 2026)

- Fixed the Meadow objective naming Grove after returning from later
  chapters. Listen follows the next campaign arch, Seed, regional task or
  return lantern. A nearby or deliberately targeted practice lesson remains
  replayable. The Meadow recognizes the original first-wish visit as optional.
- The Moon Moth Lantern uses the authored lantern silhouette. The normal
  route opens the optional fern nook with the Leafwhisk and finds both
  Hollow discoveries.
- Independent fresh profiles passed 102 checks each with the hat and shade
  choices. The route uses only player input, real arch crossings and regular
  save/reload. It resumes midway and reaches the book and persistent postgame
  without solving a practice sign. The earlier full keyboard/mouse route
  passed 92 checks in X11 with rendering enabled for capture windows.
- The 9.4 gate passed the 25-script suite and rendered A/B/C (23/70/73).
  [Alpha 9.4 release workflow](https://github.com/kidseib/starlight-hollow/actions/runs/47388186797)


## Alpha 10 presentation start (4 December 2026)

- Honey now has an original Blender mesh with a rounded banded body, folded
  scarf, stitched satchel, and veined wing lobes. The mesh uses the existing
  expression rig, wing motion, dialogue, and interaction logic.
- Meadow's entrance frames the Star Tree with an original timber arch and
  sun medallion. Both path-light placement passes measure from the real
  arrival point, keeping foreground posts out of the opening sightline
  (QA-009).
- Inspected [rendered arrival and character close-ups](docs/qa/alpha10/presentation.jpg).
  Presentation and Honey expressions passed 4 and 9 checks respectively.
- Continue with the Falls rim plates (QA-008), scattered pale props (QA-020)
  and terrain banding. Extend the Meadow treatment to island landmarks and
  character rigs, then check animations, sound and camera comfort in motion.

## Alpha 10 on-hardware pass (4 December 2026)

Work moved off the cloud/llvmpipe checkpoint onto the owner's machine (ASUS ROG
Ally Z1, Windows 11, AMD Radeon integrated). Full detail, including the measured
numbers and everything that was *not* verified, is in
`docs/iterations/61-alpha10-presentation.md`.

### Toolchain (portable, nothing system-wide)

`.toolchain/` (gitignored) holds Godot 4.7.2 stable win64 and Blender 4.5.3 LTS;
Windows export templates are installed at
`%APPDATA%/Godot/export_templates/4.7.2.stable`. Earlier captures in
`godot/docs/qa/` were all software-rendered; captures from this pass are not.

### Defects fixed

| ID | Root cause found | Fix |
| --- | --- | --- |
| QA-020 | `_build_rocks()` laid a rock GLB flat at 100× scale, so it became a pale disc repeated on every island | Authored low-poly boulders with mossy crowns, buried skirts, varied scale/tilt and a pebble pass; collision follows |
| QA-008 | Not terrain: decorative plates inside `falls-puzzles.glb`, up to 6.8 m across and 0.58 m tall, cold grey and stacked | New `world/adventure/stage_dressing.gd` warms the stage materials and replaces each wide thin plate with a chamfered stone slab plus a ring of bedded stones, inside the same group so `_stage_state()` keeps visibility |
| QA-011 | Terrain shader rebuilt ground from luminance only (hue discarded) and the ridge faded fully to the very light sky colour | Shader compresses the baked field, keeps 26% of the painted hue and darkens the rim into warm stone using an island-centre/radius uniform; ridges fade to a computed haze on a `k*k` curve |
| — | Wide light/dark radial wedges on island ground | Same shader change: the baked brightness field is compressed and per-pixel grain carries the detail |
| Windows | `storage_paths_smoke` simulated read-only with `chmod`, absent on Windows, so the suite was red on the primary platform | A file placed where the `data` folder belongs fails every write on every OS; assertions unchanged |

### New production tooling

- `godot/tools/qa/windows/build.ps1`, `qa.ps1`, `smoke.ps1`, `shot-resize.ps1`,
  `shot-crop.ps1`. `qa.ps1` parses `run_suite.sh` so Windows and Linux CI cannot
  drift.
- `--data-root=<path>` in the shipped game: a packaged run can use a throwaway
  data root and never touch a player's saves.
- `--qa-benchmark[=N]` (`world/qa_benchmark.gd`): the packaged build leaves the
  title screen, renders for real and writes `data/logs/benchmark.json`.
- `qa_base`: `STARLIGHT_QA_GRABBER=0` and `_ensure_playing()` for desktop runs.

### Measured on the packaged EXE (AMD Radeon integrated, hardware)

| Run | FPS mean | frame ms mean / median / p95 / max | draw calls |
| --- | --- | --- | --- |
| 1920×1080, 15 s | 75.6 | 13.23 / 12.96 / 15.17 / 137.8 | 743 mean, 910 max |
| 1280×720, 15 s | 76.1 | 13.14 / 12.96 / 15.02 / 138.5 | 740 mean, 910 max |

Primitives ≈ 940k, video memory 120 MB. 60 FPS holds with ~4 ms of p95 headroom
at 1080p; the single 138 ms frame is a startup hitch. Draw calls (740 mean) are
the next headroom item and do not change with resolution, so they are scene
complexity rather than fill rate. Main-memory usage is **not** measured:
`Performance.MEMORY_STATIC` reports 0 in the export.

### Still open

- Draw-call reduction (740 mean is above what this art style needs).
- Human, child, gamepad, touch and listening passes: none in this pass.
- The 1080p number is a 15 s idle opening view, not the busiest campaign moment.
- Next art target: island landmarks and character rigs under the new palette,
  then motion, sound and camera comfort.

## Alpha 10.6–10.7 — the mystery on the main path, and characters with opinions

Published: `godot-alpha.10.6` (tag at `511da27`). `godot-alpha.10.7` is this
pass; it counts as published only once its release job on the exact SHA is green.
Notes: `godot/releases/godot-alpha.10.6.md`, `godot/releases/godot-alpha.10.7.md`.
Detail: `docs/iterations/66-alpha10.6-islands-get-weird.md`,
`docs/iterations/67-alpha10.7-a-critic-and-a-conversation.md`.

- **10.6 renamed the mystery's gate.** `MysteryTrail` is the only owner of the
  rule: three finished islands make Honey nervous, five produce the confession
  and the key. The hollow's own star is excluded, order does not matter, and
  hidden finds are flavour. `mystery_trail_smoke` covers every order.
- **10.6 gave every island an event** (`IslandOddities`): whisper trees and a
  fleeing letter, a boiler that pops, chime stones that summon a fourth note, a
  sign that rewrites itself, a tide with opinions.
- **10.6's published tag does not contain the two follow-up fixes** made in
  `732c7fc`. That commit's release job failed only because the version was
  already published; its code ships in 10.7 rather than moving a tag.
- **10.7 added Admiral Pinch**, a hermit crab at the Cove whose reviews are
  keyed to the tide objects, and **the Falls two-hander** between Wick and
  Honey, remembered per save. Wick no longer talks over the narrator.

### Open, in priority order

1. **The key paid off in the ending.** It is touchable in the hollow but the
   regional ending still does not use it. It must respect `progress.ended`, both
   endings and a postgame save, and must not add a second ceremony after the
   festival.
2. **Education rework.** The remaining stations still read as furniture with a
   quiz attached next to the authored story beats.
3. **Lighting and atmosphere pass.** Dusk is one global exposure; islands do not
   have their own hour.
4. **Draw calls** (740 mean, measured on hardware): the next performance item.
5. Human listening, loudness balance across four Kokoro voices, controller and
   child passes: still none.

## Alpha 10.8 — the key comes home

Built on `e11b362` (which carries the two 10.7 post-release fixes). Published
only once the release job on its exact SHA is green; nothing in this section is
a claim about a running build.

- **The finale is at the tree.** `world/adventure/star_finale.gd` owns five
  stages: key waiting, Honey's three-beat confession, the key on the lock, one
  turn, awake. `FinaleRules` owns whether the scene is owed (five islands, any
  order, never postgame, never with a star missing).
- **The hollow's key is gone.** It was only ever reachable after the ending;
  the key now waits where it is used. `island_runtime.reveal_star_key` and its
  state were deleted rather than left as a second key.
- **The tree wakes when the narrator finishes the sentence about the key**
  (clip length + 0.15 s). A fixed 1.05 s timer cut the line, the same defect
  class as 10.7's commentary fix.
- **The world answers.** Admiral Pinch's postgame greeting is the returned boot
  (with a matching boot beside his bucket); Wick's first postgame line is about
  the tree; Honey's ambient pool becomes `after`.
- **Conversation flag timing.** `IslandOddities` writes `wick-honey` after the
  last line's playing time, so a travel during the payoff replays the argument
  instead of recording it unheard.
- **New gate.** `tests/finale_smoke.gd`, 50 checks, wired into `run_suite.sh`.
  11 new clips (132/132 available).

### Still open

1. Education rework: the remaining stations still read as furniture with a quiz
   beside the authored beats.
2. Lighting: dusk is one global exposure; islands have no hour of their own.
3. Draw calls (740 mean on hardware).
4. Human listening, loudness balance, controller, touch and child passes: none.

### Audit round for 10.8

- The first audit caught the shipping defect: `StarFinale.setup()` ran once at
  boot with no stars, so the finale never armed for a child who earned the fifth
  star in the session. `refresh()` now runs from `_refresh_status`, and
  `adventure_smoke` proves the key turns with a real E-key zap.
- The key and its lock travel with the meadow (`set_active`) and no longer stand
  in every island's grass or answer aim assist from elsewhere.
- The second audit's four fixes: a cut final argument line is no longer saved as
  heard (`IslandOddities.note_line`), each of the five oddities answers the
  ending once per visit, Honey's closer is queued immediately instead of after a
  1.4 s window, and the release note no longer claims the hollow's celebration
  book wakes at the tree.
- 136 baked lines. `finale_smoke` is 63 checks.
