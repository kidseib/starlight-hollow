# Changelog

Child-visible changes, newest first. Development detail lives in
`docs/iterations/` (iteration 34 onward) and `DEVELOPMENT_LOG.md` + `docs/ITERATIONS.md`
(iterations 1–33, kept as the archive).

Release notes for every build are generated from this file by
`scripts/release-notes.mjs`, so a feature commit should add its entry under
`## Unreleased` while the work is fresh.

> The file was restructured at 0.2.0: the long-form 0.1.x entries remain verbatim
> on each release page and in git history at tag `v0.1.5-beta.3`. New entries stay
> short and player-facing.

## Unreleased

**A build you can trust, and a plan worth following.**

- The game now publishes itself. Every green change to `main` builds the Windows
  package and the Android APK from the same commit, runs the whole test suite, a
  size budget and a real browser boot test, then publishes a prerelease with
  SHA-256 checksums and notes.
- Every download is checked twice: once when it is built, once by re-downloading
  the published file and comparing its hash.
- Nothing about the game itself changed in this update. Saves, progression and
the seven places are exactly as they were in 0.1.5-beta.3.

## Release index

Full notes for each of these are on its release page.

| Version | Date | Headline |
|---|---|---|
| [0.1.5-beta.3](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.3) | 2026-11-28 | Pip speaks the next step; choices reshuffle after three misses; Android native speech and a steadier render buffer |
| [0.1.5-beta.2](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.2) | 2026-11-28 | Android offline speech, quieter ambience, speech-aware music, sound test |
| [0.1.5-beta.1](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.1) | 2026-11-28 | Static batching (203 → 61 draw calls), six knowledge gates, first Android APK |
| [0.1.4-beta.1](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.4-beta.1) | 2026-11-27 | The Star Tree Workshop: find shards, hang ornaments, decorate the tree |
| [0.1.3-beta.1](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.3-beta.1) | 2026-11-27 | Momo's Wisp Market and its permanent gifts |
| [0.1.2-beta.1](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.2-beta.1) | 2026-11-27 | Gentler second chances; finished islands marked |
| [0.1.1-beta.1](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.1-beta.1) | 2026-11-27 | Repeat controls; safer saves |
| [0.1.0](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.0) | 2026-11-27 | First public Windows beta |
