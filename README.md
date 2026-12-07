# Starlight Hollow

**A gentle first-person adventure where ages 5–7 learn letters, sounds, words and
numbers by exploring — not by answering quizzes.**

You wake in Sunbeam Meadow with a small firefly-bird named **Pip** on your
shoulder. Six arches lead to floating islands full of soft grass, paper lanterns,
bouncy creatures and hidden corners; a seventh place, **Lantern Hollow**, is not
on any arch until you have made a real wish.
There is a sleeping Star Tree to wake, a garden to grow, a market to visit,
keepsakes to find and a Star Tree Workshop to finish.

No timers. No lives. No wrong-answer punishment. Everything a child meets is
spoken aloud, so reading is never a requirement to play.

[Releases](https://github.com/kidseib/starlight-hollow/releases) ·
[Master plan](PLAN.md) · [Roadmap](ROADMAP.md) · [Changelog](CHANGELOG.md) ·
[Agent handoff](HANDOFF.md) · [Design reference](docs/GAME_DESIGN.md) ·
[Report feedback](https://github.com/kidseib/starlight-hollow/issues/new)

> **Status:** the latest prerelease ships a Windows x64 ZIP and an Android test
> APK built by `.github/workflows/release.yml` from one commit, with SHA-256
> checksums. **Neither has been played on physical hardware yet**, and no child
> has been observed playing. See `docs/PLAYTEST.md` for what that pass involves.

The current plan is in **[PLAN.md](PLAN.md)**: stability first, then a shipped
voice (recorded, not text-to-speech), then new activity types, then art.

## Why it feels different

- **Exploration is the reward.** Islands hide keepsakes, lantern trees, moonpetal
  ponds and quiet corners. You can ignore every sign and still have a place worth
  wandering.
- **Learning lives in the world.** A sign is a wooden board with pictures and
  symbols; a wrong answer fades to grey and leaves two friendly choices; hints
  arrive by themselves. Nothing is graded.
- **Everything is spoken, repeatable on demand.** Speech carries every
  instruction; on-screen text only mirrors it.
- **Gentle by design.** Calm-motion mode, no failure states, no streaks, no "come
  back tomorrow", no advertising, no purchases, no accounts, no network needed.

## The world

| Place | What is there |
| --- | --- |
| **Sunbeam Meadow** | Home. The Star Tree, Pip's garden and Moon Arbor, Momo's Wisp Market, the keepsake shelf, the Moonwell Grotto and six arches |
| **Letterleaf Grove** | Letter names, letter sounds, blending and first words |
| **Tallybrook Falls** | Counting, number order, addition and subtraction |
| **Pattern Peaks** | Picture patterns and watch-then-copy memory |
| **Storysong Glade** | Beginning sounds, rhymes, syllables and word building |
| **Pebblecount Cove** | Pictured quantities and small number puzzles |
| **Lantern Hollow** | A dusk island behind a sleeping arch: a moonpetal pond, a lantern walk, moths, two hidden prizes and a moonword gate |

## Build 11.16 — Seven character beats, nine quiz rows left

This build finishes the two remaining resident beats and the station-conversion
pass. **Bramble Puff's Quiet Dell** in Letterleaf Grove and **Snow Puff's Warm
Spot** on Pattern Peaks are ordinary walk-up-and-zap stories in each resident's
own corner. Both have a real authored prop, a baked line, one Story page, a
persistent world change, reduced-motion behaviour and one payout only.

**25 of 29 station lessons are now physical and 4 remain.** The four survivors
are the demonstrated memory rows (`peaks-memory3`, `peaks-memory4`,
`words-animals`, `cove-memory`); carrying or stepping labelled stones would
replace a heard sequence with a choice, so those rows keep their answer cards,
prompts, hints, rewards and saves. Nine staged rows also became body verbs:
Grove's word pick and sound sequence, Peaks' bridge and pattern lift, Words'
letter sequence and sound path, Cove's pebbles and tide sequence, and Hollow's
moon word. **Five staged rows remain, all the Falls rising-bridge family**, where
the answer row is what raises each authored bridge piece; replacing it with
free pads would remove the crossing. The honest total is **9 quiz-shaped
learning stops of 47** (4 station memories + 5 staged Falls bridges).

### What you'll notice in this build

- **Bramble Puff's corner:** a low bramble bed, moss mattress, tiny pillow,
  three fireflies and a “SHHH… INSPECTING EYELIDS” board. Zap it to hear the
  baked line, flip the board to “THE THOROUGH NAP” and leave a warm page.
- **Snow Puff's corner:** a six-stone hearth, copper bowl, cups, scarf and a
  “COLD OUTSIDE / WARM INSIDE” board. Zap it to light the brazier, start the
  steam and confirm the diagnosis.
- **Pattern Peaks:** the AB/AAB pattern rows now ask the child to carry the
  next shape stone to the hollow; the pattern card stays above the question.
- **Storysong Glade:** sound and rhyme rows are carry stones; C-A-T and D-O-G
  are step circuits. The peaks shape pick and the remaining sound rows use the
  same shared body verbs as the earlier zones.
- **A clean line of nine:** every survivor is named and justified in
  `docs/education-inventory.md`; there is no hidden quiz row.

**Verification:** **39/39 suite scripts pass** (`character_beats` and
`lesson_conversion` are new; `lesson_budget`, `moving_targets` are green), the
parse gate is **148 scripts, 3 shaders, 0 broken**, a windowed loading-veil
pass reports **both beat previews built once and 153 clips decoded**, and both packaged
1920×1080 first-five routes on the stamped binary are **46/46 checks, 0
failures, 0 soft locks, 0 input fallbacks**, at **0 frames over 22.2 ms**:
132.67 / 134.40 fps mean, 7.54 / 7.44 ms mean, 14.58 / 14.38 ms worst. The
stamped Windows build is `builds/2026-12-07_0256_11.16/` (196,516,848 bytes,
SHA-256 `a212541d…5e1040cf`, `godot-alpha.11.16`). Evidence is in
`docs/qa/11.16/`; stills are in `docs/screenshots/11.16-character/`.
**Automated evidence only; no human, child, controller or touch review.**

#### Grove — Bramble Puff's quiet dell

| Before: the resident's corner | After: the authored nap beat |
| --- | --- |
| <img src="docs/screenshots/11.16-character/grove-resident.png" width="470" alt="Bramble Puff's quiet corner before the beat"> | <img src="docs/screenshots/11.16-character/grove-beat.png" width="470" alt="Bramble Puff's authored nap beat with its board and page"> |

#### Peaks — Snow Puff's warm spot

| Before: the resident's corner | After: the authored warm spot |
| --- | --- |
| <img src="docs/screenshots/11.16-character/peaks-resident.png" width="470" alt="Snow Puff's corner before the beat"> | <img src="docs/screenshots/11.16-character/peaks-beat.png" width="470" alt="Snow Puff's authored hearth beat with steam"> |

#### Peaks — pattern row to carry

| Before: answer cards | After: loose shape stones and the same pattern card |
| --- | --- |
| <img src="docs/screenshots/11.16-character/peaks-pattern-before.png" width="470" alt="The old Peaks pattern answer cards"> | <img src="docs/screenshots/11.16-character/peaks-pattern-after.png" width="470" alt="The Peaks pattern carry lesson with loose stones"> |

#### Storysong Glade — letter row to step circuit

| Before: answer cards | After: letter step pads |
| --- | --- |
| <img src="docs/screenshots/11.16-character/words-letter-before.png" width="470" alt="The old Storysong letter answer cards"> | <img src="docs/screenshots/11.16-character/words-letter-after.png" width="470" alt="The Storysong letter step pads"> |

The Words still is a composition record from the station's right side; it
records the converted C pad and the fan, while `lesson_conversion` walks and
asserts all three C→A→T pads rather than inferring the circuit from the frame.

## Build 11.15 — Learning by doing in Tallybrook Falls and Pebblecount Cove

The sections below are retained as the previous checkpoint's before/after record.


This build lifts the two weakest whole areas instead of adding another island.
Ten answer-row stations in Tallybrook Falls and Pebblecount Cove now use the
same physical verbs as the Meadow and Grove: carry a loose stone to its hollow
or step the numbered pads in order. The teaching content, spoken prompt, sign,
reward and save id are unchanged. **The total is now 12 quiz-shaped stations
and 17 physical stations**; the one remaining answer-row station in these
zones is `cove-memory`, because its objective is remembering a demonstrated
sequence, and carrying stones would remove the demonstration. The three staged
puzzle rows (`falls-bridge`, `cove-pebbles`, `cove-tide`) are separate puzzle
apparatus and were not part of this station conversion; they remain open.

Each zone also earns a reason to return after its star. A test-flight gantry
appears in the Falls and a review booth in the Cove; Wick and Admiral Pinch move
there for the return visit, and one zap plays their staged character moment and
earns one Story page. The hero mill wheel and lighthouse were already authored
in 11.3, so these are second authored landmark/character anchors, not a second
replacement of the same hero prop. W-09 moves from 5/10 to **6/10** for the
repeated island portal arch, one of the recorded repeated-prop targets. The
Lantern Hollow moon observatory is a sixth authored landmark kind outside the
recorded ten, so it is a bonus improvement and is **not** counted. Four recorded
targets remain. Both props are pre-warmed; stills are in
`docs/screenshots/11.15-w09/`.

### What you'll notice in this build

- **Tallybrook Falls:** the three-card counting, addition, more and subtraction
  rows are now loose berry stones around a hollow; number order is four step
  pads. Wick has moved from the bench to his test flight on a return visit.
- **Pebblecount Cove:** counting, addition, take-away, matching and more are
  now shell, apple and fish stones at a tide hollow. The Admiral reviews the new
  stand on a return visit.
- **Lantern Hollow's moon:** the flat orange disc is now an authored low-poly
  glowing moon face, inside an authored stone observatory ring with a carved
  base, eight orbit piers and paired lanterns, while the code still owns the
  seven orbiters and light.
- **Every island arch:** the repeated portal is now a timber arch with a sun
  medallion keystone, leaf brackets, hanging lanterns and planters instead of
  the old procedural vault.
- **A visible post-star change:** the new prop is gated on the star already
  being in the save when the island loads, so it cannot pop in during the visit
  that earned the star. Leaving and returning is the point.
- **Nothing new to learn:** the same objectives, voice lines, rewards, ids and
  accessibility alternatives remain.

#### Falls — row to loose stones

| Before | After |
| --- | --- |
| <img src="docs/screenshots/11.15-zone-lift/falls-row-before.png" width="470" alt="Three answer cards at the Falls counting station"> | <img src="docs/screenshots/11.15-zone-lift/falls-row-after.png" width="470" alt="Three loose stones around the Falls counting hollow"> |

#### Cove — row to loose stones

| Before | After |
| --- | --- |
| <img src="docs/screenshots/11.15-zone-lift/cove-row-before.png" width="470" alt="Three answer cards at the Cove counting station"> | <img src="docs/screenshots/11.15-zone-lift/cove-row-after.png" width="470" alt="Three loose stones around the Cove counting hollow"> |

#### Falls — bench to return character beat

| Before: empty bench | After: Wick at the test flight |
| --- | --- |
| <img src="docs/screenshots/11.15-zone-lift/falls-character-before.png" width="470" alt="Wick's empty bench before the return beat"> | <img src="docs/screenshots/11.15-zone-lift/falls-keepsake-after.png" width="470" alt="Wick beside the authored test-flight gantry"> |

#### Cove — bucket to return character beat

| Before: Admiral by the bucket | After: the review stand |
| --- | --- |
| <img src="docs/screenshots/11.15-zone-lift/cove-character-before.png" width="470" alt="Admiral Pinch by his bucket before the return beat"> | <img src="docs/screenshots/11.15-zone-lift/cove-keepsake-after.png" width="470" alt="Admiral Pinch beside the authored review stand"> |

#### Hero landmarks, unchanged

| Falls before | Falls after | Cove before | Cove after |
| --- | --- | --- | --- |
| <img src="docs/screenshots/11.15-zone-lift/falls-landmark-before.png" width="230" alt="Falls mill wheel before"> | <img src="docs/screenshots/11.15-zone-lift/falls-landmark-after.png" width="230" alt="Falls mill wheel after"> | <img src="docs/screenshots/11.15-zone-lift/cove-landmark-before.png" width="230" alt="Cove lighthouse before"> | <img src="docs/screenshots/11.15-zone-lift/cove-landmark-after.png" width="230" alt="Cove lighthouse after"> |

#### W-09 bonus — moon landmark, before and after (not counted)

| Before: procedural ring and disc | After: authored observatory |
| --- | --- |
| <img src="docs/screenshots/11.15-w09/hollow-moon-before.png" width="470" alt="The old procedural moon ring in Lantern Hollow"> | <img src="docs/screenshots/11.15-w09/hollow-moon.png" width="470" alt="The authored moon observatory in Lantern Hollow"> |

#### W-09 — repeated portal arch, before and after

| Before: procedural vault | After: authored arch |
| --- | --- |
| <img src="docs/screenshots/11.15-w09/hollow-arch-before.png" width="470" alt="The old procedural stone portal vault"> | <img src="docs/screenshots/11.15-w09/meadow-arch.png" width="470" alt="The authored timber portal arch in Sunbeam Meadow"> |

**Verification for this pass:** the full headless suite is **37 scripts / 37
PASS / exit 0**; the parse gate is **144 scripts, 3 shaders, 0 broken**. The
stamped Windows build is `builds/2026-12-07_0938_11.15/` (196,345,400 bytes,
SHA-256 `ac8f8a60…7d355826`, `godot-alpha.11.15`). The W-09 smoke test is
**0 failures** and the W-09 capture is **3 checks, 0 failures**. The packaged
1920×1080 46-check route passed twice on this exact binary, both clean across
the frame budget: **0 frames over 22.2 ms**, mean **132.1 / 134.0 fps**, p95
**11.25 / 11.67 ms**, worst **16.59 / 14.10 ms**. This is automated evidence
only: no human, child, controller or touch review. Logs and all route JSONs
are in `docs/qa/11.15-w09/` and `docs/qa/11.15-zone-lift/`.

## Learning without a quiz show

| Subject | How it appears |
| --- | --- |
| Letters & phonics | Letter boards, sound matching, blending a word from its sounds |
| Words & sentences | Word building, rhymes, syllables, simple sentence reading |
| Counting & number | Counting pictured things, number order, quantities, compare |
| Addition & subtraction | Small sums with pictures and counters, then numerals |
| Memory & patterns | Watch-then-copy sequences and repeating picture patterns |
| Problem solving | Finding what a tool opens, what a shape fits, where a path leads |

Adaptive difficulty is **per subject**: the pause screen's grown-up corner shows
how many signs a child has met and how often the first answer landed, then offers
Auto, Gentle or Stretch for reading and for maths independently. Rewards never
change with the level, so being helped is never a punishment.

The curriculum map — phonics order, maths progression, and the activity families
planned to replace "zap one of three pads" — is in
[docs/CURRICULUM.md](docs/CURRICULUM.md).

**Still ahead:** local co-op, separate child profiles, a full parent dashboard,
and the first physical/child playtest. Time, money, measurement, place value and
letter formation now all have shipped world activities.

## Toys, tools and things to find

- **Starbolt** — a friendly blaster that wakes signs, rings bells and pops
  harmless creatures into giggles. Forgiving aim, no damage, no death.
- **Leafwhisk** — a vacuum that gathers leaf drifts and sips away curtains of
  sleepy ferns.
- **Scanning gaze** — look steadily at a listening stone and it tells you a small
  true fact.
- **Garden and Moon Arbor** — bring gathered bundles to Pip's garden; fill the bed,
  then wake the arbor; every wish after that carves the moon further.
- **Thirteen keepsakes** — two hidden finds on every island and three in the
  meadow, shown on the meadow shelf and in each island's cairn.
- **Star Tree Workshop** — find a star shard on each island, then hang ornaments.
- **Momo's Wisp Market** — spend sparkles on permanent gifts. No real money, ever.

## Controls

| Action | Keyboard & mouse | Touch | Gamepad |
| --- | --- | --- | --- |
| Walk | WASD / arrows | Thumb pad | Left stick |
| Look | Mouse | Drag to look | Right stick |
| Zap / hold tool | Click | Zap button | A / trigger |
| Switch tool | Q or right-click | Tool button | B |
| Jump | Space | Jump button | A |
| Repeat the nearby sign | R | Repeat button | Y |
| Pause | Esc | Pause button | Start |

## Grown-ups: safety and privacy

- **Offline.** The game runs from local files; the Windows app blocks network
  requests during play.
- **No accounts, no ads, no microtransactions, no loot boxes, no energy timers, no
  push notifications.**
- **Local saves only**, with a previous-checkpoint fallback.
- **Recorded voice clips** ship with the game and play offline; every line is
  also captioned. No system voice is required.
- **No personal data is collected.** Please leave children's personal information
  out of GitHub issues.

## Build from source

Node.js 22 and npm.

```bash
npm ci
npm run dev        # http://localhost:3000
npm test           # 115 tests
npm run build      # production bundle in dist/
```

```bash
npm run build:windows                                   # Windows ZIP (needs Windows/Wine)
npx cap sync android                                    # copy dist into the shell
cd android && ./gradlew assembleDebug                   # debug APK (JDK 21 + SDK 35)
```

| Part | Implementation |
| --- | --- |
| World and first-person play | Three.js and vanilla JavaScript modules |
| Development and web build | Vite 5 |
| Windows app | Electron, packaged with electron-builder |
| Android app | Capacitor 7 WebView shell, Android SDK 35, landscape immersive activity |
| Renderer budget | Static mesh batching, far-island detachment, adaptive resolution (`src/world/staticMerge.js`, `src/engine/renderQuality.js`) |
| Art and sound | Original procedural geometry, canvas-drawn signs, synthesised music and effects |
| Font and speech | Bundled Fredoka font; recorded offline voice clips with captions |
| Save data | Local storage with a previous-checkpoint fallback |

## Quality, testing and releases

| Document | What it covers |
| --- | --- |
| [docs/QUALITY_AUDIT.md](docs/QUALITY_AUDIT.md) | Evidence-based review, findings by severity |
| [docs/PERFORMANCE.md](docs/PERFORMANCE.md) | Budgets, measured baselines, how to measure |
| [docs/TEST_PLAN.md](docs/TEST_PLAN.md) | What CI proves, conventions, manual gates |
| [docs/PLAYTEST.md](docs/PLAYTEST.md) | Device matrix and child-observation protocol |
| [docs/RELEASE.md](docs/RELEASE.md) | Versioning, publishing, rollback, signing |
| [docs/ADR-001-engine.md](docs/ADR-001-engine.md) | Why the engine stays |
| [docs/ADR-002-voice.md](docs/ADR-002-voice.md) | Why runtime TTS is being replaced |
| [docs/BACKLOG.md](docs/BACKLOG.md) | Ordered, sized work queue |

Every green push to `main` runs the full test suite, the bundle budget and a real
browser boot test, then publishes a prerelease with a Windows ZIP, an Android
APK, `SHA256SUMS.txt` and generated notes. The pipeline re-downloads what it
published and verifies the hashes.

Three.js (MIT) and Fredoka (SIL Open Font License) are used under their
licenses; their texts ship with the Windows app.
