# Iteration 58 — The Sun Clock (B-15)

Released: **0.1.5-beta.48** on 1 December 2026. Run
[46589614471](https://github.com/kidseib/starlight-hollow/actions/runs/46589614471),
tag [`v0.1.5-beta.48`](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.48),
target commit `105c430d3d4b69ab2e04d88dec1fb535ccdfc4bd`, published
2026-12-01T07:33:25Z. Previous release: beta.47, 749 clips, run 46568921100.

## What changed

The Sun Clock stands in Sunbeam Meadow at `(-26, 32)`, facing the landing path.
It is the **one documented hub world-puzzle exception** (`meadow-sundial`,
`hubException: true`), because the meadow is where a child first meets Pip,
walking and the spark, and the clock is a discovery on that same walk rather
than another themed clearing.

- **One dial, one handle.** The dial is a carved slate face with three sun
  medallions: sunrise low left, midday high centre, sunset low right. The child
  holds the existing spark trigger on the central golden handle and sweeps the
  reticle. The shadow follows the reticle; a carved sun seats when the shadow is
  within `SUNDIAL_TOLERANCE` (0.22 rad) for `SUNDIAL_DWELL` (0.52 s).
- **Three rounds.** Pip asks for sunrise, then midday, then sunset. A miss,
  release, walk-away or pause costs nothing: the shadow stays, the hint returns
  after a short hold, and the round can be retried forever.
- **The terrace.** All three seats open a sun gate beside the dial. Behind it is
  a sunlit terrace with a pedestal and the **Sunstone**, the place's named
  discovery. The solve pays the existing **8 sparkles** once and saves
  `meadow-sundial` in `solvedPuzzles`; the gate stays open.
- **Replay.** A solved clock keeps its handle live. `_beginSundial` enters a
  practice run, and `_advanceSundial` loops the three suns without ever calling
  `_solvePuzzle`, so no second reward can be paid.
- **Time is a subject.** `SUBJECTS` now has six entries: letters, words, numbers,
  patterns, memory and **time**. `sanitizeDifficulty` and `sanitizeReport` fill
  the missing key on old saves. No storage key changed.
- **Feedback.** `sunTurn` is a low stone-on-stone sweep, `sunSeal` marks a seat,
  and `sunGate` is the wider solve rise. Every authored line is a whole
  sentence and is baked by the Kokoro pipeline; there are **18 net-new lines**
  (three asks, three hints, three successes, instruction, hint, wrong, final
  success, replay invitation, practice success and Sunstone discovery), taking
  the working tree from 749 to **767 clips**.

## Design decisions

- The dial faces the landing path and the gate is offset beside it, so the child
  sees the full face on approach and the gate is not hidden directly behind the
  face.
- The answer is a **screen-space shadow angle**, not a local mesh angle. The
  suns are placed by that same angle; do not mirror the dial without rechecking
  the visible left/top/right seats.
- The interaction reuses `Input.traceHeld`, the one held-trigger path already
  used by the Sky Writer: keyboard E/Enter, mouse click or drag fallback, the
  touch Zap button and controller RT/X all feed the same state. No new control
  was introduced.
- The terrace discovery is deliberately not a second currency or a new
  keepsake. The existing 8-sparkle reward and the saved gate are the progression;
  the Sunstone is a spoken, visible reward for walking through.

## Verified locally

- `npm test`: **270 passing, 0 failing** (eight new Sundial tests plus updated
  world-puzzle, progress and icon checks).
- `npm run build`: passes; `node scripts/check-budget.mjs`: within budget
  (`1,101.9 kB raw / 298.6 kB gzip` reported from the local bundle without the
  generated voice directory; measured ceilings 1,225 kB / 322 kB). CI bakes the
  voice library and is the authoritative shipped-byte check.
- `node scripts/voice-extras.mjs`: every call-site sentence resolves; no new
  gaps beyond the documented player-name gap. `node scripts/voice-script.mjs
  --write` reports **767 lines**.
- Real Chromium at 390×844, on the Vite dev server:
  - approached the dial from the landing side and read the full face; sunrise
    appeared on the visible left, midday top, sunset right;
  - the instruction bubble named the clock and the golden handle;
  - completed sunrise → midday → sunset by holding the shared trigger and
    sweeping the reticle, with the correct three `setRound` states;
  - observed the gate open, the 8-sparkle award, `solvedPuzzles` containing
    `meadow-sundial`, and the save reading back the solved id;
  - walked to the terrace and received the one-time Sunstone discovery;
  - ran the full practice loop after solving and confirmed sparkles stayed at
    the same count and `_solvePuzzle` was not called again.
- Screenshots (layout evidence only; Chromium does not rasterise canvas text):
  `artifacts/b15-final-orientation.png`, `artifacts/b15-sundial-gate-open.png`,
  `artifacts/b15-terrace.png`, `artifacts/b15-sundial-approach-2.png`.

## Published release

All six jobs were read individually as **success**: Decide version, Tests and web
build, Windows package, Android APK, Boot and play smoke test, and Publish
prerelease. The CI suite reported **270 tests, 270 pass, 0 fail**; sentence
coverage, production build and bundle budget passed. Exactly one prerelease was
created, with no second beta.48 and no beta.49 tag. The tag targets `105c430`.

Fresh downloads in a new directory matched `SHA256SUMS.txt`:

```text
f73ded9e6c85c3b7f0b230adfe14a848f174334e1e8c904b448f807b832a0c16  Starlight-Hollow-Android-0.1.5-beta.48.apk
b75695eda8e5a1388240e2b0d326f173520b7d4802febc050709b4f0746e0728  Starlight-Hollow-Windows-x64.zip
both OK against SHA256SUMS.txt (208 B)
```

The APK is **14,589,563 B**; the Windows ZIP is **242,744,038 B**. The ZIP holds
three entries (`START-HERE.txt`, portable EXE, setup EXE). The APK expands to
**767 clips** and the portable's `app.asar` also carries **767 clips** (beta.47:
749; **+18 net**). Package measurements:

