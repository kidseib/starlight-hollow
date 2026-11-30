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

const dist = process.argv[2] ?? 'dist';
const KiB = 1024;

const BUDGETS = {
  // 1,100 kB raw: iteration 37 added the compiled voice script (476 sentences, ~80 kB
  // of text) and iteration 46 measured the baked clip manifest (`voice-clips.js`,
  // 604 clips, ~89 kB) sitting at 1,053 kB — 3 kB inside the old 1,050 ceiling.
  // The manifest grows with every spoken line, so the raw ceiling moved with a
  // measured number rather than by guesswork. Gzip, the number a child's
  // download actually sees, measured 274 kB against its unchanged 300 kB.
  js: { raw: 1100 * KiB, gzip: 300 * KiB, label: 'JavaScript' },
  css: { raw: 60 * KiB, gzip: 20 * KiB, label: 'CSS' },
};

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
