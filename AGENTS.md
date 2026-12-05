# Starlight Hollow — permanent instructions for agents

Read this first, then `MISSION_STATE.md` (the durable live checkpoint),
`PLAN.md` (where the game is going), `ROADMAP.md` (the current milestone order),
`HANDOFF.md` (what the last agent left), `docs/BACKLOG.md` (item detail) and
`docs/GAME_DESIGN.md` (how the game works). `docs/iterations/` is the history.

**Scope.** The product is the native Godot 4.7.2 game on `godot-development`,
delivered Windows-first. Sections 1–12 below began as the web/Electron track and
remain the design, honesty and release rules for it; where a command or
platform detail conflicts, the native-track sections §13–§14 win. The archived
web build is not the active product.

**Owner directive.** `agent_pack/starlight_agent_pack/MASTER_MISSION.md` and its
`specs/` remain the authority for quality, scope and presentation: one complete
AA-quality adventure, simplified rendering, Windows-first delivery, no failure
states, everything spoken. Read the pack once per mission, not once per turn.

**Mission mode.** Development is continuous and self-directed. `MISSION_STATE.md`
holds the current phase, HEAD, verified state, roadmap position and next action.
Read it before touching code and update it at every checkpoint. Do not ask for
permission already granted, do not repeat capability evaluations, and never stop
at a milestone, release, audit or context reset. The operating contract is §14.

Alpha 8 and Alpha 9 are closed history (`ALPHA9_PROGRESS.md`,
`docs/archive/ALPHA8_PROGRESS.md`). The working branch is `godot-development`;
Windows is the routine player build. Preserve the current worktree, commit
validated checkpoints, and never reset or stash useful work merely to make a
clean tree.

---

## 1. Mission

An outstanding first-person adventure that a five-to-ten-year-old **chooses to
play again**, where learning is a verb in the world and never a quiz between
worlds.

Three tests decide whether a change belongs:

1. **Can a child who cannot read use it alone?** Speech, pictures and
   demonstration carry every objective. Text only mirrors speech.
2. **Would a child ask for it again tomorrow?** Exploration, discovery and
   surprise before repetition and reward tables.
3. **Is it kind?** No failure, no timers, no loss, no ads, no accounts, no
   purchases, no network.

## 2. Non-negotiables

- **Offline.** No network calls during play. The Windows app blocks them; the
  web build must not need them.
- **No monetisation, no accounts, no analytics, no personal data.** Ever.
- **No failure states.** Wrong answers never lose progress, never end a turn,
  never cost a resource.
- **Everything spoken.** A child must be able to finish the whole game with the
  sound on and the text ignored.
- **All four inputs.** Every core action reachable on keyboard, mouse, touch and
  gamepad.
- **Old saves keep loading.** The key `starlight-hollow-save-v1` is a contract.
- **Respect the frame budget** (§5.1).
- **Say what was not tested.** A successful build is not a playtest.

> **Archived web-track rules (sections 3–9).** The paths, npm commands, browser
> tests, Electron/Android packaging and release steps below describe the archived
> 0.1.5-beta.48 web build. They remain accurate for that code but are not the
> active product; the native Godot rules are §13–§14.

## 3. Repository map

| Path | What lives there |
|---|---|
| `src/content.js` | Zones, stations, pads, creatures, prompts — content is data |
| `src/game/*.js` | Rules and gameplay: `game.js` (orchestrator), station, progress, tools, gifts, secrets, hubBloom, workshop, worldPuzzles, shop, companion, creatures |
| `src/world/*.js` | Three.js scene building: terrain, props, garden, discoveries, growth, gates, puzzle art, whisk, ornaments, curios, staticMerge |
| `src/engine/*.js` | audio, input, voice, save, motion, renderQuality, utils |
| `src/ui/*.js` | hud, touch, progressPanel |
| `tests/` | 270 pure-rule tests, `node --test` |
| `scripts/` | Release tooling: version, notes, budget, smoke, asset manifest, baseline |
| `desktop/` | Electron main process, installer, ZIP bundler |
| `android/` | Capacitor shell, TTS plugin, manifest |
| `docs/` | Design, ADRs, standards, backlog, playtest, iteration history |

## 4. Commands

```bash
npm ci                    # install (keep package-lock.json)
npm run dev               # Vite on 0.0.0.0:3000
npm test                  # 270 tests, node --test
npm run build             # production bundle
npm run check:budget      # shipped-size gate
npm run test:smoke        # real browser: press Play, assert the game runs
npm run build:windows     # portable EXE + installer + ZIP (needs Windows/Wine)
npx cap sync android && (cd android && ./gradlew assembleDebug)
node scripts/version.mjs show
```