| Measure | beta.48 APK | beta.48 Windows asar |
| --- | ---: | ---: |
| JavaScript | 1,236,955 B | 1,236,962 B |
| JavaScript gzip level 9 | 329,159 B | 329,136 B |
| CSS | 35,453 B | 35,453 B |
| CSS gzip level 9 | 8,962 B | 8,962 B |
| Voice clips | 767 | 767 |
| Voice bytes | 9,880,926 B | 9,877,581 B |

Against the measured **1,254,400 B / 329,728 B** JS ceilings the APK has
**17,445 B / 569 B** of headroom and the Windows asar **17,438 B / 592 B**; voice
has 80,546 B / 83,891 B against 9,961,472 B. `check-budget` passed with its own
rounded report (`1208.0 kB raw / 321.4 kB gzip`, voice `9648.7 kB`). The play
frame measured **230 draw calls** at 390×844, well under 900.

Both bundles contain the new markers `meadow-sundial` (1), `sun-clock` (2), `The
Sun Clock` (6), `Sunstone` (5) and `sunstone` (12); beta.47 contains none of
them. Preserved markers are identical in both betas: `sky-writer` 1,
`words-library` 1, `story-tree` 3, `The Clapping Glade` 4, `The Sky Writer` 4,
`title-screen` 1 and `play-btn` 2.

## Not verified

- **No child session.** A child using the hold-and-sweep control with captions
  off, and asking for it again, is the real acceptance.
- **No listener.** None of the 18 new clips has been heard; speech synthesis
  cannot be judged in this runner. The first listening checks are the three asks
  (**sunrise**, **midday**, **sunset**) and the Sunstone line.
- **No physical touch or controller hardware.** The shared `traceHeld` code path
  was exercised through the browser's touch state; a real touchscreen hold and a
  real controller trigger still need hardware.
- **No Windows or Android install.** Both published packages were downloaded,
  checksummed and unpacked, and the APK/asar clip counts were checked; neither
  was launched on a device. The CI smoke gate proves the web bundle boots.
- The local browser's canvas text is not a glyph proof; the dial medallions and
  HUD labels were checked as layout, not as rendered words.
