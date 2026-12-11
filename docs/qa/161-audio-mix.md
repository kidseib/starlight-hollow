# Audio mix — one steady voice, measured on all 833 lines

Measured 11 December 2026 on `godot-development`. Every number below comes from a
measured file or a measured buffer; none is a target taken on trust. I cannot hear
the result, so a person's ear is still the final check.

## The goal

Every spoken line a child hears comes out at one loudness, clearly above the music,
the ambience and the effects, and never clips.

## What was wrong

The 833 shipped Ogg files were not levelled at all. Measured before this pass:

| | LUFS | true peak |
| --- | --- | --- |
| quietest line | -24.93 | — |
| median line | -20.28 | — |
| loudest line | -19.32 | — |

That is a **5.6 dB spread** across the library: the
same sentence would arrive loud in one zone and soft in another.

## The target and the band

| Voice | Value | Why |
| --- | --- | --- |
| Target | **-16 LUFS** integrated | The beds were already mixed against a -16 LUFS voice: music idles 14 dB under it and ducks 20 dB, ambience 22 dB under and 26.5 dB ducked. |
| Band | **±1.0 dB** (-17 to -15) | One decibel is under the step a listener can hear in speech, so a line is heard as the same loudness at either end. |
| Peak ceiling | **-2.0 dBTP** | 2 dB of headroom means no decoder overshoot and nothing to clip on a phone speaker. |

Each file got **one fixed gain**, `-16 − measured`, so its inner shape does not
change, and a look-ahead limiter at **-2.6 dBFS sample peak** where that gain would have
pushed a peak over the ceiling. A fixed gain plus a limiter was chosen over
`loudnorm`'s dynamic mode because dynamic mode also rides the level inside a line,
which flattens the consonants a child needs to hear.

Gains applied: **2.78 to 8.16 dB**
(median 3.83 dB).
Where a file still missed the band after that, it got one correction pass, measured again.

## The result

| | Value |
| --- | --- |
| Lines in the band (-17 to -15 LUFS) | **831 of 833** |
| Lines within ±0.5 dB | 461 of 833 |
| Quietest line | `number-word-bec9703f.ogg` at -17.23 LUFS |
| Loudest line | `phoneme-85781735.ogg` at -15.71 LUFS |
| Highest true peak | -1.75 dBTP on `puzzle-hint-d097f664.ogg` |
| Median | -16.47 LUFS |
| Silent or near-silent files | 0 |
| Longest line | `puzzle-instruction-cd1f67cb.ogg` 14.25 s |

The highest true peak is -1.75 dBTP, so it sits 0.25 dB above the -2 dBTP goal and still 1.75 dB below full scale: no sample clips, on any of the 833 files. The limiter works on sample peaks and the lossy encode lifts a true peak a little afterwards; that line's limit is the measured one.

Before and after, per file. LUFS is integrated loudness; the last column is the true
peak after the pass.

