# Starlight Hollow — agent handoff

Updated: 30 November 2026. Read `AGENTS.md` for the permanent rules, `PLAN.md`
for where this is going, then this file for what is true right now. Verify release
status on GitHub; older notes describe what was true when they were written.

## Where the project stands

- **Latest published release: [0.1.5-beta.37](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.37)** — run 46359119210, all six jobs read as success. Play frame 757, title frame 761 (143 calls under the 900 budget). 189 tests, 604 clips in both bundles, JS 1071.2 kB raw / 286.0 kB gzip against 1,100/300. Detail: `docs/iterations/48-icon-pads.md`.
- **B-09 is closed**: no pad, sign, counting group or answer card in the game is
  drawn with a platform emoji font. Animals are painted by
  `src/world/animalArt.js`, everything else — moon, sun, leaf, hat, sock, eyes,
  star, flower, apple, berry, wave, ball, palette, sparkle, scales, digits — by
  `src/world/iconArt.js`, through the same `picture` glyph path.
- **beta.23 was prepared but never published**: its Windows job found 0 clips
  because the Kokoro model had been cached inside `node_modules` and ONNX
  Runtime could not read it (Windows error 13). No tag or release exists for it;
  beta.24 is the first release with the Crate Ferry. Nothing was overwritten.
- **The game is voiced end to end**: 604 clips, baked offline by Kokoro-82M.
  Script compiled by `scripts/voice-script.mjs`, call-site sentences by
  `scripts/voice-extras.mjs`. Four voices: Pip `af_heart`, narrator
  `am_michael`, Momo `af_bella`, creatures `am_puck`.
- **Eight build-it stations now exist.** The Sound Arch (`grove-sounds`) builds
  *sun*; the Hollow Word Tree builds *cat*; the Whispering Tide Pool builds
  *fish*; the Counting Steps and The Twenty Steps raise crossings for 1–5 and
  16–20; the Twin Spouts skip-count 2/4/6/8/10; the Crate Ferry counts in
  fives; **the Counting Cairn** (`falls-cairn`, kind `next`,
  `mechanism: 'number-cairn'`) says a number and asks for the stone with the
  number that comes next, fifteen to twenty. Fourteen world challenges, six of
  them in the falls.
- Saves: writes are read back and verified, a failed write is repaired from the
  last checkpoint, and a grown-up can export/restore the adventure as one code.
- Tests: **189 passing**. Build: passes. Budget: **1071.2 kB JS / 286.0 kB
  gzip** against 1,100/300 (raised in iteration 46 with a measurement; unchanged
  here); CSS 18.8 kB / 5.2 kB gzip.
- **Do not ship `v0.1.5-beta.11`'s Windows package**: it was published with an
  empty `dist/voice`. beta.14 fixed the Windows bake path and the Windows job now
  hard-fails under 400 packed clips. The release itself is left in place,
  awaiting the user's decision.
- **Nobody has heard the audio.** Iteration 48 added no dialogue and its 604
  clips are byte-identical to beta.36, so the newest unheard lines are still the
  Counting Cairn's: its instruction, hint, success and wrong lines, its five
  round prompts, and the number words fifteen to twenty in that new phrasing —
  then the tide pool lines and *fish*, the Twin Spouts lines, the cat gate, and
  the phoneme clips.
- **Still no physical playtest of any build** — no Android device, no Windows PC,
  no child session. The largest unknown.

## Recent iterations

| Iteration | What shipped | Release |
|---|---|---|
| 43 | Four-chip HUD, hand-painted pad and market cards, merged garden and stall | beta.28 |
| 44 | Hub growth merged, The Twenty Steps, spoken counting demonstrations | beta.31 |
| 45 | The Whispering Tide Pool: third blending word and first digraph (*fish*) | beta.33 |
| 46 | The Counting Cairn: choose the number that comes next, 15→20 | beta.35 |
| 47 | Every animal picture pad painted by the game's own brush; cairn moved off the cliff edge; counting dots only under 1–9 | beta.36 |
| 48 | Every remaining picture pad and counting group painted; the cairn's stair rebuilt as five solid stone steps | beta.37 |

`v0.1.5-beta.7`, `.8`, `.10`, `.12`, `.16`–`.19`, `.23` and `.34` **do not
exist**: those runs failed or were cancelled and never published. beta.34's run
stopped at the bundle-budget gate after baking the new lines, and beta.35 was the
release that followed the fix.

## Next concrete action: the title screen as a guided demo (B-07)

B-09 is closed and the cairn stair is rebuilt and seen rendered. The next task
that can be finished without hardware is **B-07**: turn the title into a short
guided demonstration. From a cold boot a child should be able to learn, without
reading, that the stick or the left half of the screen walks, the button or the
right half looks, and one press greets the world — by watching Pip do it once,
hear it said, and then be invited to try. Keep the existing attract camera and
music; add the demonstration as a scripted overlay that skips itself the moment
any real input arrives, so a returning child never has to sit through it twice.

Rules unchanged: same aim-and-press path on every input, no reading, spoken
prompt and demonstration, forgiving retries, new tests alongside the existing
189, a smoke run measured under 900, and the 1,100/300 ceiling left alone unless
a measurement forces a justification in `scripts/check-budget.mjs` and
`docs/PERFORMANCE.md`. Any new line must be voiced by the bundled Kokoro bake.

After that: B-10 (spoken market) needs no hardware either. B-06 (Android flicker)
and the guided title's real feel need a device; the physical playtest comes
before any device-only tuning.

## Things that will bite you

- **Never write a large file through the contents API.** It truncates around
  7 kB. `DEVELOPMENT_LOG.md` (~128 kB), `src/game/game.js` (100 kB) and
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
  `src/content.js`, `src/game/*.js`, the two voice scripts — any gate change
  rebakes all 575 clips (~45 minutes per job). The Linux cache is restored by
  Linux jobs; the Windows cache is not cross-OS, so Windows still bakes its own
  copy. The manifest ships no sentence text (hash only).
- **The Windows bake needs a writable model cache.** `bake-voice.mjs` sets
  `transformers.env.cacheDir` to `.voice-cache/hf/`; without it Windows fails
  with `system error number 13` and, because the step is `continue-on-error`, the
  job only fails later at the package gate.
- **The boot-and-play gate now waits for the scenery batcher.** It presses Play,
  waits for `state === 'play'`, polls until the draw-call count stops moving
  (≤20 s), then judges the median of 60 frames. Before batching the same scene
  costs ~980 calls, after ~95; the old fixed delay was timing the batcher, which
  is why the gate was flaky. Do not replace it with a sleep.
- Never hand-edit `main` while the release pipeline is building from it.
- **A push made with the Actions `GITHUB_TOKEN` does not start another
  workflow.** A helper workflow that commits and pushes to `main` lands the code
  but triggers no Release run, because GitHub suppresses runs caused by that
  token. Dispatch `release.yml` (bump `prerelease`) after such a push, or push
  with a user token.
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
