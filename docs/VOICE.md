# Voice system specification

Status: design accepted (`docs/ADR-002-voice.md`); implementation planned for M2. The `34,240` that was spliced into this line is the byte size of the `meadow-return-lit` clip, and the three captions spliced here are that clip and its two neighbours in the 11.22 table below.
This file is the contract between content, the bake pipeline and the runtime.

## Principles

1. **A line that has no audio is a build failure.** Never a silent moment.
2. **Speech is authored, not synthesised at play time.** Same words, same warmth,
   every device, every launch.
3. **One channel.** Speech never overlaps itself; a new line interrupts or queues
   according to an explicit policy.
4. **Text mirrors speech, never replaces it.** Captions exist for adults and for
   accessibility, not as the instruction channel.
5. **Phonics is recorded, not spelled.** Letter *sounds* are phoneme assets.

## Content model

```js
// src/dialogue.js (new)
export const LINES = {
  'pip.intro': { speaker: 'pip', text: 'Hi there! I am Pip...', tags: ['intro'] },
  'station.grove.b.prompt': { speaker: 'pip', text: 'Which letter starts the word... ball?' },
  'momo.gift.tooFew': { speaker: 'momo', text: 'You need {missing} more sparkles for that.' },
  'phoneme.b': { speaker: 'phonics', text: '/b/', phoneme: true },
};
```

Rules:

- IDs are `area.subject.detail`, lowercase, stable forever; renaming one is a
  content migration, not a refactor.
- `{name}` placeholders are filled from a whitelist of runtime values (numbers,
  item names). Each combination needs either its own recorded line or a
  pre-rendered number bank (`number.0` … `number.20`, `number.tens`).
- Legacy strings in `src/content.js` keep working during migration: the loader
  maps existing prompt/hint fields to generated ids.

## Build pipeline

```
npm run voice:build
  → reads src/dialogue.js (and legacy content strings)
  → renders missing lines into public/voice/<id>__<speaker>.<ext>
  → writes public/voice/manifest.json
  → fails on: missing line, empty text, duplicate id, > 12 s duration
```

Manifest entry:

```json
{
  "id": "pip.intro",
  "speaker": "pip",
  "file": "pip.intro__pip.opus",
  "duration": 6.4,
  "bytes": 41234,
  "textHash": "sha256:…",
  "phonemes": null
}
```

`textHash` is the guard against drift: changing the words without re-baking is
caught by a test, not by a child hearing the old sentence.

## Runtime rules

- `Voice.say(id | text, { interrupt, priority, onEnd })`.
- One active line. `interrupt: true` stops the current line and starts the new
  one; `interrupt: false` queues behind it.
- Priorities: `hint` < `feedback` < `objective` < `story`. A higher priority may
  interrupt a lower one; never the reverse.
- `audio.setSpeechActive(true/false)` on start/end so music ducks to 0.055 and
  returns to the zone level within 0.35 s.
- Every line is replayable: the goal speaker, the bubble replay button and `R`
  all resolve to the same clip.
- Preload per zone on arrival; a line that has not loaded waits for its buffer
  rather than skipping.
- Captions always mirror the clip, with the same words, including punctuation.

## The ledge line (note 112)

`secret-ledge-4b7e2a19` (af_sky, 1.05): "Up on the ledge! A warm stone was
waiting there for you." It is the found line for `falls-ledge-stone` in the
Falls, baked and listed in `godot/ASSET_CREDITS.md`, preloaded at boot with the
rest of the manifest. It is heard only from the top of the shelf.

## Assets

- Format: Opus in Ogg for Windows/web, AAC/M4A for Android where Opus is
  unreliable on old WebViews. Ship both only if measurement demands it.
- Target: 48 kbps mono, 24 kHz, normalised to −16 LUFS with a true-peak ceiling
  of −1 dBTP.
- Budget: ≤ 9 MB total for the base game; per-zone folders so a zone can be
  lazy-loaded if the budget is exceeded.

## Acceptance tests