| File | Seconds | LUFS before | LUFS after | Peak after (dBTP) |
| --- | --- | --- | --- | --- |
| `arbor-empty-8c6ddc8f.ogg` | 6.97 | -20.27 | -16.22 | -2.43 |
| `arbor-line-1390f38b.ogg` | 3.25 | -20.06 | -16.66 | -2.46 |
| `arbor-line-7f5f0a20.ogg` | 4.42 | -19.77 | -16.20 | -2.50 |
| `arbor-line-835f5a82.ogg` | 4.50 | -19.92 | -16.49 | -2.44 |
| `arbor-line-a3a6916c.ogg` | 3.05 | -20.08 | -16.59 | -2.49 |
| `arbor-line-aec7eba5.ogg` | 3.79 | -20.04 | -16.56 | -2.58 |
| `arbor-line-d5884ba9.ogg` | 3.60 | -20.62 | -16.81 | -2.40 |
| `basket-hint-804bc3d6.ogg` | 5.13 | -19.32 | -16.28 | -2.49 |
| `basket-hint-cea686cd.ogg` | 4.34 | -20.35 | -16.34 | -2.41 |
| `basket-hint-d39b8f2b.ogg` | 3.93 | -20.27 | -16.37 | -2.40 |
| `call-site-05b38371.ogg` | 6.42 | -20.49 | -16.36 | -2.45 |
| `call-site-0df731ac.ogg` | 2.60 | -20.00 | -16.01 | -2.57 |
| `call-site-33a3f8f5.ogg` | 5.53 | -20.48 | -16.46 | -2.25 |
| `call-site-34dd1758.ogg` | 2.41 | -20.09 | -16.10 | -2.53 |
| `call-site-648cb2db.ogg` | 4.12 | -19.87 | -16.56 | -2.51 |
| `call-site-73fe2768.ogg` | 3.78 | -20.13 | -16.50 | -2.41 |
| `call-site-74e26c15.ogg` | 4.50 | -20.41 | -16.80 | -2.45 |
| `call-site-85929ac7.ogg` | 2.96 | -19.94 | -16.28 | -2.54 |
| `call-site-8cae8224.ogg` | 3.08 | -20.03 | -16.33 | -2.46 |
| `call-site-946d4a2b.ogg` | 2.57 | -20.04 | -16.53 | -2.43 |
| `call-site-a86850ca.ogg` | 2.56 | -19.97 | -16.14 | -2.63 |
| `call-site-cdcb319a.ogg` | 2.70 | -20.06 | -16.28 | -2.64 |
| `call-site-e20144cd.ogg` | 5.73 | -20.22 | -16.36 | -2.40 |
| `call-site-ed0feef3.ogg` | 2.63 | -20.00 | -16.43 | -2.35 |
| `call-site-f766ac46.ogg` | 3.81 | -20.14 | -16.35 | -2.39 |
| `call-site-ffb14752.ogg` | 6.62 | -20.43 | -16.45 | -2.46 |
| `chapter92-peaks-done.ogg` | 4.91 | -20.09 | -16.51 | -2.39 |
| `chapter92-peaks-guide.ogg` | 4.76 | -19.85 | -16.33 | -2.47 |
| `chapter92-peaks-hint.ogg` | 4.28 | -20.29 | -16.61 | -2.39 |
| `chapter92-peaks-step.ogg` | 3.61 | -20.24 | -16.45 | -2.54 |
| `chapter92-sluice-locked.ogg` | 4.19 | -20.57 | -16.58 | -2.28 |
| `chapter92-sluice-opened.ogg` | 4.39 | -20.27 | -16.25 | -2.33 |
| `chapter92-sluice-ready.ogg` | 4.96 | -20.30 | -16.43 | -2.47 |
| `chapter92-wheel-carry.ogg` | 3.43 | -20.26 | -16.64 | -2.25 |
| `chapter92-wheel-guide.ogg` | 4.98 | -20.28 | -16.35 | -2.12 |
| `chapter92-wheel-hint.ogg` | 4.24 | -19.96 | -16.20 | -2.46 |
| `chapter92-wheel-step.ogg` | 3.32 | -20.17 | -16.16 | -2.50 |
| `chapter93-cove-guide.ogg` | 4.77 | -20.17 | -16.61 | -2.43 |
| `chapter93-cove-lit.ogg` | 5.04 | -20.01 | -16.45 | -2.41 |
| `chapter93-cove-ready.ogg` | 5.64 | -20.34 | -16.28 | -2.40 |
| `chapter93-cove-step.ogg` | 3.46 | -20.32 | -16.46 | -2.42 |
| `chapter93-story-berry.ogg` | 4.56 | -20.35 | -16.55 | -2.42 |
| `chapter93-story-carry.ogg` | 2.90 | -20.06 | -16.30 | -2.36 |
| `chapter93-story-guide.ogg` | 5.04 | -20.04 | -16.29 | -2.42 |
| `chapter93-story-hat.ogg` | 5.72 | -20.26 | -16.44 | -2.36 |
| `chapter93-story-hint.ogg` | 4.92 | -20.32 | -16.40 | -2.45 |
| `chapter93-story-ready.ogg` | 6.22 | -20.39 | -16.33 | -2.15 |
| `chapter93-story-shade.ogg` | 5.39 | -20.42 | -16.27 | -2.41 |
| `chapter93-story-step.ogg` | 4.13 | -19.98 | -16.41 | -2.31 |
| `chapter94-arrival.ogg` | 5.39 | -20.38 | -16.34 | -2.42 |
| `chapter94-bells.ogg` | 4.93 | -20.41 | -16.46 | -2.35 |
| `chapter94-ending.ogg` | 5.83 | -20.20 | -16.58 | -2.44 |
| `chapter94-home.ogg` | 7.13 | -20.42 | -16.38 | -2.52 |
| `chapter94-invite.ogg` | 5.89 | -20.28 | -16.43 | -2.44 |
| `chapter94-welcome.ogg` | 6.21 | -20.30 | -16.51 | -2.40 |
| `chapter94-wish.ogg` | 4.62 | -20.32 | -16.18 | -2.30 |
| `chapter95-return.ogg` | 5.32 | -20.09 | -16.43 | -2.46 |
| `chapter95-seed-carried.ogg` | 5.38 | -20.41 | -16.33 | -2.45 |
| `chapter95-seed-revealed.ogg` | 5.14 | -20.37 | -16.56 | -2.42 |
| `coin-change-79415713.ogg` | 3.84 | -20.31 | -16.66 | -2.35 |
| `coin-change-b4faf92e.ogg` | 3.79 | -20.30 | -16.58 | -2.40 |
| `coin-change-ebec9664.ogg` | 2.20 | -20.04 | -16.52 | -2.47 |
| `coin-change-ed9b9f05.ogg` | 3.74 | -20.61 | -16.66 | -2.42 |
| `coin-change-fa156f05.ogg` | 3.86 | -20.23 | -16.60 | -2.51 |
| `coin-value-294c442b.ogg` | 1.77 | -19.97 | -16.35 | -2.36 |
| `coin-value-9e601ddd.ogg` | 1.84 | -20.02 | -16.09 | -2.50 |
| `coin-value-d2cb9a07.ogg` | 1.88 | -20.04 | -16.66 | -2.55 |
| `creature-intro-17c5f3c7.ogg` | 4.89 | -20.75 | -16.77 | -2.32 |
| `creature-intro-1c3e2802.ogg` | 5.12 | -20.70 | -16.58 | -2.43 |
| `creature-intro-228580c0.ogg` | 6.43 | -20.95 | -16.57 | -2.34 |
| `creature-intro-23a70c56.ogg` | 5.50 | -20.99 | -16.57 | -2.42 |
| `creature-intro-42857801.ogg` | 5.66 | -20.95 | -16.47 | -2.46 |
| `creature-intro-44a7651a.ogg` | 5.49 | -20.94 | -16.92 | -2.40 |
| `creature-intro-468f7289.ogg` | 4.86 | -21.05 | -16.51 | -2.49 |
| `creature-intro-58c3d549.ogg` | 5.75 | -20.91 | -16.55 | -2.49 |
| `creature-intro-64c0c53f.ogg` | 4.58 | -20.69 | -16.69 | -2.31 |
| `creature-intro-678e40c5.ogg` | 4.47 | -20.44 | -16.71 | -2.21 |
| `creature-intro-6a950aed.ogg` | 5.12 | -21.12 | -16.98 | -2.43 |
| `creature-intro-7297db9c.ogg` | 8.45 | -20.46 | -16.74 | -2.44 |
| `creature-intro-7b103cac.ogg` | 4.54 | -20.59 | -16.75 | -2.24 |
| `creature-intro-8ff3cd8d.ogg` | 4.91 | -20.75 | -17.00 | -2.37 |
| `creature-intro-9afea539.ogg` | 5.39 | -21.00 | -16.64 | -2.52 |
| `creature-intro-a214b56f.ogg` | 5.52 | -20.79 | -16.92 | -2.44 |
| `creature-intro-afaab6a1.ogg` | 5.36 | -21.01 | -16.43 | -2.49 |
| `creature-intro-ce806536.ogg` | 4.33 | -20.29 | -16.37 | -2.37 |
| `creature-intro-d1fe1d55.ogg` | 5.01 | -20.86 | -16.99 | -2.38 |
| `creature-intro-de96d91b.ogg` | 7.22 | -20.69 | -16.80 | -2.26 |
| `creature-intro-df8afb45.ogg` | 4.96 | -20.76 | -16.78 | -2.34 |
| `curio-line-00a7beae.ogg` | 3.38 | -20.10 | -16.20 | -2.39 |
| `curio-line-01f23799.ogg` | 4.32 | -20.06 | -16.32 | -2.57 |
| `curio-line-e5f8d22f.ogg` | 3.90 | -20.60 | -16.46 | -2.49 |
| `curio-line-ed2a859e.ogg` | 3.85 | -20.50 | -16.37 | -2.47 |
| `curio-line-effb9db8.ogg` | 3.10 | -20.09 | -16.12 | -2.60 |
| `encourage-eda25cda.ogg` | 2.19 | -19.95 | -16.04 | -2.49 |
| `event-cove-awake.ogg` | 3.99 | -20.54 | -16.11 | -2.42 |
| `event-cove-tide-1.ogg` | 4.28 | -20.20 | -16.43 | -2.39 |
| `event-cove-tide-2.ogg` | 2.72 | -20.09 | -16.49 | -2.39 |
| `event-cove-tide-3.ogg` | 4.22 | -20.08 | -16.27 | -2.36 |
| `event-duo-1.ogg` | 4.02 | -20.66 | -16.76 | -2.28 |
| `event-duo-2.ogg` | 3.33 | -20.13 | -16.72 | -2.34 |
| `event-duo-3.ogg` | 3.80 | -20.50 | -16.60 | -2.45 |
| `event-duo-4.ogg` | 1.81 | -20.02 | -16.32 | -2.41 |
| `event-duo-5.ogg` | 2.56 | -19.96 | -16.33 | -2.38 |
| `event-falls-awake.ogg` | 4.07 | -20.17 | -16.32 | -2.43 |
| `event-falls-pop-1.ogg` | 3.74 | -20.66 | -16.47 | -2.29 |
| `event-falls-pop-2.ogg` | 3.90 | -20.22 | -16.27 | -2.45 |
| `event-falls-pop-3.ogg` | 4.09 | -20.75 | -16.48 | -2.49 |
| `event-glade-sign.ogg` | 4.62 | -19.84 | -16.21 | -2.29 |
| `event-grove-awake.ogg` | 3.33 | -20.07 | -16.45 | -2.35 |
| `event-grove-letter.ogg` | 4.88 | -20.32 | -16.30 | -2.33 |
| `event-key-turn.ogg` | 5.14 | -19.94 | -16.40 | -2.47 |
| `event-peaks-awake.ogg` | 3.42 | -19.93 | -16.28 | -2.47 |
| `event-peaks-signal.ogg` | 4.96 | -20.64 | -16.18 | -2.39 |
| `event-whisper-1.ogg` | 2.75 | -19.98 | -16.08 | -2.36 |
| `event-whisper-2.ogg` | 3.99 | -20.02 | -16.36 | -2.47 |
| `event-whisper-3.ogg` | 2.69 | -20.02 | -16.61 | -2.49 |
| `fun-bonk-giggle.ogg` | 3.44 | -23.56 | -16.44 | -2.42 |
| `gate-open-7d3e9ef2.ogg` | 4.54 | -19.98 | -16.54 | -2.44 |
| `gate-open-e5a335f8.ogg` | 3.29 | -20.17 | -16.55 | -2.53 |
| `gate-teach-14122a5c.ogg` | 4.95 | -20.15 | -16.86 | -2.40 |
| `gate-teach-3a0323ff.ogg` | 5.93 | -20.36 | -16.76 | -2.48 |
| `gift-empty-4d8c32c5.ogg` | 5.80 | -20.44 | -16.32 | -2.50 |
| `gift-empty-e3b3817b.ogg` | 6.12 | -20.65 | -16.40 | -2.29 |
| `gift-empty-fd49f7b9.ogg` | 6.10 | -20.17 | -16.45 | -2.35 |
| `gift-full-7a42e940.ogg` | 3.96 | -20.96 | -16.71 | -2.36 |
| `gift-full-ac4bbac3.ogg` | 5.02 | -20.18 | -16.38 | -2.49 |
| `gift-full-b3cd8cfe.ogg` | 5.10 | -19.68 | -16.36 | -2.32 |
| `gift-line-0d83120a.ogg` | 3.16 | -20.10 | -16.43 | -2.53 |
| `gift-line-152716ca.ogg` | 4.22 | -20.17 | -16.78 | -2.44 |
| `gift-line-27c233ff.ogg` | 3.88 | -20.13 | -16.54 | -2.43 |
| `gift-line-45fd0e64.ogg` | 3.21 | -20.00 | -16.37 | -2.49 |
| `gift-line-484552d6.ogg` | 3.92 | -20.59 | -16.70 | -2.46 |
| `gift-line-51adace2.ogg` | 3.23 | -20.02 | -16.74 | -2.36 |
| `gift-line-7111fc66.ogg` | 3.42 | -20.64 | -16.47 | -2.50 |
| `gift-line-f706a67f.ogg` | 3.22 | -20.15 | -16.97 | -2.45 |
| `gift-line-fe6641b5.ogg` | 3.94 | -20.15 | -16.69 | -2.45 |
| `hollow-asleep-48924b1c.ogg` | 4.11 | -20.11 | -16.59 | -2.41 |
| `hollow-found-boat.ogg` | 6.26 | -20.23 | -16.27 | -2.34 |
| `hollow-found-starwell.ogg` | 5.34 | -20.37 | -16.26 | -2.43 |
| `hollow-gate-52990ce4.ogg` | 4.23 | -20.70 | -16.61 | -2.39 |
| `hollow-gate-b5016690.ogg` | 6.10 | -20.39 | -16.66 | -2.38 |
| `hollow-hint-bells.ogg` | 3.76 | -20.37 | -16.05 | -2.36 |
| `hollow-hint-count.ogg` | 4.22 | -19.87 | -16.53 | -2.42 |
| `hollow-hint-lantern-count.ogg` | 3.62 | -19.71 | -16.71 | -2.21 |
| `hollow-hint-lanterns.ogg` | 4.54 | -20.54 | -16.20 | -2.49 |
| `hollow-hint-moon-word.ogg` | 4.66 | -20.26 | -16.16 | -2.51 |
| `hollow-hint-moth.ogg` | 4.59 | -19.95 | -16.50 | -2.56 |
| `hollow-prompt-bells.ogg` | 6.58 | -20.24 | -16.31 | -2.43 |
| `hollow-prompt-count.ogg` | 5.34 | -19.97 | -16.14 | -2.43 |
| `hollow-prompt-lantern-count.ogg` | 5.97 | -20.22 | -16.24 | -2.37 |
| `hollow-prompt-lanterns.ogg` | 6.13 | -20.44 | -16.37 | -2.37 |
| `hollow-prompt-moon-word.ogg` | 3.74 | -20.19 | -16.27 | -2.22 |
| `hollow-prompt-moth.ogg` | 5.46 | -19.85 | -16.21 | -2.08 |
| `hollow-success-bells.ogg` | 5.71 | -20.41 | -16.21 | -2.32 |
| `hollow-success-moth.ogg` | 5.04 | -20.28 | -16.23 | -2.37 |
| `hollow-wake-d80587aa.ogg` | 5.11 | -20.31 | -16.45 | -2.32 |
| `hollow-welcome.ogg` | 5.00 | -20.75 | -16.48 | -2.53 |
| `hollow-wonder-moon.ogg` | 6.31 | -20.44 | -16.39 | -2.28 |
| `hollow-wrong-bells.ogg` | 4.01 | -20.23 | -16.23 | -2.25 |
| `hollow-wrong-moth.ogg` | 4.66 | -19.93 | -16.95 | -2.51 |
| `honey-a-letter-fell-out-of-the-air-and-cc190ae8ce15.ogg` | 4.71 | -20.60 | -16.36 | -2.52 |
| `honey-a-shiny-thing-my-favourite-kind-37cbeb35adb4.ogg` | 3.96 | -20.49 | -16.91 | -2.47 |
| `honey-all-right-if-you-find-a-nest-mad-75649ed2b3fe.ogg` | 4.97 | -20.73 | -16.58 | -2.45 |
| `honey-another-warm-speck-i-d-keep-that-329c6d5b0617.ogg` | 4.50 | -20.42 | -16.92 | -2.39 |
| `honey-come-back-soon-i-ll-keep-the-wei-295855f037dd.ogg` | 3.30 | -20.20 | -16.95 | -2.45 |
| `honey-count-the-lamps-there-is-one-mor-5cf6336e520d.ogg` | 4.25 | -20.12 | -16.54 | -2.48 |
| `honey-did-you-hear-that-no-great-me-ne-5f8a13c3fbec.ogg` | 3.45 | -20.01 | -16.55 | -2.35 |
| `honey-every-island-is-missing-the-same-691a1d892146.ogg` | 4.87 | -20.09 | -16.55 | -2.37 |
| `honey-every-waterfall-is-a-river-showi-6fc1f879747c.ogg` | 3.08 | -20.00 | -16.66 | -2.51 |
| `honey-everything-here-is-slightly-too-2cfbb7a24e84.ogg` | 4.12 | -20.52 | -16.60 | -2.05 |
| `honey-from-up-here-everything-looks-li-ac4392640628.ogg` | 3.82 | -20.17 | -16.69 | -2.32 |
| `honey-half-the-specks-half-a-key-half-aca476d5b427.ogg` | 4.60 | -19.85 | -16.98 | -2.42 |
| `honey-happens-to-the-best-of-us-also-t-ada5465673e1.ogg` | 3.10 | -20.04 | -16.48 | -2.50 |
| `honey-i-am-not-a-thief-i-am-a-temporar-2d35c09f942c.ogg` | 4.37 | -20.29 | -16.48 | -2.44 |
| `honey-i-am-not-scared-of-the-dark-wate-223f3427ca82.ogg` | 4.19 | -20.72 | -16.48 | -2.42 |
| `honey-i-could-carry-you-but-my-arms-ar-aa0ce5461c87.ogg` | 3.80 | -20.17 | -16.32 | -2.50 |
| `honey-i-counted-the-clouds-two-it-s-a-6eb0e5251c5f.ogg` | 3.37 | -20.08 | -16.81 | -2.42 |
| `honey-i-didn-t-mean-to-make-the-star-t-8c054bdc551d.ogg` | 4.85 | -20.39 | -16.72 | -2.48 |
| `honey-i-fell-in-once-the-water-apologi-be9a1c9099a0.ogg` | 3.98 | -20.50 | -16.90 | -2.29 |
| `honey-i-gave-a-thing-back-today-it-fel-43ec1a39270c.ogg` | 4.14 | -20.45 | -16.71 | -2.41 |
| `honey-i-have-a-very-important-job-i-m-274119c8b102.ogg` | 4.49 | -19.96 | -16.48 | -2.37 |
| `honey-i-have-decided-that-rock-is-call-107a43f8fb81.ogg` | 4.67 | -20.23 | -16.40 | -2.57 |
| `honey-i-have-years-of-experience-i-hav-357ee6cc51bf.ogg` | 4.35 | -20.28 | -16.85 | -2.37 |
| `honey-i-hummed-a-note-at-that-tree-it-d76e19530c5c.ogg` | 4.47 | -20.40 | -16.80 | -2.38 |
| `honey-i-kept-one-key-s-worth-of-light-d5b6864f93a6.ogg` | 5.33 | -20.34 | -16.92 | -2.34 |
| `honey-i-m-not-saying-that-rock-is-aliv-0202600b5ebe.ogg` | 4.45 | -20.63 | -16.32 | -2.46 |
| `honey-i-m-not-scared-my-wings-just-do-ca2dbd168c25.ogg` | 4.62 | -20.47 | -16.18 | -2.44 |
| `honey-i-moved-your-hat-you-weren-t-wea-684e3b496909.ogg` | 3.57 | -20.75 | -16.39 | -2.47 |
| `honey-i-once-counted-all-the-grass-the-05fa4330736d.ogg` | 4.40 | -20.31 | -16.46 | -2.55 |
| `honey-i-saw-a-butterfly-do-a-loop-show-83c3431ac359.ogg` | 3.12 | -20.07 | -16.68 | -2.38 |
| `honey-i-swallowed-a-letter-once-it-was-e7619919e661.ogg` | 4.30 | -20.83 | -16.66 | -2.56 |
| `honey-i-told-the-mushroom-a-secret-it-4022c1f3da0d.ogg` | 3.69 | -20.27 | -16.85 | -2.38 |
| `honey-if-a-tree-falls-and-nobody-hears-119febce3347.ogg` | 4.03 | -20.35 | -16.58 | -2.46 |
| `honey-if-anyone-asks-we-were-never-in-b15d699554aa.ogg` | 3.74 | -20.49 | -16.54 | -2.45 |
| `honey-if-you-find-anything-shiny-tell-7c6a47adda07.ogg` | 4.59 | -20.52 | -16.60 | -2.48 |
| `honey-if-you-get-lost-i-ll-find-you-if-2f92ab885d98.ogg` | 4.54 | -20.51 | -16.97 | -2.40 |
| `honey-if-you-hear-footsteps-behind-us-97894b0ffa4d.ogg` | 4.54 | -20.33 | -16.55 | -2.44 |
| `honey-it-s-warm-it-was-always-warm-i-j-25c5358a5bae.ogg` | 4.52 | -20.68 | -16.92 | -2.40 |
| `honey-leaves-are-just-trees-being-dram-b0de40cea03f.ogg` | 3.56 | -20.34 | -16.60 | -2.46 |
| `honey-letterlings-bite-holes-in-words-1d198ba988f0.ogg` | 4.52 | -20.58 | -16.95 | -2.45 |
| `honey-little-bits-of-light-all-over-th-413f4010f952.ogg` | 5.16 | -20.10 | -16.52 | -2.42 |
| `honey-look-behind-you-ha-nothing-imagi-b1eae1785529.ogg` | 4.04 | -20.19 | -16.67 | -2.44 |
| `honey-off-you-go-i-ll-guard-the-island-222b0cf3c376.ogg` | 3.95 | -20.32 | -16.87 | -2.46 |
| `honey-okay-i-have-been-gathering-starl-c8573431e8a5.ogg` | 5.46 | -20.00 | -16.67 | -2.48 |
| `honey-ooh-that-was-not-on-the-map-i-lo-6fe9f59ee3eb.ogg` | 3.97 | -20.05 | -16.44 | -2.53 |
| `honey-put-them-back-with-me-then-the-t-dd0d7c86ac46.ogg` | 4.87 | -20.34 | -16.78 | -2.34 |
| `honey-read-me-the-big-sign-actually-do-f5dba346d891.ogg` | 3.92 | -20.54 | -16.45 | -2.46 |
| `honey-shells-are-just-rocks-with-a-hob-79dc814acce2.ogg` | 2.77 | -19.92 | -16.50 | -2.57 |
| `honey-some-words-are-longer-than-other-d6d5843ebf79.ogg` | 3.72 | -20.58 | -16.42 | -2.36 |
| `honey-something-in-that-pool-blinked-a-de9a36652fb2.ogg` | 4.38 | -20.56 | -16.68 | -2.41 |
| `honey-something-in-the-water-is-collec-7538707f688c.ogg` | 5.94 | -20.12 | -16.30 | -2.44 |
| `honey-something-just-whispered-my-name-18974dec607a.ogg` | 4.68 | -20.24 | -16.92 | -2.31 |
| `honey-something-under-the-ground-just-dd9e1a82db51.ogg` | 4.01 | -20.58 | -16.28 | -2.59 |
| `honey-that-cloud-looks-like-a-spoon-ev-400bd7f9c4e1.ogg` | 4.24 | -20.16 | -16.76 | -2.46 |
| `honey-that-s-fine-that-s-normal-i-do-t-64d8dfb7c88a.ogg` | 4.01 | -20.26 | -16.47 | -2.53 |
| `honey-that-s-three-warm-specks-or-four-bfd320421184.ogg` | 4.83 | -20.54 | -16.56 | -2.49 |
| `honey-that-shell-was-singing-badly-i-c-75520dc70b29.ogg` | 3.49 | -19.97 | -16.89 | -2.27 |
| `honey-that-speck-came-off-the-star-tre-d9afc7eb6acf.ogg` | 4.38 | -20.38 | -16.62 | -2.41 |
| `honey-that-sun-clock-has-one-job-and-i-bb9a2c3c2f4c.ogg` | 4.35 | -20.28 | -16.27 | -2.32 |
| `honey-that-thing-was-hiding-poorly-but-0d07ffce976c.ogg` | 2.92 | -20.05 | -16.71 | -2.40 |
| `honey-that-tree-has-been-following-us-d640b82d46d9.ogg` | 4.91 | -20.29 | -16.41 | -2.46 |
| `honey-that-was-not-there-yesterday-i-c-c07f2d43cc26.ogg` | 3.68 | -20.62 | -16.65 | -2.53 |
| `honey-the-bark-is-cold-in-one-stripe-l-d624ad59b7e4.ogg` | 4.83 | -20.06 | -16.91 | -2.42 |
| `honey-the-grass-is-soft-here-i-ve-been-fca25aa49b6c.ogg` | 5.12 | -20.04 | -16.81 | -2.48 |
| `honey-the-guardian-is-a-big-soft-leaf-19522288f1e2.ogg` | 4.90 | -20.33 | -16.97 | -2.41 |
| `honey-the-lamps-are-lit-for-us-mostly-1efbe3b59788.ogg` | 4.34 | -20.28 | -16.90 | -2.33 |
| `honey-the-letters-keep-rearranging-the-4eec43f9ea6b.ogg` | 5.04 | -20.11 | -16.67 | -2.52 |
| `honey-the-lift-is-just-a-fancy-stairca-49d8f23f3515.ogg` | 3.94 | -20.38 | -16.87 | -2.56 |
| `honey-the-mill-is-very-old-and-very-pr-c945e7ccb7dd.ogg` | 3.22 | -20.01 | -16.37 | -2.46 |
| `honey-the-moon-looks-close-tonight-sho-14f71b751834.ogg` | 2.80 | -20.14 | -16.09 | -2.70 |
| `honey-the-nest-is-empty-i-sleep-in-it-c12b41ca651b.ogg` | 4.60 | -20.16 | -16.79 | -2.45 |
| `honey-the-star-tree-is-asleep-i-checke-285e43187dcd.ogg` | 3.80 | -20.37 | -17.00 | -2.34 |
| `honey-the-tide-keeps-borrowing-the-bea-5a3457f54407.ogg` | 3.74 | -20.03 | -16.36 | -2.42 |
| `honey-the-tide-keeps-bringing-these-ba-d4d98661de48.ogg` | 4.52 | -20.11 | -16.84 | -2.23 |
| `honey-the-trees-are-doing-that-thing-a-5e0902b1bb55.ogg` | 3.75 | -20.10 | -16.71 | -2.54 |
| `honey-the-trees-are-whispering-numbers-df32e363db99.ogg` | 3.92 | -20.20 | -16.55 | -2.43 |
| `honey-the-tune-has-a-wrong-note-in-it-e7f3c6f5828b.ogg` | 4.09 | -20.32 | -16.53 | -2.16 |
| `honey-the-water-s-running-uphill-just-5340df60e43f.ogg` | 4.77 | -20.13 | -16.67 | -2.24 |
| `honey-the-wheel-turned-backwards-for-a-9bf9c7b5b366.ogg` | 4.16 | -20.56 | -16.56 | -2.49 |
| `honey-the-wind-is-humming-a-tune-i-kno-93a92fb88234.ogg` | 4.66 | -20.15 | -16.52 | -2.47 |
| `honey-these-stones-are-warm-either-geo-8734e3ebc411.ogg` | 5.12 | -20.32 | -16.73 | -2.42 |
| `honey-these-trees-keep-saying-she-know-295effe78599.ogg` | 5.02 | -19.96 | -16.91 | -2.41 |
| `honey-this-is-the-star-tree-i-have-bee-71b9ed46fbf3.ogg` | 4.93 | -19.92 | -16.57 | -2.44 |
| `honey-this-is-where-the-wishes-go-and-aad43ad88a6e.ogg` | 4.68 | -20.05 | -16.89 | -2.45 |
| `honey-this-meadow-is-suspiciously-well-6ae6e8411951.ogg` | 3.92 | -20.52 | -16.53 | -2.38 |
| `honey-this-place-smells-like-moonlight-6e3b6c3efa96.ogg` | 3.49 | -19.94 | -16.25 | -2.58 |
| `honey-try-again-i-ll-pretend-i-wasn-t-5f5b6341d22e.ogg` | 4.15 | -20.36 | -16.63 | -2.36 |
| `honey-warm-speck-wet-pocket-this-is-a-92ab66356f2d.ogg` | 4.03 | -20.29 | -16.55 | -2.43 |
| `honey-water-goes-down-that-is-the-whol-78c0473e70bc.ogg` | 3.85 | -20.61 | -16.85 | -2.48 |
| `honey-we-are-absolutely-not-supposed-t-28fbac08bae8.ogg` | 3.77 | -20.46 | -16.81 | -2.46 |
| `honey-well-the-good-news-is-nobody-is-6639157f994c.ogg` | 5.01 | -20.50 | -16.84 | -2.47 |
| `honey-whatever-s-in-there-it-s-been-wa-726c8608a743.ogg` | 4.26 | -20.49 | -16.37 | -2.41 |
| `honey-wind-up-here-has-been-saying-my-bf2761421617.ogg` | 4.26 | -20.38 | -16.51 | -2.44 |
| `honey-words-are-just-letters-standing-40ba3d4d62c9.ogg` | 4.50 | -20.32 | -16.97 | -2.43 |
| `honey-you-did-the-thing-i-believed-in-22f9b13b0e34.ogg` | 3.99 | -20.03 | -16.62 | -2.47 |
| `honey-you-didn-t-hear-this-from-me-but-d3f876a9d42a.ogg` | 4.48 | -20.21 | -16.64 | -2.44 |
| `honey-you-found-a-secret-i-found-it-fi-db24eb5513ac.ogg` | 4.07 | -20.51 | -16.48 | -2.51 |
| `honey-you-put-the-stars-back-i-ll-put-8dfd80ee7b65.ogg` | 3.96 | -20.60 | -16.64 | -2.46 |
| `honey-you-re-getting-close-to-a-questi-9c3d1ad174ee.ogg` | 4.78 | -20.27 | -16.74 | -2.49 |
| `hour-dawn.ogg` | 4.03 | -20.37 | -16.69 | -2.49 |
| `hour-dusk.ogg` | 3.84 | -20.14 | -16.86 | -2.42 |
| `hour-golden.ogg` | 3.97 | -20.25 | -16.52 | -2.45 |
| `hour-green-noon.ogg` | 3.58 | -20.67 | -16.17 | -2.49 |
| `hour-hint.ogg` | 4.91 | -20.30 | -16.44 | -2.44 |
| `hour-low-tide.ogg` | 4.36 | -20.42 | -16.92 | -2.41 |
| `hour-mist.ogg` | 4.62 | -20.51 | -16.72 | -2.37 |
| `hour-night.ogg` | 3.75 | -19.94 | -16.30 | -2.54 |
| `landmark-cove.ogg` | 5.36 | -19.98 | -16.24 | -2.36 |
| `landmark-falls.ogg` | 4.62 | -20.67 | -16.53 | -2.37 |
| `landmark-grove.ogg` | 5.61 | -20.17 | -16.32 | -2.41 |
| `landmark-peaks.ogg` | 3.79 | -20.78 | -16.72 | -2.07 |
| `landmark-words.ogg` | 4.58 | -20.23 | -16.50 | -2.44 |
| `line-08178097.ogg` | 3.75 | -20.04 | -16.15 | -2.43 |
| `line-e236523d.ogg` | 4.93 | -20.55 | -16.59 | -2.39 |
| `loot-line-0f555435.ogg` | 6.03 | -20.63 | -17.07 | -2.44 |
| `loot-line-40ed15be.ogg` | 4.71 | -20.33 | -16.52 | -2.52 |
| `market-line-699c298c.ogg` | 4.77 | -20.44 | -16.61 | -2.44 |
| `market-line-b72fcb6c.ogg` | 3.71 | -20.32 | -16.21 | -2.46 |
| `market-line-e0dd60c9.ogg` | 5.07 | -20.89 | -16.59 | -2.46 |
| `market-line-f5750a4a.ogg` | 4.52 | -19.94 | -16.40 | -2.41 |
| `market-pay-2fc6c173.ogg` | 4.72 | -20.25 | -16.09 | -2.30 |
| `market-pay-36a43318.ogg` | 5.72 | -20.32 | -16.18 | -2.49 |
| `market-pay-78a87abd.ogg` | 4.42 | -20.60 | -16.31 | -2.31 |
| `market-pay-7ccb2f9a.ogg` | 4.80 | -20.31 | -16.01 | -2.42 |
| `market-poor-012137c2.ogg` | 5.58 | -20.56 | -16.46 | -2.43 |
| `market-poor-02132e67.ogg` | 5.56 | -20.54 | -16.47 | -2.39 |
| `market-poor-051e21bd.ogg` | 5.61 | -20.46 | -16.48 | -2.42 |
| `market-poor-085e31de.ogg` | 5.68 | -20.34 | -16.55 | -2.46 |
| `market-poor-0ba8d263.ogg` | 5.58 | -20.56 | -16.46 | -2.51 |
| `market-poor-0e40f673.ogg` | 5.38 | -20.50 | -16.55 | -2.29 |
| `market-poor-132b37f9.ogg` | 5.50 | -20.51 | -16.45 | -2.42 |
| `market-poor-14131f9d.ogg` | 5.55 | -20.57 | -16.47 | -2.41 |
| `market-poor-15314848.ogg` | 5.58 | -20.49 | -16.63 | -2.36 |
| `market-poor-1b4de70a.ogg` | 5.63 | -20.42 | -16.54 | -2.40 |
| `market-poor-1b6f1722.ogg` | 5.53 | -20.54 | -16.46 | -2.48 |
| `market-poor-200392ec.ogg` | 5.54 | -20.23 | -16.67 | -2.45 |
| `market-poor-20bc1637.ogg` | 5.55 | -20.54 | -16.45 | -2.47 |
| `market-poor-212ebfcc.ogg` | 5.68 | -20.71 | -16.46 | -2.36 |
| `market-poor-21cef763.ogg` | 5.98 | -20.54 | -16.41 | -2.39 |
| `market-poor-21f853e0.ogg` | 5.71 | -20.39 | -16.47 | -2.42 |
| `market-poor-229bff44.ogg` | 5.50 | -20.54 | -16.51 | -2.41 |
| `market-poor-2412ad3f.ogg` | 5.47 | -20.57 | -16.55 | -2.42 |
| `market-poor-24976768.ogg` | 5.45 | -20.39 | -16.40 | -2.50 |
| `market-poor-256d85f6.ogg` | 5.15 | -20.57 | -16.46 | -2.48 |
| `market-poor-29cdfdaf.ogg` | 5.60 | -20.66 | -16.39 | -2.40 |
| `market-poor-2b4b79ab.ogg` | 5.42 | -20.47 | -16.48 | -2.38 |
| `market-poor-2d593265.ogg` | 5.10 | -20.71 | -16.42 | -2.36 |
| `market-poor-32457b16.ogg` | 5.13 | -20.60 | -16.45 | -2.36 |
| `market-poor-35830a4b.ogg` | 5.57 | -20.47 | -16.37 | -2.49 |
| `market-poor-35f3cd46.ogg` | 5.28 | -20.49 | -16.40 | -2.42 |
| `market-poor-36a458f2.ogg` | 5.33 | -20.74 | -16.36 | -2.46 |
| `market-poor-3ccd9b29.ogg` | 5.47 | -20.37 | -16.47 | -2.48 |
| `market-poor-3f22257c.ogg` | 5.55 | -20.43 | -16.49 | -2.44 |
| `market-poor-412aa970.ogg` | 5.50 | -20.52 | -16.47 | -2.44 |
| `market-poor-47b94111.ogg` | 5.14 | -20.74 | -16.46 | -2.48 |
| `market-poor-4913581d.ogg` | 5.53 | -20.64 | -16.44 | -2.36 |
| `market-poor-499d0e42.ogg` | 5.57 | -20.38 | -16.50 | -2.42 |
| `market-poor-4afd133f.ogg` | 5.50 | -20.40 | -16.56 | -2.52 |
| `market-poor-4f461425.ogg` | 5.78 | -20.70 | -16.32 | -2.45 |
| `market-poor-4f5edc7a.ogg` | 5.70 | -20.56 | -16.56 | -2.39 |
| `market-poor-4f838a7d.ogg` | 5.45 | -20.40 | -16.60 | -2.47 |
| `market-poor-54dad9a9.ogg` | 5.65 | -20.63 | -16.50 | -2.40 |
| `market-poor-557229ab.ogg` | 5.83 | -20.53 | -16.53 | -2.44 |
| `market-poor-56e17785.ogg` | 5.36 | -20.53 | -16.55 | -2.47 |
| `market-poor-58770691.ogg` | 5.14 | -20.55 | -16.55 | -2.40 |
| `market-poor-6413331c.ogg` | 5.48 | -20.39 | -16.65 | -2.43 |
| `market-poor-64198965.ogg` | 5.60 | -20.60 | -16.39 | -2.49 |
| `market-poor-64b2fb20.ogg` | 5.58 | -20.50 | -16.56 | -2.37 |
| `market-poor-68e94cd7.ogg` | 5.27 | -20.79 | -16.45 | -2.47 |
| `market-poor-69531f91.ogg` | 5.60 | -20.38 | -16.65 | -2.48 |
| `market-poor-6a14068b.ogg` | 5.63 | -20.44 | -16.51 | -2.49 |
| `market-poor-6b0b7d68.ogg` | 5.00 | -20.54 | -16.45 | -2.50 |
| `market-poor-6bce2338.ogg` | 5.43 | -20.48 | -16.39 | -2.35 |
| `market-poor-6df36349.ogg` | 5.36 | -20.58 | -16.39 | -2.45 |
| `market-poor-743ded18.ogg` | 5.50 | -20.61 | -16.40 | -2.39 |
| `market-poor-75775b84.ogg` | 5.80 | -20.71 | -16.19 | -2.43 |
| `market-poor-7824af49.ogg` | 5.66 | -20.42 | -16.55 | -2.38 |
| `market-poor-7839e584.ogg` | 5.30 | -20.50 | -16.51 | -2.50 |
| `market-poor-78691c04.ogg` | 5.65 | -20.43 | -16.45 | -2.43 |
| `market-poor-796db69d.ogg` | 5.19 | -20.45 | -16.57 | -2.46 |
| `market-poor-79a2180b.ogg` | 5.88 | -20.53 | -16.43 | -2.40 |
| `market-poor-7ea333e2.ogg` | 5.62 | -20.55 | -16.42 | -2.41 |
| `market-poor-7ed59687.ogg` | 5.58 | -20.40 | -16.53 | -2.41 |
| `market-poor-7f1a1397.ogg` | 5.28 | -20.56 | -16.50 | -2.38 |
| `market-poor-7f9693f0.ogg` | 5.63 | -20.39 | -16.46 | -2.44 |
| `market-poor-7fe9bfd1.ogg` | 5.40 | -20.49 | -16.39 | -2.44 |
| `market-poor-80d1b9cd.ogg` | 5.54 | -20.46 | -16.42 | -2.43 |
| `market-poor-820adc96.ogg` | 5.58 | -20.48 | -16.50 | -2.36 |
| `market-poor-85ae28eb.ogg` | 5.47 | -20.57 | -16.48 | -2.46 |
| `market-poor-8a4c8955.ogg` | 5.40 | -20.47 | -16.52 | -2.37 |
| `market-poor-8a53ec86.ogg` | 5.66 | -20.58 | -16.41 | -2.38 |
| `market-poor-9987548b.ogg` | 5.52 | -20.63 | -16.46 | -2.31 |
| `market-poor-99ce14c3.ogg` | 5.65 | -20.67 | -16.58 | -2.39 |
| `market-poor-9d702ead.ogg` | 5.60 | -20.67 | -16.43 | -2.44 |
| `market-poor-9e503e84.ogg` | 5.56 | -20.29 | -16.66 | -2.42 |
| `market-poor-9f3a4666.ogg` | 5.65 | -20.73 | -16.47 | -2.50 |
| `market-poor-a0270d0e.ogg` | 5.58 | -20.47 | -16.48 | -2.45 |
| `market-poor-a2a387d0.ogg` | 5.54 | -20.51 | -16.64 | -2.45 |
| `market-poor-a54c1be8.ogg` | 5.53 | -20.34 | -16.41 | -2.45 |
| `market-poor-a58aee7a.ogg` | 5.53 | -20.51 | -16.45 | -2.45 |
| `market-poor-afca1cba.ogg` | 5.58 | -20.38 | -16.54 | -2.45 |
| `market-poor-b09a0f8f.ogg` | 5.90 | -20.46 | -16.44 | -2.39 |
| `market-poor-b2352571.ogg` | 5.80 | -20.66 | -16.40 | -2.44 |
| `market-poor-b492fea4.ogg` | 5.45 | -20.48 | -16.47 | -2.43 |
| `market-poor-b671b898.ogg` | 5.75 | -20.62 | -16.43 | -2.43 |
| `market-poor-b6cbfda8.ogg` | 5.41 | -20.74 | -16.51 | -2.44 |
| `market-poor-ba96a49b.ogg` | 5.30 | -20.60 | -16.54 | -2.49 |
| `market-poor-baca2371.ogg` | 5.63 | -20.44 | -16.47 | -2.34 |
| `market-poor-c0939831.ogg` | 5.58 | -20.39 | -16.66 | -2.42 |
| `market-poor-c4768eeb.ogg` | 5.22 | -20.52 | -16.41 | -2.41 |
| `market-poor-c48d4855.ogg` | 5.53 | -20.69 | -16.43 | -2.46 |
| `market-poor-c80aa259.ogg` | 5.42 | -20.42 | -16.46 | -2.42 |
| `market-poor-ca7eadeb.ogg` | 5.32 | -20.47 | -16.50 | -2.43 |
| `market-poor-ceec3713.ogg` | 5.53 | -20.31 | -16.55 | -2.44 |
| `market-poor-d19e250b.ogg` | 5.13 | -20.35 | -16.50 | -2.44 |
| `market-poor-d2ea16b6.ogg` | 5.45 | -20.60 | -16.45 | -2.43 |
| `market-poor-d465fdce.ogg` | 5.65 | -20.59 | -16.52 | -2.31 |
| `market-poor-d8266fb0.ogg` | 5.85 | -20.59 | -16.44 | -2.35 |
| `market-poor-da71518a.ogg` | 5.62 | -20.60 | -16.44 | -2.41 |
| `market-poor-e05850ec.ogg` | 5.55 | -20.73 | -16.46 | -2.38 |
| `market-poor-e08f0d23.ogg` | 5.50 | -20.30 | -16.64 | -2.41 |
| `market-poor-e110d250.ogg` | 5.42 | -20.43 | -16.40 | -2.42 |
| `market-poor-e5ad1263.ogg` | 5.17 | -20.73 | -16.36 | -2.42 |
| `market-poor-e5cb4132.ogg` | 5.42 | -20.47 | -16.47 | -2.44 |
| `market-poor-e7ec8ec5.ogg` | 5.48 | -20.48 | -16.50 | -2.41 |
| `market-poor-e944f42b.ogg` | 5.63 | -20.59 | -16.50 | -2.41 |
| `market-poor-ea7ec5cf.ogg` | 5.40 | -20.34 | -16.46 | -2.44 |
| `market-poor-ef438235.ogg` | 5.38 | -20.52 | -16.45 | -2.49 |
| `market-poor-f089f657.ogg` | 5.56 | -20.66 | -16.36 | -2.39 |
| `market-poor-f08abc46.ogg` | 5.70 | -20.38 | -16.61 | -2.48 |
| `market-poor-fa7cd262.ogg` | 5.30 | -20.56 | -16.53 | -2.27 |
| `market-poor-fad53ab8.ogg` | 5.65 | -20.60 | -16.42 | -2.34 |
| `market-poor-fbd0ade2.ogg` | 5.42 | -20.43 | -16.46 | -2.44 |
| `market-poor-fe2c58ec.ogg` | 5.50 | -20.56 | -16.37 | -2.39 |
| `market-price-19a0fea6.ogg` | 4.17 | -20.56 | -16.55 | -2.32 |
| `market-price-b886636c.ogg` | 4.42 | -20.54 | -16.56 | -2.41 |
| `market-price-d183cabe.ogg` | 4.54 | -20.41 | -16.68 | -2.41 |
| `market-price-ee880537.ogg` | 5.45 | -20.84 | -16.37 | -2.32 |
| `meadow-arch.ogg` | 3.47 | -20.28 | -16.38 | -2.49 |
| `meadow-return-ask.ogg` | 6.23 | -24.81 | -16.99 | -2.39 |
| `meadow-return-hint.ogg` | 4.78 | -24.93 | -16.99 | -2.39 |
| `meadow-return-lit.ogg` | 4.42 | -24.04 | -16.49 | -2.42 |
| `moon-line-12777c9a.ogg` | 5.46 | -21.00 | -16.61 | -2.43 |
| `moon-line-b0e76652.ogg` | 4.17 | -20.97 | -16.94 | -2.48 |
| `moon-line-b8ef8966.ogg` | 4.44 | -20.18 | -16.33 | -2.37 |
| `moon-line-ca4b0984.ogg` | 3.79 | -20.37 | -16.54 | -2.40 |
| `moon-line-f4a8eb0c.ogg` | 4.12 | -20.94 | -16.87 | -2.43 |
| `number-word-4db2c1df.ogg` | 1.38 | -20.57 | -16.29 | -2.54 |
| `number-word-5cf896e6.ogg` | 1.49 | -20.05 | -16.27 | -2.63 |
| `number-word-885c39ac.ogg` | 1.54 | -19.99 | -16.95 | -2.05 |
| `number-word-8a13a01d.ogg` | 1.52 | -19.96 | -16.74 | -2.57 |
| `number-word-9f8f7eec.ogg` | 1.34 | -20.08 | -16.97 | -2.50 |
| `number-word-a00bbe56.ogg` | 1.46 | -20.03 | -16.53 | -2.52 |
| `number-word-ad782ecd.ogg` | 1.40 | -20.10 | -16.00 | -2.94 |
| `number-word-b4ddce18.ogg` | 1.42 | -20.00 | -16.14 | -2.58 |
| `number-word-b521f939.ogg` | 1.30 | -20.08 | -16.58 | -2.54 |
| `number-word-bec9703f.ogg` | 1.32 | -20.01 | -17.23 | -2.45 |
| `number-word-c1777d8e.ogg` | 1.62 | -20.02 | -16.60 | -2.46 |
| `number-word-cc5a0c50.ogg` | 1.46 | -20.06 | -16.63 | -2.58 |
| `number-word-d479fa0e.ogg` | 1.25 | -20.04 | -16.65 | -2.54 |
| `number-word-dd356244.ogg` | 1.42 | -20.04 | -16.16 | -2.34 |
| `number-word-fc955a19.ogg` | 1.58 | -20.07 | -16.30 | -2.60 |
| `number-word-fe05bcdc.ogg` | 1.29 | -20.00 | -16.41 | -2.58 |
| `opening-bud-9b2c114f.ogg` | 5.39 | -20.42 | -16.60 | -2.47 |
| `opening-cinematic-one.ogg` | 3.67 | -20.63 | -16.78 | -2.17 |
| `opening-cinematic-three.ogg` | 4.42 | -20.49 | -16.64 | -2.45 |
| `opening-cinematic-two.ogg` | 4.81 | -20.02 | -16.41 | -2.42 |
| `opening-cold-open-ahem.ogg` | 2.99 | -20.14 | -16.51 | -2.34 |
| `opening-cold-open-sunbeams.ogg` | 3.10 | -20.05 | -16.72 | -2.39 |
| `opening-grove-c5a4a514.ogg` | 3.54 | -20.38 | -16.51 | -2.18 |
| `opening-guide-4f1d8a2c.ogg` | 6.77 | -20.41 | -16.54 | -2.50 |
| `opening-intro-751e932a.ogg` | 6.29 | -20.66 | -16.39 | -2.23 |
| `opening-jump-3ce0a712.ogg` | 3.20 | -19.95 | -16.44 | -2.42 |
| `opening-lantern-ask.ogg` | 8.31 | -24.50 | -16.86 | -2.39 |
| `opening-lantern-dark.ogg` | 4.56 | -24.08 | -16.82 | -2.40 |
| `opening-lantern-grove.ogg` | 5.23 | -24.01 | -16.98 | -2.36 |
| `opening-lantern-lit.ogg` | 4.73 | -24.49 | -16.84 | -2.36 |
| `opening-lantern-near.ogg` | 4.70 | -24.16 | -16.66 | -2.33 |
| `opening-lantern-next.ogg` | 4.37 | -24.40 | -16.58 | -2.50 |
| `opening-lantern-wick-near.ogg` | 4.50 | -24.46 | -16.95 | -2.47 |
| `opening-lantern-wick-take.ogg` | 5.77 | -24.27 | -16.92 | -2.30 |
| `opening-lantern-words.ogg` | 5.34 | -24.01 | -16.45 | -2.51 |
| `opening-mossy-7e6e3a7f.ogg` | 4.60 | -20.03 | -16.63 | -2.29 |
| `opening-one-21bd69ea.ogg` | 4.31 | -20.32 | -16.39 | -2.39 |
| `opening-rescue-7a2c914e.ogg` | 6.14 | -20.03 | -16.60 | -2.44 |
| `opening-return-8c29b2b8.ogg` | 4.39 | -20.04 | -16.35 | -2.48 |
| `opening-spark-found.ogg` | 5.52 | -20.32 | -16.56 | -2.42 |
| `opening-spark-hint.ogg` | 3.50 | -20.23 | -16.75 | -2.37 |
| `opening-starling-dbb4bdaf.ogg` | 5.47 | -20.35 | -16.22 | -2.36 |
| `opening-three-addf58c5.ogg` | 4.76 | -20.41 | -16.65 | -2.43 |
| `opening-two-8bf026f4.ogg` | 2.76 | -20.07 | -16.31 | -2.51 |
| `pattern-again.ogg` | 2.07 | -19.97 | -16.04 | -2.61 |
| `pattern-watch.ogg` | 3.90 | -20.35 | -16.47 | -2.44 |
| `phoneme-0c731a5f.ogg` | 1.53 | -20.04 | -16.42 | -2.61 |
| `phoneme-10133f79.ogg` | 1.41 | -19.93 | -16.24 | -2.43 |
| `phoneme-1107c345.ogg` | 1.27 | -20.01 | -16.65 | -2.50 |
| `phoneme-348a3f15.ogg` | 1.30 | -20.01 | -16.87 | -2.39 |
| `phoneme-40fa37ec.ogg` | 1.56 | -20.04 | -16.21 | -2.54 |
| `phoneme-482acf60.ogg` | 1.36 | -20.07 | -16.80 | -2.41 |
| `phoneme-4acb05bf.ogg` | 1.33 | -20.03 | -16.18 | -2.53 |
| `phoneme-52b5f606.ogg` | 1.19 | -19.98 | -16.61 | -2.49 |
| `phoneme-7f88bb68.ogg` | 1.47 | -20.03 | -15.98 | -2.63 |
| `phoneme-85781735.ogg` | 1.57 | -19.98 | -15.71 | -2.55 |
| `phoneme-8f16126d.ogg` | 1.26 | -20.11 | -16.38 | -2.69 |
| `phoneme-91223fd1.ogg` | 1.18 | -20.01 | -15.91 | -3.29 |
| `phoneme-ba49ace7.ogg` | 1.47 | -20.01 | -16.60 | -2.49 |
| `phoneme-bf9661de.ogg` | 1.59 | -19.99 | -16.86 | -2.56 |
| `phoneme-d4543b4f.ogg` | 1.39 | -20.09 | -16.58 | -2.46 |
| `phoneme-da3fbbe6.ogg` | 1.63 | -19.99 | -16.55 | -2.55 |
| `phoneme-dbe6cae2.ogg` | 1.54 | -19.93 | -15.97 | -3.05 |
| `phoneme-e80b2d26.ogg` | 1.47 | -19.98 | -16.12 | -2.97 |
| `phoneme-f6949a8c.ogg` | 1.47 | -20.05 | -16.55 | -2.63 |
| `phoneme-f96349da.ogg` | 1.36 | -20.11 | -16.08 | -2.39 |
| `physical-hint-grove-b.ogg` | 4.07 | -20.26 | -16.64 | -2.43 |
| `physical-hint-grove-cat.ogg` | 3.48 | -20.17 | -16.65 | -2.33 |
| `physical-hint-grove-f.ogg` | 5.25 | -20.39 | -16.51 | -2.58 |
| `physical-hint-grove-m.ogg` | 4.64 | -19.97 | -16.57 | -2.22 |
| `physical-hint-grove-sun.ogg` | 4.27 | -20.52 | -16.99 | -2.42 |
| `physical-hint-meadow-color.ogg` | 4.60 | -20.15 | -16.67 | -2.41 |
| `physical-hint-meadow-shape.ogg` | 4.95 | -20.07 | -16.85 | -2.31 |
| `physical-hint-peaks-echo.ogg` | 3.70 | -23.91 | -16.96 | -2.37 |
| `physical-hint-words-echo.ogg` | 3.81 | -24.08 | -16.74 | -2.43 |
| `physical-prompt-grove-b.ogg` | 4.58 | -20.04 | -16.76 | -2.44 |
| `physical-prompt-grove-cat.ogg` | 5.20 | -20.44 | -16.62 | -2.38 |
| `physical-prompt-grove-f.ogg` | 4.68 | -20.03 | -16.89 | -2.48 |
| `physical-prompt-grove-m.ogg` | 4.72 | -19.84 | -16.25 | -2.46 |
| `physical-prompt-grove-sun.ogg` | 4.11 | -20.67 | -16.46 | -2.55 |
| `physical-prompt-meadow-color.ogg` | 3.43 | -20.35 | -16.54 | -2.42 |
| `physical-prompt-meadow-shape.ogg` | 4.75 | -19.99 | -16.57 | -2.39 |
| `physical-prompt-peaks-echo.ogg` | 3.85 | -23.73 | -16.95 | -2.37 |
| `physical-prompt-words-echo.ogg` | 4.42 | -24.23 | -16.55 | -2.50 |
| `pinch-boot-pair.ogg` | 7.70 | -20.13 | -16.11 | -2.42 |
| `pinch-boot.ogg` | 5.87 | -20.25 | -16.25 | -2.49 |
| `pinch-bottle.ogg` | 5.58 | -20.35 | -16.35 | -2.46 |
| `pinch-bucket.ogg` | 5.36 | -20.20 | -16.21 | -2.23 |
| `pinch-hello.ogg` | 5.52 | -20.01 | -15.93 | -2.55 |
| `pinch-late.ogg` | 4.60 | -20.25 | -16.12 | -2.36 |
| `pinch-starfish.ogg` | 5.54 | -20.15 | -16.17 | -2.51 |
| `pinch-tree.ogg` | 5.84 | -20.08 | -16.18 | -2.40 |
| `pinch-weather.ogg` | 6.91 | -20.35 | -16.13 | -2.42 |
| `pip-hello.ogg` | 6.75 | -20.50 | -16.39 | -2.33 |
| `praise-47aa2927.ogg` | 1.52 | -19.97 | -15.97 | -2.75 |
| `praise-starberry.ogg` | 2.79 | -20.14 | -16.43 | -2.19 |
| `puzzle-choice-5a9213b1.ogg` | 1.23 | -20.02 | -16.64 | -2.43 |
| `puzzle-choice-706a483d.ogg` | 1.22 | -20.10 | -16.81 | -2.63 |
| `puzzle-choice-80c3d7b3.ogg` | 1.20 | -20.00 | -16.99 | -2.59 |
| `puzzle-choice-a44b3377.ogg` | 1.27 | -20.02 | -16.87 | -2.36 |
| `puzzle-choice-a7ce5b0c.ogg` | 1.35 | -20.63 | -15.99 | -2.74 |
| `puzzle-choice-f2fc9e17.ogg` | 1.35 | -20.08 | -16.55 | -2.54 |
| `puzzle-choice-fd0aa934.ogg` | 1.26 | -20.16 | -16.26 | -3.27 |
| `puzzle-hint-12740130.ogg` | 9.54 | -20.03 | -16.16 | -2.44 |
| `puzzle-hint-16a16116.ogg` | 4.18 | -20.65 | -15.95 | -2.46 |
| `puzzle-hint-259266b9.ogg` | 5.12 | -20.24 | -16.27 | -2.41 |
| `puzzle-hint-260ae0a7.ogg` | 8.29 | -20.34 | -16.31 | -2.27 |
| `puzzle-hint-2de21326.ogg` | 5.30 | -20.03 | -16.48 | -2.37 |
| `puzzle-hint-46aeff06.ogg` | 6.95 | -20.02 | -16.62 | -2.41 |
| `puzzle-hint-4974e530.ogg` | 4.25 | -20.74 | -16.15 | -2.40 |
| `puzzle-hint-5e633ae9.ogg` | 6.04 | -19.86 | -16.41 | -2.26 |
| `puzzle-hint-738b74f3.ogg` | 8.28 | -20.11 | -16.23 | -2.36 |
| `puzzle-hint-7ccaf8e1.ogg` | 7.16 | -20.29 | -16.44 | -2.34 |
| `puzzle-hint-82442cc9.ogg` | 6.01 | -20.24 | -16.15 | -2.41 |
| `puzzle-hint-9266b1b2.ogg` | 6.32 | -20.05 | -16.50 | -2.38 |
| `puzzle-hint-955d3678.ogg` | 5.50 | -20.06 | -16.27 | -2.29 |
| `puzzle-hint-9b2aae62.ogg` | 5.85 | -20.17 | -16.73 | -2.28 |
| `puzzle-hint-9e5c1e25.ogg` | 6.03 | -20.37 | -16.74 | -2.38 |
| `puzzle-hint-c7ba5995.ogg` | 10.89 | -20.07 | -16.28 | -2.37 |
| `puzzle-hint-cff802ca.ogg` | 6.24 | -19.90 | -16.71 | -2.36 |
| `puzzle-hint-d097f664.ogg` | 4.59 | -20.49 | -16.75 | -1.75 |
| `puzzle-hint-d6dcf3e4.ogg` | 9.97 | -20.01 | -16.30 | -2.41 |
| `puzzle-hint-da4f19aa.ogg` | 3.89 | -20.46 | -16.12 | -2.44 |
| `puzzle-hint-dfc59abc.ogg` | 9.78 | -19.86 | -16.23 | -2.44 |
| `puzzle-hint-e0cc174e.ogg` | 5.80 | -19.84 | -16.19 | -2.38 |
| `puzzle-hint-f4c26205.ogg` | 7.11 | -20.22 | -16.34 | -2.26 |
| `puzzle-hint-ff371e0f.ogg` | 7.49 | -20.19 | -16.40 | -2.36 |
| `puzzle-instruction-03b6eae3.ogg` | 7.71 | -20.33 | -16.32 | -2.41 |
| `puzzle-instruction-12f92876.ogg` | 12.62 | -20.16 | -16.35 | -2.40 |
| `puzzle-instruction-20227e7a.ogg` | 6.59 | -20.05 | -16.52 | -2.33 |
| `puzzle-instruction-2a66b1df.ogg` | 10.52 | -20.10 | -16.42 | -2.39 |
| `puzzle-instruction-3146f3b1.ogg` | 8.98 | -20.24 | -16.44 | -2.35 |
| `puzzle-instruction-3b2ee3de.ogg` | 11.57 | -20.04 | -16.21 | -2.35 |
| `puzzle-instruction-56b37f68.ogg` | 7.80 | -20.33 | -16.21 | -2.40 |
| `puzzle-instruction-57136909.ogg` | 10.80 | -20.18 | -16.26 | -2.04 |
| `puzzle-instruction-5d77e8b3.ogg` | 10.18 | -20.10 | -16.18 | -2.45 |
| `puzzle-instruction-5feddfa0.ogg` | 10.78 | -20.34 | -16.23 | -2.35 |
| `puzzle-instruction-62171f01.ogg` | 10.85 | -20.15 | -16.27 | -2.40 |
| `puzzle-instruction-6a7ec471.ogg` | 10.37 | -19.88 | -16.30 | -2.31 |
| `puzzle-instruction-700524f1.ogg` | 10.03 | -20.27 | -16.45 | -2.39 |
| `puzzle-instruction-7e8623ac.ogg` | 12.92 | -20.02 | -16.27 | -2.40 |
| `puzzle-instruction-8963e186.ogg` | 7.60 | -20.19 | -16.28 | -2.50 |
| `puzzle-instruction-8bc40798.ogg` | 9.52 | -20.25 | -16.29 | -2.38 |
| `puzzle-instruction-93bfde78.ogg` | 8.80 | -20.25 | -16.22 | -2.41 |
| `puzzle-instruction-9940841c.ogg` | 12.42 | -19.94 | -16.25 | -2.29 |
| `puzzle-instruction-cd1f67cb.ogg` | 14.25 | -20.02 | -16.32 | -2.36 |
| `puzzle-instruction-f9f33b0d.ogg` | 7.65 | -20.31 | -16.58 | -2.45 |
| `puzzle-replay-8e41795d.ogg` | 5.84 | -20.39 | -16.36 | -2.21 |
| `puzzle-round-006d33d9.ogg` | 3.94 | -20.52 | -16.33 | -2.41 |
| `puzzle-round-00af8fba.ogg` | 4.36 | -20.42 | -16.69 | -2.43 |
| `puzzle-round-06bde95a.ogg` | 2.58 | -20.27 | -16.59 | -2.47 |
| `puzzle-round-0b2bd3a5.ogg` | 4.24 | -20.73 | -16.53 | -2.35 |
| `puzzle-round-0c839eca.ogg` | 4.27 | -20.41 | -16.19 | -2.42 |
| `puzzle-round-13786765.ogg` | 3.62 | -20.23 | -16.42 | -2.43 |
| `puzzle-round-14848f2d.ogg` | 4.57 | -19.72 | -16.23 | -2.31 |
| `puzzle-round-182e773e.ogg` | 3.39 | -20.53 | -16.45 | -2.42 |
| `puzzle-round-1aeb2a89.ogg` | 5.16 | -20.12 | -16.49 | -2.30 |
| `puzzle-round-23b6233e.ogg` | 2.95 | -19.97 | -16.49 | -2.56 |
| `puzzle-round-25ceaba0.ogg` | 3.60 | -20.41 | -16.69 | -2.38 |
| `puzzle-round-299228e4.ogg` | 5.94 | -20.20 | -16.23 | -2.45 |
| `puzzle-round-331f8b89.ogg` | 5.84 | -20.09 | -16.38 | -2.36 |
| `puzzle-round-369bce74.ogg` | 3.95 | -20.60 | -16.34 | -2.58 |
| `puzzle-round-3dbdfc50.ogg` | 2.72 | -20.02 | -16.41 | -2.65 |
| `puzzle-round-3ef1faed.ogg` | 4.34 | -20.58 | -16.56 | -2.38 |
| `puzzle-round-42f85656.ogg` | 4.72 | -20.23 | -16.28 | -2.45 |
| `puzzle-round-43ce111a.ogg` | 3.44 | -19.89 | -16.54 | -2.34 |
| `puzzle-round-47da655b.ogg` | 5.44 | -20.51 | -16.45 | -2.40 |
| `puzzle-round-4ddd03aa.ogg` | 4.19 | -20.20 | -16.74 | -2.43 |
| `puzzle-round-4f31d0c2.ogg` | 3.67 | -20.27 | -16.64 | -2.42 |
| `puzzle-round-538d2a04.ogg` | 3.94 | -20.75 | -16.56 | -2.38 |
| `puzzle-round-5a24fd2e.ogg` | 5.94 | -20.21 | -16.29 | -2.41 |
| `puzzle-round-5bc89c85.ogg` | 2.74 | -20.02 | -16.54 | -2.37 |
| `puzzle-round-62c1c7ba.ogg` | 3.00 | -20.01 | -16.51 | -2.49 |
| `puzzle-round-62fcc5c2.ogg` | 3.75 | -20.29 | -16.26 | -2.51 |
| `puzzle-round-67ed0580.ogg` | 3.97 | -20.75 | -16.63 | -2.32 |
| `puzzle-round-6b1cb37b.ogg` | 3.16 | -19.78 | -16.57 | -2.30 |
| `puzzle-round-6bc8b757.ogg` | 4.21 | -20.55 | -16.43 | -2.39 |
| `puzzle-round-8f4c121f.ogg` | 3.47 | -20.34 | -16.47 | -2.45 |
| `puzzle-round-91315a99.ogg` | 3.81 | -20.18 | -16.19 | -2.51 |
| `puzzle-round-95ed462d.ogg` | 3.06 | -20.06 | -16.18 | -2.65 |
| `puzzle-round-974a99b3.ogg` | 2.60 | -19.97 | -16.65 | -2.64 |
| `puzzle-round-a456f34d.ogg` | 3.05 | -19.97 | -16.26 | -2.36 |
| `puzzle-round-a654d489.ogg` | 4.25 | -20.02 | -16.48 | -2.45 |
| `puzzle-round-af303873.ogg` | 4.32 | -20.49 | -16.27 | -2.53 |
| `puzzle-round-b1ae0fe2.ogg` | 3.87 | -19.94 | -16.30 | -2.48 |
| `puzzle-round-b61dc1ed.ogg` | 3.04 | -19.98 | -16.51 | -2.36 |
| `puzzle-round-c384767a.ogg` | 2.58 | -19.95 | -16.88 | -2.41 |
| `puzzle-round-c834b5e4.ogg` | 3.10 | -20.02 | -16.29 | -2.44 |
| `puzzle-round-c9796c64.ogg` | 4.01 | -20.21 | -16.22 | -2.46 |
| `puzzle-round-cde394ac.ogg` | 5.70 | -20.38 | -16.54 | -2.45 |
| `puzzle-round-ddfca797.ogg` | 3.84 | -20.37 | -16.12 | -2.48 |
| `puzzle-round-e07c002b.ogg` | 5.32 | -20.28 | -16.36 | -2.38 |
| `puzzle-round-e5f15359.ogg` | 5.20 | -20.38 | -16.42 | -2.49 |
| `puzzle-round-e94a89cf.ogg` | 3.04 | -20.13 | -16.25 | -2.54 |
| `puzzle-round-ec814f19.ogg` | 3.30 | -20.13 | -15.98 | -2.52 |
| `puzzle-round-efe62a25.ogg` | 3.21 | -20.06 | -16.15 | -2.37 |
| `puzzle-round-f291605a.ogg` | 2.58 | -20.04 | -16.57 | -2.43 |
| `puzzle-round-ff08a779.ogg` | 2.65 | -20.11 | -16.69 | -2.41 |
| `puzzle-success-0266e715.ogg` | 2.87 | -19.90 | -16.55 | -2.02 |
| `puzzle-success-02732bb6.ogg` | 4.15 | -20.12 | -16.54 | -2.35 |
| `puzzle-success-02b95851.ogg` | 3.69 | -20.27 | -16.31 | -2.44 |
| `puzzle-success-18cddab3.ogg` | 6.97 | -19.93 | -16.34 | -2.42 |
| `puzzle-success-195e3525.ogg` | 2.78 | -20.12 | -16.25 | -2.46 |
| `puzzle-success-1c813295.ogg` | 4.88 | -19.90 | -16.35 | -2.39 |
| `puzzle-success-1f14e7c8.ogg` | 3.35 | -20.11 | -16.34 | -2.38 |
| `puzzle-success-2b81073b.ogg` | 3.29 | -19.97 | -16.57 | -2.48 |
| `puzzle-success-2ddb02bf.ogg` | 8.06 | -20.13 | -16.91 | -2.54 |
| `puzzle-success-2e4c7fba.ogg` | 2.17 | -20.01 | -16.09 | -2.47 |
| `puzzle-success-2f6e8d00.ogg` | 9.04 | -20.14 | -16.34 | -2.32 |
| `puzzle-success-30ab2d84.ogg` | 3.77 | -20.13 | -16.40 | -2.29 |
| `puzzle-success-3163ea9f.ogg` | 9.89 | -20.48 | -16.32 | -2.38 |
| `puzzle-success-31c5e544.ogg` | 4.67 | -20.57 | -16.18 | -2.47 |
| `puzzle-success-3aeae309.ogg` | 4.88 | -20.14 | -16.41 | -2.47 |
| `puzzle-success-3b5b34d9.ogg` | 3.00 | -20.13 | -16.85 | -2.11 |
| `puzzle-success-3c1269dd.ogg` | 2.89 | -20.09 | -16.47 | -2.06 |
| `puzzle-success-3c31cb23.ogg` | 3.59 | -20.23 | -16.20 | -2.16 |
| `puzzle-success-4184621b.ogg` | 2.25 | -20.07 | -16.56 | -2.39 |
| `puzzle-success-426ff948.ogg` | 4.20 | -20.36 | -16.44 | -2.10 |
| `puzzle-success-42bc041d.ogg` | 3.62 | -20.51 | -16.38 | -2.01 |
| `puzzle-success-4392138c.ogg` | 2.32 | -20.02 | -16.55 | -2.46 |
| `puzzle-success-4e52da8f.ogg` | 3.10 | -20.01 | -16.46 | -2.44 |
| `puzzle-success-4e8af2b4.ogg` | 4.72 | -20.42 | -16.69 | -2.33 |
| `puzzle-success-50528c44.ogg` | 3.70 | -20.25 | -16.25 | -2.39 |
| `puzzle-success-56ae21be.ogg` | 7.61 | -20.37 | -16.49 | -2.39 |
| `puzzle-success-578075d0.ogg` | 4.60 | -19.77 | -16.41 | -2.40 |
| `puzzle-success-5ca14668.ogg` | 4.62 | -19.96 | -16.29 | -2.38 |
| `puzzle-success-676a67ca.ogg` | 3.67 | -20.09 | -16.23 | -2.49 |
| `puzzle-success-7156a290.ogg` | 4.80 | -19.94 | -16.26 | -2.44 |
| `puzzle-success-7ca335f8.ogg` | 5.70 | -20.15 | -16.58 | -2.41 |
| `puzzle-success-823ae301.ogg` | 6.01 | -19.89 | -16.20 | -2.36 |
| `puzzle-success-90e8eeb2.ogg` | 3.85 | -19.98 | -16.30 | -2.57 |
| `puzzle-success-9226cfed.ogg` | 4.77 | -20.17 | -16.54 | -2.40 |
| `puzzle-success-9336e503.ogg` | 10.58 | -20.23 | -16.20 | -2.45 |
| `puzzle-success-94ed92da.ogg` | 6.91 | -20.55 | -16.36 | -2.23 |
| `puzzle-success-95e4582e.ogg` | 4.79 | -20.66 | -16.43 | -2.41 |
| `puzzle-success-96010e3f.ogg` | 4.12 | -20.58 | -16.50 | -2.37 |
| `puzzle-success-9633e13b.ogg` | 2.35 | -20.11 | -16.49 | -2.59 |
| `puzzle-success-9687d811.ogg` | 5.14 | -20.43 | -16.61 | -2.20 |
| `puzzle-success-96d41a48.ogg` | 3.22 | -20.00 | -16.56 | -2.44 |
| `puzzle-success-99a3917b.ogg` | 4.33 | -20.49 | -16.61 | -2.36 |
| `puzzle-success-9ac05b0d.ogg` | 3.73 | -20.60 | -16.86 | -2.49 |
| `puzzle-success-9e52020c.ogg` | 3.96 | -20.78 | -16.72 | -2.37 |
| `puzzle-success-a115d092.ogg` | 6.34 | -19.99 | -16.28 | -2.42 |
| `puzzle-success-a3d8e6d1.ogg` | 5.46 | -20.37 | -16.45 | -2.31 |
| `puzzle-success-a4d868ac.ogg` | 3.92 | -20.54 | -16.48 | -2.42 |
| `puzzle-success-a627692d.ogg` | 3.44 | -20.27 | -16.38 | -2.47 |
| `puzzle-success-bd1ef153.ogg` | 4.97 | -20.08 | -16.27 | -2.37 |
| `puzzle-success-c06367ed.ogg` | 3.77 | -20.19 | -16.38 | -2.35 |
| `puzzle-success-c3e87648.ogg` | 7.24 | -20.03 | -16.25 | -2.46 |
| `puzzle-success-c94421d5.ogg` | 2.27 | -20.01 | -16.58 | -2.44 |
| `puzzle-success-cbaf6456.ogg` | 5.93 | -20.13 | -16.25 | -2.54 |
| `puzzle-success-d7ed4cfc.ogg` | 5.74 | -20.54 | -16.66 | -2.32 |
| `puzzle-success-ddb70efc.ogg` | 2.30 | -20.06 | -16.80 | -2.41 |
| `puzzle-success-ddc4a4a4.ogg` | 10.52 | -20.08 | -16.53 | -2.40 |
| `puzzle-success-e3bfa44f.ogg` | 4.75 | -20.39 | -16.32 | -2.49 |
| `puzzle-success-ef31d3ae.ogg` | 5.02 | -20.22 | -16.25 | -2.40 |
| `puzzle-success-f0d2a77a.ogg` | 2.72 | -20.06 | -16.77 | -2.56 |
| `puzzle-success-faf812fa.ogg` | 6.42 | -20.41 | -16.41 | -2.48 |
| `puzzle-success-fb154c0f.ogg` | 5.08 | -20.64 | -16.65 | -2.41 |
| `puzzle-success-fd82b591.ogg` | 2.30 | -20.02 | -16.52 | -2.52 |
| `puzzle-wrong-183b0478.ogg` | 6.87 | -20.32 | -16.20 | -2.42 |
| `puzzle-wrong-18e3811c.ogg` | 4.55 | -20.18 | -16.25 | -2.56 |
| `puzzle-wrong-1cca07d5.ogg` | 4.17 | -20.05 | -16.53 | -2.49 |
| `puzzle-wrong-1d25ca34.ogg` | 5.02 | -19.76 | -16.25 | -2.51 |
| `puzzle-wrong-29959c15.ogg` | 6.52 | -20.28 | -16.67 | -2.42 |
| `puzzle-wrong-2c8338c9.ogg` | 5.69 | -20.59 | -16.79 | -2.45 |
| `puzzle-wrong-45bdd549.ogg` | 4.56 | -20.04 | -16.21 | -2.36 |
| `puzzle-wrong-593e71bb.ogg` | 7.82 | -20.03 | -16.50 | -2.38 |
| `puzzle-wrong-5b17998a.ogg` | 5.86 | -20.29 | -16.24 | -2.38 |
| `puzzle-wrong-6545a363.ogg` | 5.67 | -20.54 | -16.54 | -2.37 |
| `puzzle-wrong-73a395bd.ogg` | 6.97 | -19.93 | -16.31 | -2.40 |
| `puzzle-wrong-7fd37f30.ogg` | 6.21 | -20.24 | -16.66 | -2.28 |
| `puzzle-wrong-aca54ba5.ogg` | 7.55 | -19.85 | -16.20 | -2.41 |
| `puzzle-wrong-bd93386f.ogg` | 6.98 | -20.49 | -16.69 | -2.45 |
| `puzzle-wrong-def404bd.ogg` | 6.20 | -19.94 | -16.29 | -2.38 |
| `puzzle-wrong-e277eab1.ogg` | 4.59 | -20.30 | -16.41 | -2.24 |
| `puzzle-wrong-f7936dcb.ogg` | 5.10 | -20.04 | -16.35 | -2.42 |
| `puzzle-wrong-fb749995.ogg` | 4.01 | -19.91 | -16.11 | -2.41 |
| `puzzle-wrong-fd05ce81.ogg` | 4.82 | -19.90 | -16.64 | -2.48 |
| `return-grove-7e2b4c11.ogg` | 4.25 | -23.96 | -16.64 | -2.47 |
| `return-meadow-3d1f8a55.ogg` | 4.10 | -24.14 | -16.86 | -2.42 |
| `return-words-5a9f2d33.ogg` | 3.93 | -24.61 | -16.45 | -2.39 |
| `secret-arch-6b3d7e21.ogg` | 3.76 | -23.97 | -16.72 | -2.27 |
| `secret-cove-bottle.ogg` | 6.06 | -20.25 | -16.64 | -2.45 |
| `secret-cove-brass-button.ogg` | 4.81 | -20.61 | -16.62 | -2.32 |
| `secret-crate-2f9a1c40.ogg` | 4.62 | -24.12 | -16.31 | -2.40 |
| `secret-falls-lastdrop.ogg` | 5.12 | -20.44 | -16.93 | -2.37 |
| `secret-grove-between-bell.ogg` | 5.21 | -20.58 | -16.40 | -2.45 |
| `secret-grove-moonribbon.ogg` | 6.28 | -20.52 | -16.42 | -2.46 |
| `secret-grove-tin-kettle.ogg` | 4.42 | -20.59 | -16.69 | -2.42 |
| `secret-hidden-20e18874.ogg` | 3.18 | -20.06 | -16.38 | -2.35 |
| `secret-hidden-37cc99a1.ogg` | 4.34 | -19.78 | -16.32 | -2.25 |
| `secret-hidden-55bcd82a.ogg` | 3.44 | -20.31 | -16.41 | -2.40 |
| `secret-hidden-5b03c72c.ogg` | 3.40 | -20.13 | -16.41 | -2.38 |
| `secret-hidden-60b2e688.ogg` | 3.88 | -20.22 | -16.45 | -2.53 |
| `secret-hidden-6169e7e2.ogg` | 3.87 | -20.18 | -16.42 | -2.50 |
| `secret-hidden-62b13eef.ogg` | 4.17 | -19.90 | -16.11 | -2.48 |
| `secret-hidden-7f8b36f3.ogg` | 3.48 | -20.29 | -16.72 | -2.36 |
| `secret-hidden-b6d6a4d4.ogg` | 5.63 | -20.88 | -16.28 | -2.39 |
| `secret-hidden-bbe2026e.ogg` | 4.12 | -19.77 | -16.17 | -2.48 |
| `secret-hidden-bc555189.ogg` | 3.45 | -20.08 | -16.28 | -2.63 |
| `secret-hidden-cdacbce9.ogg` | 3.87 | -19.85 | -16.39 | -2.43 |
| `secret-hidden-f7c6337a.ogg` | 3.37 | -20.05 | -16.49 | -2.43 |
| `secret-ledge-4b7e2a19.ogg` | 3.63 | -23.68 | -16.72 | -2.51 |
| `secret-meadow-kettle.ogg` | 4.90 | -20.79 | -16.59 | -2.44 |
| `secret-meadow-teacup.ogg` | 5.62 | -20.72 | -16.88 | -2.44 |
| `secret-peaks-cloudbutton.ogg` | 5.74 | -20.09 | -16.54 | -2.39 |
| `secret-post-9c4e5a12.ogg` | 4.62 | -24.04 | -16.54 | -2.48 |
| `secret-words-curtaincall.ogg` | 5.27 | -20.36 | -16.85 | -2.46 |
| `secret-words-paper-boat.ogg` | 4.48 | -20.40 | -16.93 | -2.41 |
| `shard-line-1bc26e27.ogg` | 4.50 | -20.18 | -16.49 | -2.34 |
| `shard-line-277c1cf0.ogg` | 4.27 | -20.03 | -16.34 | -2.53 |
| `shard-line-4454d6c0.ogg` | 4.44 | -20.19 | -16.50 | -2.45 |
| `shard-line-9b835dc4.ogg` | 4.37 | -20.19 | -16.26 | -2.23 |
| `shard-line-d4db2ecd.ogg` | 4.24 | -20.06 | -16.12 | -2.40 |
| `shard-line-dab71309.ogg` | 4.08 | -19.91 | -16.30 | -2.42 |
| `shard-place-9d191aa4.ogg` | 3.17 | -20.01 | -16.25 | -2.56 |
| `shard-place-9f4c6c97.ogg` | 3.08 | -20.02 | -16.41 | -2.60 |
| `shard-place-b9f04de8.ogg` | 2.82 | -20.05 | -16.39 | -2.39 |
| `shard-place-c4c84a54.ogg` | 3.28 | -19.99 | -16.38 | -2.53 |
| `shard-place-e6571166.ogg` | 3.45 | -20.24 | -16.41 | -2.18 |
| `shard-place-e9d48879.ogg` | 3.13 | -20.10 | -16.38 | -2.44 |
| `sight-word-042dc451.ogg` | 1.35 | -20.08 | -16.55 | -2.54 |
| `sight-word-1ec558a6.ogg` | 1.30 | -20.04 | -16.47 | -2.56 |
| `sight-word-3d637fc6.ogg` | 1.32 | -19.83 | -16.60 | -2.60 |
| `sight-word-3ece1471.ogg` | 1.36 | -19.99 | -16.36 | -2.48 |
| `sight-word-4374aaee.ogg` | 1.40 | -20.10 | -16.00 | -2.94 |
| `sight-word-8af56de6.ogg` | 1.27 | -20.06 | -16.58 | -2.60 |
| `sight-word-bbccdf2e.ogg` | 1.29 | -20.08 | -16.42 | -2.52 |
| `sight-word-cffa50a3.ogg` | 1.34 | -19.99 | -16.69 | -2.35 |
| `station-hint-11e658fe.ogg` | 5.26 | -20.23 | -16.65 | -2.35 |
| `station-hint-276b4016.ogg` | 3.99 | -20.20 | -16.73 | -2.43 |
| `station-hint-28768940.ogg` | 4.20 | -20.27 | -16.41 | -2.30 |
| `station-hint-292dbab3.ogg` | 3.37 | -19.97 | -16.40 | -2.41 |
| `station-hint-2b995ddd.ogg` | 3.19 | -20.04 | -16.33 | -2.40 |
| `station-hint-3028eac6.ogg` | 3.57 | -20.30 | -16.19 | -2.33 |
| `station-hint-366f1c76.ogg` | 2.93 | -19.97 | -16.28 | -2.43 |
| `station-hint-3fd42411.ogg` | 3.40 | -20.11 | -16.37 | -2.47 |
| `station-hint-44194190.ogg` | 3.98 | -20.71 | -16.61 | -2.30 |
| `station-hint-62b67559.ogg` | 5.30 | -20.16 | -16.59 | -2.46 |
| `station-hint-7459e389.ogg` | 4.57 | -20.30 | -16.18 | -2.37 |
| `station-hint-85969c28.ogg` | 4.89 | -20.01 | -16.76 | -2.22 |
| `station-hint-896cefed.ogg` | 2.80 | -20.03 | -16.68 | -2.28 |
| `station-hint-8bf630db.ogg` | 5.91 | -20.62 | -16.71 | -2.38 |
| `station-hint-8dfe1157.ogg` | 3.54 | -19.94 | -16.29 | -2.47 |
| `station-hint-903953ca.ogg` | 5.30 | -20.38 | -16.58 | -2.01 |
| `station-hint-95eeae93.ogg` | 5.58 | -20.29 | -16.22 | -2.35 |
| `station-hint-961ea6ec.ogg` | 5.22 | -20.40 | -16.71 | -2.45 |
| `station-hint-a0b1c839.ogg` | 3.36 | -20.27 | -16.73 | -2.37 |
| `station-hint-ac86679e.ogg` | 4.74 | -20.58 | -16.58 | -2.36 |
| `station-hint-bda571b1.ogg` | 3.69 | -20.63 | -16.44 | -2.33 |
| `station-hint-c095a86a.ogg` | 2.85 | -20.15 | -16.71 | -2.47 |
| `station-hint-d34c2d83.ogg` | 3.89 | -20.34 | -16.59 | -2.34 |
| `station-hint-d34d2f44.ogg` | 3.53 | -20.31 | -16.50 | -2.36 |
| `station-hint-d4b753ed.ogg` | 3.66 | -20.02 | -16.63 | -2.46 |
| `station-hint-dc280997.ogg` | 4.40 | -20.19 | -16.80 | -2.30 |
| `station-hint-ddd8bc4f.ogg` | 4.47 | -19.97 | -16.31 | -2.39 |
| `station-hint-e2eb4911.ogg` | 4.29 | -20.17 | -16.51 | -2.42 |
| `station-hint-f6695102.ogg` | 4.68 | -20.48 | -16.53 | -2.47 |
| `station-prompt-08c84158.ogg` | 5.80 | -20.28 | -16.32 | -2.45 |
| `station-prompt-101a86c0.ogg` | 5.77 | -20.44 | -16.66 | -2.30 |
| `station-prompt-116f8d3f.ogg` | 2.95 | -20.11 | -16.31 | -2.09 |
| `station-prompt-1bc86740.ogg` | 3.95 | -19.93 | -16.18 | -2.26 |
| `station-prompt-324d0109.ogg` | 4.10 | -20.06 | -16.38 | -2.51 |
| `station-prompt-358387f9.ogg` | 2.02 | -19.96 | -16.09 | -2.53 |
| `station-prompt-36e16f3e.ogg` | 4.41 | -19.70 | -16.04 | -2.48 |
| `station-prompt-3d8c31d3.ogg` | 3.64 | -20.36 | -16.56 | -2.37 |
| `station-prompt-4656698c.ogg` | 3.46 | -20.52 | -16.53 | -2.46 |
| `station-prompt-4ebe4607.ogg` | 3.68 | -20.26 | -16.17 | -2.49 |
| `station-prompt-508faa68.ogg` | 2.92 | -20.14 | -16.65 | -2.35 |
| `station-prompt-50cac79b.ogg` | 3.94 | -20.47 | -16.44 | -2.46 |
| `station-prompt-51cf70b5.ogg` | 4.45 | -20.14 | -16.38 | -2.35 |
| `station-prompt-5e2f6ca5.ogg` | 3.51 | -20.17 | -16.13 | -2.58 |
| `station-prompt-662713c7.ogg` | 4.64 | -20.25 | -16.21 | -2.51 |
| `station-prompt-6687f788.ogg` | 1.75 | -20.09 | -16.87 | -2.45 |
| `station-prompt-857b31da.ogg` | 2.77 | -20.02 | -16.86 | -2.32 |
| `station-prompt-8758fb25.ogg` | 4.07 | -20.05 | -16.25 | -2.42 |
| `station-prompt-89de0b6f.ogg` | 3.45 | -20.22 | -16.70 | -2.45 |
| `station-prompt-91d57fe9.ogg` | 2.72 | -20.01 | -16.21 | -2.52 |
| `station-prompt-a8b44dc8.ogg` | 5.35 | -20.10 | -16.25 | -2.36 |
| `station-prompt-b719065f.ogg` | 3.85 | -20.52 | -16.38 | -2.48 |
| `station-prompt-bff94a42.ogg` | 3.80 | -20.46 | -16.37 | -2.42 |
| `station-prompt-c239701f.ogg` | 3.21 | -19.93 | -16.30 | -2.34 |
| `station-prompt-c3c22944.ogg` | 2.80 | -20.00 | -16.75 | -2.39 |
| `station-prompt-d8287fa6.ogg` | 6.10 | -20.54 | -16.51 | -2.34 |
| `station-prompt-e2ce431d.ogg` | 4.93 | -20.24 | -16.17 | -2.35 |
| `station-prompt-ebd4d065.ogg` | 3.48 | -20.07 | -16.38 | -2.47 |
| `station-prompt-ffc39004.ogg` | 3.62 | -20.57 | -16.66 | -2.40 |
| `story-cove-arrive.ogg` | 5.46 | -20.19 | -16.34 | -2.43 |
| `story-cove-complete.ogg` | 3.77 | -20.30 | -16.76 | -2.20 |
| `story-cove-review-stand-repeat.ogg` | 5.20 | -20.29 | -16.19 | -2.45 |
| `story-cove-review-stand.ogg` | 6.87 | -20.08 | -16.19 | -2.43 |
| `story-falls-arrive.ogg` | 4.87 | -20.06 | -16.39 | -2.28 |
| `story-falls-complete.ogg` | 4.19 | -20.25 | -16.47 | -2.30 |
| `story-falls-test-flight-repeat.ogg` | 4.11 | -21.08 | -16.90 | -2.40 |
| `story-falls-test-flight.ogg` | 4.78 | -20.58 | -16.57 | -2.41 |
| `story-festival-thanks.ogg` | 5.32 | -20.49 | -16.41 | -2.37 |
| `story-festival.ogg` | 5.48 | -20.70 | -16.61 | -2.47 |
| `story-grove-arrive.ogg` | 6.17 | -20.15 | -16.47 | -2.38 |
| `story-grove-bramble-nap-repeat.ogg` | 3.54 | -20.61 | -16.60 | -2.42 |
| `story-grove-bramble-nap.ogg` | 5.26 | -20.70 | -16.32 | -2.43 |
| `story-grove-complete.ogg` | 3.75 | -20.42 | -16.68 | -2.51 |
| `story-honey-nest.ogg` | 4.34 | -20.31 | -16.73 | -2.48 |
| `story-lantern-progress.ogg` | 3.81 | -20.58 | -16.31 | -2.41 |
| `story-lantern.ogg` | 4.73 | -20.14 | -16.42 | -2.60 |
| `story-page-mossy.ogg` | 4.24 | -20.43 | -16.75 | -2.39 |
| `story-page-starry.ogg` | 4.00 | -20.51 | -17.00 | -2.35 |
| `story-peaks-arrive.ogg` | 4.70 | -20.33 | -16.39 | -2.38 |
| `story-peaks-complete.ogg` | 3.62 | -20.06 | -16.79 | -2.37 |
| `story-peaks-warm-inside-repeat.ogg` | 4.14 | -20.11 | -16.87 | -2.42 |
| `story-peaks-warm-inside.ogg` | 4.79 | -20.40 | -16.90 | -2.33 |
| `story-tree-finale.ogg` | 4.30 | -20.37 | -16.65 | -2.47 |
| `story-wick-bench.ogg` | 2.76 | -20.09 | -16.83 | -2.43 |
| `story-words-arrive.ogg` | 5.02 | -20.17 | -16.58 | -2.44 |
| `story-words-complete.ogg` | 4.06 | -20.46 | -16.60 | -2.50 |
| `sunstone-discovery-ad0d1102.ogg` | 6.07 | -20.28 | -16.49 | -2.29 |
| `title-look.ogg` | 2.37 | -19.98 | -16.49 | -2.55 |
| `title-play.ogg` | 4.50 | -20.80 | -16.66 | -2.39 |
| `title-walk.ogg` | 2.15 | -20.02 | -16.19 | -2.56 |
| `tree-all.ogg` | 4.52 | -19.98 | -16.42 | -2.42 |
| `wick-bye.ogg` | 3.88 | -20.75 | -16.74 | -2.46 |
| `wick-first.ogg` | 3.90 | -21.09 | -16.94 | -2.37 |
| `wick-hint.ogg` | 5.13 | -20.57 | -16.58 | -2.47 |
| `wick-mill.ogg` | 5.02 | -20.36 | -16.59 | -2.39 |
| `wick-mistake.ogg` | 4.77 | -20.49 | -16.68 | -2.39 |
| `wick-tree.ogg` | 5.60 | -21.54 | -16.52 | -2.51 |

