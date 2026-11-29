# Starlight Hollow — agent handoff

Updated: 29 November 2026. Read `AGENTS.md` for the permanent rules, `PLAN.md`
for where this is going, then this file for what is true right now. Verify release
status on GitHub; older notes describe what was true when they were written.

## Where the project stands

- `main` holds the source. The automated pipeline `.github/workflows/release.yml`
  now owns publishing: on a green push it versions, builds Windows and Android
  from one commit, runs the full suite plus a browser boot test, publishes a
  prerelease and verifies the uploaded checksums.
- The pipeline is **live and observed green**: run 46216915541 published
  **0.1.5-beta.5** (Windows ZIP 223,413,827 B, Android APK 4,404,146 B,
  `SHA256SUMS.txt`), all six jobs passing, assets re-downloaded and verified.
  The last hand-built release was 0.1.5-beta.3.
- Android `versionCode` is now `10505` (derived from the version, never lower than
  the previous build). The beta.4 APK carried code `2` — below beta.3's `3` — so
  that one build cannot install over beta.3; use beta.5 or later.
- **Iteration 35**: saves are verified on write and repaired if a write is
  dropped; a grown-up can export/import the adventure as one save code; and
  backgrounding the app (phone call, home button) pauses, flushes, then restores
  audio and speech on return. Tests: 125 (10 new).
- **Nothing about gameplay changed** in the foundation iteration. Saves,
  progression, the seven places, 29 signs and six gates are untouched.
- Tests: 125 passing. Bundle: 864.1 kB JS (238.9 kB gzip), 17.8 kB CSS — all
  inside the budget enforced by `scripts/check-budget.mjs`. Opening view: 59 draw
  calls, 109,990 triangles (measured 29 Nov 2026).
- The boot-and-play smoke test has run for real in CI: the built bundle starts in
  Chromium, Play is pressed, and the game reaches `play` state.
- **Still no physical playtest of any build** — no Android device, no Windows PC,
  no child session has been recorded. This is the largest unknown in the project.

## What changed in iteration 34

The paper trail and the release path, not the game:

- New: `PLAN.md`, `docs/QUALITY_AUDIT.md`, `docs/ADR-001-engine.md`,
  `docs/ADR-002-voice.md`, `docs/VOICE.md`, `docs/PERFORMANCE.md`,
  `docs/RELEASE.md`, `docs/TEST_PLAN.md`, `docs/PLAYTEST.md`,
  `docs/CURRICULUM.md`, `docs/BACKLOG.md`, `docs/iterations/34-foundation.md`.
- New: `scripts/version.mjs`, `release-notes.mjs`, `check-budget.mjs`,
  `smoke.mjs`, `asset-manifest.mjs`, `baseline.mjs`.
- `AGENTS.md` rewritten; `ROADMAP.md` renumbered; `CHANGELOG.md` restructured;
  `README.md` corrected; the old `windows-beta.yml` workflow retired.
- `package-lock.json` is committed normally; the `.github/lock-parts/` workaround
  was removed.

## Next concrete actions (in order)

1. **B-01/B-03 voice** (next): add `src/dialogue.js`, the bake pipeline and the
   manifest coverage test, then switch `Voice.say` to the clip player. Free and
   redistributable options are already decided in `docs/ADR-002-voice.md`.
   Kokoro-82M (Apache-2.0) is the approved model; nothing paid is required.
2. **B-11 blending**: the first new mechanic family, a sound-painting puzzle that
   opens a world gate. Design it so the bake pipeline can voice it directly.
3. **First physical pass**: any Android phone and any Windows PC, using
   `docs/PLAYTEST.md`. Do this before content expansion.

Do not start M4 (new mechanics) before M2 (voice) — every new activity would
otherwise need re-recording or re-baking later.

## Leave the next agent a note

After each meaningful pass, update **this file** with the current release and
commit, what changed, checks actually run, unresolved device feedback, and the
next concrete action. Record the detail in `docs/iterations/NN-*.md`, add
player-facing words to `CHANGELOG.md`, and move priorities in `ROADMAP.md` when
they move. Commit and push these notes with the code: chat-local files do not
carry into another agent's checkout.
