# Starlight Hollow — Autonomous QA Report (historical ledger)

> **Historical.** All 41 findings below are marked fixed as of `godot-alpha.10.8`.
> This is the defect history, not an open list. Current state and next actions
> are in `MISSION_STATE.md`.

Date: 2026-12-03
Branch: `godot-development`
Baseline: `godot-alpha.8.1` (`120c156`)
Engine: Godot 4.7.2 stable, OpenGL Compatibility renderer, Mesa llvmpipe
(software rasteriser) inside Xvfb at 1280×720.

This revision of the report covers the Alpha 8.3 art-and-QA pass on top of the
published `godot-alpha.8.2` build (`2c9967c`). Sections 1-5 and 7-9 describe the
8.2 pass and are unchanged where the 8.3 work did not touch them; section 6 and
the defect table carry the 8.3 additions.

This report covers an automated QA pass performed without owner playtesting.
Every claim below is either reproduced by a committed script or explicitly
labelled as unverified. There was no human listening test, no child playtest,
no physical GPU measurement and no Wine run of the Windows executable.

## Opening route checkpoint

The integrated headless suite passed 25 scripts. On the fresh route, 23
checks passed with headless simulated touch and in a separate sampled X11
keyboard/mouse run. Both took the normal route through the three rescues,
S–U–N, Seed collection, Meadow return, planting and Falls reveal. The
Windows x64 embedded pack booted in Linux Godot. Test shutdown reports some
engine cleanup warnings. The renders and their source revisions are in
`godot/docs/qa/alpha9/opening-route/`.

The sampled graphical route is functional evidence. Continuous rendering
stress, final-revision exploratory visual QA, Windows runtime, human
listening and child playtesting are separate checks.

## 0. Alpha 9.1 pass (this checkpoint)

Alpha 8 is closed; the active brief is `docs/ALPHA9.1-REFERENCE.md`. This pass
started with the beat the brief calls *Return of the light*, because it is the
9.1 climax and the first thing that has to feel like a production game rather
than a checklist.

**New harness.** `godot/tools/qa/qa_return_of_light.gd` boots a mid-campaign
state (three sunbeams, the grove Star shard in hand), walks the player up the
meadow path with normal input, plants the star with `E`, and captures the tree
before, during and after. `godot/tools/qa/qa_probe_tree_meshes.gd` lists every
mesh near the Star Tree with its world size and albedo, which is how the stray
white blobs were traced (they are the background cloud sprites, not geometry).

**Fixed (all verified by re-running the failing path):**

| ID | Severity | Defect |
| --- | --- | --- |
| QA-028 | P2 | The carried golden star spawned inside the trunk collider at canopy height |
| QA-029 | P2 | Planting the star changed nothing visible; `tree_unfold` was dead code |
| QA-030 | P2 | Every island rendered washed out by filmic tonemapping over 1.6 irradiance |
| QA-031 | P2 | The Star Tree read as a beach umbrella: the Alpha 2 placeholder tree was still drawn over it |

Evidence lives in `godot/docs/qa/alpha9/` (before/after pairs, same camera).
The canopy now renders (0.37, 0.55, 0.35) against its authored (0.28, 0.57,
0.34) albedo, where it previously rendered (0.75, 0.98, 0.76).

**What the beat now does.** The star waits on the path in front of the trunk.
Zapping it flies the star into the crown, unfolds 22 new leaf clusters over
about a second and a half, lights every branch and the top star, keeps the light
at 4.0 through later `_update_tree()` calls, and has Mossy celebrate if she is
home. The narration still names the Falls path in the same breath.

**Validation.** Headless suite `SUITE PASSED` (including `quest_campaign`),
playthroughs A 12/12, B 70/70, C 73/73, grove visual 13/13, return-of-light
12/12. All on llvmpipe under Xvfb; no Windows hardware run.

**Landmark.** QA-031: `_style_star_tree()` was dead code that recoloured the
Alpha 2 placeholder tree instead of removing it, so a flat board umbrella was
drawn over the modelled Star Tree. The placeholder is now hidden and three tiers
of round tapered limbs with leaf tips reach into the canopy. The probe tool
(`Meadow/Node87/StarTree/wish-tree-static`) is what proved which node owned the
umbrella after two wrong guesses, so keep it for the next art pass.

