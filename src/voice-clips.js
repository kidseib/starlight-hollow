// Placeholder manifest. `scripts/bake-voice.mjs` replaces this file with the
// real library (engine, durations, sizes) before a release build runs, and CI
// bakes it on every release. With no clips the game falls back to the installed
// speech engine, so a checkout without audio still plays.
export default {
  engine: 'none (bake with scripts/bake-voice.mjs)',
  generated: null,
  totalMs: 0,
  totalBytes: 0,
  clips: {},
};
