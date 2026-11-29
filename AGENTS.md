## 9. Release

- `.github/workflows/release.yml` is the only supported publisher
  (`docs/RELEASE.md`).
- Version lives in `package.json`; use `node scripts/version.mjs`. Never hand-edit
  three files.
- Android `versionCode` only ever increases. It is derived from the version
  (`0.1.5-beta.5` → `10505`) and clamped above whatever `build.gradle` already
  holds; never feed it a workflow run number, which can be lower than the
  published code.
- Write the `CHANGELOG.md` entry in the same commit as the change, under
  `## Unreleased`; the pipeline turns it into release notes.
- Tags are immutable. Never `--clobber`, never move a published tag.
- The pipeline runs the full suite, the budget gate, the smoke test, both
  platform builds, and re-downloads the assets to verify checksums. Do not
  publish around it.

## 10. Documentation duties

After each meaningful pass:

| File | What to update |
|---|---|
| `docs/iterations/NN-*.md` | What changed, what was verified, what was not |
| `HANDOFF.md` | Current release, current state, next concrete action |
| `CHANGELOG.md` | Child-visible changes, under `Unreleased` |
| `ROADMAP.md` | When priorities move |
| `docs/BACKLOG.md` | New items, completed items |
| `PLAN.md` | Only when the plan itself changes |
| `AGENTS.md` | Only for a permanent rule |

`DEVELOPMENT_LOG.md` and `docs/ITERATIONS.md` are the archive through iteration
33; new iterations go in `docs/iterations/`.

## 11. Honesty rules

- Distinguish **verified** from **assumed** in every report.
- Never say "tested" when you mean "compiled", or "works" when you mean "built".
- If a check could not run, say why and what would be needed.
- If you break something and cannot fix it, say so in `HANDOFF.md`.

## 12. Do not

- Do not migrate the engine without a new ADR that satisfies
  `docs/ADR-001-engine.md`'s tripwires.
- Do not rewrite working systems for tidiness.
- Do not add dependencies for something the project already does.
- Do not commit a keystore, a token, or a child's data.
- Do not publish, force-push or rewrite history without explicit instruction.
- Do not lower `versionCode`; Android will not install the build.