**Still open for 9.1.** A small brown asterisk of imported limb boards is still
visible at the trunk top from the path, and the Meadow still scatters its
activities instead of composing a welcoming village. The grove arrival view is
dominated by bare dirt wedges and repeated letter signboards. These are the next
art tasks, not cosmetic polish.

## 0a. Alpha 8.4 pass

Scope: ordered-letter quest logic, quest-target feedback (sockets, word banner,
carried item), the waterwheel jam, Honey's emote set, and a visual review of
newly rendered states. Tooling: two new graphical scenarios,
`tools/qa/qa_mechanics.gd` and `tools/qa/qa_honey_emotes.gd`, plus
`tools/qa/qa_probe_island_meshes.gd` for isolating merged island meshes.

What was verified in a rendered run (13 + 9 checks, 0 failures):

- Grove "The Lost Letters" refuses an out-of-order letter and accepts S, U, N
  in order; each socket fills and the word banner rises on completion.
- Falls "The Counting Falls" jams the rotor on a skipped number and completes
  when the paddles are placed in order.
- Honey stays upright in every emote (`idle`, `greet`, `excited`, `curious`,
  `sad`, `celebrate`) and her mouth now curls for each state.

Defects found and fixed in this pass:

- QA-017 (P2): every island that ships puzzle art displayed the mechanisms it
  never attached, so loose puzzle plates and spirals hung in the air. Fixed by
  hiding unattached `Puzzle*` stage nodes at island load. Evidence:
  `godot/docs/qa/alpha84/stage-art-before-after.png`.
- QA-018 (P2, tooling): the QA harness accepted a screenshot left by an earlier
  run, so two passes could silently show the same frame. Fixed by deleting the
  target file before each grab, and by adding a duplicate-image guard to the CI
  release capture.
- QA-019 (P3): the completed word banner overlapped the arch beam and the loose
  letter meshes read as white eggs below the sockets. Fixed by framing and
  raising the banner and by relying on the socket glyph for placed letters.
  Evidence: `godot/docs/qa/alpha84/grove-arch-before-after.png`.
- QA-003 is now re-checked: Honey's closeups (`godot/docs/qa/alpha84/honey-emotes.png`)
  show the whole character in frame with the camera 1.9 m away.

A review of all 43 screenshots published with `godot-alpha.8.4` found one further
polish item that is not fixed: pale flat stone discs repeat across every island
and read as white litter at 20-40 m (QA-020, P3, open; evidence
`godot/docs/qa/alpha84/island-stone-discs.png`). The same review found no
missing assets, no HUD collisions and no untextured placeholders in the release
frames.

Still open from this pass: the stacked rock plates on the falls rim (QA-008)
are baked into the merged `falls.glb` art, so they need the 8.3 scatter
generator rather than a runtime fix. The grey slabs at the horizon were not
moved by hiding `Mesh`/`Mesh2`, which confirms they are part of the imported
island mesh.

## 0b. Alpha 8.5 QA pass (this checkpoint)

Scope: an end-to-end graphical replay of the grove quest on top of the 8.4
milestone, plus a full campaign regression run. The pass started from the
13-check `tools/qa/qa_visual_grove.gd` scenario, then widened to
`tools/qa/run_suite.sh` (25 scripts) and the 143-check campaign smoke.

Defects found and fixed in this pass:

- QA-021 (P1, campaign blocker). `GroveStory._on_word_complete()` was connected
  to `IslandQuest.completed(quest)` but declared no parameters, so Godot raised
  "Error calling from signal 'completed'..." and aborted the completion chain.
  The grove Starberry never spawned, the falls arch never awoke and the
  campaign stalled at the second island. Fixed by accepting the quest argument.
  Verified: `tests/quest_campaign_smoke.gd` went from four failures and a
  cascade of `null` quest errors to 143 checks, 0 failures.
- QA-022 (P1, world integrity). The grove storybook landmark had no collision,
  so the player could stand inside it and the camera filled with blank page
  (before: `arch-view-before.png`). Adding a collider exposed the second half
  of the defect: the landmark sat across the approach corridor of the
  `grove-f` lesson, so the answer ray hit the book and that lesson became
  unsolvable - the same campaign stall. Fixed by giving the landmark a box
  collider and moving it to `(14, 0, -2)`, clear of every station approach
  (after: `arch-view-after.png`, `grove-arrival-after.png`).