### Lines outside the band (2)

Both were pushed to where another decibel of gain would only have been taken back by the
limiter, because the source peaks so far above its own body. Each is within 0.25 dB of the
band, so a listener cannot hear the difference; the numbers stay as measured instead of
being written down as a target met.

| File | LUFS before | LUFS after | Peak after (dBTP) | Crest before (dB) | Seconds |
| --- | --- | --- | --- | --- | --- |
| `number-word-bec9703f.ogg` | -20.01 | -17.23 | -2.45 | 17.3 | 1.32 |
| `loot-line-0f555435.ogg` | -20.63 | -17.07 | -2.44 | 19.3 | 6.03 |

## Music, ambience and effects

Those are not files: `godot/world/adventure/adventure_sound.gd` synthesises them at
run time. They were measured by building the shipped node headless, reading the buffers
it makes and dumping each one to a WAV (`tools/qa/qa_audio_levels.gd`). Peaks are
dBFS at unity, before the bus gain.

| Theme | Peak | RMS | Seconds |
| --- | --- | --- | --- |
| meadow | -18.1 | -31.9 | 19.20 |
| grove | -18.5 | -32.0 | 19.20 |
| falls | -17.9 | -32.1 | 19.20 |
| peaks | -18.3 | -32.2 | 19.20 |
| words | -18.3 | -32.0 | 19.20 |
| cove | -18.5 | -32.1 | 19.20 |
| wishing-lights | -18.3 | -32.1 | 19.20 |
| hollow | -18.4 | -31.9 | 19.20 |

