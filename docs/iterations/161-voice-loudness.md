# 161 — one steady voice on all 833 lines

11 December 2026, `godot-development`, on top of `1cfe295`.

## The problem

The music, ambience and effects had been mixed against a "-16 LUFS voice", but no
voice file had ever been levelled. Measured across all 833 shipped Oggs:

| | LUFS |
| --- | --- |
| quietest | -24.93 |
| median | -20.28 |
| loudest | -19.32 |

A 5.6 dB spread, and the whole library 4 dB under the level the beds were chosen
against. That is why a line could arrive loud in the Meadow and soft in the Falls.

## What was done

1. **Measured every file, not a sample.** `godot/tools/audio/measure_voice.mjs`
   existed and worked: ffmpeg decodes each Ogg and its `loudnorm` meter reports
   integrated loudness and true peak. 833 files, 0 errors, twice before and twice
   after the change.
2. **One target and one band.** -16 LUFS integrated, band ±1.0 dB (-17 to -15),
   true peak no higher than -2 dBTP. -16 is the level the beds were already mixed
   against (the meadow music idles 14 dB under it, the meadow ambience 22 dB under
   it; the falls and cove water loops are louder by design); ±1 dB is under the
   step a listener can hear in speech.
3. **Gain, not re-shaping.** Each file got a fixed gain of `-16 − measured`
   (2.78 to 8.16 dB, median 3.83), applied where that gain would have pushed a peak
   over the ceiling a look-ahead limiter at -2.6 dBFS sample peak.
   `normalise_voice.mjs` was rewritten for this: the old version used `loudnorm`'s
   dynamic mode, which also rides the level inside a line and flattens consonants.
4. **Measured again, corrected what missed, measured a third time.**
   390 files came in low after the first pass because peak limiting takes energy
   back; 56 needed a correction, 10 were over the true-peak ceiling, 3 were still
   under the band. Each correction was measured.

## The result

| | Value |
| --- | --- |
| Lines in the band (-17 to -15 LUFS) | **831 of 833** |
| Within ±0.5 dB | 461 of 833 |
| Median | -16.47 LUFS |
| Quietest | `number-word-bec9703f.ogg` -17.23 |
| Loudest | `phoneme-85781735.ogg` -15.71 |
| Highest true peak | -1.75 dBTP, `puzzle-hint-d097f664.ogg` |

The two lines outside the band miss it by 0.07 and 0.23 dB: both peak 17 to 19 dB
above their own body, so the next decibel of gain is taken straight back by the
limiter. They are reported as measured, not as met.

The highest true peak is 1.75 dB below full scale. Nothing clips.

## The mix in the running game

`tools/qa/qa_mix_margin.gd` (new) starts the real line `landmark-cove` in the game,
fires the loudest effect of the set (a landing) while it speaks, and reads the gains
the game has set on that frame:

| Element | Gain | Peak | RMS |
| --- | --- | --- | --- |
| Voice | 0.00 dB | -2.1 dBFS | -16.1 dBFS |
| Landing effect | -13.10 dB | -18.0 dBFS | -28.1 dBFS |
| Meadow theme | -7.30 dB | -18.1 dBFS | -31.9 dBFS |
| Meadow ambience | -14.23 dB | -18.8 dBFS | -32.0 dBFS |

The -3.1 dB on every non-voice player is the child's effects-volume setting
(`hud.effects_volume`, default 0.7); the voice is not on that bus, so a child who
turns effects down only widens the gap. Margins are in `docs/qa/161-audio-mix.md`.

## One line at a time, and a find that does not swallow a story line

`qa_voice_channel` counts the Ogg streams sounding each frame: one, never two, and
a queued line still speaks when the first ends.

`qa_find_line` gained a case: a story line held in `queued_recording` when a find
cuts in still speaks when the find ends. A find still cuts in over the line that is
already speaking — that is its design — but it no longer throws away a line that
was waiting for its turn.

## Tools

- `godot/tools/audio/measure_voice.mjs` — unchanged, measured all 833 with 0 errors.
- `godot/tools/audio/normalise_voice.mjs` — rewritten: fixed gain plus limiter,
  reports the gains it applied.
- `godot/tools/audio/audio_report.mjs` — rewritten to write this pass's note from
  measured files only.
- `godot/tools/audio/mix_margin.mjs` — kept, not used this pass; the runtime probe
  replaced its offline sum.
- `godot/tools/qa/qa_audio_levels.gd` — the WAV dump directory can now be passed
  after `--`, so a measurement no longer writes into `godot/build/`.
- `godot/tools/qa/qa_mix_margin.gd` — new probe for the live gains.

## Not proven

- Nobody has listened. Levels are measured; how the limited plosives and the
  re-encoded files sound is a person's call.
- The engine's audio capture returns silence on this machine, so the margin is
  summed from measured peaks and live gains, not recorded from a speaker.
- The library is lossy and was re-encoded: one Vorbis pass, plus a correction pass on
  69 files. The original WAVs are not in the repository.