`package-lock.json` is committed normally. Do not add a second lockfile format or
split it into fragments.

## 5. Architecture rules

### 5.1 Frame budget

Static scenery must go through `mergeStatic()` (`src/world/staticMerge.js`) or an
`InstancedMesh` — never hundreds of one-off meshes. Keep animated subtrees in
`keep`. Only the island being explored stays attached; extend
`Game._updateVisibility` when adding a scene-level decoration. The resolution
governor is `src/engine/renderQuality.js`; `window.__starlight.perf` exposes draw
calls, triangles, FPS and ratio. Budgets and baselines are in
`docs/PERFORMANCE.md`.

### 5.2 Use the existing systems

Do not build a parallel version of anything that already exists: stations, audio,
voice, save, HUD, input, tools. If a system needs to change, change it and its
tests.

### 5.3 Content is data

A new sign, creature, curio or secret is an entry in `src/content.js` or its
own data module — not code in `game.js`.

### 5.4 Saves

`src/engine/save.js` is the only writer. Every new key must sanitise on load,
default for old saves, and keep a hostile save from inventing progress. Never
change the storage key.

## 6. Per-system invariants

### Stations and retries

`Game.speakObjective` turns the goal speaker into contextual help and may point
Pip at a main-path target; **never** at hidden keepsakes. Sign and world-puzzle
choices move to different existing slots after three wrong answers in a round
(`reshuffledSlots`), with a short retry lock so rapid zaps do not count twice.
Keep the right choice available, preserve the Pattern Peaks lift's earned steps,
and keep total misses in the per-subject record. A shuffle is session-only.

### Adaptive difficulty

Lives in `src/game/progress.js` (pure). Set **only** from the pause screen's
grown-up corner (`src/ui/progressPanel.js`). Keep it per subject: **letters,
words, numbers, patterns, memory and time** (six). `subjectOfStation` files a
sign, `levelFor` chooses the level, and `narrowAfter`/`hintDelay` are the only
knobs a level may turn. Never let a level change sparkles, stars or save keys,
and never let one subject affect another. `save.learning` and
`save.difficulty` are sanitised on load; a save without `time` gains its default
rather than failing.

### The Sun Clock (B-15)

`src/game/sundial.js` is the pure rule/data half and `buildSundial` in
`src/world/puzzleArt.js` is the art. It is the **one documented hub world-puzzle
exception**: `meadow-sundial`, `hubException: true`, `replayable: true`. The dial
has one golden handle, not an answer row; the child holds the existing
`Input.traceHeld` path and sweeps the shadow to sunrise, midday or sunset. The
shadow is a screen-space angle; do not invert its sign or move the suns without
rechecking all four inputs against the visible left/top/right seats. A miss costs
nothing, partial progress survives a walk-away, and `solvedPuzzles` gates the
gate and the **8-sparkle** award. Replaying a solved clock must never call
`_solvePuzzle`; it loops practice and pays nothing. The terrace's Sunstone is a
spoken discovery, not a second currency. Any new line is a baked clip; the
`time` subject must remain backward-compatible in saves.

### Input

`src/engine/input.js` is the single source of movement, look and zapping;
`src/ui/touch.js` is the thumb pad and buttons; `src/game/controls.js` owns the
legend text each device shows. Set `device` through `Input.setDevice` and keep
the HUD legend in step. Never add a control only one device can reach.

### Tools

`src/game/tools.js` (pure) and `src/world/whisk.js` (art). The switch is **Q**,
right mouse, `#touch-tool`, or gamepad **B**. `Input.firingHeld` folds in
keyboard, mouse, touch and pad hold. Switching must never block movement,
jumping or pausing. Keep the HUD chip in step via `HUD.setTool` and speak the
first switch of a session.

Gathering pays per *family* per session (`familyReward(type, game.greeted)`), is
never a currency, regrows by itself, and is never timed or gated. Every
gatherable prop is authored 3D with a permanent `base`, a `remnant`, and a
`gather` group. The suction cone stays forgiving (`SUCTION_RANGE` 7.5 m,
`SUCTION_COS` 0.88) and every suction animation straightens under
`reducedMotion()`.

### Garden, arbor and the moon

