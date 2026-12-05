# Roadmap

Ordered by what most helps a five-to-ten-year-old play on their own. Milestones
and their acceptance criteria live in `PLAN.md`; item detail in
`docs/BACKLOG.md`. Updated at the end of every iteration.

## Mission mode — the road to Beta 1

The product is the native Godot 4.7.2 adventure on `godot-development`,
Windows-first. `MISSION_STATE.md` is the live checkpoint and `AGENTS.md` §14 is
the operating contract. Alpha 8 and Alpha 9 are closed history; Alpha 10.8 (tag
`1b15127`) is the current published build.

Development is continuous. A milestone, release or audit is a checkpoint, not an
ending: after verifying it, take the next highest-impact unblocked item. Every
milestone ships one defining feature, the coherence fixes it exposes, and one
quality slice so lighting, audio and performance do not starve. A version ships
when its feature and gates are done, not on a date.

### Milestones

| # | Milestone | Defining work | Done when |
|---|---|---|---|
| **10.9** | Learning by Doing | Replace the first quiz-shaped lessons with physical verbs; make the lesson-verb budget measurable | Meadow and Grove converted; pick count down; suite, campaign QA, native capture and Windows export green |
| **11.0** | The First Fifteen Minutes | Cold open with humour, mystery and a discovery before the first gate | Timed fresh-save route; three discoveries before the gate; spoken-only objectives; capture |
| **11.1** | Every Island Has an Hour | Per-island lighting, atmosphere and environmental storytelling | Five distinct moods captured; draw calls within +10% of baseline; no framerate regression |
| **11.2** | Secrets Worth Telling | Exploration, collectibles, replayability, postgame returns | Ten new finds; three return reasons; collection ledger; no dead ends |
| **11.3** | Faces and Places | Original Blender landmarks, props and expressive animation | Ten most visible placeholders replaced; sources, hashes and credits recorded; captures |
| **11.4** | Honey and the Others | Relationships, visual comedy, supernatural encounters | A character beat on every island; two hauntings; postgame relationships evolve |
| **11.5** | Sound That Carries | Music, ambience, SFX and voice balance | Loudness map across four voices; ambience beds; no overlapping lines in a capture audit |
| **11.6** | Hands and Eyes | Movement, camera, targeting, controller, UI, accessibility | All four inputs on every core action; remap; caption scale; camera never traps |
| **11.7** | Forty Frames of Headroom | Draw calls, memory and frame pacing on the ROG Ally Z1 | ≤450 mean draw calls; p95 ≤16.6 ms at 1080p; memory measured and bounded |
| **12.0** | The Whole Story | Campaign, mystery, finale and postgame refinement | Three fresh packaged saves (both endings and an unusual order); save matrix; pacing |
| **Beta 1 RC** | Content complete, fix-only | No P0/P1; hardware matrix; offline verification; accessibility; release checklist |
| **Beyond** | 1.0 candidate and post-launch content | Owner decision |

### The ten workstreams

| ID | Workstream | Priority | First action |
|---|---|---|---|
| W1 | Education as physical play | 1 — 10.9 | Inventory the 37 pick/sequence lessons; convert Meadow and Grove; add the budget test |
| W2 | First 15 minutes | 2 — 11.0 | Storyboard the cold open; one discovery before the first gate |
| W3 | Exploration, secrets, collectibles, replay | 3 — 11.2 | A second layer of finds that rewards curiosity, then three postgame returns |
| W4 | Lighting, scenery, atmosphere, storytelling | 4 — 11.1 | Give each island an hour and a mood; capture day and dusk |
| W5 | Original Blender assets and animation | 5 — 11.3 | Replace the ten most visible placeholders; add expressive idles |
| W6 | Honey, NPCs, comedy, supernatural | 6 — 11.4 | Give Honey a running scheme and the others opinions; stage two hauntings |
| W7 | Music, ambience, SFX, voice balance | 7 — 11.5 | Measure loudness; add ambience beds; verify ducking |
| W8 | Movement, camera, targeting, controller, UI, accessibility | 8 — 11.6 | Controller glyphs and remap; camera collision; caption scale |
| W9 | Performance for the Ally | 9 — 11.7 | Profile the busiest scene; cut draw calls; measure memory |
| W10 | Campaign, mystery, finale, postgame | 10 — 12.0 | Full-campaign save matrix and pacing; refine both endings and the postgame loop |

Standing rules: Windows-first delivery, portable storage beside the EXE,
offline play, no failure or loss, all four inputs, every objective spoken and
pictured, no reading required, and the autonomous gates (full suite, campaign
smoke, native capture, exported-pack boot) as the release gate. Owner
playtesting is welcome but is not a dependency.

