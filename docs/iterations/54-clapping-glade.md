# Iteration 54 — The Clapping Glade (B-13)

Released as **0.1.5-beta.44** on 30 November 2026:
[release](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.44),
[run 46487274153](https://github.com/kidseib/starlight-hollow/actions/runs/46487274153).
All six jobs — including **Publish prerelease** — were read individually and
finished `success`. The version commit is
`2a8ac8d3d9f79008788714e0ecff17da6bdc1b37`; the feature commit is
`f1c125cae1b0f61acfd9f056cdfa72995b2663da`.

## What B-13 is

The Clapping Glade is a real world puzzle in Storysong Glade. Pip names a word
and plays one beat for every part of it on three painted drums. The child copies
the beats in order. The first word is **Starberry** (three parts:
`clap, clap, stomp`); the second is **Starlight Hollow** (four parts:
`stomp, clap, tap, clap`). The second rhythm is only offered once the first is
copied, so the child measures three before four.

Every drum has a painted face — a hand, a boot, a tapping finger — and the beat
ribbon lights one carved tile at a time. Nothing asks the child to read. The
shared aim-and-zap path is unchanged: mouse, tap, arrows plus Enter/Space, and
controller d-pad/stick plus A/RT all fire the same `aimPuzzle` target.

The rules are deliberately forgiving:

- A wrong drum plays its own sound, speaks a short correction, and never clears a
  beat already copied or takes a sparkle.
- Tapping during the demonstration is ignored, not counted as a miss. The demo
  lock is cleared when the last demonstrated beat has sounded.
- Walking away and returning preserves the flat progress count, including a
  partly copied second rhythm.
- Three misses narrow the choices through the existing shared puzzle difficulty
  path; they do not shuffle a row the child is already building.
- The completed glade opens its painted flowers and lights its arch lanterns.
  The stars and lantern motes stay as the world-state reward.

Implementation: `src/game/rhythm.js` owns the rounds, drums, flat sequence and
window rules; `words-rhythm` in `src/game/worldPuzzles.js` carries the copy;
`_demoRhythm` and `_answerRhythm` in `src/game/game.js` drive the shared
aim/demo/progress path; `buildRhythmGlade` in `src/world/puzzleArt.js` builds
the bandstand, ribbon, drums and flower heads; the painted beat glyphs are in
`src/world/textures.js`; `rhythmBeat` in `src/engine/audio.js` is the three-
sound kit. The flower heads are merged with `mergeStatic` under the
`rhythm-flower-head` tag. Six new tests in `tests/rhythm-glade.test.js` cover the
two-round structure, the three distinct drums, the second-call gate, whole-
sentence voice lines, retained progress after wrong drums/walking/second round,
and the wiring into the aim path, demo, SFX and world art.

## Voice

The eight new utterances come from `src/game/worldPuzzles.js` and the round
lines in `src/game/rhythm.js`; `scripts/voice-script.mjs` picked them up with
ordinary hashed ids and `bake-voice.mjs` baked them through the same bundled
Kokoro pipeline. No runtime TTS, paid service or network voice is used. The
shipped library is **641 clips** in both packages, up from 633; exactly eight
were added and none were removed:

- `puzzle-instruction-cd1f67cb.ogg`
- `puzzle-hint-dfc59abc.ogg`
- `puzzle-success-9336e503.ogg`
- `puzzle-wrong-aca54ba5.ogg`
- `puzzle-wrong-165e936d.ogg`
- `puzzle-round-4ddd03aa.ogg` — “Listen: Starberry. Three parts, three beats. Copy the beats.”
- `puzzle-round-cde394ac.ogg` — “That was Starberry! Listen: Starlight Hollow. Four parts, four beats. Copy them.”
- `travel-puzzle-a174386c.ogg`

Each sentence is one clip, so a slow tap cannot cut a sentence in half. The
round calls name the word and count its parts; the success line repeats that
Starberry has three parts and Starlight Hollow has four. No fraction is spoken.
**Nobody has listened to these eight clips.** Pronunciation, pacing and the
pronunciation of “Starberry” remain for the user's ear; a clean-download count
proves presence, not heard quality.

## Browser playtest

A production build was played in Chromium at 1280×720 and then at **390×844**.
The title's Play button was clicked through the real DOM; the session then used
the real aim-and-E path for every drum. (The camera was placed in Storysong
Glade with the game's travel helper rather than walking the whole hub; hub
navigation itself was not re-driven in this pass.)

Observed:

- A deliberate wrong drum registered a miss, spoke the correction, and kept the
  first copied beats. The first round then completed normally.
- A wrong second-round beat followed by walking away and back preserved progress
  at 3 of 7; the second round completed and `words-rhythm` entered
  `solvedPuzzles`.
- The completed glade opened its flowers and lit its lanterns.
- The four chips were present: `chip-sparkles`, `chip-discoveries`, `chip-tool`,
  `chip-goal`. There was never a fifth.
- The goal chip reported `goalFits: true` at 390×844; the bubble measured
  504–826 px in an 844 px viewport, with no clipping and no overlap. The
  document did not scroll horizontally.
- After starting play, `document.activeElement` was `BODY`; the hidden Play
  button no longer held focus.
- The console showed only the browser's WebGL `ReadPixels` performance warnings;
  no game exception was logged.
- **Found while playing before release:** the second rhythm's caption could still
  show the previous miss while the new call was being prepared. The next round's
  line is now named immediately when the first row completes. The fix was
  observed in the retest. The narrow-phone goal wrap was also found in this
  session and fixed before release.

Frame measurements from the same session at 1280×720: title **761** draw calls
(median; peak 761), play **757** (median; peak 757), i.e. **139** and **143**
below the unchanged 900-call budget. These are browser numbers on a
virtualised desktop GPU; they are not phone performance and not the CI smoke
gate's post-batching ~95 calls.

## Tests, budget and package contents

`npm test` on the release tree: **231 tests, 231 pass, 0 fail**. The previous
suite was 222; the six B-13 tests and three retry tests (see below) are the new
coverage.

Clean-download proof (fresh directory, no local build artifacts):

```text
bb251540b029eeb31eb6da495914a2b4b622818dcc77b56bbc6eb3b549f97e95  Starlight-Hollow-Android-0.1.5-beta.44.apk
9f88577f6c47759c7c14a68a783b008bc72439cc6471b46b2e6c48742fd83e4d  Starlight-Hollow-Windows-x64.zip
both OK against SHA256SUMS.txt
```

Unpacking the APK and the Windows portable's `app.asar`:

| Measure | APK | Windows asar |
| --- | ---: | ---: |
| JavaScript | 1,145,042 B | 1,145,040 B |
| JavaScript, gzip -9 | 305,156 B | 305,160 B |
| CSS | 35,311 B | 35,311 B |
| CSS, gzip -9 | 8,908 B | 8,908 B |
| Voice clips | 641 | 641 |
| Voice bytes | 8,327,589 B | 8,325,583 B |

Ceilings are unchanged: **1,152,000 B raw** (1,125 KiB) and **307,200 B gzip**
(300 KiB). Headroom is **6,958 B raw** and **2,044 B gzip** in the APK
(6,960 B / 2,040 B in the Windows asar). Against the beta.43 control measured
the same way, the APK grew **+13,884 B raw / +4,019 B gzip** and gained **eight
clips**; beta.43 shipped 1,131,158 B raw / 301,137 B gzip and 633 clips.

B-13 and preserved code markers are present in both bundles with the same grep
counts (1 means present on the bundle's single minified line): `rhythm-glade`
2, `words-rhythm` 1, `rhythm-flower-head` 1, `The Clapping Glade` 1,
`Starberry` 3, `Starlight Hollow` 1, `peaks-bridge` 1, `measure-bridge` 2,
`zapShopJar` 1, `shop-jar` 1, `pay-bowl` 1, `shop-items` 1, `title-screen` 1,
`play-btn` 1, `goal-pips` 1, `chip-sparkles` 1, `chip-discoveries` 1,
`chip-tool` 1, `getGamepads` 2 and `hub-lantern-static` 1. The two B-13 round
clips and all five B-13 puzzle clips are in the 641-file voice directory.

## Release pipeline hardening

The beta.43 publish job created the release, uploaded all assets, then failed its
own post-upload `gh release download` with a CDN
`stream error: stream ID 3; PROTOCOL_ERROR`. The check now lives in
`scripts/verify-release.sh` and is called from the publish job with
`RELEASE_VERIFY_ATTEMPTS=4` and `RELEASE_VERIFY_DELAY_SECONDS=5`.

For each attempt the script removes the verification directory, downloads from
the published release, and runs `sha256sum -c SHA256SUMS.txt`. It retries at
most four times with 5 s, 10 s and 15 s linear backoff, then exits non-zero. A
missing asset or a bad checksum is not hidden: it is re-downloaded and checked
on every attempt and still fails loudly at the end. `tests/release-verify.test.js`
proves the three paths by substituting a fake `gh`: two transient stream errors
then success on attempt 3; a permanently failing download fails after exactly
three bounded attempts; a bad checksum fails after exactly three. The beta.44
publish job's step 8 was read as `success`. No transient failure occurred in
this run, so the retry itself was not observed in production; the tested failure
paths are the evidence for the behaviour.

## Cleanup and next

`apply-iter54fix.yml` is removed; only `release.yml` and `append-devlog.yml`
remain. The temporary `patches/` directory is gone. `main` is left clean after
the docs and DEVLOG commits. The next backlog task is **B-14, air-trace letter formation**:
the next unresolved playable family that needs no hardware. Child acceptance for
B-13, as for B-17, B-16, B-10, B-08 and B-07, still needs a child session; no
Android or Windows hardware was available, and no human has heard any clip.

## Standing gaps

- No child playtest; B-07, B-08, B-10, B-16, B-17 and B-13 child-comprehension
  acceptance is unproven.
- No physical Android or Windows run. Controller and touchscreen paths are
  code-verified and browser-driven only.
- No human listening pass for the 641 clips; the eight new B-13 lines listed
  above are the newest bytes and need the user's ear.
- The browser was a virtualised desktop GPU; draw calls on an Android phone are
  still unmeasured.
