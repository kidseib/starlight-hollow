# Iteration 38 — The Sound Arch: blending changes the world

**Shipped in [0.1.5-beta.15](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.15)**
(prerelease, Windows ZIP + Android APK + `SHA256SUMS.txt`). Workflow run
46255467504: all six jobs green.

## The problem this iteration answered

Every world gate so far asked a child to *choose* (read the word, count the
lilies, match the call, finish the pattern). B-11 asks for the first mechanic
where a child *builds* something out of what they know, and B-02 says the sounds
to build with must be real recorded phonemes — not letter names, not runtime
TTS. `/sss/` teaches a child to read; "ess" teaches them the alphabet.

## What a child does at the Sound Arch

In Letterleaf Grove, past the bramble, a stone arch stands with **three empty
sockets**. Four sound stones sit in front of it, each carrying one letter.

1. Pip explains it once, in words: *"Listen: sss… uhh… nnn. Three sounds! Zap the
   stones in that order and the arch will paint the word for you."*
2. After the sentence finishes, the arch demonstrates: it says `/s/`, `/u/`, `/n/`
   in order, one clip at a time, waiting on `voice.busy` so the demonstration
   never talks over the instruction.
3. The child zaps stones. A correct sound fills the next socket with its letter
   and **speaks that phoneme** — the word is audible as it is built. A wrong
   stone says its own sound first, then Pip gives a hint; progress is never lost,
   and after repeated misses the distractor stone lies down instead of the game
   repeating itself.
4. When the third socket fills, the arch lights and lifts a sky shelf that was
   out of reach: the place changes, not just a score.

No reading is required to play: the instruction is spoken, the demonstration is
spoken, every stone answers with its own sound, and the sockets show progress
visually. The same aim-and-press input drives keyboard, mouse, controller and
touch, because the gate uses the existing world-puzzle path.

## What changed

- `src/game/phonics.js` (new): the **44 sounds** in teaching order, each with an
  id, its letters and the spelling that is *said* (`sss`, `mmm`, `ay`), plus a
  ten-word CVC bank (`sun cat map dog pig hen bug net ram fox`) and the pure
  blending rules (`blendStep`, `blendIsNext`, `blendComplete`, `distractorFor`).
- `src/game/worldPuzzles.js`: a seventh world gate, `grove-sounds`, of a new
  kind `blend`, with its spoken instruction, hint, success and retry lines; the
  arch's `sequence` is the word's sounds, so the shared step machinery (progress
  never resets, narrowing never hides a needed stone) applies unchanged.
- `src/game/game.js`: blending audio — the demonstration after the instruction,
  the phoneme spoken on each correct stone, and the tapped sound on a wrong one.
- `src/world/puzzleArt.js`: the arch reuses the pattern lift's skeleton (an arch
  of sockets that fill as each step is earned), so there is one drawing of an
  arch in the game, not two.
- `scripts/voice-script.mjs`: the `phoneme` and `blend-word` families, baked with
  `force` because a sound is shorter than a sentence and would fail the
  sentence filter.
- `tests/blending.test.js` (new, 6 tests): pack completeness, every sound and
  word resolves to a line, word-bank integrity, forward-only progress, the arch
  is a real gate (sequence = word sounds, one distractor, a shelf to lift,
  speaking lines), and narrowing safety.

## Measured, from clean downloads

Local build artifacts were deleted first (`dist/`, `public/voice/`,
`src/spoken-lines.js`), then both assets were downloaded again from the release
and checked against the published `SHA256SUMS.txt`.

| Check | Result |
| --- | --- |
| `sha256sum -c SHA256SUMS.txt` | APK **OK**, Windows ZIP **OK** |
| Android APK | 11,045,402 B |
| Windows ZIP | 236,006,847 B (Portable exe 117,925,792 B, asar 19,986,863 B) |
| Clips in the APK | **535** |
| Clips in the Windows app | **535** |
| New `phoneme-*` clips | **43** in the APK and **43** in the Windows asar |
| New `blend-word-*` clips | **10** in both |
| Existing `call-site-*` clips | **76** in both (unchanged) |
| Voice library | 6,454,264 B (6.16 MB) across 535 clips |
| Families (APK) | market-poor 110, call-site 76, phoneme 43, station-hint 29, station-prompt 29, blend-word 10, creature-fact 21, creature-intro 21, … 47 families |
| Sample new clips | `phoneme-085908f6.ogg` 2,850 B, `blend-word-22fa6121.ogg` 2,974 B |

The 44-sound pack compiles to 43 clips because `/c/` and `/k/` are the same
sound: one clip, two letters, resolved by text so both stones speak it.

## Tests and budget on the pushed tree

- `npm test`: **144 passing, 0 failing** (138 before this iteration).
- `vite build`: passes. Budget: **937.8 kB JS / 254.7 kB gzip** against the
  1,050 kB ceiling, CSS 18.2 kB.
- `node scripts/voice-script.mjs`: **535 lines** (24 curated + 376 compiled + 76
  call-site + 44 phoneme + 10 blend-word + 5 blend-gate lines).
- The coverage gate is unchanged and now covers the new families: any call-site
  sentence without a line fails the build, the compiled script must be fresh,
  and the CI audit step runs both compilers before the 144 tests.

## Known gaps (honest)

- **Nobody has listened to these clips.** The phoneme approximations are the most
  delicate audio in the game: `/sss/`, `/mmm/`, `/ah/` and the stops (`puh`,
  `tuh`, `kuh`) are written the way they are said and synthesised by Kokoro, and
  a phoneme that sounds like a letter name or a word would teach the wrong
  thing. This needs the human listening pass, on the sounds first.
- Only one blending gate exists so far, for one word (`sun`). The pack and bank
  are ready for more gates; adding them is content, not engine work.
- No physical playtest, no child has played this gate; the art reuses the
  pattern lift, so nobody has seen the sockets fill on real hardware.
- Controller and touch paths are the same code as the other gates and remain
  untested on hardware.

## Next task

**B-12, the number-crossing family** — the next mechanic built on this pattern
(a stepping-stone crossing whose stones rise by counting), with its spoken
lines baked into the same pipeline. B-02's pack can grow from 44 sounds to the
full phonics scope as more blending gates are added.