## Done

- **Godot Alpha 8.5 → 10.8** (3–5 December 2026): the five-island campaign,
  both story endings, the Star Tree finale and the persistent postgame, ending
  at `godot-alpha.10.8` (tag `1b15127`). Detail in `ALPHA9_PROGRESS.md` and
  `docs/iterations/`; the 10.8 note is `docs/iterations/68-alpha10.8-the-key-comes-home.md`.
- **Godot Alpha 7** (3 December 2026, `godot-alpha.7`): five optional island
  quests with real pickup, carrying, placement and stepping verbs; six
  hand-built quest props; composed themes for every island; spoken quest
  guidance and Honey reactions; a normal-campaign control test; and Windows and
  Android builds with screenshots, checksums and credits. This is the playtest
  checkpoint before the next production milestone.
- **Godot Alpha 6** (3 December 2026, `godot-alpha.6`): a spoken wonder on every
  island landmark, deeper island lighting, HUD-visible screenshots, a
  ground-level meadow walk check and a real landmark zap check. Published with
  Windows x64, Android arm64, eight screenshots and checksums.
- **Godot Alpha 5** (3 December 2026, `godot-alpha.5`): five spoken chapters and
  landmarks, Star Tree finale, return lanterns, steadier movement and touch
  jump hold, solid scenery/curios/pond edges/island boundaries, 140-check
  adventure smoke, 97-check collision smoke, Windows PE32+ export and an Android
  arm64 APK. Published with eight 1280×720 screenshots including the ending.
- **M0 — Truth and tooling** (iteration 34): master plan, audit, engine and voice
  ADRs, standards, automated release pipeline, measured baselines.
- 0.1.0 → 0.1.5-beta.3: the seven places, 29 signs, six world gates, 13
  keepsakes, garden → arbor → moon phases, hub growth, workshop, market,
  Starberry quest, four input paths, calm motion, Lantern Hollow, batched
  scenery, Android build.
- **M1 save and lifecycle** (iteration 35): verified writes, save codes,
  Android pause/resume.
- **M1 voice pipeline** (iteration 36): Kokoro baked offline, clip player, CI bake.
- **M2 voice coverage** (iteration 37, beta.14): the whole spoken surface compiled
  and baked, verified inside both shipped packages.
- **M2 phoneme pack + B-11 blending** (iteration 38, beta.15): the 44-sound pack,
  a ten-word CVC bank, and the Sound Arch. 535 clips.
- **B-12 number crossing** (iteration 39, beta.20): The Counting Steps. 552 clips.
- **B-02 growth — second blending gate** (iteration 40, beta.21): The Hollow Word
  Tree in the words wood; three panes light one letter at a time as a child
  rebuilds *cat*, and the door opens onto a lit hollow. 558 clips.
- **B-12 growth — skip counting by twos** (iteration 41, beta.22): The Twin
  Spouts; 2/4/6/8/10 opens five water jets, and a lantern boat sails into the
  pool. 564 clips, 156 tests.

- **B-12 growth — counting in fives** (iteration 42, beta.24): The Crate Ferry.
  5/10/15 loads groups of five crates onto a raft; a full load lights the
  far-bank lanterns. Numbers reach fifteen; 575 clips, 161 tests, and both CI
  gates root-caused (smoke batching, Windows model cache).

## Done — earlier milestones

- Iteration 43: four-chip HUD with bud pips; painter-drawn pad slab and market
  cards; garden posies and market stall merged (897/896/898 draw calls on three
  independent smoke runs); beta.28 published.
- Iteration 44: hub growth merged (worst local frame 806→674, CI 757/753/757 on
  one commit, 143/139 calls of margin); The Twenty Steps counts to twenty;
  spoken counting demonstration for every crossing; beta.31 published.

- Iteration 45: The Whispering Tide Pool at Pebblecount Cove, the third blending
  word and the first digraph (`fish`); 757/760 draw calls (143 under 900), 171
  tests, 593 clips; beta.33 published.

- Iteration 46: The Counting Cairn at Tallybrook Falls — Pip says a number,
  the child finds the stone with the number that comes next, fifteen to twenty;
  755/759 draw calls (145 under 900), 175 tests, 604 clips; beta.35 published
  (beta.34 never existed: its run stopped at the bundle-budget gate, which then
  moved to a measured 1,100 kB).

