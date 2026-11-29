# Iteration 40 — The Hollow Word Tree: a second blending gate

Date: 29 November 2026. Release: **v0.1.5-beta.21**.

## Why this iteration

The Sound Arch (B-11) taught blending with a stone arch that lifts a shelf.
HANDOFF named the next task: a second blending gate for the word **cat**. The
point was never a second copy of the arch; it was a second place where a child
who cannot read hears three sounds, rebuilds them in order, and watches the
world answer.

## What a child does

A hollow old tree stands in the words wood with three bark-glass panes above its
door and the sounds it is holding. Pip gives the objective once — “kuh… ah…
tuh. Three sounds make cat!” — and the station then speaks the three sounds in
order after the sentence, so the target is heard twice: as instruction, then as
demonstration.

Each stone a child zaps speaks its own sound. The right next sound lights one
pane and paints its letter (C, A, T) into the glass, and stays lit. A wrong
stone says its own sound and Pip repeats “kuh… ah… tuh” with the next one
named; a second miss dims the extra stone. Nothing ever takes a lit pane back.

When the third pane lights, the word is spoken whole — “kuh… ah… tuh… cat!” —
the door creaks inward, the hollow fills with warm light, and fireflies rise out
of it. The reward is a place the child can walk into, not a counter or a card.

## Why it is not the arch again

| | Sound Arch (`grove-sounds`) | Hollow Word Tree (`words-cat`) |
|---|---|---|
| World | Letterleaf Grove | the words wood |
| Silhouette | stone arch on a plinth, open air | a tree with roots and a crown |
| Presentation | three empty sockets banded on the lintel | three panes in bark above a door |
| Progress | sockets fill, deck lamps brighten | panes light one letter at a time |
| Completion | deck rises 5.5 m and a shelf becomes walkable overhead | door swings in and a lit hollow opens at ground level |
| Sounds | sss, uhh, nnn → sun | kuh, ah, tuh → cat |

They share the blending engine — the same `blend` kind, phoneme pack, stone
aiming, progression and save handling — and nothing else. The mechanism is
selected by `def.mechanism === 'hollow-tree'`, so the arch code is untouched.

## Educational accuracy

- `cat` is the CVC bank entry `{ sounds: ['c', 'a', 't'] }`, so the sequence is
  the word’s own sounds in order; each is the existing 44-sound pack entry
  (c → “kuh”, a → “ah”, t → “tuh”), not a re-recording.
- The assembly spoken on success is the same three clips joined in order; no
  flair sound was inserted into the word.
- The panes show the written letters while the sounds are heard, so the child
  sees that three sounds spell one word — the relationship the arch teaches, in
  a second context.
- The distractor is `distractorFor('cat')` (p), which is not a sound in the word,
  so narrowing can never remove something still needed. A wrong stone never
  regresses the gate; a solved gate stays solved through saves.

## Voice

The gate adds six shipped clips (instruction, hint, success, two wrong-take
lines, travel). Shipped library after this build: 9 puzzle-instruction, 9
puzzle-hint, 9 puzzle-success, 18 puzzle-wrong, 9 travel-puzzle. The word’s
phoneme clips and `blend-word-cat` were already in the 552, so those counts are
unchanged. The bake is best-effort; the audit step compiles both scripts and the
coverage test fails the release if any sentence lacks a clip or any clip lacks a
line.

## Measured release

- Run **46271582268**, six of six jobs green, published
  [v0.1.5-beta.21](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.21).
- Clean downloads, `sha256sum -c SHA256SUMS.txt`: both **OK**.
- APK 11,368,919 B; Windows ZIP 236,551,150 B; portable exe 118,197,952 B;
  asar 20,294,009 B.
- **558 clips in the APK and 558 in the asar**, voice library 6,777,315 B:
  43 phoneme, 10 blend-word (cat = `blend-word-9d989e8d.ogg`, 2,776 B),
  76 call-site, 11 number-word, 9 puzzle-instruction, 9 puzzle-hint,
  9 puzzle-success, 18 puzzle-wrong, 9 travel-puzzle, 29 station-prompt.
- 152 tests, build green, 945.9 kB JS / 256.9 kB gzip (budget 1,050/300).

## Still open

- Nobody has listened to any clip. The new cat gate lines and the word *cat* are
  the newest unverified audio.
- No hardware playtest; the door swing and fireflies have not been watched on a
  phone or a TV.
- Next task: **B-12 growth — skip counting by twos** in the falls, then a
  group-of-five crossing and B-08/B-09 HUD and pad art.