- QA-023 (P2, companion framing). Honey hovered 2.2 m from the camera and
  covered roughly a third of the frame whenever the player turned toward her
  (before: `companion-before.png`). Fixed by moving her follow offset to
  `(1.85, 1.74, -5.1)` and raising the camera-clearance radius to 3.1 m
  (after: `companion-after.png`).
- QA-024 (P2, instruction text). Every whisk-gated rescue told the player to
  "swirl the buried shell free", including the letter rescuers, which float in
  a vine arch. Letter rescuers now read "Q Leafwhisk - tickle the sleepy letter
  free".
- QA-025 (P3, HUD). The carried-item icon was 0.30 m and overlapped the bottom
  narration panel. Reduced to 0.22 m and moved outboard.
- QA-026 (P2, tooling). `qa_base._walk_to()` walked straight into trees and
  props and gave flaky results: the same grove run alternated between failing
  letter-s and failing letter-n across consecutive runs. It now detects a lack
  of progress, sidesteps and occasionally jumps, and logs how far short it
  stopped. The grove scenario is deterministic at 13/13.

Investigated and found *not* to be a defect:

- The completed word banner looked mirrored in `G05-arch-complete.png`. The
  glyph atlas cell is correct, and the ring sockets read correctly in the same
  frame; the apparent mirroring was falling confetti occluding part of each
  letter. Forcing `flip_h` made it worse, so the sprite orientation is right
  and no change shipped.

- QA-027 (P2, tooling). The fresh-player scenario aimed at `game.mossy`, the
  marker left at the old beam point after Mossy flies home, so the first
  sunbeam could never be woken and four checks failed from the opening onward.
  It now aims at `mossy_creature`. The same run showed the walk to the grove
  arch holding W after the travel, so the capture showed the player 40 m inside
  the new island; `_walk_to()` gained an optional `stop_when` callable.

Playthrough results after the fixes, all with normal movement and input:

| Scenario | Checks | Failures | Time |
| --- | --- | --- | --- |
| A fresh player follows the adventure | 12 | 0 | 93 s |
| B exploratory, islands out of order | 70 | 0 | 27 s |
| C stress: travel, save, reload, resets | 73 | 0 | 273 s |

The arrival frame the player actually sees after walking through the grove arch
is `godot/docs/qa/alpha85/arch-travel-arrival.png`; it matches the intended
arrival composition, with the arch, both lesson stations, the storybook and
Honey all in view.

The exported Windows resource pack was extracted from the built executable and
booted on the Linux engine (same 4.7.2 build): the title screen renders, Enter
starts the opening cinematic, and no script errors appear. That validates the
shipped pack contents, not Windows behaviour.

Still open after this pass: QA-008 (baked falls rim slabs), QA-020 (pale stone
discs), and the wide light/dark banding on island ground, which is baked into
the merged island meshes and was not improved here.

## 1. What was run

| Harness | Kind | Result |
| --- | --- | --- |
| `tools/qa/run_suite.sh` (24 scripts) | headless regression | 24/24 scripts, 0 failures |
| `tools/qa/qa_playthrough_a.gd` | graphical, normal adventure | 0 failures |
| `tools/qa/qa_playthrough_b.gd` | graphical, five-island tour | 70 checks, 0 failures |
| `tools/qa/qa_playthrough_c.gd` | graphical, stress loop | 73 checks, 0 failures |
| `tools/qa/qa_visual_tour.gd` | graphical, screenshot tour | 7 checks, 25 captures |
| `tools/qa/qa_mechanics.gd` | graphical, quest feedback (8.4) | 13 checks, 12 captures |
| `tools/qa/qa_honey_emotes.gd` | graphical, companion emotes (8.4) | 9 checks, 6 captures |
| `tests/storage_recovery_smoke.gd` | headless, new | 15 checks, 0 failures |
| `tests/developer_console_smoke.gd` | headless, extended | 0 failures |
| `tests/collision_audit.gd` | headless, extended | 0 failures |

Graphical runs pair Xvfb with an external X grabber (`ImageMagick import`)
because `Viewport.get_texture().get_image()` returns stale frames under
llvmpipe. That distinction matters: engine-side captures in earlier passes were
sometimes one or more frames behind, and several "visual bugs" seen then were
capture artefacts rather than render bugs.

## 2. Playthrough results