Rules in `src/game/gifts.js` (pure), art in `src/world/garden.js`, placement in
`GARDEN` (`src/content.js`), save keys `bundles`, `gifts`, `arbor`, `wishes`.
- A full bed must never refuse: `_giveGift` routes to the arbor once
  `allSpotsFull`, and the arbor keeps accepting gifts forever (each is a wish).
- `wishCount` sanitises to `WISH_CAP` and must **not** clamp at `WISH_MAX`: the
  firefly flock stops at twelve for legibility, the wishes do not.
- Every wish changes something visible: `MOON_PHASES` + `moonPhase(wishes)` carry
  that, and the copy lives in the data, never hardcoded in `game.js`.
- The moon is a sphere lit by a shader from `phase.angle` in the camera's frame
  (`MOON_VERT`/`MOON_FRAG`, `phaseLight()`). Never a dark disc in front of a bead
  (reads as an eyeball) and never a bead that only shrinks (reads as a small
  ball). Keep lanterns honey-warm in every phase, tie the halo to the lit
  fraction, and keep the pure-copy/sanitised-rules split.
- One sound per event: family chime, `audio.arbor()`, `audio.wish()`. One toast,
  one Pip line.
- Two hollows only sleep behind a `gate`: the leaf drift (Leafwhisk suction) and
  the frost bell (a bolt). Gates are one-way, saved as sanitised ids in `gates`,
  silent on revisit, hidden while shut, and owe exactly one chime, one bubble and
  one line when they open. Never gate the other eleven finds.
- An empty basket is the only refusal (`ARBOR_EMPTY`/`GIFT_EMPTY`), with no
  sound, no particles and nothing spent. Keep the leaf drift out of the basket
  (`BUNDLE_KINDS` is petal/dust/mote). The garden is optional scenery: never gate
  a sign, a keepsake or the Star Tree on it.
- Every garden animation stops under `reducedMotion()`, including one already
  running when the setting changes — read `reducedMotion()` inside
  `Garden.update`.

### Hidden discoveries and hub growth

- `src/game/secrets.js` (data + rules), `src/world/discoveries.js` (geometry).
  Finding one is **proximity only**: no button, prompt or marker; never charge a
  second visit. `save.secrets` is sanitised to known ids.
- Every island hides at least two; the meadow shelf carries one keepsake per
  island plus a gem per secret. `progressByWorld`/`worldTotals`/`firstFoundInWorld`
  are the only place counts are computed, and a test enforces off-path placement.
- Hub growth: pure data in `src/game/hubBloom.js`, 3D in `src/world/growth.js`.
  Every count comes from `hubBloom`, never from adding up ids in world code. A
  junk save must not over-grow it. The Moonwell Grotto opens **only** at all
  thirteen; `save.grotto` accepts only a literal `true`; it is a place you walk
  into, not a menu.
- Announcements come from `growthChange(before, after)` and its line builders —
  never write announcement copy in world or game code. `flourish`/`flourishAt`
  add light, a swell and a burst; they must never move the camera or take input.
  Resumed saves, reloads and duplicate finds stay silent.

### Workshop, market, curios

- Workshop: `src/game/workshop.js` (rules) + `src/world/ornaments.js` (one shape
  painter for pouch, market, outlines and 3D). `save.shards`/`save.placed`.
  Hook positions follow `trunkRadius(y)`; move a row only with that helper.
- Market: `SHOP_ITEMS` in `src/game/shop.js`; ids are the save keys in
  `save.upgrades`, so renaming one takes a purchased gift away. A new gift needs a
  price, an icon, a spoken line and a real effect.
- Curios: `src/world/curios.js` + `src/game/curios.js`, two per island, added to
  scatter blockers. Optional scenery: no prompt, marker, failure or loss. First
  play pays once per session (`curioReward`). The scanning stone needs 0.7 s
  within 4.6 m (`curioScanReady`).
- The meadow shelf is one row of six on a low bench, readable from 3 m. Judge hub
  art at 1280×720, never in a portrait preview.

### Motion

`src/engine/motion.js`: `reducedMotion()` follows the OS until the player chooses
in the pause screen; the choice lives in `starlight-hollow-calm-motion` (not the
save). **Any new animation must soften or stop under it.**

### Android

`StarlightVoicePlugin.java` selects an installed offline English voice;
`src/engine/voice.js` uses its completion callback for dialogue chains. Keep
captions and the no-voice hint working when speech is unavailable. Android
currently uses a fixed 1.25 WebGL pixel ratio and a dark backing after a
physical flicker report — retest on hardware before restoring live buffer
reallocations. `_updateGoal` owns both the HUD label and the spoken objective.

