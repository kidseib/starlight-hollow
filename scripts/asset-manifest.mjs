#!/usr/bin/env node
// Build the download manifest and checksum file for a release.
//
// Releases are only trustworthy if the bytes a page advertises are the bytes
// that were verified, so the SHA-256 in the notes, the SHA256SUMS.txt asset and
// the upload itself all come from this one pass over the files.
//
// Usage: node scripts/asset-manifest.mjs <dir> [--json assets.json] [--sums SHA256SUMS.txt]

import { readdirSync, readFileSync, writeFileSync, statSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { join } from 'node:path';

const argv = process.argv.slice(2);
const dir = argv[0];
if (!dir) {
  console.error('asset-manifest: give me a directory of release assets');
  process.exit(1);
}
const arg = (name, fallback) => {
  const index = argv.indexOf(`--${name}`);
  return index === -1 ? fallback : argv[index + 1] ?? fallback;
};
const jsonOut = arg('json', 'assets.json');
const sumsOut = arg('sums', 'SHA256SUMS.txt');
const include = /\.(apk|zip|msi|exe|aab)$/i;

const files = readdirSync(dir)
  .filter((name) => include.test(name))
  .sort();

if (!files.length) {
  console.error(`asset-manifest: no release assets found in ${dir}`);
  process.exit(1);
}

const entries = files.map((name) => {
  const path = join(dir, name);
  const body = readFileSync(path);
  return {
    name,
    size: statSync(path).size,
    sha256: createHash('sha256').update(body).digest('hex'),
  };
});

writeFileSync(jsonOut, `${JSON.stringify(entries, null, 2)}\n`);
writeFileSync(sumsOut, `${entries.map((e) => `${e.sha256}  ${e.name}`).join('\n')}\n`);

for (const entry of entries) {
  console.log(`${entry.sha256}  ${entry.name}  ${entry.size} bytes`);
}
console.log(`asset-manifest: ${entries.length} asset(s) -> ${jsonOut}, ${sumsOut}`);