Scenario A (intended path) and Scenario B (exploratory) both complete the
meadow opening, the hub unlock, and all five star islands through the normal
arches with ordinary movement, jumping, zapping and interacting. Scenario C
runs eight full cycles of every island plus the meadow with jumping, tool
switches, pause open/close, save and reload.

Verified in these runs:

- Title card → Play → opening cinematic → first playable meadow.
- Meadow sunbeams, hub unlock, workshop, market, garden, Sun Clock, grove trail.
- Island travel in both directions for `grove`, `falls`, `peaks`, `words`,
  `cove`, `hollow`, including repeated transitions in the same session.
- Three curios zapped and three friends greeted per island.
- Save, reload and resume inside every island.
- Campaign ending path via the developer harness (not via normal progression —
  see limitations).

Not verified by a human: whether the *experience* is fun, whether a 5–7 year
old can navigate without help, and whether the ending sequence lands
emotionally.

## 3. Storage

`tests/storage_recovery_smoke.gd` (new) proves:

- A truncated slot falls back to the surviving slot instead of resetting.
- Two unreadable slots start a clean campaign, and the next save repairs the
  install.
- String, negative and out-of-range `revision` values are rejected, so a
  hand-edited file cannot hijack the newest-slot choice.
- `import_legacy` merges into existing progress and never drops stars; a
  tampered checksum is refused.
- Settings written to the portable root round-trip through `ConfigFile`.

`tests/storage_paths_smoke.gd` continues to prove portable root resolution,
profile isolation and the read-only warning path.

## 4. Collision and world integrity

`tests/collision_audit.gd` was extended to sweep more of each island: walking
routes, jumps, arch thresholds, prop colliders and island edges. All checks
pass, including the new assertions that hidden quest items drop their
`ZapTarget` collision layer when hidden and regain it when shown (see
QA-004).

Residual risk: the audit samples specific routes, not every square metre, and
it runs under the same physics tick rate as the game. A player who finds a
corner outside the sampled grid can still get stuck.

## 5. Developer console

Every documented command is exercised by `tests/developer_console_smoke.gd`,
including `savepath`, `profile`, unknown-command handling, `fps`, `quest`,
`inspect`, `screenshot`, `history`, tab completion, `respawn`, `questreset` and
`report`. Destructive commands stay on the `dev` profile.

Two improvements landed:

- `screenshot` no longer claims success in headless mode; it prints
  `Screenshot unavailable: the headless renderer draws no frames.`
- Tab completion now fills a unique match and appends a space instead of only
  listing candidates.

## 6. Visual audit

Twenty-five captures were taken across the title card, the cinematic, the first
playable moment and all seven islands, then inspected by eye at 1:1 and at 2×
crops. Six defects were fixed this pass and one was improved; before/after pairs
live in `godot/docs/qa/alpha82/`.

- **QA-001 — arrival view blocked by scenery.** Trees, boulders and lamps could
  spawn inside the camera bubble at the spawn point and at every arch, filling
  the first frame a player sees. `island_runtime.gd` now excludes a 6.5 m
  radius around `definition.spawn` and widens the portal exclusion from 3.2 m
  to 6.5 m.
- **QA-002 — bald foreground after the exclusion.** Widening the bubble also
  deleted the grass, leaving an empty green band in front of the player.
  `storybook_scenery.gd` now lets ground clutter (grass) grow inside the bubble
  at 40 % radius while large props stay excluded.
- **QA-003 — the guide filled the lens.** After a teleport or a fast turn,
  Honey lerped through the camera and covered up to a quarter of the frame.
  `honey.gd` keeps her at least 2.2 m from the active camera.
- **QA-009 — meadow lantern in the spawn view.** The path lantern at the last
  segment of the first path stood 3 m ahead of the spawn. `meadow_world.gd` now
  skips lanterns within 6 m of `SPAWN_POINT`.
- **QA-012 — Lantern Hollow arrival blocked.** The hollow's baked lantern stand
  sits on the spawn axis 5 m out, so it cannot be moved from code.
  `meadow.gd` now honours an optional per-zone `spawn_yaw`; the hollow uses
  0.42 rad, which frames the stand on the right third and shows the moon.
  Captures: `hollow-arrival-before.png` / `hollow-arrival-after.png`.
- **QA-010 — duplicate chapter title.** Chapter 6 is now `The Wishing Lights`
  instead of repeating the zone name.

