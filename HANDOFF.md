# Starlight Hollow — agent handoff

Updated: 29 November 2026. Read `AGENTS.md` for the permanent rules, `PLAN.md`
for where this is going, then this file for what is true right now. Verify release
status on GitHub; older notes describe what was true when they were written.

## Where the project stands

- **Latest published release: [0.1.5-beta.22](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.22)**
  (prerelease, Windows ZIP + Android APK + `SHA256SUMS.txt`). Run 46276587262,
  published from attempt 2: attempt 1 failed only the boot-and-play gate, and the
  same commit passed it on re-run (environmental, nothing published from the
  failed attempt). Local artifacts were deleted, both assets re-downloaded,
  `sha256sum -c SHA256SUMS.txt` passed, and the packages were opened: **564
  clips in the APK and 564 inside the Windows app** (43 phoneme, 10 blend-word,
  76 call-site, 11 number-word, 10 each of puzzle instruction/hint/success,
  20 wrong-take, 10 travel-puzzle). Measured: APK 11,539,171 B; Windows ZIP
  236,889,734 B; asar 20,467,720 B; voice library 6,944,150 B.
  Detail: `docs/iterations/41-twin-spouts.md`.
- **The game is voiced end to end**: 564 clips, baked offline by Kokoro-82M.
  Script compiled by `scripts/voice-script.mjs`, call-site sentences by
  `scripts/voice-extras.mjs`. Four voices: Pip `af_heart`, narrator
  `am_michael`, Momo `af_bella`, creatures `am_puck`.
- **Three build-it stations now exist.** The Sound Arch (`grove-sounds`) builds
  *sun*; the Hollow Word Tree (`words-cat`, `mechanism: 'hollow-tree'`) builds
  *cat* behind a door that opens onto a walk-in hollow; **The Twin Spouts**
  (`falls-spouts`, kind `skip`, `mechanism: 'spout-ladder'`) counts 2/4/6/8/10
  and sends a lantern boat down a flume into a pool. The Counting Steps
  (`falls-steps`) still builds the path across the brook. Ten world challenges.
- Saves: writes are read back and verified, a failed write is repaired from the
  last checkpoint, and a grown-up can export/restore the adventure as one code.
- Tests: **156 passing**. Build: passes. Budget: **950.2 kB JS / 258.0 kB gzip**
  against 1,050/300; CSS 18.2 kB.
- **Do not ship `v0.1.5-beta.11`'s Windows package**: it was published with an
  empty `dist/voice`. beta.14 fixed the Windows bake path and the Windows job now
  hard-fails under 400 packed clips. The release itself is left in place,
  awaiting the user's decision.
- **Nobody has heard the audio.** Newest unverified: the six Twin Spouts lines,
  then the Hollow Word Tree lines and *cat*, the number words, the 43 phoneme
  clips, the invented names (Pip, Momo, Starberry, Leafwhisk) and letter sounds.
- **Still no physical playtest of any build** — no Android device, no Windows PC,
  no child session. The largest unknown.

## Recent iterations

| Iteration | What shipped | Release |
|---|---|---|
| 37 | Whole spoken surface compiled and baked, verified in the packages | beta.14 |
| 38 | The Sound Arch: blending gate, 44-sound pack, 535 clips | beta.15 |
| 39 | The Counting Steps: counting crossing, 11 number words, 552 clips | beta.20 |
| 40 | The Hollow Word Tree: second blending gate (*cat*), 558 clips | beta.21 |
| 41 | The Twin Spouts: skip counting by twos, 564 clips (`docs/iterations/41-twin-spouts.md`) | beta.22 |

`v0.1.5-beta.7`, `.8`, `.10`, `.12`, `.16`–`.19` **do not exist**: those runs
failed or were cancelled and never published. **beta.22 was published from
attempt 2 of run 46276587262**, after a boot-and-play failure on attempt 1 that
passed unchanged on re-run.

## Next concrete action: B-12 growth — a group-of-five crossing

**Start here.** `numbers.js` has `SKIP_BY_TWOS` and `countingOrder`; add
`groupsOfFive` helpers beside them, and reuse the `crossing` mechanism with a
`step: 5` field so the stones rise in fives (5, 10, 15) rather than inventing a
fourth mechanism.

1. Add a `crossing` gate in the falls that walks 5, 10, 15 (all within the baked
   number words; 15+ is not baked, so keep the run at three steps).
2. Keep the claim exact: the sequence is the multiples of five, the spoken line
   says “five, ten, fifteen”, and the distractor is never a multiple of five.
3. Give it a visible change: the stones rise in groups and the far bank path
   lights, or an equivalent the mechanism already supports.
4. Tests: sequence, forward-only progress, distractor never dimmed, lines.
5. Release through the pipeline, then verify the clips in both packages.

After that: B-08/B-09 (HUD and pad art), B-07, B-10, B-13/B-14.

## Things that will bite you

- **Never write a large file through the contents API.** It truncates around
  7 kB. `DEVELOPMENT_LOG.md` (~123 kB), `src/game/game.js` (100 kB) and
  `src/world/puzzleArt.js` (54 kB) have all been damaged this way.
  - Append to the log with the **Append development log** workflow (defaults
    point at the latest iteration; change them each time).
  - Edit large files with fragment files plus a small apply script and a
    `workflow_dispatch` workflow that runs it, tests, builds and commits.
  - Verify pushed blobs with `git cat-file -s origin/main:<path>`.
- **A workflow cannot push changes to `.github/workflows/`** with GITHUB_TOKEN
  (`workflows` is not a valid permission key). Edit workflow files through the
  API, or keep them out of runner-made commits.
- **A budget check needs a build first.** `check:budget` reads `dist/`; after a
  clean checkout it fails with “no bundle”. Build, then check.
- **Voice cache**: the key hashes `src/dialogue.js`, `src/voice-lines.js`,
  `src/content.js`, `src/game/*.js`, the two voice scripts — any gate change
  rebakes all 564 clips (~45 minutes across three jobs). The manifest ships no
  sentence text (hash only).
- **The boot-and-play gate can fail for infrastructure reasons** (browser or GPU
  in CI). Check the failing step; when the same commit passes a re-run of the
  failed jobs, record it as environmental in the docs and watch for a pattern.
- Never hand-edit `main` while the release pipeline is building from it.
- The bake is best-effort (`continue-on-error`); the Windows job hard-fails under
  400 clips, and the audit step guards coverage.
- `onnxruntime-node` needs `ONNXRUNTIME_NODE_INSTALL_CUDA=skip`; runners have no
  `ffmpeg`. `public/voice/`, `dist/` and `src/spoken-lines.js` are gitignored
  artifacts; `src/voice-lines.js` is committed.

## Leave the next agent a note

After each pass, update this file with the current release and commit, checks
actually run, unresolved device feedback, and the next concrete action. Record
the detail in `docs/iterations/NN-*.md`, player-facing words in `CHANGELOG.md`,
and move priorities in `ROADMAP.md`. Chat-local files do not carry into another
agent's checkout.
