# Quality audit — 29 November 2026

Evidence-based review of 0.1.5-beta.3. Every finding below was read in the
source or measured on the production build; nothing is inferred from vibes.
Severity: **S1** blocks release, **S2** materially harms the child experience,
**S3** polish or maintainability.

| ID | Area | Sev | Evidence | Why it matters | Action |
|---|---|---|---|---|---|
| QA-01 | Voice | S1 | `src/engine/voice.js`; `StarlightVoicePlugin.chooseOfflineEnglishVoice()` rejects when no offline English voice exists | The game is **silent** for a pre-reader on a tablet without a voice pack | ADR-002, M2 |
| QA-02 | Voice | S1 | Android plugin clamps `rate` 0.75–1.15 and `pitch` 0.9–1.2; every line uses the same engine voice | Pip, Momo and the narrator are one robot; no acting, no humour | ADR-002, M2 |
| QA-03 | Phonics | S1 | `content.js` prompts are spoken by TTS letter names | "B" is taught as *bee*, not /b/ — the core curriculum is mispronounced | ADR-002 phoneme pack |
| QA-04 | Learning | S2 | `content.js`: nearly all stations are `type: 'pick'`; `progress.js` only varies `narrowAfter`/`hintDelay` | 29 signs feel like one activity repeated; "adaptive" never changes the task | M4, CURRICULUM |
| QA-05 | UX | S2 | `index.html`: 8 HUD chips; title screen is text key bindings | A non-reader cannot onboard alone | M3 |
| QA-06 | Art | S2 | Pad art is emoji (`🐟`, `🧦`, `🎩`) | Glyphs differ or vanish across Windows/Android/emulator | M3 (shape painter) |
| QA-07 | Saves | S2 | `save.js`: single `localStorage` key + backup; silent `false` on quota failure | Android may evict storage; progress can vanish with no recovery path | M1 |
| QA-08 | Android | S2 | `MainActivity` has no `onPause`/`onResume`; `AudioContext` suspends | "Speech stopped after switching apps" | M1 |
| QA-09 | Android | S2 | Fixed 1.25 pixel ratio for all devices (`AGENTS.md`) | Blurry on good phones, expensive on weak ones | M1 device tiers |
| QA-10 | CI | S2 | `windows-beta.yml` ran 3 of 18 test files, manual dispatch, `--clobber` uploads | Regressions could ship; published assets could be overwritten | **Fixed** (release.yml) |
| QA-11 | Docs | S3 | `ROADMAP.md` had two items numbered 9; `docs/GAME_DESIGN.md` §9 still says "no Android build" | Future agents act on stale facts | This iteration |
| QA-12 | Architecture | S3 | `src/game/game.js` is 100 kB owning aim, puzzles, gates, market, garden, saves and the update loop | Every feature taxes the riskiest file | Extract behind pure modules, incrementally |
| QA-13 | Content | S2 | 29 signs across five islands | A returning child runs dry | M4/M5 |
| QA-14 | Sound | S3 | All audio synthesised in `audio.js`; speech ducking to 0.055 | Serviceable, but music is a 16-step loop per zone | M8 |
| QA-15 | Accessibility | S3 | No text scaling, caption size, colour-blind pads | Excludes some children | M7 |

## What is genuinely strong (protect it)

1. **Progression spine** — sparkles → Momo → workshop → garden → arbor → moon
   phases → grotto → Lantern Hollow. Layered, legible, visible in the world.
2. **Knowledge opens places** — six world gates are the correct design thesis.
3. **Engineering discipline** — pure rule modules, sanitised saves, 115 tests,
   written invariants, `staticMerge` and an adaptive resolution governor.
4. **Ethics** — offline, no ads, no accounts, no purchases, no timers, no loss.
5. **Calm motion**, four input paths, forgiving aim and a wide suction cone.
6. **Documentation culture** — better than most commercial teams.

## Baseline measurements (production build, 29 Nov 2026)

| Metric | Value | Method |
|---|---|---|
| Tests | 115 pass / 0 fail, 479 ms | `npm test` |
| Build | 1.76 s | `npm run build` |
| JS bundle | 864.1 kB raw / 238.9 kB gzip | `scripts/check-budget.mjs` |
| CSS | 17.8 kB raw / 5.0 kB gzip | same |
| dist total | 956 kB, 6 files | `du -sh dist` |
| Opening view | 59 draw calls, 109,990 triangles | `window.__starlight.perf` at 1280×720 |
| HUD chips | 8 | DOM query |

**Not measured:** frame rate on real Android or Windows hardware, audio latency,
memory over a long session. The cloud browser is a virtualised desktop GPU and
its FPS is meaningless for a phone; see `docs/PERFORMANCE.md`.

## Honesty record

Three published prizes carried the phrase "not tested on hardware". That is the
right instinct and it should stay. This audit makes no claim about how the game
*feels* to a child, because no child has been observed playing it.