Alpha 8.3 additions (captures in `godot/docs/qa/alpha83/`):

- **QA-013 — the meadow had no grass.** `assets/nature/Grass.glb` is authored in
  millimetre units, so a tuft was about 2 cm tall and invisible at the old
  scale. The meadow now instances the procedural clump mesh that the islands
  use, 16 000 clumps biased toward the playable heart. Before/after:
  `meadow-ground-before.png` / `meadow-ground-after.png`.
- **QA-014 — islands had no path language.** New `world/adventure/island_paths.gd`
  draws a terrain-following ribbon from the arrival point to the landmark and
  from the landmark to every study station and portal. Before/after:
  `island-ground-before.png` / `island-trails-after.png`.
- **QA-015 — island grass read as spiky plants.** The shared clump mesh now has
  11 thin blades and 16 000 instances at 0.26-0.52 scale, and the island terrain
  shader samples the detail texture at two scales so the ground is no longer a
  flat plastic plane.
- **QA-016 — trail ribbons climbed trees.** The first trail build used the
  generic ground raycast, which hit trees, rocks and stations, producing 4.5 m
  tall translucent walls across the camera. Walkable terrain now also sits on
  collision layer 4 and trails raycast against that layer only.

Also verified in this pass: the full headless suite (25 scripts, 0 failures),
`qa_playthrough_b` (70 checks), `qa_playthrough_c` (73 checks) and
`qa_visual_tour` (7 checks) all pass with the new ground cover and trails.

Still open and unfixed, recorded honestly:

- A stacked rock formation at the Tallybrook Falls rim reads as floating
  plates at distance. Hiding `Mesh`, `Mesh3`, `Mesh4`, `Mesh5` and the sky
  meshes one at a time did not remove it, so it is baked into the imported
  terrain silhouette rather than a toggleable prop. This is art polish, not a
  blocker.
- The far horizon used to fade into a flat pale band. It is now two layered
  ridges with a height fade toward the sky (landed after the 8.2 build, so the
  published 8.2 still shows the old band). The hard edge is gone; the ridges are
  still subtle and need palette work in Alpha 8.3.

## 7. Audio

No human listening was possible. What is verifiable was verified:
`narration_smoke`, `narration_lifecycle_smoke`, `voice_library_smoke`,
`music_smoke` and `opening_quiet_smoke` all pass, which covers missing streams,
duplicate tutorial lines, narration triggered by hidden objects, and music
transitions in the covered paths. Subjective mix quality, clipping and
"does the voice sound right" remain unverified.

## 8. Child-friendly design review (desk review, not a child playtest)

- The opening does state an objective (three sunbeams) and Honey speaks it.
- The first interaction is a large, glowing, reachable target; the HUD prompt
  names the tool.
- Reading is needed for the HUD subtitle and the quiz captions. Voice carries
  the same content, so a non-reader can proceed, but the captions are text-only.
- Repetition risk: each island runs the same shape of lesson (three targets,
  then a placement). Variation comes from the subject, not the verb.
- Failure is forgiving: misses retry in place, no lives, no timer.
- Unnecessary friction found: the arrival composition used to hide the island
  behind props (QA-001) — that was the biggest "where do I go?" problem in the
  first seconds, and it is now fixed.

## 9. Performance and stability

Measured under llvmpipe, so these numbers are a floor, not a GPU prediction:

- Baseline: 2063 nodes, 91.1 MB static memory, ~377 ms process time per frame.
- After eight full stress cycles: 2067 nodes, 98.3 MB, orphans 6, ~376 ms per
  frame.
- Save operations complete inside a frame; no measurable hitch observed.

The +4 nodes and +7 MB after 40 island transitions is small but non-zero. It
was not proven to be a leak; it was also not proven to be a fixed cache. No
unbounded growth was seen within the bounded test.

## 10. Defects

Machine-readable tracker: `qa-defects.json`.