| Ambient loop | Peak | RMS | Seconds |
| --- | --- | --- | --- |
| meadow | -18.8 | -32.0 | 7.00 |
| grove | -19.5 | -31.7 | 7.00 |
| falls | -14.3 | -24.3 | 7.00 |
| peaks | -17.2 | -32.0 | 7.00 |
| words | -18.3 | -32.0 | 7.00 |
| cove | -14.0 | -24.3 | 7.00 |
| hollow | -19.3 | -33.2 | 7.00 |

| Effect | Peak | RMS | Seconds |
| --- | --- | --- | --- |
| zap | -23.8 | -31.8 | 0.15 |
| zap_hit | -27.0 | -34.5 | 0.14 |
| coin | -25.6 | -32.6 | 0.34 |
| place | -26.3 | -33.4 | 0.46 |
| rescue | -27.4 | -34.6 | 0.52 |
| restore | -29.3 | -36.9 | 1.90 |
| win | -24.9 | -32.0 | 0.86 |
| trail-sun | -29.6 | -37.7 | 0.38 |
| trail-star | -29.6 | -37.7 | 0.38 |
| trail-leaf | -29.6 | -37.7 | 0.38 |
| trail-motif | -29.6 | -37.7 | 1.14 |
| route-note-1 | -26.0 | -33.2 | 0.18 |
| route-note-2 | -26.0 | -33.2 | 0.18 |
| route-note-3 | -26.0 | -33.2 | 0.18 |
| route-wake | -27.4 | -35.0 | 1.10 |
| route-inside | -34.5 | -44.4 | 1.60 |
| sluice | -25.7 | -34.1 | 0.76 |
| step | -29.0 | -39.1 | 0.12 |
| step-grass | -25.4 | -35.6 | 0.13 |
| step-stone | -27.0 | -36.7 | 0.11 |
| step-sand | -31.1 | -40.2 | 0.17 |
| step-wood | -25.2 | -35.6 | 0.12 |
| step-cave | -27.6 | -37.4 | 0.18 |
| jump | -23.6 | -31.2 | 0.21 |
| land | -18.0 | -28.1 | 0.16 |
| tool | -21.9 | -29.7 | 0.10 |
| rustle | -26.2 | -39.3 | 0.32 |
| sneeze | -21.3 | -34.7 | 0.16 |

