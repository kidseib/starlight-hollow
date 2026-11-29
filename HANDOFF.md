# Starlight Hollow — agent handoff

Updated: 29 November 2026. Read `AGENTS.md` for the permanent rules, `PLAN.md`
for where this is going, then this file for what is true right now. Verify release
status on GitHub; older notes describe what was true when they were written.

## Where the project stands

- **Latest published release: [0.1.5-beta.15](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.15)**
  (prerelease, Windows ZIP + Android APK + `SHA256SUMS.txt`). Workflow run
  46255467504: **all six jobs green**. Local build artifacts were deleted, both
  assets were downloaded again, `sha256sum -c SHA256SUMS.txt` passed, and the
  packages were opened: **535 voice clips in the APK and 535 inside the Windows
  app**, including **43 `phoneme-*` and 10 `blend-word-*`** in each. Measured:
  APK 11,045,402 B, Windows ZIP 236,006,847 B, voice library 6,454,264 B
  (6.16 MB). Detail: `docs/iterations/38-blending.md`.
- **The game is voiced end to end**: 535 lines in 47 families (24 curated + 376
  compiled + 76 call-site + 44 phoneme + 10 blend-word + 5 blend-gate). The
  spoken surface is compiled by `scripts/voice-script.mjs`, the sentences typed
  into gameplay code are collected by `scripts/voice-extras.mjs`, and Kokoro-82M
  bakes it offline. Four character voices: Pip `af_heart`, narrator
  `am_michael`, Momo `af_bella`, creatures `am_puck`.
- **The first build-it mechanic exists.** The Sound Arch (`grove-sounds`, kind
  `blend`) in Letterleaf Grove: Pip speaks the three sounds, the arch
  demonstrates them after the sentence, each correct stone speaks its phoneme
  and fills a socket, a wrong stone says its own sound before the hint, and
  finishing lifts a sky shelf. Non-reading by design; keyboard, mouse, controller
  and touch all use the existing aim-and-press path.
- Saves: writes are read back and verified, a failed write is repaired from the
  last checkpoint, and a grown-up can export/restore the adventure as one code.
- Tests: **144 passing**. Build: passes. Budget: **937.8 kB JS / 254.7 kB gzip**
  against 1,050 kB.
- **Do not ship `v0.1.5-beta.11`'s Windows package**: it was published with an
  empty `dist/voice`. beta.14 fixed the Windows bake path and the Windows job now
  hard-fails under 400 packed clips. The release itself is left in place,
  awaiting the user's decision.
- **Nobody has heard the audio.** The phoneme clips are the most delicate in the
  game: `/sss/`, `/mmm/`, `/ah/` and the stops (`puh`, `tuh`, `kuh`) are written
  as they are said, and a sound that lands as a letter name teaches the wrong
  thing. The listening pass starts with the 43 phoneme clips.
- **Still no physical playtest of any build** — no Android device, no Windows PC,
  no child session. The largest unknown.

## Recent iterations

| Iteration | What shipped | Release |
|---|---|---|
| 35 | Save durability, save codes, Android lifecycle | beta.6 |
| 36 | Baked Kokoro voice library, clip player, CI bake | beta.9 |
| 37 | Whole spoken surface compiled and baked, verified in the shipped packages | beta.14 |
| 38 | The Sound Arch: blending gate, 44-sound phoneme pack, CVC bank, 535 clips (`docs/iterations/38-blending.md`) | beta.15 |

`v0.1.5-beta.7`, `.8`, `.10` and `.12` **do not exist**: those runs failed or were
cancelled and never published. Versions are consumed only when a release exists.

## Next concrete action: B-12, the number-crossing family

**Start here.** Blending proved the pattern for a *build-it* mechanic; the next
mechanic is a stepping-stone crossing whose stones rise as a child counts and
places groups — the number counterpart of the Sound Arch.

1. Pure rules in a new module (like `src/game/phonics.js`): the crossing's stone
   sequence, what counts as the next stone, and the spoken lines it needs.
2. A world gate of a new kind (`crossing`) using `sequence`, so step progress,
   retries, narrowing and the four input paths come for free.
3. Audio: spoken counts, not notes, on each correct stone; a demonstrated
   count after the instruction (see `_demoSounds` in `game.js`).
4. Tests, then a prerelease through the pipeline.

After B-12: B-08/B-09 (HUD and pad art), B-07 (title demo), B-10 (spoken
market), B-13/B-14 (rhythm, air-trace), then curriculum breadth (B-18).

## Things that will bite you

- **Never write a large file through the contents API.** It truncates around
  7 kB. `DEVELOPMENT_LOG.md` (~112 kB), `scripts/version.mjs` (6.8 kB),
  `src/game/game.js` (100 kB) and `src/world/puzzleArt.js` (46 kB) have all been
  damaged this way, and a truncated commit broke the release pipeline twice.
  - Append to the log with the **Append development log** workflow.
  - Edit large source files with the **apply-in-repo** pattern: push a small
    script plus a `workflow_dispatch` workflow that runs the script, runs the
    tests and build, and only then commits (iteration 38 did this; see
    `681ead0` for the retirement of the helper).
  - Verify every pushed blob with `git cat-file -s origin/main:<path>` against
    the local size before trusting it.
- Never hand-edit `main` while the release pipeline is building from it: a push
  races `prepare`'s version commit and fails the run.
- `package.json` on `main` must never be behind the last published version, or
  `prepare` computes a version whose tag already exists and refuses to start.
- The bake is best-effort (`continue-on-error`); the Windows job hard-fails under
  400 clips, and the audit step (both compilers + 144 tests) is what actually
  guards coverage.
- `onnxruntime-node` needs `ONNXRUNTIME_NODE_INSTALL_CUDA=skip`; CI runners have
  no `ffmpeg` (the bake installs `@ffmpeg-installer/ffmpeg`). A full bake is
  ~45 minutes for 535 clips and checkpoints after every clip.
- `public/voice/`, `dist/` and `src/spoken-lines.js` are gitignored build
  artifacts; `src/voice-lines.js` **is** committed because the coverage test
  diffs it against a fresh scan of `src/`.
- The coverage test fails on: a stale `voice-lines.js`, a stale compiled script,
  a call-site sentence with no line, a line with no clip once baked. Fix the
  source, then `npm run voice:extras && npm run voice:bake`.

## Leave the next agent a note

After each pass, update this file with the current release and commit, checks
actually run, unresolved device feedback, and the next concrete action. Record
the detail in `docs/iterations/NN-*.md`, player-facing words in `CHANGELOG.md`,
and move priorities in `ROADMAP.md`. Chat-local files do not carry into another
agent's checkout.
