# Test plan

## Principles

1. **Rules are pure, art is not.** Anything that can be expressed as a function of
   data — progression, saves, gates, shop, gifts, hub growth, workshop, world
   puzzles, adaptive difficulty — is a pure module with unit tests.
2. **A test that would pass with the feature deleted is not a test.**
3. **Never weaken an assertion to make a build green.** If the behaviour is
   wrong, fix the behaviour or change the spec in the same commit.
4. **The save file is a contract.** Old saves must keep loading; that is tested,
   not assumed.

## The pyramid

| Layer | What | Where | Runs |
|---|---|---|---|
| Unit | Pure rules, sanitisation, formatting, geometry maths | `tests/*.test.js` (18 files, 115 tests) | every commit, CI |
| Contract | Dialogue coverage and manifest integrity | `tests/voice-manifest.test.js` (M2) | every commit, CI |
| Smoke | Real browser, real bundle, press Play, assert state | `scripts/smoke.mjs` | every release, CI |
| Playtest | A child, a device, an adult taking notes | `docs/PLAYTEST.md` | every milestone |

There is deliberately no DOM snapshot suite. The game is judged by a child, not
by a pixel diff.

## What CI must prove (and does)

`npm test` — the whole suite, not a subset. The previous pipeline ran three files;
that is how a regression can ride along in a release.

`npm run build` — the import graph resolves and the bundle is produced.

`node scripts/check-budget.mjs` — shipped JavaScript and CSS stay inside the
budgets in `docs/PERFORMANCE.md`.

`node scripts/smoke.mjs` — the built game reaches `play` state, renders draw
calls and triangles, hides the title screen, produces a goal, and logs no
console errors.

## Conventions for new tests

- File name: `<subject>.test.js` in `tests/`.
- Import the pure module directly; do not construct the game.
- Name the behaviour, not the function: `junk saves cannot invent a solved puzzle`.
- One assertion per rule where practical; group by scenario with `test()`.
- For anything save-shaped, test **four** inputs: fresh, valid, partially
  corrupt, and hostile (wrong types, unknown ids, huge arrays).
- For anything time- or frame-dependent, express it as a pure function of `dt`
  and test the function, not a timer.

## Save integrity

Every save-shape change must:

1. keep the `starlight-hollow-save-v1` key,
2. sanitise unknown or malformed fields rather than throwing,
3. add a test that a **0.1.5-beta.3 save** loads with sensible defaults,
4. add a test that a hostile save does not over-grow hub state, invent solved
   content, or open a gate.

A randomised fuzz pass (1,000 generated saves) is an M1 deliverable.

## Manual gates (cannot be automated here)

| Gate | Why |
|---|---|
| Voice listening panel | Pronunciation and warmth are judged by ear |
| Physical Android run | Flicker, touch latency, audio focus, thermals |
| Physical Windows run | SmartScreen, installer, controller, iGPU |
| Child playtest | Comprehension and joy |

## Definition of done for a code change

- [ ] `npm test` passes without new skips
- [ ] `npm run build` passes and the budget is unchanged or explained
- [ ] A new pure rule has a new test, or a note says why it cannot
- [ ] Saves from the previous version still load
- [ ] All four inputs still work if a control was touched
- [ ] `npm run test:smoke` passes when the change touches boot, scene or input
- [ ] `CHANGELOG.md` updated if a child can notice the change
- [ ] `docs/iterations/NN-*.md` records what was actually verified