1. Every id in `LINES` has a manifest entry and a file (unit test, CI gate).
2. Changing a line's text without re-baking fails the same test.
3. On a device with **zero** TTS voices installed, a full sign solves with audio.
4. Two lines triggered in the same frame produce one voice, not two.
5. Interrupting a line mid-word leaves no stuck `speechActive` state (music
   returns).
6. The phonics panel listens to all 44 phonemes and signs off.

## Migration plan (M2)

1. Add `src/dialogue.js` with the 40 highest-value lines (intro, goal, praise,
   encouragement, gate teaching, first-sign prompts).
2. Build the bake script and the manifest test.
3. Switch `Voice.say` to the player; keep TTS behind a feature flag.
4. Move `content.js` prompts to ids zone by zone, keeping text as the caption.
5. Delete the flag once coverage is 100%.

## Godot library bake (native track)

`godot/assets/adventure_voice/` is baked by `scripts/bake-godot-voice.mjs`.
Setup is intentionally outside the project's shipped assets:

```bash
# portable Node in .toolchain/, then
cd .toolchain/voice && npm init -y && ONNXRUNTIME_NODE_INSTALL_CUDA=skip \
  npm install kokoro-js@1.2.1 @ffmpeg-installer/ffmpeg
node scripts/bake-godot-voice.mjs           # missing/changed only
node scripts/bake-godot-voice.mjs --check   # CI gate
```

Rules learned the hard way:

- Encode **Vorbis** (`libvorbis -q:a 4`, 48 kHz mono). Godot imports Ogg Vorbis;
  Opus-in-Ogg fails to decode and gets cached as `valid=false`.
- After baking **new** files, run the importer before any test or capture:
  `Godot_v4.7.2-stable_win64_console.exe --headless --path godot --import`.
  A freshly written `.ogg` has no `.import` companion yet, and the runtime
  answers `No loader found for resource` until it does. The symptom is not a
  silent line or a failed test: `adventure_smoke` and `honey_personality_smoke`
  can hang or die when a clip is requested every frame. Import once after the
  bake, then test.
- After changing codec, delete the affected `.import` files or the importer will
  keep serving the invalid cache.
- Clip ids are content-addressed by `sha256(text)`; the runtime derives the same
  id, so a rewritten line simply misses its clip and falls back to a chirp.

## Authored lines added by the 11.22 chapter 2 pass

Baked with `scripts/bake-godot-voice.mjs` (Kokoro-82M, CPU, offline), written to
`godot/assets/adventure_voice/<id>.ogg` and listed in
`godot/tools/voice/manifest.json`. Voice and speed are the entry's bake fields.

| id | voice | speed | clip bytes | text |
| --- | --- | --- | --- | --- |
| `meadow-return-ask` | af_sky | 1.05 | 49,630 | This little lantern is dark too. Point at it and hold, and its light will climb up to the sleeping one. |
| `meadow-return-hint` | af_sky | 1.05 | 37,490 | Point at the little lantern and hold E. Keep your hand there until it catches. |
| `meadow-return-lit` | af_sky | 1.05 | 34,240 | You did it! The light is climbing. Look, the first sleeper is waking. |

## Authored lines added by the 11.24 Meadow return pass

Baked with `scripts/bake-godot-voice.mjs` (Kokoro-82M, CPU, offline) before
they were used. Both are in `godot/assets/adventure_voice/` and in
`godot/tools/voice/manifest.json`.

| id | voice | speed | clip bytes | text |
| --- | --- | --- | --- | --- |
| `secret-crate-2f9a1c40` | af_sky | 1.05 | 36,873 | A tiny brass bell on top of the crate! It rings when the wind finds it. |
| `return-meadow-3d1f8a55` | af_sky | 1.05 | 33,127 | A small lantern by the path. It woke when the big light did. |

## Authored lines added by the 11.24 Grove and Words returns

Baked with the same offline Kokoro pass, before use.

