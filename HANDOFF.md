# Starlight Hollow — agent handoff

Updated: 30 November 2026. Read `AGENTS.md` for the permanent rules, `PLAN.md`
for where this is going, then this file for what is true right now. Verify release
status on GitHub; older notes describe what was true when they were written.

## Where the project stands

- **Latest published release: [0.1.5-beta.44](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.44)** — run 46487274153; **all six jobs, including publish, were read individually as success**. Target commit `2a8ac8d3d9f79008788714e0ecff17da6bdc1b37`. Play frame 757, title frame 761 (143/139 calls under the 900 budget). 231 tests, **641 clips** in both bundles, JS **1,145,042 B raw / 305,156 B gzip** in the APK and 1,145,040 B / 305,160 B in the Windows asar, against the measured 1,152,000 B raw / unchanged 307,200 B gzip ceilings (6,958 B / 2,044 B raw/gzip headroom). The old publish-job CDN failure is fixed with bounded retries; detail and clean-download proof: `docs/iterations/54-clapping-glade.md`.
- **B-13 is closed**: The Clapping Glade in Storysong Glade is a two-round call-and-response drum puzzle. Pip names *Starberry* (three parts: clap, clap, stomp) and *Starlight Hollow* (four: stomp, clap, tap, clap) and the child copies each rhythm on painted hand, boot and finger drums. The second call waits for the first; wrong drums, ignored demo taps, walking away and a part-copied second round never erase earned beats. Solving opens the glade's flowers and lanterns. `rhythm.js`, `_demoRhythm`/`_answerRhythm`, `buildRhythmGlade` and `rhythmBeat` are the code; six tests live in `tests/rhythm-glade.test.js`.
- **B-16 is closed**: a second zap on a quoted jar opens a painted coin bowl.
  The child taps 10/20/50 coins; the total climbs; the first coin reaching the
  price settles; Momo charges the real price and gives change back in coins and
  words. No wrong coin, no timer, no way to lose sparkles. `payStatus`,
  `coinBreakdown`, `coinChoices`, `payCoinStates` and the three spoken-line
  builders live in `src/game/shop.js`; the tray is in `src/ui/hud.js`; seven
  tests in `tests/market-coins.test.js`. B-16 exposed a real second-purchase
  defect during browser play — every coin stayed disabled after a settled bowl —
  fixed by re-arming from the purse on open.
- **B-17 is closed**: The Broken Span in Pattern Peaks is a two-span measure
  bridge. The near gap is three rungs wide and the far gap five; three planks
  carry two, three and five painted step marks. Zap the matching plank and that
  span seats as a real walkable surface; the first span stays seated while the
  far stones re-arm, so the child measures twice. A wrong plank costs nothing
  and three misses narrow the choices without shuffling a finished span.
  `measureGap`, `plankFits`, `plankLine` and `plankGlyph` live in
  `src/game/measure.js`; the world challenge is `peaks-bridge`; the painted
  plank is in `src/world/textures.js`; the ravine, rungs and surfaces are in
  `src/world/puzzleArt.js`; the flow is in `src/game/game.js`; and the wooden
  `plank()` sound is in `src/engine/audio.js`. Seven tests in
  `tests/measure-bridge.test.js`. Browser play exposed a flat-dock read, a
  half-step seam over the solved bridge, a lookout crystal in the walking line
  and a stale caption; all four were fixed before release.
- **B-10 is closed**: the market is a picture-only shelf of four glass jars. A
  first zap has Momo speak the jar's name, exact price in words and “Zap it again
  to buy it”; a second zap on the same jar buys it. A different jar restarts the
  quote. Mouse/tap, arrows plus Enter/Space, and d-pad/stick plus A/RT all use
  the same aim-and-zap path. `zapShopJar` and `shopTargetId` live in
  `src/game/game.js`; `priceWords`/`priceLine` in `src/game/shop.js`;
  `pollShopPad` in `src/main.js`; five tests in `tests/market-shelf.test.js`.
- **B-08 is closed**: the play HUD renders at most four chips — sparkles,
  discoveries, the tool, and one goal. The basket swaps into the tool chip's slot;
  it never adds a fifth. The goal chip shows progress as growing painted pips
  (berry, sign, ornament) and no fractions or emoji prefixes remain. The real
  defect exposed in browser play was CSS: `.chip { display:inline-flex }` beat
  `.hidden`, so six chips had been painted all along despite iteration 43's
  budget. `.chip.hidden` now wins. `chipPlan`, `goalProgress`, `setGoalProgress`
  and `setBundles` live in `src/ui/hud.js`; `tests/hud-pad-art.test.js` has five
  new tests.
- **B-07 is closed**: the title is a guided demonstration. Pip stands in a little
  meadow between a movement pad and a big eye; a six-second loop shows walk, look
  and zap and then rests, pointing at the one giant Play button. The first touch,
  key or controller button unlocks the voice and Pip names each pose, then invites
  the child to press Play. `src/ui/titleDemo.js` holds the timing and the
  narration; the title's card of key names is gone; mouse, tap, Enter/Space,
  W A S D, arrows and a pad's A/Start all start the game instantly.
