# Iteration 34 — foundation, tooling and truth

Date: 29 November 2026 · Build: 0.1.5-beta.3 → first pipeline release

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
| `version.mjs bump --dry-run` | 0.1.5-beta.3 → 0.1.5-beta.4, tag and versionCode correct |
| `release-notes.mjs` | renders downloads, provenance and the not-verified block |
| Game boot (cloud browser, production build) | reached `play`, zone `meadow`, goal "Choose a glowing arch", 59 draw calls, 109,990 triangles, no console errors |

## Not verified here

- The GitHub Actions run itself: the workflow is committed and validated by
  `actionlint`, but the first live run is the proof (see the release it creates).
- `scripts/smoke.mjs` under Playwright on this machine: the sandbox cannot
  install Chromium's system libraries. The same assertions were confirmed by
  hand against the live build in the cloud browser.
- Any physical Android or Windows playtest. Unchanged from before this iteration.
- Audio quality, pronunciation, touch latency, thermals.

## Next

B-01/B-02/B-03 (voice), B-04 (save durability) and B-05 (Android lifecycle).