| id | voice | speed | clip bytes | text |
| --- | --- | --- | --- | --- |
| `secret-arch-6b3d7e21` | af_sky | 1.05 | 29,695 | A paper star caught in the arch! Somebody wished on it. |
| `secret-post-9c4e5a12` | af_sky | 1.05 | 36,593 | A smooth pebble behind the gate post. It is still warm from the sun. |
| `return-grove-7e2b4c11` | af_sky | 1.05 | 34,614 | A paper lantern in the grove. It is keeping the arch company. |
| `return-words-5a9f2d33` | af_sky | 1.05 | 31,688 | A little lantern by the gate. The words glow on its glass. |

Piece 443 re-baked `return-words-5a9f2d33` and `secret-post-9c4e5a12` with new
text after the 441 Words look cut removed the gate, and also re-baked the
second-run find `secret-words-paper-boat`; see "Lines re-voiced after the 441
Words look cut (piece 443)" below for the current clips and measurements. The
11.24 rows above are kept as history.

## Lines re-voiced after the 441 Words look cut (piece 443)

Piece 441 removed the Words arrival gate; three voiced Words lines still named
it. Piece 443 rewrote the captions and re-baked only those three clips with the
same pipeline (`scripts/bake-godot-voice.mjs`, Kokoro-82M q8, CPU, Vorbis
48 kHz mono) and the same voices/speeds (`af_sky`, 1.05). The raw clips were
levelled with `godot/tools/audio/normalise_voice.mjs` (fixed gain + limiter) in
two passes: pass 1 at a -2.0 dBFS ceiling reached the band but Vorbis true peaks
measured -1.85..-1.87 dBTP; pass 2 at -2.6 dBFS brought them under the -2.0 dBTP
ceiling.

| id | voice | speed | clip bytes | duration | LUFS | true peak | text |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `return-words-5a9f2d33` | af_sky | 1.05 | 41,325 | 4.079 s | -16.24 | -2.52 dBTP | A little lantern by the flags. The words glow on its glass. |
| `secret-post-9c4e5a12` | af_sky | 1.05 | 47,199 | 4.809 s | -16.44 | -2.32 dBTP | A smooth pebble beside the round stones. It is still warm from the sun. |
| `secret-words-paper-boat` | af_sky | 1.05 | 45,511 | 4.516 s | -16.40 | -2.47 dBTP | A paper boat in the tall grass. Somebody wrote a wish on the sail. |

Measured after re-baking (ffmpeg `loudnorm` meter, same as `measure_voice.mjs`):
**3 of 3 in band -17..-15 LUFS**, highest true peak **-2.32 dBTP**. Manifest
hashes: `e367c496ec63`, `34cfd063b64d`, `14322ad4fa31`; manifest text matches
the captions (new probe `qa_443_words_landmarks`). Nobody has listened; these
are file measurements only. Record: `docs/qa/443-words-lines.md`.

## Authored lines added by the story pass (piece 175)

Baked with `scripts/bake-godot-voice.mjs` (Kokoro-82M, CPU, Vorbis 48 kHz mono)
and levelled to -16 LUFS, band -17..-15, ceiling -2.0 dBTP. Piece 177 re-baked every
Moss line in **am_fenrir** because she shared `af_heart` with the narrator.
Measured after re-baking: **12 of 12 in band, -16.94 to -16.19 LUFS**, highest
true peak **-2.14 dBTP**. Ids are listed in `preload.txt`.