| ID | Severity | Area | Status |
| --- | --- | --- | --- |
| QA-001 | P2 | Visual / arrival composition | Fixed |
| QA-002 | P2 | Visual / ground coverage | Fixed |
| QA-003 | P2 | Visual / companion camera | Fixed |
| QA-004 | P1 | Quest items kept live colliders when hidden | Fixed |
| QA-005 | P2 | Codex could not be closed with Esc | Fixed |
| QA-006 | P3 | Console screenshot lied in headless | Fixed |
| QA-007 | P2 | Screenshot harness captured stale frames | Fixed (tooling) |
| QA-008 | P3 | Stacked rock plates read as floating, falls rim | Fixed in Alpha 10 (stage dressing) |
| QA-009 | P2 | Meadow lantern stood inside the spawn view | Fixed |
| QA-010 | P3 | Duplicate `Lantern Hollow` chapter title | Fixed (`The Wishing Lights`) |
| QA-011 | P2 | Washed-out horizon band on all islands | Fixed in Alpha 10 (terrain shader + rim) |
| QA-012 | P2 | Lantern Hollow arrival view blocked by the lantern stand | Fixed |
| QA-013 | P1 | Meadow grass rendered as a bare flat plane | Fixed |
| QA-014 | P2 | Islands had no path language between spawn, landmark and stations | Fixed |
| QA-015 | P3 | Island grass clumps read as spiky plants | Fixed |
| QA-016 | P3 | Trail ribbons climbed trees and props | Fixed |
| QA-017 | P2 | Unattached puzzle stage art floated over every island | Fixed |
| QA-018 | P2 | QA harness could reuse a stale screenshot | Fixed (tooling) |
| QA-019 | P3 | Completed word banner overlapped the arch; placed letters read as eggs | Fixed |
| QA-020 | P3 | Pale stone discs read as white litter at distance | Fixed in Alpha 10 (authored boulders) |
| QA-021 | P1 | Grove completion signal aborted the campaign chain | Fixed |
| QA-022 | P1 | Storybook landmark had no collision and blocked a lesson | Fixed |
| QA-023 | P2 | Companion hovered in the near field and blocked the view | Fixed |
| QA-024 | P2 | Letter rescuers used the shell-rescue prompt | Fixed |
| QA-025 | P3 | Carried-item icon overlapped the narration panel | Fixed |
| QA-026 | P2 | Graphical walk helper was flaky against props | Fixed (tooling) |

## 11. Limitations

- The Windows executable was not run. All evidence is native Linux source runs
  plus the exported pack smoke test in CI. Wine was not attempted this pass.
- No GPU timing. Software rendering dominates the frame time above.
- No human listening test, no child playtest, no accessibility review by a
  person who uses the features.
- The campaign ending was exercised through the harness, not by grinding every
  lesson by hand.
- "Fixed" means the failing path was retested and the regression suite still
  passes. It does not mean the area is exhaustively correct.

## 12. Next production action

The campaign is playable end to end again (QA-021/QA-022) and the grove quest
is deterministic in the graphical harness (QA-026). Next: bake the ground
banding and the falls rim slabs into the scatter generator (QA-008, QA-020
plus the striped terrain noted in 0b), then continue Alpha 8.3 landmark
silhouettes and signboard decluttering before 8.4 character work.

A generator rule worth adding with that work: a solid landmark must not sit
within 8 m of any lesson approach point (`station.position` plus 5.5 m along
the station's facing), which is exactly how QA-022 turned a cosmetic fix into a
campaign blocker.

## Alpha 9.1 completion pass (2026-12-03)

This section supersedes the Alpha 8 numbers above for the 9.1 build. The
authoritative per-requirement gate is in `ALPHA9_PROGRESS.md`.

- Integrated suite: 25 scripts, `SUITE PASSED`, 0 failures.
- Fresh graphical route A, title → Meadow → Grove → Meadow → Falls with injected
  ordinary input and no overrides: 23 checks, 0 failures.
- Exploratory route B: 70 checks, 0 failures.
- Stress route C (repeated travel, save, reload, reset, long session): 73 checks,
  0 failures.
- Grove visual scenario: 13 checks, 0 failures.
- Windows x64 export: `PE32+ executable (GUI) x86-64`, embedded pack verified by
  running `tests/adventure_smoke.gd` against the built executable (0 failures).
- New defects QA-033 to QA-039 (HUD tofu, imported green wedge, bare Grove dirt,
  station beacons, Star Tree boughs, duplicate Grove intro, walker oscillation)
  are fixed with evidence in `qa-defects.json`.
- QA-011 remains a cosmetic inherited horizon band, carried into the 9.2 terrain
  pass; no open P0/P1/P2 gameplay defects.
- Not verified: human listening, child playtest, gamepad/touch, Windows hardware,
  and the 20–30 minute pacing target.