- Iteration 47: every animal picture pad painted by the game's own brush (eleven
  animals, a new `picture` glyph kind, no emoji font in any animal pad); teen
  numerals lose their counting dots; the Cairn moved onto flat ground with its
  six stones fanned around it. 754/758 draw calls (146 under 900), 181 tests,
  604 clips, bundle 1060.8 kB raw / 283.7 kB gzip; beta.36 published.

- Iteration 48: **B-09 closed.** Every remaining pad, sign, pattern, counting
group, sum and take is painted by the game's own brush (seventeen new icon
painters, a shared `picture` path for rows, columns and grids); no pad depends on
an emoji font. The Counting Cairn's spiral stair is rebuilt as five solid stone
steps with dark rims and warm tops, seated on the terrain and no longer spinning.
757/761 draw calls (143 under 900), 189 tests, 604 clips (byte-identical to
beta.36 — no new dialogue), bundle 1071.2 kB raw / 286.0 kB gzip; beta.37
published.

- Iteration 49: **B-07 closed.** The title is a guided demonstration: a six-second
hands-off loop shows walk, look and zap in a little meadow, the first touch or
key lets Pip name each pose, and a bouncing arrow points at one giant Play. The
key-name card is gone. Any start input — mouse, tap, Enter/Space, WASD, arrows,
controller A/Start — begins instantly, and mute/repeat never start the game.
756/760 draw calls (144 under 900), 199 tests, 608
clips (four new title lines), bundle 1,074.7 kB raw / 287.2 kB gzip;
beta.38 published.

- Iteration 50: **B-08 closed.** The HUD renders at most four chips in every
state; the Starberry basket swaps into the tool slot instead of adding a fifth;
the goal chip shows painted berry/sign/ornament pips that light as the child
progresses, with every fraction and emoji prefix removed. The latent CSS defect
that had kept six chips painted since iteration 43 is fixed. 756/760 draw calls
(144 under 900), 204 tests, 608 clips in both bundles, bundle 1,101,724 B raw /
293,296 B gzip in the APK (1,075.9 / 286.4 KiB) against unchanged 1,100/300;
beta.39 published, all six jobs read individually.

- Iteration 51: **B-10 closed.** Momo's market is a picture-only shelf of four
  glass jars. A first zap speaks the jar's name, price in words and “Zap it
  again to buy it”; a second zap on the same jar buys it. Mouse/tap, arrows plus
  Enter/Space and d-pad/stick plus A/RT share the same aim-and-zap path. 758/762
  draw calls (142 under 900), 209 tests, 612 clips in both bundles, bundle
  1,105,904 B raw / 294,829 B gzip in the APK (1,079.98 / 287.92 KiB) against
  unchanged 1,100/300; beta.40 published, all six jobs read individually. Detail:
  `docs/iterations/51-spoken-market.md`.

- Iteration 52: **B-16 closed.** A second zap on a quoted jar opens a wooden coin
  bowl. Painted 10/20/50 coins climb a spoken total; the first coin reaching the
  price settles; Momo charges the real price and gives change back in coins and
  words. 758/760 draw calls (140 under 900), 216 tests, **624 clips**, bundle
  1,120,093 B raw / 297,908 B gzip in the APK against unchanged 1,100/300;
  beta.42 published, all six jobs read individually. Detail:
  `docs/iterations/52-market-coins.md`.

- Iteration 53: **B-17 closed.** The Broken Span in Pattern Peaks is a two-span
  measure bridge: near gap three rungs, far gap five, planks painted with two,
  three and five step marks. A matching plank seats a real walkable span; the
  first span stays while the far stones re-arm. A wrong plank costs nothing and
  three misses narrow the choices without moving a seated span. 722/732 draw
  calls (168/178 under 900), 222 tests, **633 clips**, bundle 1,131,158 B raw /
  301,137 B gzip measured by CI against the measured 1,110/300 ceilings; beta.43
  published. Five build jobs read individually as success; the publish job
  created the release, then failed its post-upload re-download on a CDN stream
  error, and the assets were independently verified. Detail:
  `docs/iterations/53-measure-bridge.md`.

- Iteration 54: **B-13 closed.** The Clapping Glade in Storysong Glade is a
  two-round call-and-response drum puzzle. *Starberry* is three beats, *Starlight
  Hollow* is four; the second call waits for the first, wrong drums keep copied
  beats, demo taps are ignored, and solving opens the glade's flowers and
  lanterns. The publish job now bounds its post-upload re-download with four
  attempts and backoff. 761/757 draw calls (139/143 under 900), 231 tests,
  **641 clips**, bundle 1,145,042 B raw / 305,156 B gzip in the APK against the
  measured 1,152,000/307,200 ceilings; beta.44 published, all six jobs read
  individually as success. Detail: `docs/iterations/54-clapping-glade.md`.