Loudest effect: **land at -18.0 dBFS peak**; quietest:
route-inside at -34.5. All effects carry one 4 dB trim
(`SFX_TRIM`), applied where they are made.

The two water loops are the loudest beds: falls measures -24.3 dBFS RMS
at unity against hollow's -33.2, 8.9 dB more. At the ducked bus in the
water zones that still leaves the ambience **21.3 dB under a line**.

## The margin in the running game

Measured by `tools/qa/qa_mix_margin.gd`, which starts the real line
`landmark-cove.ogg` in the running game, fires the loudest effect of the set (`land`)
while it speaks, and reads the gains the game has actually set on that frame. The
stream peaks and averages are read from the same buffers the players are sounding.

| Element | Gain on that frame | Peak dBFS | RMS dBFS |
| --- | --- | --- | --- |
| Voice (`landmark-cove.ogg`) | 0.00 dB | -2.36 | -17.21 |
| Loudest effect (`land`) | -13.10 dB | -18.0 | -28.1 |
| Music (meadow) | -7.30 dB | -18.1 | -31.9 |
| Ambience (meadow) | -14.23 dB | -18.8 | -32.0 |
| Footsteps | -11.10 dB | — | — |
| Trail chimes | -11.10 dB | — | — |
| Ogg lines sounding on the frame | 1 | — | — |