> The voice plan changes this: see `docs/ADR-002-voice.md` and `docs/VOICE.md`.
> Bundled audio replaces runtime TTS for all authored lines; the plugin remains
> as a fallback until coverage is 100%.

## 7. Voice and audio rules

- Authored speech is a **shipped asset**, not a runtime synthesis call.
- Letter sounds are recorded **phonemes** (/b/), never TTS letter names.
- One speech channel. A new line either interrupts or queues by explicit policy;
  two lines never overlap.
- Speech sets `audio.setSpeechActive(true/false)` so music ducks and returns.
- Captions mirror the clip exactly.
- Every child-facing string has a stable line id before it is recorded.

## 8. Testing and verification

- `npm test` must pass; never skip or weaken a test to go green.
- New pure rule → new test. Save shape change → migration test plus hostile-save
  test.
- `npm run build` and `npm run check:budget` must pass.
- Anything touching boot, scene construction or input must pass
  `npm run test:smoke`.
- Look at the change with `window.__starlight` (game, camera, scene, audio,
  voice, hud) before claiming it works.
- **A Windows or Android playtest is never implied by a successful cloud build.**
  State exactly what ran and what did not.

## 9. Release

- `.github/workflows/release.yml` is the only supported publisher
  (`docs/RELEASE.md`).
- Version lives in `package.json`; use `node scripts/version.mjs`. Never hand-edit
  three files.
- Android `versionCode` only ever increases. It is derived from the version
  (`0.1.5-beta.5` → `10505`) and clamped above whatever `build.gradle` already
  holds; never feed it a workflow run number, which can be lower than the
  published code.
- Write the `CHANGELOG.md` entry in the same commit as the change, under
  `## Unreleased`; the pipeline turns it into release notes.
- Tags are immutable. Never `--clobber`, never move a published tag.
- The pipeline runs the full suite, the budget gate, the smoke test, both
  platform builds, and re-downloads the assets to verify checksums. Do not
  publish around it.

## 10. Documentation duties

After each meaningful pass:

| File | What to update |
|---|---|
| `docs/iterations/NN-*.md` | What changed, what was verified, what was not |
| `MISSION_STATE.md` | Phase, HEAD, verification ledger and exact next action at every checkpoint |
| `HANDOFF.md` | Current release, current state, next concrete action |
| `CHANGELOG.md` | Child-visible changes, under `Unreleased` |
| `ROADMAP.md` | When priorities move |
| `docs/BACKLOG.md` | New items, completed items |
| `PLAN.md` | Only when the plan itself changes |
| `AGENTS.md` | Only for a permanent rule |

`DEVELOPMENT_LOG.md` and `docs/ITERATIONS.md` are the archive through iteration
33; new iterations go in `docs/iterations/`.

## 11. Honesty rules

- Distinguish **verified** from **assumed** in every report.
- Never say "tested" when you mean "compiled", or "works" when you mean "built".
- If a check could not run, say why and what would be needed.
- If you break something and cannot fix it, say so in `HANDOFF.md`.

## 12. Do not

- Do not migrate the engine without a new ADR that satisfies
  `docs/ADR-001-engine.md`'s tripwires.
- Do not rewrite working systems for tidiness.
- Do not add dependencies for something the project already does.
- Do not commit a keystore, a token, or a child's data.
- Do not publish a stable or 1.0 release, force-push or rewrite history without
  explicit instruction. Prerelease publication is governed by §13–§14.
- Do not lower `versionCode`; Android will not install the build.


## 13. Native Godot production mandate (Mission mode)

This section is permanent for the native Godot track. It supplements, and does
not erase, the existing web-track rules above.

- **Authority.** `agent_pack/starlight_agent_pack/START_HERE.md` and
  `MASTER_MISSION.md`, followed by its `specs/` and `reference/` files, are the
  current owner directive. Do not repeat obsolete capability evaluations or ask
  for development permission already granted. The pack is committed in this
  repository so a fresh agent can resume without the original ZIP.
- **Recovery.** `MISSION_STATE.md` is the live checkpoint: phase, safe commit,
  active task, validation, known limits and exact next command. Update it at
  every checkpoint and after any interruption. `ALPHA9_PROGRESS.md` and
  `docs/archive/ALPHA8_PROGRESS.md` are history; do not resume them as active
  plans.
- **Windows first.** Routine player builds are Windows x64. Keep Android, Linux,
  touch, gamepad and cross-platform code intact, but do not spend routine
  development time on secondary exports. Android/Linux CI may be made optional
  when an architectural change warrants it.