| id | voice | speed | clip bytes | text |
| --- | --- | --- | --- | --- |
| `story-open-one` | am_fenrir (Moss) | 1.0 | 25,289 | You came. Good. We did not think anyone would come. |
| `story-open-two` | am_fenrir (Moss) | 1.0 | 22,692 | The lanterns are going out. One by one. |
| `story-open-three` | am_fenrir (Moss) | 1.0 | 33,188 | The way north is shut. The first lantern is past the market. |
| `story-open-four` | am_fenrir (Moss) | 1.0 | 22,322 | Light it and the path opens. That is all. |
| `story-open-five` | am_fenrir (Moss) | 1.0 | 21,448 | Take what the light leaves. You will need it. |
| `story-first-wick` | am_fenrir (Moss) | 1.0 | 37,312 | The first lantern is dark. Its wick hides in the Grove storybook. |
| `moss-light-meadow` | am_fenrir (Moss) | 1.0 | 26,598 | One lantern back. The Grove way is open now. |
| `moss-light-grove` | am_fenrir (Moss) | 1.0 | 32,565 | The Grove is brighter. Tally will pretend she did not notice. |
| `tally-light-falls` | af_bella (Tally) | 1.0 | 38,639 | You lit it. Hm. The mill can turn tonight. |
| `tally-light-peaks` | af_bella (Tally) | 1.0 | 38,568 | Up here too. Do not look down. I looked down. |
| `boat-light-words` | bm_lewis (Paper Boat) | 1.0 | 37,223 | You read the dark. The Cove door knows you now. |
| `boat-light-cove` | bm_lewis (Paper Boat) | 1.0 | 37,557 | The tide left a light. Take the last one too. |
| `moss-light-hollow` | am_fenrir (Moss) | 1.0 | 28,148 | The Hollow is lit. Listen. The wind has a hum in it. |
| `moss-leave-meadow` | am_fenrir (Moss) | 1.0 | 17,472 | Go on. The Grove is listening. |
| `moss-leave-grove` | am_fenrir (Moss) | 1.0 | 20,644 | The trees will tell the next one you came. |
| `tally-leave-falls` | af_bella (Tally) | 1.0 | 35,470 | The wheel is turning. That is thanks, from the mill. |
| `tally-leave-peaks` | af_bella (Tally) | 1.0 | 30,726 | Down you go. I will watch the sky. |
| `boat-leave-words` | bm_lewis (Paper Boat) | 1.0 | 29,779 | Say the door's name on your way out. |
| `boat-leave-cove` | bm_lewis (Paper Boat) | 1.0 | 33,069 | The tide keeps what you leave. Bring nothing. |

## Who speaks which lines

| Character | Kokoro voice | Lines |
| --- | --- | --- |
| Narrator | `af_heart` | the event and discovery lines (`event-*`), the Hollow prompts, `story-whisper-*`, `story-page-mossy` |
| Honey | `af_sky` | the station prompts, hints and successes that are Honey's, and the Meadow's chapter-2 lantern lines |
| Moss | `am_fenrir` | `story-open-one` … `-five`, `story-first-wick`, `moss-light-*`, `moss-leave-*` |
| Tally | `af_bella` | `tally-light-*`, `tally-leave-*` |
| Paper Boat | `bm_lewis` | `boat-light-*`, `boat-leave-*` |
| Grove's Bramble | `bm_george` | `story-grove-bramble-nap` and its repeat |

Moss was `af_heart` until piece 177: the spine asks for four voices and the
narrator had the same one, so Moss now speaks in `am_fenrir` (warm, low, a
little worried). The narrator did not change.

## Lines replaced by the story pass

`opening-cold-open-ahem`, `opening-cold-open-sunbeams`, the three
`opening-cinematic-*` history lines and `opening-lantern-ask` are no longer
spoken: the first four contradicted the spine (a snoring tree, sunbeams first,
Honey in the opening) and the last was 23 words. Their clips stay in the pack
until a later cleanup; `opening.intro` now names `story-first-wick`, and
`opening.cinematic` names `story-open-one`/`-two`.

## Lines added by the story's ending (piece 643)

Baked with `scripts/bake-godot-voice.mjs` (Kokoro-82M, CPU, Vorbis 48 kHz mono,
`--only=ending`), then levelled with `godot/tools/audio/normalise_voice.mjs` in
two passes at a -2.6 dBFS ceiling (pass 1: +7.49 / +6.85 / +3.10 dB; pass 2:
+1.50 / +1.93 / +1.13 dB) and measured with `godot/tools/audio/measure_voice.mjs`.
Raw bake was -23.49 / -22.85 / -19.10 LUFS. Measured after pass 2: **3 of 3 in
band -17..-15 LUFS**, highest true peak **-2.24 dBTP**, all under -2.0. Voices
are the existing cast: `am_fenrir` (Moss) and `bm_lewis` (the Paper Boat). Ids
are in `preload.txt` and `extra_lines.json`; the ending in `meadow.gd` speaks
these three through `_record` -> `_speak` -> `hud.say`.

