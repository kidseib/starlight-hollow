# Iteration 36 — Pip gets a real voice

Date: 29 November 2026 · Build: 0.1.5-beta.9

## Why

B-01/B-03 were blocked on a question: can a legally redistributable, offline
voice actually be produced here? The answer is yes. Kokoro-82M (Apache-2.0
weights and code) runs on CPU through kokoro-js and onnxruntime-node, the clips
are encoded to Ogg Opus with a static ffmpeg, and nothing is fetched at play
time. No paid service is involved at any point, and the engine is never shipped:
only the audio is.

## What was built

- `src/dialogue.js` — the authored script: 24 lines, stable ids, two voices
  (`af_heart` for Pip, `am_michael` for the narrator), plus a normaliser so a
  spoken string finds its line however it is typed.
- `scripts/bake-voice.mjs` — real bake at build time: Kokoro → WAV → 32 kbps
  Ogg Opus, hash-keyed so only changed lines are re-baked, writing
  `src/voice-clips.js` and a `--check` mode for staleness.
- `src/engine/voice.js` — plays a baked clip when the line matches, before any
  installed engine; falls back to Android TTS / Web Speech for every unbaked
  line, so nothing that used to speak went silent.
- `tests/voice-library.test.js` — coverage gate: unique ids, known voices, no
  orphan clips, clip text must match the script, and every line must have a real
  file once the library is baked.
- `.github/workflows/release.yml` — the bake runs before every build (web,
  Android, Windows) with a cached model, and the smoke job reports how many
  clips reached the bundle.

## Verified

| Check | Result |
|---|---|
| Local bake | 24 clips, 88.5 s of speech, 322 kB, ~3 s per line on CPU |
| `npm test` | 130 pass, 0 fail |
| `npm run build`, `check:budget` | pass, within budget |
| beta.9 pipeline | 6/6 jobs green; bake step green on **web, Android and Windows** |
| Published APK | contains all 24 `assets/public/voice/*.ogg` (4,742,872 B total APK) |
| Checksums | both assets re-downloaded and matched `SHA256SUMS.txt` |

## What went wrong, and what changed

1. The first bake attempt failed on the runner: no `ffmpeg` on GitHub's Ubuntu
   image. Fixed by installing `@ffmpeg-installer/ffmpeg` with the model, and by
   teaching the script to resolve that static binary.
2. `onnxruntime-node`'s installer assumes CUDA when `nvcc` is missing and asks
   for a GPU tarball that 404s. `ONNXRUNTIME_NODE_INSTALL_CUDA=skip` fixes it,
   locally and in CI.
3. Two failed releases were spent learning that the bake is a third-party
   download: it is now best-effort. A bake failure warns and the build ships the
   installed-speech fallback instead of blocking a release. No user-visible
   feature should be one download away from a red pipeline.

## Not verified

- **Nobody has heard the audio.** The files decode and are inside the shipped
  APK, but quality, pace and pronunciation need human ears. Needs your review.
- Windows playback of the clips was not exercised (the bake succeeded there; the
  packaged app was not launched on Windows).
- Coverage is 24 lines of a much larger script: every unbaked line still uses the
  device voice, so the game is not yet "fully baked" end to end.

## Next

Expand the script to every child-facing line and bake again; then the phoneme
pack (B-02) for letter sounds, which must be recorded speech, never TTS.