- **Portable data.** Exported Windows keeps mutable data beside the EXE in
  `data/` (saves, settings, logs, screenshots, cache). Editor/headless tests use
  an injected temporary root. Android keeps normal user storage. `res://` stays
  embedded. Never silently share AppData, auto-import a legacy save, or delete
  user data without an explicit action.
- **Developer tools.** Developer mode is hidden from normal play and uses a
  separate `dev` save. It must support safe teleport, respawn, collision and
  trigger inspection, object inspection, audio history/stop/replay, quest
  status/reset, save paths, performance, screenshots and reload. Typing must not
  activate gameplay; closing restores mouse capture and pause state.
- **Lifecycle.** Hiding a hub object must synchronise visibility, processing,
  `StaticBody3D` collision layers, `Area3D` monitoring and ray targets. Restore
  the saved original layer, never a guessed magic value; answer tiles are
  `ZapTarget` layer 2. Cancel stale narration by zone/source and disconnect
  obsolete signals. A hidden object must not keep a trigger or voice alive.
- **Rendering.** Keep the cheap default: no directional shadow maps, screen-space
  glow, SSAO or volumetric fog unless a measured ROG Ally Z1 test justifies the
  cost. Per-island lighting is a roadmap item: authored ambient colour, baked or
  vertex light, emissive materials, fog cards and time-of-day palettes are
  allowed, must stay inside the frame budget, and must be captured for review.
  Diagnose ground stripes and white highlights by isolating surfaces, textures,
  mipmaps, normals and duplicate meshes. Art quality comes from authored forms
  and composition, not advanced effects.
- **Art.** Prefer coherent, appropriately licensed or original GLB assets with
  rounded silhouettes, bevels and intentional scale. Blender headless and
  reproducible build scripts are the production path; a crash is a tooling
  defect to investigate, not a reason to stop art. Record source, version,
  license, credit, hash and modifications. Never ship third-party reference
  imagery as a game asset.
- **Gameplay.** Complete and then deepen the existing five island adventures
  before adding scope. Movement, character behaviour, physical verbs and
  readable goals come before new effects. An educational beat is a **physical
  verb in the world** — carry, pour, weigh, stack, build, tune, trace, lure,
  light, climb — never an answer row beside a decorated sign. Legacy quiz-like
  stations are replaced, not multiplied. No failure, timers, loss, ads, accounts
  or purchases. Every objective is spoken and pictured.
- **Validation.** Focused headless tests while developing; the full smoke suite
  plus a Windows export at meaningful gates. Do not weaken tests. Never claim
  Windows runtime, hardware FPS, child enjoyment or AA quality from headless
  tests or software-rendered screenshots.
- **Release.** Publish consolidated, meaningful prereleases through
  `.github/workflows/godot-playtest.yml`. `godot/VERSION` must match
  `godot-alpha.N` or `godot-alpha.N.N` — that is the whole accepted grammar; a
  patch like `10.8.1` is impossible. The tag must not already exist, and the
  version is read from the file at publish time. A push whose commit message
  contains `[release]`, or a manual dispatch with `publish=true`, publishes; an
  ordinary push only runs the gates. Release notes come from
  `godot/releases/<tag>.md`. Tags are immutable and never reused. Windows-only
  developer previews are pre-authorised when the gates are green. The latest
  verified publication is `godot-alpha.10.8` at `1b15127`; the next milestone is
  `godot-alpha.10.9`. No force-push, no main merge.

### Autonomous QA

The routine machine is Windows with a real GPU. Run the suite through the
Windows runner, which reads the same script list as Linux CI:

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/<fresh-dir>
```

Graphical harnesses run on the desktop with the engine's own capture:

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
  -Out build/qa/tour -Scenario tools/qa/qa_visual_tour.gd
```

On a Linux container, `godot/tools/qa/run_suite.sh` and `qa_run.sh` with Xvfb
plus an X grabber remain the equivalent path; engine-side captures go stale
under llvmpipe there, which is why the Windows machine is preferred for visual
review.

`QA_REPORT.md` and `qa-defects.json` at the repository root are the historical
defect ledger: all 41 recorded findings are marked fixed as of 10.8. Use them for
defect history, not as an open list; new findings go in the milestone's iteration
note and `MISSION_STATE.md`.