- Iteration 55: **B-14 closed.** The Sky Writer on the Pattern Peaks sky shelf
  teaches capital **L** (top to bottom, then left to right) and capital **T**
  (across the top, then down the middle) as a held-reticle air trace. A silent
  demonstration draws each stroke, the start star stays lit, a wrong direction
  only brings the hint back, a partial stroke resumes after a pause or walk
  away, and the second letter waits for the first. The four-input path is the
  same held trigger; the phone pause panel and a runtime-assembled Pattern Peaks
  objective were fixed during browser play. The reported 467/466 title/play
  frames were **withdrawn in iteration 56**: the same 1280×720 method measured
  758/754 on the beta.46 tree. 241 tests, **655 clips**, bundle 1,167,342 B raw /
  311,736 B gzip in the APK against measured 1,203,200/316,416 ceilings; beta.45
  published, all six jobs read individually as success. Detail:
  `docs/iterations/55-sky-writer.md`.

- Iteration 56: **B-18 slice.** The Storykeeper's Tree in Storysong Glade is a
  nine-page, fully voiced lesson puzzle: one grapheme from each of sets 4–7
  (**h**, **ll**, **x**, **sh**), the sight words **the** and **and**, bonds to
  twenty (10+10, 12+8) and place value (one ten and four ones). Every page keeps
  its lanterns on a wrong answer; a half-finished tree repaints the saved page
  and a completed tree stays solved. 758/754 draw calls and 842 on the solved
  story view (58 under 900), 251 tests, **686 clips**, bundle 1,191,001 B raw /
  318,637 B gzip locally against the measured 1,203,200/321,536 ceilings;
  beta.46 published. Detail: `docs/iterations/56-storykeeper-tree.md`.

- Iteration 57: **B-18 closed, broadened into The Storykeeper's Library.**
  A 27-page second lesson in Storysong Glade finishes the curriculum: every
  remaining set 4–7 grapheme, all six remaining sight words, four number pages,
  three spoken book endings, 749 clips. The page-narrowing bug, two creatures
  stealing the front aim cone and a camera under the open book were fixed
  during browser play; keyboard, mouse, controller and touch completed all 27
  pages. 754/754 local play calls, Library front **119** (640×360), 262 tests,
  **749 clips**, shipped APK JS 1,216,779 B raw / 323,483 B gzip (37,621 / 6,245
  B under ceiling), APK 14,281,184 B and Windows ZIP 242,159,912 B; beta.47
  published, all six jobs read individually. Detail:
  `docs/iterations/57-curriculum-breadth.md`.

- Iteration 58: **B-15 closed.** The Sun Clock in Sunbeam Meadow is a carved
  sundial with one golden handle. The child holds the existing zap trigger and
  sweeps the shadow to **sunrise**, **midday** or **sunset**; all three seat
  with a forgiving hold, and a miss only brings the hint back. The three suns
  open a sun gate beside the dial onto a terrace with the **Sunstone**
  discovery and the existing **8 sparkles**, saved once; the clock then replays
  as practice with no second reward. **Time** becomes the sixth adaptive
  subject with a backward-compatible default. 270 tests, build and budget
  green; browser play completed the first solve and a full practice loop. This
  is the one documented hub world-puzzle exception. Detail:
  `docs/iterations/58-sun-clock.md`.

## Now — M3 non-reading usability

1. **B-13 child acceptance**: watch a child copy both rhythms with captions off
   and no reading, including a wrong drum and a second attempt. A browser solved
   it in beta.44; only a child session proves the acceptance.
2. **B-14 child acceptance**: watch a child form both capitals with captions off
   and no reading, including a wrong-direction start and a pause/retry. A
   browser completed L then T in beta.45; only a child session proves it.
3. **B-17 child acceptance**: watch a child measure the near and far gaps with
   captions off and no reading, including a wrong plank and a second attempt. A
   browser completed the crossing in beta.43; only a child session proves it.
4. **B-16 child acceptance**: watch a child count coins into the bowl with
   captions off and no reading, then buy a second jar. A browser completed exact
   and overpaid purchases in beta.42; only a child session proves the acceptance.
5. **B-08 acceptance**: observe a child naming the four chips and using the goal
   pips without being told. Needs a child, not a browser.

## Now — M1 stability and device truth

7. **Android flicker** (B-06): reproduce with logcat on the reporting device,
   fix the cause, then replace the global 1.25 pixel ratio with device tiers.
