# Starlight Hollow — agent handoff

Updated: 29 November 2026. Read `AGENTS.md` for the permanent rules, `PLAN.md`
for where this is going, then this file for what is true right now. Verify release
status on GitHub; older notes describe what was true when they were written.

## Where the project stands

- **Latest published release: [0.1.5-beta.31](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.31)** — six pipeline jobs green. Play frame 757/753/757, title frame 761/757/761 on commit 5b7a360 (143/139 calls under the 900 budget). 586 clips in both bundles.
  (prerelease, Windows ZIP + Android APK + `SHA256SUMS.txt`). Run 46289886115,
  attempt 1, **all six jobs green**, published 18:28:59Z. Local artifacts were
  deleted, both assets re-downloaded, `sha256sum -c SHA256SUMS.txt` passed, and
  both packages were opened: **575 clips in the APK and 575 inside the Windows
  asar**, every one of the 575 authored lines present in both. Measured: APK
  11,711,377 B; Windows ZIP 237,281,253 B; asar 20,644,802 B; voice 7,111,888 B
  in the asar and 7,114,059 B in the APK (two independent bakes). Detail:
  `docs/iterations/42-crate-ferry.md`.
- **beta.23 was prepared but never published**: its Windows job found 0 clips
  because the Kokoro model had been cached inside `node_modules` and ONNX
  Runtime could not read it (Windows error 13). No tag or release exists for it;
  beta.24 is the first release with the Crate Ferry. Nothing was overwritten.
- **The game is voiced end to end**: 575 clips, baked offline by Kokoro-82M.
  Script compiled by `scripts/voice-script.mjs`, call-site sentences by
  `scripts/voice-extras.mjs`. Four voices: Pip `af_heart`, narrator
  `am_michael`, Momo `af_bella`, creatures `am_puck`.
- **Four build-it stations now exist.** The Sound Arch (`grove-sounds`) builds
  *sun*; the Hollow Word Tree (`words-cat`, `mechanism: 'hollow-tree'`) builds
  *cat* behind a door that opens onto a walk-in hollow; The Twin Spouts
  (`falls-spouts`, kind `skip`) counts 2/4/6/8/10; **The Crate Ferry**
  (`falls-fives`, kind `groups`, `mechanism: 'crate-ferry'`) counts 5/10/15 and
  loads crates onto a raft until the far-bank lanterns light. The Counting Steps
  (`falls-steps`) still builds the path across the brook. Eleven world
  challenges.
- Saves: writes are read back and verified, a failed write is repaired from the
  last checkpoint, and a grown-up can export/restore the adventure as one code.
- Tests: **161 passing**. Build: passes. Budget: **954.9 kB JS / 259.2 kB gzip**
  against 1,050/300; CSS 18.2 kB / 5.1 kB gzip.
- **Do not ship `v0.1.5-beta.11`'s Windows package**: it was published with an
  empty `dist/voice`. beta.14 fixed the Windows bake path and the Windows job now
  hard-fails under 400 packed clips. The release itself is left in place,
  awaiting the user's decision.
- **Nobody has heard the audio.** Newest unverified: the six Crate Ferry lines
  and the number words eleven–fifteen, then the Twin Spouts lines, the Hollow
  Word Tree lines and *cat*, the phoneme clips, invented names and letter sounds.
- **Still no physical playtest of any build** — no Android device, no Windows PC,
  no child session. The largest unknown.

## Recent iterations

| Iteration | What shipped | Release |
|---|---|---|
| 39 | The Counting Steps: counting crossing, 11 number words, 552 clips | beta.20 |
| 40 | The Hollow Word Tree: second blending gate (*cat*), 558 clips | beta.21 |
| 41 | The Twin Spouts: skip counting by twos, 564 clips | beta.22 |
| 42 | The Crate Ferry: counting in fives, 575 clips, both CI gates root-caused (`docs/iterations/42-crate-ferry.md`) | beta.24 |

`v0.1.5-beta.7`, `.8`, `.10`, `.12`, `.16`–`.19` and `.23` **do not exist**:
those runs failed or were cancelled and never published. beta.22 came from
attempt 2 of run 46276587262; beta.24 came from attempt 1 of run 46289886115.

## Next concrete action: the third blending word

Counting runs one to twenty as of beta.31. Next: the third blending word for the
Sound Arch family, with the same rules — exact phonemes, no invented sounds,
distractors that are never a valid next sound, forward-only progress, and the
spoken demonstration after the instruction. Then B-06/B-07/B-10.

The HUD and pad work (B-08/B-09) shipped in beta.28. Next: extend the counting
family through twenty with the same station kinds and number-word plumbing —
every accepted value exact, distractors never a valid step, forward-only
progress, and a spoken self-demonstration after the instruction. Then paint the
remaining ~29 animal picture pads (documented remainder of B-09).

**Start here.** Three numbers stations in a row have grown the falls; the next
playability gain is the screen itself. Read `src/game/hud.js`, the pad markup in
`index.html` and the shape painter used by `src/world/puzzleArt.js`.

1. Build the answer pad from the same hand-drawn shapes as the world (no CSS
   rectangles): each choice reads as a stone/tile with a soft outline, a lift on
   focus and a press that sinks it.
2. Shrink the persistent HUD to the minimum a non-reader needs (goal icon +
   Pip's voice); move counts and grown-up controls behind the pause screen.
3. Keep every input path working: keyboard focus ring, mouse hover, controller
   focus move, touch target at least 44 px, and the existing aim-and-press path.
4. Tests: pad focus order, choice labels still map to the same values, HUD hides
   without losing the goal line, and no regression in the 161.
5. Release through the pipeline, then verify the clips in both packages.

After that: a count-then-choose gate to twenty (bake sixteen–twenty first), the
third blending word, then B-06/B-07/B-10.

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