- **B-09 is closed**: no pad, sign, counting group or answer card in the game is
  drawn with a platform emoji font. Animals are painted by
  `src/world/animalArt.js`, everything else — moon, sun, leaf, hat, sock, eyes,
  star, flower, apple, berry, wave, ball, palette, sparkle, scales, digits — by
  `src/world/iconArt.js`, through the same `picture` glyph path.
- **beta.23 was prepared but never published**: its Windows job found 0 clips
  because the Kokoro model had been cached inside `node_modules` and ONNX
  Runtime could not read it (Windows error 13). No tag or release exists for it;
  beta.24 is the first release with the Crate Ferry. Nothing was overwritten.
- **beta.38 was built three times**: run 192 was cancelled before its publish job
  when the browser playtest found that a start key narrated a syllable before the
  intro; run 194 failed the smoke gate because the new Play button's CSS
  transform made Playwright's click time out (fixed by pulsing a glow, not a
  moving box). Neither run created a tag or release; each version-only commit was
  reverted and the fix landed. Run 46382423202 passed all six jobs and published
  beta.38. Nothing was deleted or retagged.
- **The game is voiced end to end**: **641 clips**, baked offline by Kokoro-82M.
  Script compiled by `scripts/voice-script.mjs`, call-site sentences by
  `scripts/voice-extras.mjs`. Four voices: Pip `af_heart`, narrator
  `am_michael`, Momo `af_bella`, creatures `am_puck`.
- **Eight build-it stations now exist.** The Sound Arch (`grove-sounds`) builds
  *sun*; the Hollow Word Tree builds *cat*; the Whispering Tide Pool builds
  *fish*; the Counting Steps and The Twenty Steps raise crossings for 1–5 and
  16–20; the Twin Spouts skip-count 2/4/6/8/10; the Crate Ferry counts in
  fives; **the Counting Cairn** (`falls-cairn`, kind `next`,
  `mechanism: 'number-cairn'`) says a number and asks for the stone with the
  number that comes next, fifteen to twenty. Fifteen world challenges, six of
  them in the falls.
- Saves: writes are read back and verified, a failed write is repaired from the
  last checkpoint, and a grown-up can export/restore the adventure as one code.
- Tests: **231 passing**. Build: passes. Budget: the shipped APK carries
  **1,145,042 B JS raw / 305,156 B gzip** against the unchanged 1,152,000 B raw /
  307,200 B gzip ceilings; the Windows asar is 1,145,040 B raw / 305,160 B gzip.
  CSS is 35,311 B raw / 8,908 B gzip. The raw ceiling was raised for the 641-clip
  beta.44 manifest, with the measurement and reason recorded in
  `scripts/check-budget.mjs` and `docs/PERFORMANCE.md`.
- **Do not ship `v0.1.5-beta.11`'s Windows package**: it was published with an
  empty `dist/voice`. beta.14 fixed the Windows bake path and the Windows job now
  hard-fails under 400 packed clips. The release itself is left in place,
  awaiting the user's decision.
- **Nobody has heard the audio.** B-13's eight new lines are the newest bytes:
  five puzzle lines and two `puzzle-round-*` calls, plus the changed travel line.
  Still unheard: the four title lines (`title-walk`, `title-look`, `title-zap`,
  `title-play`), the B-17 nine lines, the B-16 payment lines, the B-10 price
  lines, the Counting Cairn, the tide pool lines and *fish*, the Twin Spouts
  lines, the cat gate, and the phoneme clips.
- **Still no physical playtest of any build** — no Android device, no Windows PC,
  no child session. B-07's acceptance — 9 of 10 children press Play unaided — is
  exactly what no browser session can establish. The largest unknown.

## Recent iterations

| Iteration | What shipped | Release |
|---|---|---|
| 44 | Hub growth merged, The Twenty Steps, spoken counting demonstrations | beta.31 |
| 45 | The Whispering Tide Pool: third blending word and first digraph (*fish*) | beta.33 |
| 46 | The Counting Cairn: choose the number that comes next, 15→20 | beta.35 |
| 47 | Every animal picture pad painted by the game's own brush; cairn moved off the cliff edge; counting dots only under 1–9 | beta.36 |
| 48 | Every remaining picture pad and counting group painted; the cairn's stair rebuilt as five solid stone steps | beta.37 |
| 49 | The guided title: a hands-off walk/look/zap demonstration, Pip's voice on the first touch, one giant Play and no key-name card | beta.38 |
| 50 | B-08: the HUD truly renders four chips, the basket swaps into the tool slot, and goal progress grows painted pips instead of `0/13` | beta.39 |
| 51 | B-10: a picture-only market shelf; one zap speaks the price, the same jar zapped again buys it, with no text grid | beta.40 |
| 52 | B-16: a second zap opens a coin bowl; painted 10/20/50 coins, spoken totals and change, exact-price charge | beta.42 |
| 53 | B-17: The Broken Span measures three then five; matching planks become real walkable spans, with a forgiving retry and no shuffle of a seated span | beta.43 |
| 54 | B-13: The Clapping Glade copies Starberry in three beats and Starlight Hollow in four; the glade flowers open; bounded publish retries | beta.44 |