| id | voice | speed | clip bytes | duration | LUFS | true peak | text |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `moss-ending` | am_fenrir (Moss) | 1.0 | 26,239 | 2.545 s | -16.41 | -2.44 dBTP | I came. You kept a light on for me. |
| `boat-ending-one` | bm_lewis (Paper Boat) | 1.0 | 31,497 | 3.452 s | -16.84 | -2.24 dBTP | I am free! The dark has let me go. |
| `boat-ending-two` | bm_lewis (Paper Boat) | 1.0 | 32,282 | 3.612 s | -17.03 | -2.26 dBTP | I will sail home across the stars. Thank you! |

## The market bell (piece 193)

The market's arrival sound is the first **baked effect** in the game; every other
effect is synthesised at boot in `AdventureSound`. It was made by an offline
script, so its loudness is a measurement, not a guess.

| Fact | Value |
|---|---|
| File | `godot/assets/audio/bell_market.wav` |
| Bytes | 124,844 |
| SHA-256 | `86f79dec675ea651837cef81b8c0d9f1a210ab6735574e7cd0f68a72b4a1edaf` |
| Format | 48 kHz mono 16-bit PCM, 1.30 s |
| Integrated loudness | **-16.00 LUFS** (ITU-R BS.1770: K-weighting, 400 ms blocks at 100 ms hop, -70 LU absolute gate, -10 LU relative gate) |
| Peak | **-1.96 dBFS** |
| Gain applied | 0.6855, not ceiling-limited |
| Maker | `godot/tools/audio/make_bell.py` (plain Python 3, no packages), SHA-256 `61da9dfc989fd122e6ad4eba1f0a4bfa3296612ab11a6b2f7c574142a3e88d1f` |

**Decode step.** The clip travelled base64 in a text file with `#` header lines.
On Windows PowerShell, in the repository root:

```powershell
$raw = Get-Content 'bell_market.wav.b64.txt' -Raw
$clean = ($raw -split "`n" | Where-Object { $_ -notmatch '^#' }) -join ''
[IO.File]::WriteAllBytes('bell_market.wav', [Convert]::FromBase64String($clean))
Get-FileHash bell_market.wav -Algorithm SHA256
```

The rebuilt file was **124,844 B** with the hash above, so the shipped WAV is the
measured one. `make_bell.py` rebuilds the same clip from scratch: a C6 bell with
seven partials, a 12 ms noise strike, loudness measured after K-weighting, then
one gain to -16 LUFS.

**How it plays.** `AdventureSound` loads it once at boot into `clips["bell_market"]`
and plays it through the existing `effects` `AudioStreamPlayer` at **0 dB**: the
player, the bus and its speech ducking are unchanged. The `effects` bus sits at
unity when nobody speaks and drops 10 dB under a line, so the bell arrives under
narration the same way every other effect does.

## Sound effects added by the wind puff (piece 287)

Two new one-shots, both synthesised in `AdventureSound` at boot. **No new audio
file ships, so no new licence is added.**

| Key | How it is made | Length | What it is |
|---|---|---|---|
| `gust` | `_noise(0.62, 0.20)` | 0.62 s | the puff itself: soft noise, quieter than a landing and longer than the wind column's 0.85 s answer at 0.12 |
| `lift` | `_tone([523.25, 783.99, 1046.5], 0.40, 0.17, 0.06)` | 0.40 s | the puff-jump: three rising notes with a little texture |

**How they play.** Both go through the existing `effects` `AudioStreamPlayer` at
unity (0 dB), so the speech ducking, the `SFX_TRIM` of 0.631 and the mix levels
measured in `audio_mix_smoke.gd` are unchanged: a line stays about 16 dB above a
gust. `meadow.gd` plays `gust` on `Explorer.puffed`, and `lift` only when the
puff actually lifted her, 0.09 s later, so the push and the rise are heard as two
beats and not one.
