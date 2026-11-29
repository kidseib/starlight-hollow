# ADR-002 — Ship recorded dialogue, not runtime text-to-speech

- **Status:** accepted, 29 November 2026
- **Deciders:** project owner, agent review (game director, sound, education)

## Context

Speech carries every instruction. For a five-to-seven-year-old who cannot read,
**the voice is the teacher**. Today the game calls the operating system's speech
engine: `speechSynthesis` on the web and a Capacitor plugin wrapping Android
`TextToSpeech`. The consequences are measured in the source:

- On Android the plugin refuses to speak when no *offline* English voice is
  installed, so the game falls back to subtitles — useless to a pre-reader.
- Every character shares one engine voice; rate and pitch are clamped to
  0.75–1.15 and 0.9–1.2.
- Phonics is mispronounced by construction: letter names are read as words
  ("B" → *bee*), never as phonemes (/b/).
- Prosody, timing and humour are not authorable.

## Decision

**Bake dialogue at build time into a shipped audio library and play files at
runtime.** Keep the OS voice only as a last-resort fallback for text that cannot
be pre-rendered.

This changes the voice from "a device capability" to "a game asset", exactly
like the music and effects, and it is the only way to guarantee the core promise
(fully voiced, offline, correct phonics, expressive) on every device.

## Voice sources — free and legally redistributable

The decision must cost nothing and must be safe to redistribute inside a paid or
free game binary. Options reviewed:

| Option | Licence | Commercial/redistribution | Verdict |
|---|---|---|---|
| **Kokoro-82M** (hexgrad) | Apache-2.0 weights and code | Yes | **Chosen for the bake pipeline** — 82 M params, CPU-friendly, 54 built-in voices, quality comparable to much larger models |
| **Piper** | Engine GPL-3.0 (post-2025 fork); each voice carries its own MODEL_CARD licence | Engine GPL is viral for distributed binaries; voices vary, some research-only | Allowed only as an *offline bake tool* with per-voice licence checked, and only if the output is shipped as audio, not as a linked engine |
| **Chatterbox** | MIT | Yes, output watermarked by default | Viable alternative; watermark is undesirable for a children's game |
| **Coqui XTTS v2** | CPML, non-commercial | **No** | Rejected |
| **F5-TTS** | Code MIT, weights CC-BY-NC | **No** for weights | Rejected |
| **OS text-to-speech** | Device-dependent | n/a | Fallback only |
| **Human recordings** | Buyout / CC0 session | Yes | Optional upgrade for ~250 hero lines; not required |

### Why Kokoro first

- Apache-2.0 covers weights *and* code, so the bake is unambiguously shippable.
- Runs on CPU, so `npm run voice:build` works on a normal machine and in CI.
- Small enough (tens of MB, quantised) that a contributor can run it locally.
- Multiple named voices give Pip, Momo and the narrator distinct timbres without
  cloning anybody.

Human recordings remain welcome later: the pipeline is identical, the manifest
just points at different files. Nothing in the architecture depends on which
source was used.

## Consequences

- **New build step** and a coverage gate: a missing line must fail the build, not
  go silent (`docs/VOICE.md`).
- **Bundle growth**: roughly 7–9 MB of audio for ~25 minutes of speech. APK goes
  from ~4.4 MB to ~13 MB — acceptable.
- **Content workflow change**: every child-facing string gets a stable line id.
  This is also the prerequisite for lip-sync, subtitles and translation.
- **Phonemes become real assets**: ~44 recorded phonemes plus CVC words, from a
  human if available, otherwise a validated neural pass with a pronunciation
  lexicon.
- The Android TTS plugin stays in the tree as a fallback and can eventually be
  removed.

## What this does not decide

It does not choose the final voice *performance* (casting, personality, catch
phrases). That is a sound-design task in M2 with the pipeline already in place.
