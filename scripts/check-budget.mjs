#!/usr/bin/env node
// Bundle budget gate.
//
// The game ships as one Vite bundle. It is easy to add a dependency and not
// notice the download a child's tablet has to fetch, so CI fails when the
// shipped JavaScript or CSS grows past a documented ceiling.
//
// Waivers are deliberate: change the numbers here *and* in
// docs/PERFORMANCE.md in the same commit, otherwise the budget and the docs
// drift apart.
//
// Usage: node scripts/check-budget.mjs [distDir]

import { readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { gzipSync } from 'node:zlib';
import { readFileSync } from 'node:fs';
import voiceManifest from '../src/voice-clips.js';

const dist = process.argv[2] ?? 'dist';
const KiB = 1024;

const BUDGETS = {
  // 1,125 kB raw: iteration 37 added the compiled voice script (476 sentences,
  // ~80 kB of text); iteration 46 measured the baked clip manifest (604 clips,
  // ~89 kB) at 1,053 kB and raised the ceiling to 1,100. Iteration 53 shipped
  // The Broken Span plus nine clips and measured the baked bundle at 1,131,158 B
  // raw — 4,758 B over 1,100 kB — with gzip still at 301,137 B under the
  // unchanged 300 kB. Iteration 54 adds the Clapping Glade and eight clips:
  // comparing clean builds with the same placeholder manifest shows +12,488 B
  // raw of game code, and a 641-clip synthetic manifest measured 1,144,561 B
  // raw / 305,766 B gzip locally. The clean-download beta.44 proof then measured
  // 1,145,042 B raw / 305,156 B gzip in the APK and 1,145,040 B / 305,160 B in
  // the Windows asar. Iteration 55 adds the Sky Writer trace layer and 14 baked
  // lines: the shipped packages measure 1,167,342 B raw / 311,736 B gzip in the
  // APK and 1,167,347 B / 311,684 B in the Windows asar, so the raw ceiling
  // moves to 1,175 kB (1,203,200 B) for 35,858 B APK headroom and gzip to
  // 309 kB (316,416 B) for 4,680 B APK headroom (Windows 35,853 B / 4,732 B).
  // Iteration 56 adds B-18, the Storykeeper's Tree: nine authored pages, the
  // lesson state machine, story-tree art and 31 baked clips. The local
  // production build with the full 686-clip manifest measured 1,191,001 B raw /
  // 318,637 B gzip. Raw stays inside the unchanged 1,175 kB (1,203,200 B)
  // ceiling with 12,199 B headroom. Gzip moves to 314 kB (321,536 B) with
  // 2,899 B headroom locally; the clean-download beta.46 packages are measured
  // again below in docs/PERFORMANCE.md and are authoritative. The added gzip is
  // the story copy and state machine; no unrelated dependency was added.
  // Both numbers are recorded in docs/PERFORMANCE.md and verified again from
  // the shipped APK/Windows asar.
  // Iteration 57 adds B-18 breadth: The Storykeeper's Library, 27 authored pages
  // (all remaining sets 4–7 graphemes, six sight words, four number pages), 63
  // net-new baked clips and the library art. The full 749-clip local production build
  // measured 1,216,783 B raw / 323,559 B gzip. Raw moves to 1,225 kB
  // (1,254,400 B) for 37,617 B of headroom; gzip moves to 322 kB (329,728 B)
  // for 6,169 B. The growth is authored curriculum copy and page
  // data, not a dependency. Measure the shipped packages again in
  // docs/PERFORMANCE.md before changing either number.
  js: { raw: 1225 * KiB, gzip: 322 * KiB, label: 'JavaScript' },
  css: { raw: 60 * KiB, gzip: 20 * KiB, label: 'CSS' },
};

// Iteration 56 measured 686 clips and 8,871,678 B under an 8.5 MiB ceiling.
// Iteration 57 adds 63 net-new clips: 27 Library questions, 27 successes, the
// phonics situations. The local bake declares 749 clips and 9,583,463 B
// (9,358.9 KiB); the 9.5 MiB (9,961,472 B) ceiling leaves 378,009 B. Every
// added clip is required curriculum dialogue; none is decorative. Keep this in
// step with the two voice tests and docs/PERFORMANCE.md, and measure the
// shipped APK/Windows totals again before release.
const VOICE_BUDGET = 9.5 * 1024 * 1024;

function walk(dir, found = []) {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) walk(path, found);
    else found.push(path);
  }
  return found;
}

let files;
try {
  files = walk(join(dist, 'assets'));
} catch {
  console.error(`check-budget: no ${join(dist, 'assets')} — run the build first`);
  process.exit(1);
}

const totals = { js: { raw: 0, gzip: 0 }, css: { raw: 0, gzip: 0 } };
for (const file of files) {
  const kind = file.endsWith('.js') ? 'js' : file.endsWith('.css') ? 'css' : null;
  if (!kind) continue;
  const body = readFileSync(file);
  totals[kind].raw += body.length;
  totals[kind].gzip += gzipSync(body, { level: 9 }).length;
}

const kb = (n) => `${(n / KiB).toFixed(1)} kB`;
const failures = [];

for (const [kind, budget] of Object.entries(BUDGETS)) {
  const total = totals[kind];
  const over = total.raw > budget.raw || total.gzip > budget.gzip;
  console.log(
    `${budget.label.padEnd(11)} ${kb(total.raw).padStart(10)} raw  ${kb(total.gzip).padStart(10)} gzip` +
      `   budget ${kb(budget.raw)} / ${kb(budget.gzip)}${over ? '  OVER' : ''}`,
  );
  if (over) failures.push(`${budget.label} is over budget`);
}

const voiceBytes = Object.values(voiceManifest.clips ?? {}).reduce(
  (sum, clip) => sum + (clip.bytes ?? 0),
  0,
);
const voiceOver = voiceBytes > VOICE_BUDGET;
console.log(
  `${'Voice clips'.padEnd(11)} ${kb(voiceBytes).padStart(10)} raw                ` +
    ` budget ${kb(VOICE_BUDGET)}${voiceOver ? '  OVER' : ''}`,
);
if (voiceOver) failures.push('Voice clips are over budget');

const others = files.reduce((sum, file) => {
  if (file.endsWith('.js') || file.endsWith('.css')) return sum;
  return sum + statSync(file).size;
}, 0);
console.log(`${'Other assets'.padEnd(11)} ${kb(others).padStart(10)}`);
console.log(`Source count: ${files.length} file(s) in ${dist}/assets`);

if (failures.length) {
  console.error(`\ncheck-budget: ${failures.join('; ')}`);
  console.error('If the growth is intended, update scripts/check-budget.mjs and docs/PERFORMANCE.md together.');
  process.exit(1);
}
console.log('check-budget: within budget');
