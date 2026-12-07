# Voice loudness and caption coverage

Measured with EBU R128 (`ffmpeg ebur128=peak=true`) over every shipped OGG. Captions were bound by clip-id hash, exact manifest text, or local Whisper transcription of the shipped audio. All numbers below come from `voice-baseline.json`, `voice-after.json` and `caption-coverage.json`.

## Global

| measure | before | after |
| --- | ---: | ---: |
| clips | 806 | 806 |
| integrated min | -24.90 | -20.60 |
| integrated p05 | -24.10 | -20.10 |
| integrated median | -22.60 | -20.00 |
| integrated p95 | -21.10 | -19.90 |
| integrated max | -18.10 | -19.70 |
| spread (LU) | 6.80 | 0.90 |
| true peak max | 1.90 | -1.20 |
| clipped (> -0.1 dB) | 3 | 0 |
| silent (<= -70 LUFS) | 0 | 0 |

Normalisation target: **-20 LUFS integrated**, true-peak ceiling **-1.5 dBTP**. 0 clips clip after the pass; the highest post-encode true peak is -1.2 dBTP (encoder overshoot, still 1.1 dB below full scale). No clip is silent. The `target` field in `voice-after.json` is the measuring pass's default (-18); the audio rows were measured after the -20 normalisation and are the authoritative values.

Mix: music -15 dB idle to -24 dB under speech (9 dB duck); ambience -29 to -34 dB (5 dB); one-shot effects -10 dB, steps -8 dB and trail chimes -8 dB under speech. The headless mix test passes.

## Per zone

| zone | clips | captions covered | hash | metadata | ASR | unproven | LUFS min | median | max | spread | peak max | clipped |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| code | 25 | 25 | 0 | 21 | 4 | 0 | -20.10 | -20.00 | -19.80 | 0.30 | -1.40 | 0 |
| cove | 35 | 35 | 27 | 1 | 5 | 0 | -20.10 | -20.00 | -19.90 | 0.20 | -1.60 | 0 |
| falls | 58 | 58 | 47 | 1 | 8 | 0 | -20.20 | -20.00 | -19.90 | 0.30 | -1.20 | 0 |
| finale | 230 | 230 | 207 | 8 | 11 | 0 | -20.50 | -20.00 | -19.80 | 0.70 | -1.20 | 0 |
| grove | 35 | 35 | 20 | 12 | 2 | 0 | -20.50 | -20.00 | -19.90 | 0.60 | -1.40 | 0 |
| hollow | 39 | 39 | 10 | 19 | 8 | 0 | -20.50 | -20.00 | -19.70 | 0.80 | -1.40 | 0 |
| meadow | 31 | 31 | 7 | 10 | 11 | 0 | -20.20 | -20.10 | -19.90 | 0.30 | -1.60 | 0 |
| peaks | 34 | 34 | 26 | 1 | 5 | 0 | -20.10 | -20.00 | -19.90 | 0.20 | -1.50 | 0 |
| words | 125 | 125 | 113 | 1 | 10 | 0 | -20.20 | -20.00 | -19.80 | 0.40 | -1.20 | 0 |

Caption coverage: **612/612** referenced clips covered; **0** unproven; **0** referenced clips missing; **0** conflicting captions at the provenance level. Of the 612, 457 are id-hash-bound, 74 exact metadata, and 64 match ASR (55 exact, the rest differ only in spacing/hyphenation/numerals). Id or metadata binding proves the caption came from the authored line, not that a listener heard every word.

There are **806** OGGs shipped; **194** are not referenced by campaign content or gameplay narration. They remain in the library but are not counted as spoken campaign lines.

## ASR caveats

Whisper is a witness, not a mastering engineer. Proper nouns it mishears (`Mossy`/`MOSY`, `Tallybrook`/`Talibruk`, `tidewreck`/`Tydrek`) were checked against the exact manifest text where one exists, and the semantic lines were re-heard with `whisper-small.en`. Three reviewed rows still differ at word level and are **not proved exact**: `chapter94-wish` (ASR hears singular “bell”, caption has “bells”), `chapter94-ending` (ASR hears “you help”, caption has “You helped”), and `opening-one-21bd69ea` (ASR hears “mossy puffs”, caption has “Mossy Puff”). They remain open listening gaps, not normalisation differences. The three different-sentence mismatches found earlier (opening three-sunbeam line, Grove arch line, and the key-turn line) were corrected in the authored captions.

A human has not listened to the build. This report is measurement and ASR evidence, not a listening review.

