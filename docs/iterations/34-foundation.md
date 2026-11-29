# Iteration 34 — foundation, tooling and truth

Date: 29 November 2026 · Build: 0.1.5-beta.3 → 0.1.5-beta.5

## What this iteration was for

The project had a strong game, unusually good notes, and a manual release process
that could publish a build nobody had booted. This iteration fixes the process and
the paper trail before any gameplay work.

Explicitly out of scope: gameplay changes, content changes, engine changes,
rendering changes.

## Done

- `PLAN.md` — ordered master plan with milestones, acceptance criteria and a
  release-readiness checklist.
- `docs/QUALITY_AUDIT.md` — 15 evidence-linked findings with severities.
- `docs/ADR-001-engine.md` — keep Three.js/Electron/Capacitor, with measured
  tripwires that would reopen the decision.
- `docs/ADR-002-voice.md` — replace runtime TTS with a shipped voice library;
  free, redistributable options reviewed (Kokoro Apache-2.0 chosen, Piper
  GPL caveat noted, XTTS/F5 rejected as non-commercial).
- `docs/VOICE.md`, `docs/PERFORMANCE.md`, `docs/RELEASE.md`, `docs/TEST_PLAN.md`,
  `docs/PLAYTEST.md`, `docs/CURRICULUM.md`, `docs/BACKLOG.md`.
- `AGENTS.md` rewritten as permanent instructions; `ROADMAP.md` renumbered and
  tied to milestones; `CHANGELOG.md` restructured; `HANDOFF.md` replaced.
- Release pipeline `.github/workflows/release.yml`: full test suite, bundle
  budget, headless boot-and-play smoke test, Windows ZIP, Android APK, automatic
  version and tag, generated notes, SHA-256SUMS, and a re-download verification.
- Release tooling: `scripts/version.mjs`, `release-notes.mjs`, `check-budget.mjs`,
  `smoke.mjs`, `asset-manifest.mjs`, `baseline.mjs`.

## Verified locally

| Check | Result |
|---|---|
| `npm test` | 115 pass, 0 fail, 479 ms |
| `npm run build` | pass, 1.76 s |
| Bundle budget | JS 864.1 kB raw / 238.9 kB gzip; CSS 17.8 / 5.0 — within budget |
| `actionlint` on `release.yml` | clean |
| YAML parse | 6 jobs, outputs correct |
| `version.mjs bump --dry-run` | 0.1.5-beta.4 → 0.1.5-beta.5, tag `v0.1.5-beta.5`, versionCode 10505 |
| `release-notes.mjs` | renders downloads, provenance and the not-verified block |
| Game boot (cloud browser, production build) | reached `play`, zone `meadow`, goal "Choose a glowing arch", 59 draw calls, 109,990 triangles, no console errors |

## The pipeline, proved

Two live runs, on the real repository:

| Run | Commit | Jobs | Published |
|---|---|---|---|
| [46216303090](https://github.com/kidseib/starlight-hollow/actions/runs/46216303090) | `61fd5f0` | 6/6 green | `v0.1.5-beta.4` (prerelease) |
| [46216915541](https://github.com/kidseib/starlight-hollow/actions/runs/46216915541) | `5dcea49` | 6/6 green | `v0.1.5-beta.5` (prerelease) |

What beta.5 demonstrates, checked after the fact from outside CI:

- `Decide version` bumped `0.1.5-beta.4` → `0.1.5-beta.5`, wrote
  `versionCode 10505`, and committed it with `[skip release]`.
- `Tests and web build` (115 tests, build, budget), `Boot and play smoke test`
  (Chromium, pressed Play, reached `play`), `Android APK` and `Windows package`
  all passed on that same commit.
- `Publish` created tag `v0.1.5-beta.5` as a **prerelease**, attached the APK
  (4,404,146 B), the Windows ZIP (223,413,827 B) and `SHA256SUMS.txt`, then
  re-downloaded all three and verified them.
- Independent re-download here: both binaries match `SHA256SUMS.txt`.
- The published APK reports `versionName 0.1.5-beta.5`, `versionCode 10505`,
  package `com.starlighthollow.game.test` (read from its binary manifest).
- The notes are generated from `CHANGELOG.md` and carry the
  "Not checked by this pipeline" block.

### Defect this found, and the fix

The first run passed the workflow run number as `--version-code`, producing
versionCode `2` — below the `3` already published in beta.3, so that APK would
not install over the previous one. `scripts/version.mjs` now derives the code
from the version and clamps it above the value in `build.gradle`; the workflow
override is gone. Recorded in `docs/RELEASE.md` and `AGENTS.md` so it cannot
come back.

## Not verified here

- `scripts/smoke.mjs` on *this* machine: the sandbox cannot install Chromium's
  system libraries. It has now run for real in CI (job `Boot and play smoke
  test`), which is the environment that matters.
- Any physical Android or Windows playtest. Unchanged from before this iteration.
- Audio quality, pronunciation, touch latency, thermals.

## Next

B-01/B-02/B-03 (voice), B-04 (save durability) and B-05 (Android lifecycle).
