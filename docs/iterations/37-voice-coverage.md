# Iteration 37 — every spoken line, baked

Date: 29 November 2026 · Build: 0.1.5-beta.10

## The goal

Iteration 36 proved the pipeline but baked 24 hand-written lines. Everything else
— the sign questions a child hears most, puzzle instructions, gift chatter, the
market, secrets, creature facts — still came out of the device's text-to-speech.
That is the gap between "has voice acting" and "is voiced".

## What the inventory found

The spoken surface is not in `src/dialogue.js`. It is in the content modules, and
much of it is composed at the call site:

| Family | Where it lives | How it becomes a clip |
|---|---|---|
| Sign prompts, hints, signs | `content.js` `ZONES[].stations[]` | one clip per field |
| Puzzle instruction / hint / success / wrong | `worldPuzzles.js` + `successLine()` / `wrongLine()` | one clip per field and per retry variant |
| Praise, encouragement, Pip's lines, greetings | `content.js` arrays | one clip per line |
| Secret reveals, clues, gate teaching | `secrets.js`, `hollow.js` | one clip per field |
| Creature facts and intros | `content.js` `creatures[]` | `fact`, plus the composed `This is a <species>. <fact>` |
| Market items and refusals | `shop.js` | item line, composed `name. blurb.`, `name is already yours!` |
| Sparkle shortfall | `game.js` `buyItem` + `shop.js` prices | one clip per shortfall, 1 to the priciest gift (110) |
| Star shards, ornaments, hanging | `workshop.js` | shard line, place line, composed "you need the X shard… on Y" |
| Gifts, arbor, moon | `gifts.js` (`GIFT_LINES`, `ARBOR_LINES`, `moonPhase`) | one clip per stage and phase |
| Gathering chatter, stone facts | `curios.js` (`CURIO_LINES`, `stoneFact`) | one clip per type |
| Travel guidance | `game.js` `speakObjective` | one clip per zone arch and per puzzle |
| Hand-typed call-site sentences | `game.js`, `station.js`, `hud.js`, `main.js` | found by scanning the source, then registered |

Two decisions shaped it:

1. **Compile, do not hand-write.** `scripts/voice-script.mjs` imports the real
   content modules, walks the spoken fields, calls the same `successLine()` /
   `wrongLine()` / `moonPhase()` helpers the game calls, and emits
   `src/spoken-lines.js`. When someone edits a sign, the compile changes and the
   coverage test fails until the library is re-baked. Nobody maintains a second
   copy of the script by hand.
2. **Bank the numbers, do not paraphrase.** The sparkle shortfall was the only
   genuinely dynamic number a child could hear. Rather than change what Momo says,
   the compiler reads the shop's own prices and bakes one clip per shortfall from
   1 to the priciest gift (110), so a child always hears the real count — and the
   range follows the prices automatically when an item's price changes.

## Result

- **400 lines** (24 curated + 376 compiled) across 44 families.
- Four voices: Pip (`af_heart`), the narrator (`am_michael`), Momo (`af_bella`),
  and the creatures (`am_puck`).
- **1,898 s of speech in 5,252 kB** of Ogg Opus (24 kbps mono, 24 kHz), for about
  20 seconds of CPU per clip on this machine.
- The compiled script and the audio are both build artifacts: `npm run voice:script`
  regenerates the script before dev, build and test, and `npm run voice:bake`
  renders the clips. Neither is committed; `src/voice-clips.js` stays a placeholder.

## The player stays honest

`Voice.say` already prefers a clip and only uses an engine when there is none.
Iteration 37 adds the test that makes that promise checkable:

- `tests/voice-coverage.test.js` recompiles the script from content twice (it must
  be deterministic), compares it with the file `pretest` wrote, and fails if the
  two disagree.
- Every line must resolve from its own text, have a declared voice, and appear
  exactly once.
- Every sentence typed literally into a call site is scanned out of the source
  and must exist in the script.
- With a baked library, **every** line must resolve through the real `Voice`
  object to a clip whose file exists and is not empty.
- `KNOWN_GAPS` names the speech that is not a clip and says why. Today it holds
  one entry — a child's own name, which the game never says.

## Where the pieces live

- `scripts/voice-script.mjs` — the compile (content → `src/spoken-lines.js`).
- `src/dialogue.js` — the 24 hand-authored lines, the voice table, and
  `LINES = [...CURATED, ...SPOKEN]`.
- `scripts/bake-voice.mjs` — Kokoro → Ogg Opus, hash-keyed so only changed lines
  re-bake; `--check` fails when the library is stale.
- `tests/voice-coverage.test.js` — the gate described above.
- `.github/workflows/release.yml` — compiles, then bakes, then builds, on every
  platform with a clip cache keyed on the content modules.

## Verified

| Check | Result |
|---|---|
| `npm test` | 137 pass, 0 fail, against the baked library |
| Coverage gate | every one of the 400 lines resolves through `Voice` to a non-empty file |
| Local bake | 400 clips, 1,898 s of speech, 5,252 kB, `--check` clean |
| `npm run build` + budget | pass (JS 1,005 kB raw / 269 kB gzip, ceiling raised to 1,050 kB) |
| Push integrity | the pushed generator reproduces the baked texts byte for byte |

## Not verified here (needs human ears)

- **Nobody has listened to these 400 clips.** Pronunciation of invented names
  (Pip, Momo, Starberry, Leafwhisk), letter-sound stations and numbers must be
  checked by a person. Any wrong-sounding line can be fixed by editing its text
  and re-running the bake — the pipeline re-bakes only what changed.
- Windows playback was not exercised on a Windows machine.
- A child has still not played any build.

## Open follow-ups found while doing this

- `docs/PERFORMANCE.md` documents the bundle ceiling; it moved to 1,050 kB with
  this iteration, in the same commit as `scripts/check-budget.mjs`.
- The letter-sound stations still speak *words* (`moss`), not phonemes. B-02 is
  the remaining hole in "fully voiced" and the prerequisite for blending.

## Next

B-02 (44 phonemes for blending) and then the blending mechanic in the handoff.