**A line peaks 28.7 dB above the loudest effect while the two play
together**, and **19.3 dB above everything else summed** (effects, music
and ambience at the gains the game sets under speech).

## One line at a time

`qa_voice_channel` starts a real story line, asks for a second line while it speaks, and
counts the Ogg streams sounding each frame: **1**, never 2. The waiting line sits on the
queue and speaks when the first ends.

## A find does not swallow a story line

`qa_find_line` walks the child into each of the three second-run finds while another line
speaks, and proves the find's clip reaches the voice channel and its caption the HUD. Its
last case holds a story line in `queued_recording`, lets a find cut in, and proves the
story line still speaks when the find ends.

By design a find **cuts in** over a line that is already speaking — that is the reward for
the object the child just touched — but it does not throw away a story line that was
waiting for its turn.

## What is not proven

- I cannot hear the files or the mix. Levels are measured; harshness, sibilance and
  whether a limited plosive sounds flat are for a person with headphones.
- The margin is summed from measured peaks and gains, because the engine's capture
  device returns silence on this machine. Nothing was recorded from a speaker.
- The limiter works on sample peaks, then the lossy encode shifts the true peak a little;
  the measured true peak is reported above and is the number to trust.
- Re-encoding is lossy: the library went through one Vorbis pass, and the files that
  missed the band took a second (one took a third). The source WAVs were not kept.

## Gates run on this tree

All on 11 December 2026, on the tree this pass ends with.

| Gate | Result |
| --- | --- |
| Full suite (`qa.ps1`, 59 scripts, logs in `build/qa/161-audio/suite/`) | **SUITE PASSED**, 0 failures |
| `qa_pad_arc` (pad) | 30 checks, 0 failures |
| `qa_voice_channel` (one line at a time, in the suite) | 8 checks, 0 failures |
| `qa_find_line` (find line, plus the held story line) | 27 checks, 0 failures |
| `qa_meadow_return` (return line) | 14 checks, 0 failures |
| `qa_mix_margin` (live gains) | 5 checks, 0 failures |

One finding from the probe work: the first run of the held-story-line case failed
because a Cove resident's line cut in during the wait. That line interrupts and
clears the queue by design, so the case now runs first, in the quiet Meadow. A find
still takes the channel from a line that is already speaking; what it no longer
does is throw away a story line waiting in `queued_recording`.