**Milestone gates.** Before calling any milestone done, run the full headless
suite (it includes `qa_complete_campaign.gd`, `finale_smoke`,
`honey_personality_smoke`, `mystery_trail_smoke` and `story_flags_smoke`),
inspect a fresh native capture of the changed area, and export the Windows build
to confirm the resource pack boots. `qa.ps1` reads the suite list from
`run_suite.sh`, so Windows and CI cannot drift. A red gate is never reported as
green; after a container recycle or toolchain change, re-run instead of trusting
earlier output. Use a fresh `-Out` directory per run; reusing one can leave a
stale log and a false failure.

Two rules learned the hard way (Alpha 8.5):

- A new or changed `signal` connection must match the emitting signature. A
  zero-argument handler on `IslandQuest.completed(quest)` aborts the whole emit
  chain and silently blocks the campaign (QA-021).
- Give solid props collision only after checking the lesson approach corridor:
  each station is solved from `station.position` plus ~5.5 m along its facing,
  and a collider in that line makes the station unsolvable (QA-022).

### Current Godot commands

```bash
export GODOT="$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe"

"$GODOT" --headless --path godot --script res://tests/slice_smoke.gd
"$GODOT" --headless --path godot --audio-driver Dummy --fixed-fps 60 \
  --script res://tests/adventure_smoke.gd

# Full suite (fresh output dir every run)
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
  -Out build/qa/<fresh-dir>

# Windows export
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/build.ps1

# Native capture at 1920x1080 on the real GPU
STARLIGHT_QA_GRABBER=0 "$GODOT" --path godot --audio-driver Dummy \
  --resolution 1920x1080 --script res://tools/qa/qa_hollow_capture.gd -- "$PWD/godot/build/qa/hollow"

# Import new audio or models before a headless test can load them
"$GODOT" --headless --path godot --editor --quit
```

---

## 14. Continuous mission contract

This replaces the old 120-minute session schedule. There is **no artificial
stopping point**: a milestone, a release, a green CI run, a finished audit or a
context reset is a checkpoint, not an ending. After each one, read
`MISSION_STATE.md` and continue with the next highest-impact unblocked item.

**Real limits, respected.** A Freebuff turn can end at any moment — wall-clock
limit, machine sleep, app restart, disconnect. Work is therefore organised so
that any ending is safe:

- Commit and push a coherent checkpoint every 5–10 minutes of meaningful work.
- Leave the tree buildable; never end with a half-applied edit.
- Update `MISSION_STATE.md` with phase, HEAD, what changed, what was verified and
  the exact next command at every checkpoint.
- Do not budget a fixed number of minutes or reserve the end of a turn. Do not
  stop early because the turn has already done "enough".

**Genuine stop conditions.** Stop only for a platform hard limit, exhausted
authorised resources, an explicit owner interruption, or a blocker with no
productive alternative. When blocked, pivot to another roadmap item, record the
blocker, and keep working. Human-dependent items (listening, controller, child,
physical device) are recorded as open evidence gaps, never used as reasons to
idle.

**Work selection.** Take the highest player-visible impact that is unblocked,
in this order: the current milestone's defining feature, then fixes that make it
coherent, then the next milestone's first slice. Prefer finishing an experience
the child can feel over starting a second one. If an item needs a human to
judge it, implement what can be verified and mark the rest. When the queue is
empty, expand it from the workstream table and observed play problems; never
idle because a milestone finished.

**Authority.** Independent creative and technical decisions are authorised.
Prereleases through `.github/workflows/godot-playtest.yml` are pre-authorised
when the gates in §13 are green. Not authorised: force-push, moving or reusing a
published tag, stable/1.0 publication, deleting user data, paid services,
accounts or network dependencies, engine migration, or rewriting working
systems for tidiness.

**Audits.** At most three independent audit passes per turn, run one at a time,
and only while their findings can still change the build. Tell each pass what
changed since the last. Fix what is worth fixing yourself, re-check each fix,
then run the next pass. Do not audit unchanged code repeatedly, and never let an
audit substitute for testing.

**Verification.** Focused headless test for every changed system; the full suite,
a fresh graphical capture and a Windows export at each milestone gate. Never
weaken a test or skip a gate to publish. Record exactly what ran and what did
not; headless or software-rendered evidence is never described as human,
controller, child or hardware validation.

**Parallelism.** Run one heavy job at a time (suite, export, Blender render,
voice bake). Long jobs go in the background; verify readiness and exit status
before trusting them, and keep working while CI runs.

**Cadence.** Commit small, push often, publish only consolidated milestones.
Publishing never ends the mission: after verifying the release, start the next
milestone.
