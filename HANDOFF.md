# Starlight Hollow — agent handoff

Updated: 29 November 2026. Read `AGENTS.md` for the permanent rules, `PLAN.md`
for where this is going, then this file for what is true right now. Verify release
status on GitHub; older notes describe what was true when they were written.

## Where the project stands

- **Latest published release: [0.1.5-beta.21](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.21)**
  (prerelease, Windows ZIP + Android APK + `SHA256SUMS.txt`). Workflow run
  46271582268: **six of six jobs green**. Local build artifacts were deleted, both
  assets were downloaded again, `sha256sum -c SHA256SUMS.txt` passed, and the
  packages were opened: **558 clips in the APK and 558 inside the Windows app**
  (43 phoneme, 10 blend-word, 76 call-site, 11 number-word, 9 each of
  puzzle instruction/hint/success, 18 wrong-take lines, 9 travel-puzzle lines).
  Measured: APK 11,368,919 B; Windows ZIP 236,551,150 B; asar 20,294,009 B;
  voice library 6,777,315 B. Detail: `docs/iterations/40-hollow-word-tree.md`.
- **The game is voiced end to end**: 558 clips. The script is compiled by
  `scripts/voice-script.mjs`, the sentences typed into gameplay code by
  `scripts/voice-extras.mjs`, and Kokoro-82M bakes it offline. Four voices: Pip
  `af_heart`, narrator `am_michael`, Momo `af_bella`, creatures `am_puck`.
- **Two blending gates now exist.** The Sound Arch (`grove-sounds`, kind `blend`)
  builds *sun* and lifts a shelf; **The Hollow Word Tree** (`words-cat`, kind
  `blend`, `mechanism: 'hollow-tree'`) builds *cat* — three panes light one
  letter at a time and the door opens onto a lit hollow you can walk into. A
  counting crossing (`falls-steps`, kind `crossing`) builds a real path across
  the brook. Nine world challenges in all.
- Saves: writes are read back and verified, a failed write is repaired from the
  last checkpoint, and a grown-up can export/restore the adventure as one code.
- Tests: **152 passing**. Build: passes. Budget: **945.9 kB JS / 256.9 kB gzip**
  against 1,050/300; CSS 18.2 kB.
- **Do not ship `v0.1.5-beta.11`'s Windows package**: it was published with an
  empty `dist/voice`. beta.14 fixed the Windows bake path and the Windows job now
  hard-fails under 400 packed clips. The release itself is left in place,
  awaiting the user's decision.
- **Nobody has heard the audio.** The four cat-gate lines and the word *cat* are
  the newest unverified clips; then the number words, the 43 phoneme clips, the
  invented names (Pip, Momo, Starberry, Leafwhisk) and the letter sounds.
- **Still no physical playtest of any build** — no Android device, no Windows PC,
  no child session. The largest unknown.

## Recent iterations

| Iteration | What shipped | Release |
|---|---|---|
| 36 | Baked Kokoro voice library, clip player, CI bake | beta.9 |
| 37 | Whole spoken surface compiled and baked, verified in the packages | beta.14 |
| 38 | The Sound Arch: blending gate, 44-sound pack, 535 clips | beta.15 |
| 39 | The Counting Steps: counting crossing, 11 number words, 552 clips | beta.20 |
| 40 | The Hollow Word Tree: second blending gate (*cat*), 558 clips (`docs/iterations/40-hollow-word-tree.md`) | beta.21 |

`v0.1.5-beta.7`, `.8`, `.10`, `.12`, `.16`–`.19` **do not exist**: those runs
failed or were cancelled and never published. Versions are consumed only when
a release exists.

## Next concrete action: B-12 growth — skip counting by twos

**Start here.** `src/game/numbers.js` already holds the number words and
counting helpers, `crossing` gates build through `buildCountCrossing`, and the
audio pipeline picks up any new `worldPuzzles.js` entry automatically.

1. Add a skip-counting gate (2, 4, 6, 8, 10) in the falls, reusing the crossing
   mechanism with a `step` field rather than a new cast of characters.
2. Keep the educational claim exact: the sequence is the even numbers, the
   spoken line says “two, four, six…”, and the distractor is an odd number.
3. Give it a visible change (the stones rise in twos, the far bank path lights).
4. Tests: sequence, forward-only progress, distractor never dimmed, lines.
5. Release through the pipeline, then verify the clips in both packages.

After that: a group-of-five crossing, B-08/B-09 (HUD and pad art), B-07, B-10,
B-13/B-14.

## Things that will bite you

- **Never write a large file through the contents API.** It truncates around
  7 kB. `DEVELOPMENT_LOG.md` (~118 kB), `src/game/game.js` (100 kB) and
  `src/world/puzzleArt.js` (53 kB) have all been damaged this way.
  - Append to the log with the **Append development log** workflow (its defaults
    point at the latest iteration; change them each time).
  - Edit large source files with fragment files plus a small apply script and a
    `workflow_dispatch` workflow that runs it, tests, builds and commits
    (iteration 40 did exactly this).
  - Verify every pushed blob with `git cat-file -s origin/main:<path>`.
- **A workflow cannot push changes to `.github/workflows/`** with GITHUB_TOKEN
  (`workflows` is not a valid permission key). Edit workflow files through the
  API instead, or keep them out of runner-made commits.
- **A budget check needs a build first.** `check:budget` reads `dist/`; running
  it after a clean checkout fails with “no bundle”. Build, then check.
- **Voice clip cache traps**: the cache key hashes `src/dialogue.js`,
  `src/voice-lines.js`, `src/content.js`, `src/game/*.js`,
  `scripts/voice-script.mjs`, `scripts/voice-extras.mjs` — **not**
  `scripts/bake-voice.mjs`. Any gate change therefore rebakes all 558 clips
  (~45 minutes across three jobs). The bake rewrites the manifest on a cache hit
  for exactly that reason. The manifest ships no sentence text (hash only);
  tests prove a clip against `clip.hash`.
- Never hand-edit `main` while the release pipeline is building from it: a push
  races `prepare`'s version commit and fails the run.
- `package.json` on `main` must never be behind the last published version, or
  `prepare` computes a version whose tag already exists and refuses to start.
- The bake is best-effort (`continue-on-error`); the Windows job hard-fails under
  400 clips, and the audit step (both compilers + 152 tests) guards coverage.
- `onnxruntime-node` needs `ONNXRUNTIME_NODE_INSTALL_CUDA=skip`; runners have no
  `ffmpeg` (the bake installs `@ffmpeg-installer/ffmpeg`).
- `public/voice/`, `dist/` and `src/spoken-lines.js` are gitignored build
  artifacts; `src/voice-lines.js` **is** committed because the coverage test
  diffs it against a fresh scan of `src/`.

## Leave the next agent a note

After each pass, update this file with the current release and commit, checks
actually run, unresolved device feedback, and the next concrete action. Record
the detail in `docs/iterations/NN-*.md`, player-facing words in `CHANGELOG.md`,
and move priorities in `ROADMAP.md`. Chat-local files do not carry into another
agent's checkout.
