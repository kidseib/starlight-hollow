# Iteration 39 — The Counting Steps (B-12)

**Released: [0.1.5-beta.20](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.20)**, 29 November 2026.
Workflow run 46269196327: **six of six jobs green** (decide version, Android APK,
tests and web build, Windows package, boot and smoke test, publish prerelease).

The backlog asked for a number-crossing family as the counting counterpart of the
Sound Arch, and B-12 is the first build-it numbers mechanic. The foundation —
engine, progression, saves, the 44-phoneme pack and the baked voice pipeline —
is untouched.

## What a child does

A brook at Tallybrook Falls has five stones asleep under the water. Pip says the
instruction once: *"Five stones are sleeping under the water. Count with me and
zap the number stones in order: one, two, three, four, five. Each one you get
right rises up for you to step on."*

- **Objective without reading.** Pip speaks it, then the station demonstrates
  itself: after the sentence ends (`voice.busy` is awaited, so nothing talks over
  the explanation) it counts one to five aloud.
- **Counting, not choosing.** Only the next number is accepted. A wrong number
  speaks its own name and then Pip hints; progress never moves backwards, and
  nothing the child has already earned is taken away.
- **Narrowing.** After repeated misses the extra stone lies down, never the
  number the crossing still needs.
- **The world changes.** Each correct number raises the next stone out of the
  water; the risen stones are solid ground (`surfaceAt`) so the path the child
  counted is the path the child can walk. Finishing raises the last stone, lights
  the lantern and the crossing stays open.
- **Every input works.** The station uses the shared aim-and-press path, so
  keyboard, mouse, controller and touch are the same interaction.

## Files

- `src/game/numbers.js` (new): the number words `zero`…`ten`, counting order,
  the never-in-the-crossing distractor, and `isNextCount` — the rule that only
  the next count advances the gate.
- `src/game/worldPuzzles.js`: the `falls-steps` gate (kind `crossing`, zone
  `falls`), plus `PUZZLE_KINDS` and the skill name "counting in order".
- `src/world/puzzleArt.js`: `crossing` builds the existing count-crossing brook,
  which gains `applyStep(count)` (progressive rise) and `surfaceAt` (only risen
  stones are walkable).
- `src/game/game.js`: number words on correct taps, the tapped number on a wrong
  tap, and the counting demonstration after the instruction.
- `scripts/voice-script.mjs`: a `number-word` family baked for every count.
- `tests/number-crossing.test.js` (new, five tests) and `tests/worldPuzzles.test.js`
  (eight challenges, the falls holds two).

## Audio

The crossing's instruction, hint, success and wrong lines are compiled by the
same pipeline as every other gate; the travel line (*"Follow Pip to The Counting
Steps…"*) is generated too. New clips: 11 number words + 4 gate lines + the
travel line. Total library **552 clips** (from 535).

## The regression this iteration exposed

The first two builds failed the **Bundle budget** (1,050 kB JS ceiling). The
cause was real and worth fixing properly: the baked clip manifest shipped each
clip's full sentence (`text`) inside the JavaScript, duplicating the spoken script
— about 50 kB at 552 clips. Two compounding problems made it worse:

1. The voice-clip cache key did not include `scripts/bake-voice.mjs`, so a cache
   hit restored an old-format manifest even after the generator changed.
2. `bake-voice.mjs` only wrote the manifest when it actually baked, so a cache
   hit never rewrote it.

Fixed at the source, not by raising the ceiling: the manifest no longer carries
`text`, it is written compact, shipped entries are built explicitly (so cached
objects cannot smuggle the old field back), and the manifest is rewritten even
when every clip is current. The two tests that used `clip.text` to prove a clip
matches its sentence now compare `clip.hash`, which proves the same thing in 12
bytes instead of a whole sentence. Budget after the fix: **941.6 kB JS /
255.8 kB gzip**, 18.2 kB CSS.

## Proved from clean downloads

Local `dist/`, `public/voice/` and `src/spoken-lines.js` were deleted, then both
assets were downloaded again from the release:

| Check | Observed |
|---|---|
| `sha256sum -c SHA256SUMS.txt` | APK **OK**, Windows ZIP **OK** |
| Android APK | 11,222,733 B, **552 clips** |
| Windows portable exe / asar | 118,062,484 B / 20,144,322 B, **552 clips** |
| `number-word-*` | **11 in the APK and 11 in the asar** (`zero` 3,400 B … `ten` 3,113 B) |
| `phoneme-*` | 43 in both |
| `blend-word-*` | 10 in both |
| `call-site-*` | 76 in both |
| `puzzle-instruction-*` / `puzzle-hint-*` / `puzzle-success-*` | 8 / 8 / 8 in both |
| Crossing's own lines | instruction 33,405 B, success 19,631 B, wrong 13,484 B, travel 40,176 B — all present in both |
| Voice library | 6,634,577 B inside the asar |
| Tests on the pushed tree | **149 pass, 0 fail** |

## Open, honestly

- **Nobody has listened to these clips.** The eleven number words are the newest
  unverified audio: "three" and "zero" are the ones to check first, and the
  invented names (Pip, Momo, Starberry, Leafwhisk) and letter sounds remain
  unheard too.
- One crossing exists. The pack is ready for more (different counts, skip
  counting, groups), but only one gate uses it.
- No physical playtest; controller and touch are still unverified on hardware.
- `v0.1.5-beta.11`'s voiceless Windows package is still published and untouched,
  awaiting the user's decision.

## Next

**B-02 growth: a second blending gate** (word `cat`) built from the existing
44-sound pack and CVC bank — content, not engine — followed by B-08/B-09 (HUD and
pad art).
