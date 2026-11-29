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

## What the first compile missed

A first sweep produced 400 lines and looked complete. It was not. A second pass
over the source — looking for sentences stored in a variable and spoken later
(`const speech = solved ? '…' : '…'; voice.say(speech)`) — found **76 more
sentences**, including both station retry lines after a third miss and every
zone's arrival line. Those had no content module to enumerate them from, and a
`say('literal')` scan cannot see them.

The fix is a second generated module rather than copied text:
`scripts/voice-extras.mjs` scans `src/` for sentence-like literals the compiled
script does not already speak and writes them to `src/voice-lines.js` as the
`call-site` family with a voice per source area (Pip for gameplay, Momo for the
market and the arbor, the narrator for world feedback). That file **is committed**,
and the coverage test regenerates it in memory and fails if the committed copy no
longer matches the source, so editing a spoken sentence forces a re-collect and a
re-bake instead of silently falling back to the device voice.

The bake also checkpoints now: it writes `src/voice-clips.js` after every clip.
The first attempt lost 45 minutes of CPU to a timeout and re-baked the same lines,
because the manifest was only written at the end.

## Result

- **476 lines** (24 curated + 376 compiled + 76 call-site) across 45 families.
- Four voices: Pip (`af_heart`), the narrator (`am_michael`), Momo (`af_bella`),
  and the creatures (`am_puck`).
- Compiled to Ogg Opus at 24 kbps mono, 24 kHz. The compiled script and the audio
  are both build artifacts: `npm run voice:script` regenerates the script before
  dev, build and test, and `npm run voice:bake` renders the clips.

## The player stays honest

`Voice.say` already prefers a clip and only uses an engine when there is none.
Iteration 37 adds the tests that make that promise checkable:

- `tests/voice-coverage.test.js` recompiles the script from content twice (it must
  be deterministic), compares it with the file `pretest` wrote, and fails if the
  two disagree.
- Every line must resolve from its own text, have a declared voice, and appear
  exactly once.
- Every sentence typed literally into a call site is scanned out of the source
  and must exist in the script.
- Every sentence held in a gameplay variable is re-collected from `src/`; the
  committed data module must match that scan, and every collected sentence must
  resolve to a line.
- With a baked library, **every** line must resolve through the real `Voice`
  object to a clip whose file exists and is not empty.
- `KNOWN_GAPS` names the one family that is not a clip and says why.

## Verified

| Check | Result |
|---|---|
| `npm test` | 138 pass, 0 fail |
| Compiled script freshness | passes (a fresh compile equals the file written by `pretest`) |
| Local bake | **476 clips, 2,177 s of speech (36.3 min), 6,013 kB of Ogg Opus**, ~38 min wall |
| Build and budget | `vite build` passes; 974 kB JS / 264 kB gzip, inside the raised 1,050 kB raw ceiling |
| Published APK and ZIP | verified after publishing: clips present, `SHA256SUMS.txt` matches |

## Not verified here (needs human ears)

- **Nobody has listened to these 476 clips.** Pronunciation of invented names
  (Pip, Momo, Starberry, Leafwhisk), letter-sound stations and numbers must be
  checked by a person. Any wrong-sounding line can be fixed by editing its text
  and re-running the bake — only changed lines are re-baked.
- Windows playback was not exercised on a Windows machine.
- A child has still not played any build.

## Next

B-02 (44 phonemes for blending) and the blending mechanic in the handoff.

## Release 0.1.5-beta.14 — verified from a clean download

**Published:** 29 November 2026, <https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.14>
(prerelease). Workflow run 46249691805: all six jobs green — Decide version,
Tests and web build, Android APK, Windows package, Boot and play smoke test,
Publish prerelease.

**Measured, not assumed.** Both assets were downloaded again from the release
page after publishing and checked against the published `SHA256SUMS.txt`:

| Check | Result |
| --- | --- |
| `sha256sum -c SHA256SUMS.txt` | APK **OK**, Windows ZIP **OK** |
| Android APK size | 10,709,040 B (10.2 MiB) |
| Windows ZIP size | 235,405,179 B (224.5 MiB) |
| Clips in the APK | **476** (`assets/public/voice/*.ogg`) |
| Clips in the Windows app | **476** (inside `resources/app.asar`, `/dist/voice/*.ogg`) |
| Call-site family in both | **76** clips, e.g. `call-site-0545d9ae.ogg`, 21,661 B |

The Windows figure matters most: beta.11's Windows package was published with
**no clips at all**. The cause was `URL.pathname` in `scripts/bake-voice.mjs`,
which is `/D:/…` on Windows and resolved to `D:\D:\…`, so the bake died on its
first clip and — because the bake step is best-effort — the job still packaged
an empty `dist/voice`. Fixed with `fileURLToPath()`, and the Windows job now
fails loudly if the `dist` it is about to pack carries fewer than 400 clips.

Families observed in the shipped APK: `market-poor` 110, `call-site` 76,
`station-prompt` 29, `station-hint` 29, `creature-intro` 21, `creature-fact` 21
(45 families in total; 476 lines = 24 curated + 376 compiled + 76 call-site).

**The CI bake stayed best-effort on purpose**: the "Bake the voice library"
step still has `continue-on-error: true` so a flaky model download cannot hide
the rest of the pipeline. The gate that keeps this honest is a separate,
hard-failing audit step that recompiles the script, proves every call-site
sentence resolves to a line, and runs the full suite (138 tests) — it ran on
this run, in the "Tests and web build" job, and the smoke job reported the clip
count in the bundle.

**Known gap, unchanged:** nobody has listened to these 476 clips. Pronunciation
of invented names (Pip, Momo, Starberry, Leafwhisk), the letter sounds in the
grove and the number stations is unverified by ear.

**Next task: B-11, the blending mechanic.** M2 voice coverage is now complete
enough to build on; blending starts with the B-02 phoneme clips, because
blending a word out of sounds needs real isolated sounds, not synthesised words.
