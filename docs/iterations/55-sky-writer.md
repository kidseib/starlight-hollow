# Iteration 55 — The Sky Writer (B-14)

Released as **0.1.5-beta.45** on 30 November 2026:
[release](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.45),
[run 46513138299](https://github.com/kidseib/starlight-hollow/actions/runs/46513138299).
All six jobs — including **Publish prerelease** — were read individually and
finished `success`. The version commit is
`0b2bc92df6bc07683871b966696ff385a53a7bdb`. Release id `464006213`, tag
`v0.1.5-beta.45`, prerelease `true`; no tag or release for beta.45 existed
before the run, and beta.32 through beta.44 were left untouched.

## What B-14 is

The Sky Writer is a real air-trace puzzle on the Pattern Peaks sky shelf. A
painted slate shows a capital **L** drawn stroke by stroke: start at the star at
the top, straight down, then across to the right. The child copies it, then
writes a capital **T**: across the top first, then straight down the middle. The
second letter is only offered after the first is written. Solving lights the sky
shelf's star medallions.

This is handwriting, not another answer pad. The demonstration draws the path
with a travelling pen before the child is invited to copy it. The glow, the
numbered stars, the arrows and Pip's spoken direction carry the teaching; no
caption or prompt requires reading, and no fraction is spoken.

The input is an additive held-trigger layer on the existing input abstraction.
`Input.traceHeld` is `firingHeld || dragging`, so mouse drag, touch's Zap button,
keyboard E/Enter, controller RT/X and the pointer-lock mouse all sample the same
camera ray and the same trace state. The existing aim path is unchanged for
every other station.

The rules are deliberately forgiving:

- A wrong-direction start, a backwards drag or a wobble off the guide earns no
  progress but never removes progress already earned and never counts a miss or
  takes a sparkle. It brings the spoken hint back and flashes the slate edge.
- A completed stroke advances only after the child lifts the trigger, which makes
  "lift between strokes" part of the taught order. A partial stroke keeps its
  progress and can be resumed after a pause or a walk away.
- The demonstration lock ignores taps while the star is drawing; a tap cannot
  start the next letter underneath the demonstration.
- The completed slate stays solved in the save. The two letters are consecutive
  uses of the same slate in one session: L is finished, its success line and the
  next demonstration play, and T then accepts its own held trace.

Implementation: `src/game/trace.js` owns the letters, strokes, geometry,
tolerance and pure state transitions (`createTraceState`, `traceSample`,
`traceRelease`, `traceProgress`). `peaks-trace` in
`src/game/worldPuzzles.js` is the one world definition (`kind: 'trace'`,
`mechanism: 'sky-writer'`, `subject: 'letters'`); `_beginTrace`, `_updateTrace`,
`_demoTrace`, `_beginTraceDemo`, `_updateTraceDemo` and `_finishTraceLetter` in
`src/game/game.js` drive the shared aim/demo/progress path; `buildTraceSheet` and
`buildTraceWriter` in `src/world/puzzleArt.js` build the slate, path, stars,
arrows, pen and medallions; `traceHeld` is in `src/engine/input.js`; `traceMark`
and `traceSlip` are the pen and slip sounds in `src/engine/audio.js`. Ten tests
in `tests/air-trace.test.js` cover the two letters and their educational stroke
order, the lift rule, wrong-direction and off-path recovery, whole-sentence
voice lines, the four-input wiring and the phone pause fix.

Nothing here is expressed as a fraction: the slate and pips are shapes, and the
spoken lines use words only.

## Voice

The 14 new utterances were compiled by `scripts/voice-script.mjs` and baked
through the same bundled Kokoro-82M pipeline; there is no runtime TTS, paid
service or network voice. The shipped library is **655 clips** in both packages,
up from 641. All 14 added clips use Pip (`af_heart`); no clip was removed.

| Clip | Spoken line |
| --- | --- |
| `puzzle-instruction-3146f3b1.ogg` | “This is the Sky Writer. Watch the star draw a capital L. Start at the top, straight down, then across to the right. Copy it with your spark.” |
| `puzzle-hint-2de21326.ogg` | “Start at the glowing star at the top. Draw straight down, then across to the right.” |
| `puzzle-success-823ae301.ogg` | “A capital L and a capital T, shining in the sky! The Sky Writer lit the whole shelf.” |
| `puzzle-wrong-521bedb2.ogg` | “Try again!” |
| `puzzle-wrong-6543ae20.ogg` | “The stones are moving. Look again! Start at the glowing star at the top. Draw straight down, then across to the right.” |
| `puzzle-round-331f8b89.ogg` | “Capital L. Start at the glowing star at the top. Straight down, then across to the right.” |
| `puzzle-round-1aeb2a89.ogg` | “Your turn. Start at the star at the top. Straight down, then across to the right.” |
| `puzzle-success-c06367ed.ogg` | “A capital L! Straight down, then across. Beautiful.” |
| `puzzle-round-a654d489.ogg` | “Capital T. Across the top first, then straight down the middle.” |
| `puzzle-round-13786765.ogg` | “Your turn. Across the top first, then down the middle.” |
| `puzzle-hint-e0cc174e.ogg` | “Start at the glowing star at the top left. Across the top first, then straight down the middle.” |
| `puzzle-success-1c813295.ogg` | “A capital T! Across the top, then down the middle. You wrote it yourself.” |
| `travel-puzzle-92b81918.ogg` | “Follow Pip to The Sky Writer. This is the Sky Writer. Watch the star draw a capital L. Start at the top, straight down, then across to the right. Copy it with your spark.” |
| `call-site-33a3f8f5.ogg` | “Explore this island. Find a glowing sign, listen to Pip, and zap your answer.” |

The zone-goal line is new because the Pattern Peaks objective used to be
assembled at runtime and fell through to the device voice, which showed the
“Speech is unavailable” warning. It is now one baked sentence; the four goal
pips still show how many signs are waiting. **Nobody has listened to these 14
clips.** They need the user's ear for pronunciation, pacing and the naturalness
of the L/T directions; a clean-download count proves presence, not heard
quality.

## Browser playtest

A production build was played in Chromium at 1280×720 and at **390×844** by
driving the real DOM and the real input path from the title. The slate was
reached through the game's travel helper rather than walking the whole hub; hub
navigation itself was not re-driven in this pass.

Observed:

- The title's Play button started the game. The slate's demonstration drew L
  stroke by stroke and then offered “Your turn.”
- Holding the mouse and following the glowing path completed L's down stroke,
  then the lift completed the letter; the success line played and the slate
  demonstrated T. T's across stroke, lift, down stroke and lift completed the
  second letter. The sky shelf lit and `peaks-trace` entered `solvedPuzzles`.
- A deliberate wrong-direction start at the end of the first stroke produced the
  spoken hint and the slate flash without removing progress or counting a miss.
- A partial L, an Escape pause and Continue resumed at the earned point with the
  start star still showing; the game did not restart the letter or leave the
  slate disabled.
- The second consecutive use worked: after L's success, T was demonstrated and
  accepted in the same session without reloading or re-aiming at a different
  station.
- The four chips were present: `chip-sparkles`, `chip-discoveries`, `chip-tool`
  and `chip-goal`; there was never a fifth.
- At 390×844 the four chips, objective bubble, slate and caption were all
  visible with no clipping, no overlap and no horizontal document scroll.
- After starting play, `document.activeElement` was `BODY`; the hidden Play
  button no longer held focus. Continue after the pause returned focus to the
  game.
- The console showed no game exception and no “Speech is unavailable” warning;
  only the browser's WebGL `ReadPixels` performance warnings appeared.
- **Found while playing before release:** after the demonstration the first
  stroke had no glowing start star because the slate treated “no live stroke” as
  “nothing to show.” The active stroke now stays lit until it is earned,
  including after a walk-away. The fix was observed in the retest.
- **Found while playing before release:** at phone size the grown-up pause panel
  was taller than the screen and centred, pushing Continue above the top edge.
  The panel now scrolls from the top while it is taller than the viewport, and
  Continue blurs and returns keyboard focus to the game. The 390×844 retest
  confirmed the panel and focus.
- **Found while playing before release:** the Pattern Peaks objective used a
  runtime-assembled sentence and fell through to device speech, showing the
  “Speech is unavailable” warning. The fixed baked `call-site-33a3f8f5` sentence
  replaced it; the warning was gone in the retest.

Frame measurements from the same session at 1280×720: title **467** draw calls,
play **466**, Sky Writer **179**; **137,838 / 137,814 / 118,080** triangles.
That is **433 / 434 / 721 calls of margin** under the unchanged 900-call budget.
These are browser numbers on a virtualised software GPU, not phone performance
and not the CI smoke gate's post-batching count. No draw-call regression was
observed at the new slate.

## Tests, budget and package contents

`npm test` on the release tree: **241 tests, 241 pass, 0 fail**. The previous
suite was 231; the ten B-14 tests are the new coverage. (A locally estimated 242
was corrected by the actual run.) The test run used the 655-clip manifest and
the same source as the release tree.

Clean-download proof (new directory, after deleting the local `dist`, no local
build artifacts):

```text
35904514cde1afc95656ef9ccb4b85552bf694eae1e85fcdf29985cdef8c0808  Starlight-Hollow-Android-0.1.5-beta.45.apk
e7d08259c0de24bf6e7d4eef75343d0807da117f80de0ed08b49877d907456eb  Starlight-Hollow-Windows-x64.zip
both OK against SHA256SUMS.txt
```

Unpacking the APK and the Windows portable's `app.asar`:

| Measure | APK | Windows asar | Ceiling | APK headroom | Windows headroom |
| --- | ---: | ---: | ---: | ---: | ---: |
| JavaScript | 1,167,342 B | 1,167,347 B | 1,203,200 B | 35,858 B | 35,853 B |
| JavaScript, gzip -9 | 311,736 B | 311,684 B | 316,416 B | 4,680 B | 4,732 B |
| CSS | 35,453 B | 35,453 B | 61,440 B | 25,987 B | 25,987 B |
| CSS, gzip -9 | 8,950 B | 8,950 B | 20,480 B | 11,530 B | 11,530 B |
| Voice clips | 655 | 655 | — | — | — |
| Voice bytes | 8,552,118 B | 8,549,294 B | 8,912,896 B | 360,778 B | 363,602 B |

The shipped JavaScript is slightly different from the local measurement
(1,167,335 B / 312,677 B gzip) because CI and the Windows job bake independent
copies of the voice manifest and package their own hashed asset names; the
shipped asar and APK figures above are authoritative. The local `src/voice-clips.js`
declared 8,551,325 B for its 655 clips, while the two packages total 8,552,118 B
and 8,549,294 B respectively. Both package totals stay under the 8.5 MiB
ceiling; the exact bytes are recorded rather than rounded.

Control comparison, re-downloaded and unpacked the same way:

| Measure | beta.44 APK | beta.45 APK | Delta | beta.44 Windows | beta.45 Windows | Delta |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| JavaScript | 1,145,042 B | 1,167,342 B | +22,300 B | 1,145,040 B | 1,167,347 B | +22,307 B |
| JavaScript gzip | 305,156 B | 311,736 B | +6,580 B | 305,160 B | 311,684 B | +6,524 B |
| CSS | 35,311 B | 35,453 B | +142 B | 35,311 B | 35,453 B | +142 B |
| CSS gzip | 8,908 B | 8,950 B | +42 B | 8,908 B | 8,950 B | +42 B |
| Voice clips | 641 | 655 | +14 | 641 | 655 | +14 |
| Voice bytes | 8,327,589 B | 8,552,118 B | +224,529 B | 8,325,583 B | 8,549,294 B | +223,711 B |

The clip families in both packages are **pip 394, momo 178, creature 45,
narrator 38**; beta.44 was pip 380, momo 178, creature 45, narrator 38, so the
14 new lines are all Pip. Content groups in the shipped manifest include 110
`market-poor`, 77 `call-site`, 43 `phoneme`, 34 `puzzle-wrong`, 29
`station-prompt`, 29 `station-hint`, 21 each `creature-fact`,
`creature-intro` and `number-word`, 19 `puzzle-success`, 18 `puzzle-hint`, 17
each `puzzle-instruction` and `travel-puzzle`, 13 each `secret-hidden` and
`secret-clue`, and 11 `puzzle-round`.

B-14 and preserved code markers are present in **both** bundles with identical
occurrence counts in the single minified JavaScript line: `sky-writer` 1,
`peaks-trace` 1, `The Sky Writer` 4, `trace` 49, `rhythm-glade` 2,
`words-rhythm` 1, `rhythm-flower-head` 1, `The Clapping Glade` 4, `Starberry`
40, `Starlight Hollow` 5, `peaks-bridge` 1, `measure-bridge` 2, `zapShopJar` 2,
`shop-jar` 11, `pay-bowl` 1, `shop-items` 1, `title-screen` 1, `play-btn` 2,
`goal-pips` 2, `chip-sparkles` 2, `chip-discoveries` 1, `chip-tool` 1,
`buildPads` 2, `"pad"` 3, `getGamepads` 6, `hub-lantern-static` 1,
`hub-flag-static` 1 and `hub-treeline-static` 1. Both `index.html` files also carry
the four chip ids `chip-sparkles`, `chip-discoveries`, `chip-tool` and
`chip-goal`. All 14 B-14 clip ids are present in both shipped manifests and both
voice directories.

## Cleanup and next

The temporary `apply-iter55.yml` helper is removed; only `release.yml` and
`append-devlog.yml` remain. The `patches/` directory is gone. `main` is left
with a clean working tree after the docs and exactly one DEVLOG append. The
version commit stayed the branch tip during the build and the publish job's
re-download/verify step was read as `success`. The next backlog task is
**B-18, curriculum coverage** (sets 4–7, sight words, bonds to 20, place value),
the next unresolved family that does not require hardware.

## Standing gaps

- No child playtest; B-07, B-08, B-10, B-13, B-14, B-16 and B-17
  child-comprehension acceptance is unproven. A browser completed B-14, not a
  five-to-seven-year-old.
- No physical Android or Windows run. The APK and portable EXE were unpacked and
  inspected, not launched. Controller and touchscreen paths are code-verified
  and browser-driven only.
- No human listening pass for the 655 clips. The 14 new B-14 lines listed above
  are the newest bytes and need the user's ear first.
- The browser was a virtualised software GPU; draw calls and frame rate on an
  Android phone are still unmeasured.
- Windows packages are unsigned and the APK is debug-signed; SmartScreen and
  sideload warnings remain expected.