8. **Physical pass**: one Android phone/tablet and one Windows PC through
   `docs/PLAYTEST.md`, including a listening pass that starts with the 63 new
   Library lines, then beta.46's 31 Storykeeper's Tree lines, the 14 Sky Writer
   lines, the four title lines,
   the nine Broken Span lines, the B-16 payment lines, the Twin Spouts lines,
   the cat gate, the number words and the 43 phoneme clips.

## Later — M5 to M9

8. World landmarks, vertical routes, creature behaviour and humour.
9. Pip helper-mode co-op, child profiles, grown-up dashboard, accessibility.
10. Art polish and audio mix; release readiness (signed build, store assets, QA).

## Known issues (honest, current)

- **No physical playtest of any build.** No child has been observed playing.
- **No human has listened to the 767 clips.** The 18 net-new Sun Clock lines
  are the newest bytes (three round asks, three hints, three successes, the
  instruction, hint, wrong line, final success, replay invitation, practice
  success and Sunstone discovery). The first listening checks are the Sun
  Clock's **sunrise**, **midday** and **sunset** lines. Then the 63 Library
  lines: 27 page questions, 28 success lines, the instruction and hint, two
  sight words, the travel line, two corrections and a call-site line (three
  re-baked choice prompts and four repaired bare-letter successes replace old
  files). They need the user's ear for **ck, ss, ff, ch, th, ng**, the sight
  words and the number phrasing. Then the 14 B-14 lines, the four guided-title lines
  (`title-walk`, `title-look`, `title-zap`, `title-play`), the B-13 lines, the
  B-17 lines, the B-16 payment lines, the B-10 market prices, the Counting Cairn
  and the number words fifteen–twenty, then the tide pool lines and *fish*, the
  Twin Spouts lines, the Hollow Word Tree lines and *cat*, the phoneme clips,
  invented names and letter sounds.
- **B-18's acceptance is unproven**: a browser completed all 27 Library pages on
  keyboard, mouse, controller and touchscreen with captions off, including a
  wrong answer and a second in-place reopen; a child doing it without reading
  still needs a child session.
- **B-07's acceptance is unproven**: whether 9 of 10 children press Play unaided
  needs a child session. The flow was played through the real input path in a
  cloud browser only.
- **B-13's acceptance is unproven**: a browser copied both rhythms without
  reading, recovered from a wrong drum and a wrong second-round beat, and kept
  progress across a walk-away; a child doing it with captions off still needs a
  child session.
- **B-14's acceptance is unproven**: a browser formed capital L then capital T
  with no reading, recovered from a wrong-direction start and resumed a partial
  stroke after pause/Continue; a child doing it with captions off still needs a
  child session.
- **B-17's acceptance is unproven**: a browser measured and crossed both spans
  without reading and recovered from a wrong second plank, but a child doing it
  with captions off needs a child session.
- **B-16's acceptance is unproven**: a browser completed exact and overpaid
  coin purchases without reading, but a child doing it with captions off needs a
  child session.
- **B-10's acceptance is unproven**: a browser completed the two-zap purchase
  without reading, but a child doing it with captions off needs a child session.
- **B-08's acceptance is unproven**: the four chips and growing pips were seen in
  a real browser, but whether a child can name every chip needs a child session.
- The boot-and-play CI gate was measuring the scenery batcher, not the game:
  the same build reports ~980 draw calls before batching and ~95 after. Run
  46276587262 attempt 1 failed on that timing and passed on re-run. The gate now
  waits for batching to settle and judges the median of 60 frames; five
  consecutive fresh boots passed (94–98 draw calls).
- Eight build-it stations now exist (Sound Arch, Word Tree, Tide Pool, Counting
  Steps, Twenty Steps, Twin Spouts, Crate Ferry, Counting Cairn); each family is
  ready for more.
- `v0.1.5-beta.11`'s Windows package shipped with no clips (Windows path bug in
  the bake, hidden by `continue-on-error`). Fixed in beta.14 and now gated; do
  not hand out beta.11 for Windows. The release is left in place pending the
  user's decision.
- The Windows beta is unsigned; SmartScreen warns on first launch.
- The Android APK is debug-signed and sideload-only.
- Controller support exists in code and has never been tested on hardware.
- The cloud browser used for automated checks is a virtualised desktop GPU; its
  frame rate is not evidence of phone performance.
- `docs/GAME_DESIGN.md` §9 still lists gaps from before the Android build; treat
  `PLAN.md` and this file as current (tracked as B-30).
