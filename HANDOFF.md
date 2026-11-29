# Starlight Hollow — agent handoff

Updated: 29 November 2026. Read `AGENTS.md` for the permanent rules, `PLAN.md`
for where this is going, then this file for what is true right now. Verify release
status on GitHub; older notes describe what was true when they were written.

## Where the project stands

- **Latest published release: [0.1.5-beta.20](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.20)**
  (prerelease, Windows ZIP + Android APK + `SHA256SUMS.txt`). Workflow run
  46269196327: **six of six jobs green**. Local build artifacts were deleted, both
  assets were downloaded again, `sha256sum -c SHA256SUMS.txt` passed, and the
  packages were opened: **552 voice clips in the APK and 552 inside the Windows
  app**, including **11 `number-word-*`** (zero…ten) in each. Measured:
  APK 11,222,733 B, Windows ZIP 236,280,237 B, voice library 6,634,577 B.
  Detail: `docs/iterations/39-number-crossing.md`.
- **The game is voiced end to end**: 552 lines in 48 families (24 curated + 376
  compiled + 76 call-site + 44 phoneme + 10 blend-word + 11 number-word + 5
  blend-gate). The script is compiled by `scripts/voice-script.mjs`, the
  sentences typed into gameplay code by `scripts/voice-extras.mjs`, and
  Kokoro-82M bakes it offline. Four voices: Pip `af_heart`, narrator
  `am_michael`, Momo `af_bella`, creatures `am_puck`.
- **Two build-it mechanics exist.** The Sound Arch (`grove-sounds`, kind `blend`)
  blends /sss/ /uh/ /nnn/ into *sun*; **The Counting Steps** (`falls-steps`, kind
  `crossing`) accepts only the next number, raises a real stone per count, speaks
  each number, demonstrates the count after the instruction, and leaves a
  walkable path behind. Same aim-and-press path on all four inputs.
- Saves: writes are read back and verified, a failed write is repaired from the
  last checkpoint, and a grown-up can export/restore the adventure as one code.
- Tests: **149 passing**. Build: passes. Budget: **941.6 kB JS / 255.8 kB gzip**
  against 1,050 kB; CSS 18.2 kB.
- **Do not ship `v0.1.5-beta.11`'s Windows package**: it was published with an
  empty `dist/voice`. beta.14 fixed the Windows bake path and the Windows job now
  hard-fails under 400 packed clips. The release itself is left in place,
  awaiting the user's decision.
- **Nobody has heard the audio.** The number words are the newest unverified
  clips (check "three" and "zero" first); the phoneme clips, the invented names
  (Pip, Momo, Starberry, Leafwhisk) and the letter sounds are all still unheard.
- **Still no physical playtest of any build** — no Android device, no Windows PC,
  no child session. The largest unknown.

## Recent iterations

| Iteration | What shipped | Release |
|---|---|---|
| 35 | Save durability, save codes, Android lifecycle | beta.6 |
| 36 | Baked Kokoro voice library, clip player, CI bake | beta.9 |
| 37 | Whole spoken surface compiled and baked, verified in the packages | beta.14 |
| 38 | The Sound Arch: blending gate, 44-sound pack, 535 clips | beta.15 |
| 39 | The Counting Steps: counting crossing, 11 number words, 552 clips (`docs/iterations/39-number-crossing.md`) | beta.20 |

`v0.1.5-beta.7`, `.8`, `.10`, `.12`, `.16`, `.17`, `.18`, `.19` **do not exist**:
those runs failed or were cancelled and never published. Versions are consumed
only when a release exists.

## Next concrete action: B-02 growth — a second blending gate

**Start here.** The engine for this already exists: `src/game/phonics.js` has the
44-sound pack and the ten-word CVC bank, `blend` gates build through
`buildPatternLift`, and the audio pipeline picks up any new `worldPuzzles.js`
entry automatically.

1. Add a second `blend` gate in another world (word `cat` — c/k share one clip,
   so `c` maps to `/k/`; check the word bank entry first).
2. Give it its own diegetic art: do **not** copy the arch's silhouette; the
   pattern lift is the fallback, a new mechanism is the goal.
3. Tests: gate id, zone, sequence = the word's sounds, spoken lines, no
   distractor equal to the next sound.
4. Release through the pipeline, then verify the new clips in both packages.

After that: more number gates (skip counting, groups of five), B-08/B-09 (HUD and
pad art), B-07 (title demo), B-10 (spoken market), B-13/B-14.

## Things that will bite you

- **Never write a large file through the contents API.** It truncates around
  7 kB. `DEVELOPMENT_LOG.md` (~118 kB), `src/game/game.js` (100 kB) and
  `src/world/puzzleArt.js` (46 kB) have all been damaged this way.
  - Append to the log with the **Append development log** workflow (defaults now
    point at iteration 39; change them per iteration).
  - Edit large source files with a small script file plus a `workflow_dispatch`
    workflow that runs it, then tests and builds, then commits (iteration 39
    did this; hunker in `docs/iterations/39-number-crossing.md`).
  - Verify every pushed blob with `git cat-file -s origin/main:<path>`.
- **A workflow cannot push changes to `.github/workflows/`** with GITHUB_TOKEN
  (`workflows` is not a valid permission key). Edit workflow files through the
  API instead, or keep them out of runner-made commits.
- **Voice clip cache traps**: the cache key hashes `src/dialogue.js`,
  `src/voice-lines.js`, `src/content.js`, `src/game/*.js`,
  `scripts/voice-script.mjs`, `scripts/voice-extras.mjs` — **not**
  `scripts/bake-voice.mjs`. The bake now rewrites the manifest on a cache hit for
  exactly that reason. The manifest ships no sentence text (hash only); two tests
  prove a clip against `clip.hash`, and one of those tests will fail if you ever
  put `text` back.
- Never hand-edit `main` while the release pipeline is building from it: a push
  races `prepare`'s version commit and fails the run.
- `package.json` on `main` must never be behind the last published version, or
  `prepare` computes a version whose tag already exists and refuses to start.
- The bake is best-effort (`continue-on-error`); the Windows job hard-fails under
  400 clips, and the audit step (both compilers + 149 tests) is what guards
  coverage.
- `onnxruntime-node` needs `ONNXRUNTIME_NODE_INSTALL_CUDA=skip`; CI runners have
  no `ffmpeg` (the bake installs `@ffmpeg-installer/ffmpeg`). A full bake is
  ~45 minutes for 552 clips and checkpoints after every clip.
- `public/voice/`, `dist/` and `src/spoken-lines.js` are gitignored build
  artifacts; `src/voice-lines.js` **is** committed because the coverage test
  diffs it against a fresh scan of `src/`.

## Leave the next agent a note

After each pass, update this file with the current release and commit, checks
actually run, unresolved device feedback, and the next concrete action. Record
the detail in `docs/iterations/NN-*.md`, player-facing words in `CHANGELOG.md`,
and move priorities in `ROADMAP.md`. Chat-local files do not carry into another
agent's checkout.