`v0.1.5-beta.7`, `.8`, `.10`, `.12`, `.16`–`.19`, `.23`, `.34` and `.41` **do not
exist**: those runs failed or were cancelled and never published. beta.34's run
stopped at the bundle-budget gate after baking the new lines, and beta.35 was the
release that followed the fix. beta.41 was cancelled before publish when browser
play exposed the second-purchase coin reset; beta.42 carries the fix.

## Next concrete action: B-14, air-trace letter formation

B-13 is built, voiced and played through in a browser, including a deliberate
wrong drum, a wrong second-round beat, a walk-away retry and both rounds solved.
Its only unproven acceptance is a child completing it with captions off and no
reading. The next unresolved playable family that needs no hardware is **B-14,
air-trace letter formation**: draw a letter in the air with the reticle and let
the world respond, using the existing aim path and Kokoro library.

The physical playtest still comes before device-only tuning (B-06), and a
listening pass starts with the eight new B-13 lines, then the four title lines.
The controller and touchscreen paths exist in code but still have no hardware
evidence. The publish job now bounds its re-download with four attempts and
linear backoff; a transient CDN stream error no longer reds a run that published
everything, while missing assets and bad checksums still fail.

## Things that will bite you

- **Never write a large file through the contents API.** It truncates around
  7 kB. `DEVELOPMENT_LOG.md` (~165 kB), `src/game/game.js` (100 kB) and
  `src/world/puzzleArt.js` (54 kB) have all been damaged this way.
  - Append to the log with the **Append development log** workflow (defaults
    point at the latest iteration; change them each time).
  - Edit large files with fragment files plus a small apply script and a
    `workflow_dispatch` workflow that runs it, tests, builds and commits.
  - Verify pushed blobs with `git cat-file -s origin/main:<path>`.
- **A workflow cannot push changes to `.github/workflows/`** with GITHUB_TOKEN.
  Edit workflow files through the API. Also: a Python heredoc inside a `run: |`
  block breaks YAML if its lines are not indented with the block — put multi-line
  payloads in a separate file and read them, as `patches/` did.
- **A budget check needs a build first.** `check:budget` reads `dist/`; after a
  clean checkout it fails with “no bundle”. Build, then check.
- **Voice cache**: the key hashes `src/dialogue.js`, `src/voice-lines.js`,
  `src/content.js`, `src/game/*.js`, the two voice scripts — any gate   change rebakes all 641 clips (~37 minutes Linux, ~57 minutes Windows). The
  Linux cache is restored by Linux jobs; the Windows cache is not cross-OS, so
  Windows still bakes its own copy. The manifest ships no sentence text (hash
  only).
- **The Windows bake needs a writable model cache.** `bake-voice.mjs` sets
  `transformers.env.cacheDir` to `.voice-cache/hf/`; without it Windows fails
  with `system error number 13` and, because the step is `continue-on-error`, the
  job only fails later at the package gate.
- **The boot-and-play gate now waits for the scenery batcher.** It presses Play,
  waits for `state === 'play'`, polls until the draw-call count stops moving
  (≤20 s), then judges the median of 60 frames. Before batching the same scene
  costs ~980 calls, after ~95; the old fixed delay was timing the batcher, which
  is why the gate was flaky. Do not replace it with a sleep.
- **The publish job now retries its own re-download.** `scripts/verify-release.sh`
  makes four bounded attempts with 5/10/15 s backoff, re-downloading and
  checksumming from scratch each time. `tests/release-verify.test.js` proves a
  transient stream error recovers, while a missing asset or bad checksum still
  fails after every attempt. Do not relax the checksum or remove the retry.
- Never hand-edit `main` while the release pipeline is building from it.
- **A push made with the Actions `GITHUB_TOKEN` does not start another
  workflow.** A helper workflow that commits and pushes to `main` lands the code
  but triggers no Release run, because GitHub suppresses runs caused by that
  token. Dispatch `release.yml` (bump `prerelease`) after such a push, or push
  with a user token. Commits made through the API *do* create Release runs; end
  their messages with `[skip release]`.
- The bake is best-effort; the Windows job hard-fails under 400 clips, and the
  coverage step guards every authored line.
- `onnxruntime-node` needs `ONNXRUNTIME_NODE_INSTALL_CUDA=skip`; runners have no
  `ffmpeg`. `public/voice/`, `dist/` and `src/spoken-lines.js` are gitignored
  artifacts; `src/voice-lines.js` is committed.

## Leave the next agent a note

After each pass, update this file with the current release and commit, checks
actually run, unresolved device feedback, and the next concrete action. Record
the detail in `docs/iterations/NN-*.md`, player-facing words in `CHANGELOG.md`,
and move priorities in `ROADMAP.md`. Chat-local files do not carry into another
agent's checkout.
