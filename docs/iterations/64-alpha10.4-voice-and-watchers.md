# Alpha 10.4 · Honey speaks, and the island watches back

## Voice production is unblocked

The 605 existing clips were baked on a machine that had kokoro-js and the
Kokoro-82M weights; this workspace had neither Node nor the model, which is why
the last pass left Honey on chirps. That is now a solved tooling problem:

- `scripts/bake-godot-voice.mjs` runs Kokoro-82M q8 on CPU through kokoro-js and
  onnxruntime-node, entirely offline once cached. The engine lives in
  `.toolchain/voice` (gitignored) and is never shipped; only the `.ogg` files
  land in `godot/assets/adventure_voice/`.
- The line list is the game's own data: `godot/world/adventure/honey_lines.json`.
  The clip id is `honey-<slug>-<sha256(text)[0..12]>` and the runtime computes
  the same id, so editing a line misses its clip instead of playing the old
  words over new text.
- Incremental and interruption-safe: the manifest
  (`godot/tools/voice/manifest.json`) is written after every clip, clips are
  written to a temp file and renamed into place, and `--check` exits non-zero if
  anything is missing.
- **Vorbis, not Opus.** The first bake produced Opus-in-Ogg, which Godot's
  importer rejects ("Ogg Vorbis decoding failed") and caches as `valid=false`;
  the encoder is now `libvorbis -q:a 4`, 48 kHz mono, matching the existing
  library. Clearing stale `.import` files is required after a codec change.

Honey's voice is Kokoro `af_sky` at speed 1.05 — brighter and quicker than the
narrator, which is the whole point of giving her a voice. 64 clips, average
~4.0 s, all decoded by the engine. Chirps remain for nonverbal reactions
(cheering, petting) and as the fallback when a line has not been baked yet.

Captions are the authored text, unchanged; the meadow reads the clip's real
length for the caption hold, so speech and caption cannot drift.

## The island watches back

`watcher.gd` is a stone with eyes, placed in the grove and the hollow. It blinks
on its own schedule, tracks the player slowly from a distance, and sinks out of
sight when a child gets within about four metres, then peeks back after they
walk away. No prompt, no collision, no line of dialogue: the joke is that the
game never mentions it.

## Verified

- `tests/honey_personality_smoke.gd` now asserts that a live quip resolves to a
  real `.ogg` and decodes with a sane duration, on top of the bank and the
  queued-joke checks. **PASS**.
- `bake-godot-voice.mjs --check`: 64/64 lines available; `--import` reports zero
  decode errors after the Vorbis transcode.
- Not verified: no human listening test, no loudness/ducking measurement, no
  child reaction. The Windows gameplay capture was not produced this session.

## Not done

Story rewrite and new NPCs. The voice pipeline was the gate for both, and it is
now open: a new line only needs to be added to the JSON and baked.
