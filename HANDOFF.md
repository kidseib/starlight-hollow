# Starlight Hollow — agent handoff

Updated: 29 November 2026. Read `AGENTS.md` for the permanent rules, `PLAN.md`
for where this is going, then this file for what is true right now. Verify release
status on GitHub; older notes describe what was true when they were written.

## Where the project stands

- **Latest published release: [0.1.5-beta.14](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.14)**
  (prerelease, Windows ZIP + Android APK + `SHA256SUMS.txt`). Workflow run
  46249691805: **all six jobs green**. Both assets were re-downloaded after
  publishing, `sha256sum -c SHA256SUMS.txt` passed, and the packages were opened:
  **476 voice clips in the Android APK and 476 inside the Windows app**, 76 of
  them `call-site-*` in each. Measured sizes: APK 10,709,040 B, Windows ZIP
  235,405,179 B. Detail: `docs/releases/0.1.5-beta.14.md`.
- **The game is voiced end to end.** The spoken surface is *compiled* from the
  content modules by `scripts/voice-script.mjs` into `src/spoken-lines.js`, plus
  the sentences written into gameplay code, collected by
  `scripts/voice-extras.mjs` into `src/voice-lines.js`: **476 lines** (24 curated +
  376 compiled + 76 call-site) across 45 families, in four character voices (Pip
  `af_heart`, narrator `am_michael`, Momo `af_bella`, creatures `am_puck`). Baked
  offline with Kokoro-82M into 2,177 s of Ogg Opus, 6,013 kB.
  `tests/voice-coverage.test.js` fails the build if any known line lacks a
  non-empty clip, if the compiled script is stale, or if a sentence typed into a
  call site was never registered.
- Saves: writes are read back and verified, a failed write is repaired from the
  last checkpoint, and a grown-up can export/restore the adventure as one code.
  Backgrounding the app pauses, flushes, then restores audio and speech.
- Tests: **138 passing** (`node --test`). Bundle: 974 kB JS / 264 kB gzip, plus
  5.9 MB of voice clips. Both the compiled script (`src/spoken-lines.js`) and the
  audio are build artifacts: `npm run voice:script` runs before dev/build/test.
- **Do not ship `v0.1.5-beta.11`'s Windows package.** It was published with an
  empty `dist/voice` (a Windows-only `URL.pathname` bug in the bake, hidden by
  `continue-on-error`). beta.14 fixes it and the Windows job now fails if fewer
  than 400 clips are about to be packed.
- **Nobody has heard the audio yet.** 476 clips decode and ship correctly, but
  pronunciation of invented names (Pip, Momo, Starberry, Leafwhisk), the letter
  sounds in the grove and the number stations need a human listening pass. Fix a
  line by editing its text and re-running `npm run voice:bake`; only changed
  lines re-bake.
- **Still no physical playtest of any build** — no Android device, no Windows PC,
  no child session. Unchanged, and still the largest unknown.

## Recent iterations

| Iteration | What shipped | Release |
|---|---|---|
| 34 | The paper trail: plan, ADRs, backlog, standards, release pipeline | beta.4–beta.5 |
| 35 | Save durability, save codes, Android lifecycle (`docs/iterations/35-durability.md`) | beta.6 |
| 36 | Baked Kokoro voice library, clip player, CI bake (`docs/iterations/36-voice.md`) | beta.9 |
| 37 | Whole spoken surface compiled and baked, 476 clips, verified in the shipped packages (`docs/iterations/37-voice-coverage.md`) | beta.14 |

`v0.1.5-beta.7`, `.8`, `.10` and `.12` **do not exist**: those pipeline runs failed
or were cancelled and were never published. Versions are only consumed when a
release is created. beta.13 exists from an earlier pass; beta.14 supersedes it.

## Next concrete action: B-11, the blending mechanic

**Start here.** M2 (voice coverage) is complete enough to build on, so the next
task is the first new mechanic family: sound painting that opens a gate
(`docs/BACKLOG.md` B-11). Do it in this order:

1. **B-02 phoneme clips** — 44 isolated letter sounds plus a CVC word bank,
   baked and registered like any other line, because blending a word from sounds
   needs real phonemes rather than synthesised letter names. Accuracy first: a
   wrong phoneme teaches a wrong sound.
2. **The mechanic** — a child hears `/m/ /a/ /p/`, drags or presses the three
   sound tiles in order, and the painted arch lights up as the word forms; a
   wrong order wobbles the paint and Pip says the sounds again (replayable, no
   reading required).
3. **Evidence** — tests for the sound→tile mapping and the gate state, then a
   prerelease through the pipeline with the clips baked.

After B-11: B-07 title demo, B-08/B-09 HUD and pad art, B-10 spoken market, then
the remaining usability items. Every new activity adds spoken lines, so run
`npm run voice:extras && npm run voice:bake` with it.

## Things that will bite you

- `onnxruntime-node` fails to install unless `ONNXRUNTIME_NODE_INSTALL_CUDA=skip`
  is set: without it the installer fetches a GPU tarball that 404s.
- CI runners have no `ffmpeg`; the bake installs `@ffmpeg-installer/ffmpeg`.
- The bake is best-effort in the pipeline (`continue-on-error`), by design. The
  Windows job now hard-fails if `dist/voice` carries fewer than 400 clips, so a
  voiceless package cannot be published even when the bake fails.
- **Never write a large file through the contents API.** `DEVELOPMENT_LOG.md`
  (~107 KB) and `scripts/version.mjs` (6.8 KB) were both truncated that way, and
  the truncated commit broke the release pipeline. Append to the log with the
  `Append development log` workflow (`.github/workflows/append-devlog.yml`), which
  appends a small record file in-repo and commits it with `[skip release]`.
- Never hand-edit a file on `main` that the pipeline is building from: a push
  during a run races `prepare`'s version commit and fails the run.
- `src/voice-clips.js` is generated by the bake; do not hand-edit it, and do not
  commit a baked one — the tracked copy is a placeholder.
- The full bake took ~38 minutes on this machine (476 lines, 1–7 s each). The
  bake writes its manifest after every clip, so an interrupted run resumes.
- Editing a sentence that lives in gameplay code needs
  `npm run voice:extras`, or the coverage test fails the build.
- `public/voice/` and `src/spoken-lines.js` are gitignored build artifacts;
  `src/voice-lines.js` **is** committed because the coverage test diffs it
  against a fresh scan of `src/`.

## Leave the next agent a note

After each meaningful pass, update **this file** with the current release and
commit, what changed, checks actually run, unresolved device feedback, and the
next concrete action. Record the detail in `docs/iterations/NN-*.md`, add
player-facing words to `CHANGELOG.md`, and move priorities in `ROADMAP.md` when
they move. Commit and push these notes with the code: chat-local files do not
carry into another agent's checkout.
