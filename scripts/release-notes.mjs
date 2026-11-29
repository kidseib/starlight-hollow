#!/usr/bin/env node
// Release notes for one published build.
//
// The body is assembled from things that are verifiable, in this order:
//   1. the CHANGELOG section for this exact version (player-facing words)
//   2. the download table with real byte sizes and SHA-256 digests
//   3. what the pipeline actually ran, and what it did not
//
// The "what was not checked" block is not boilerplate: this project has twice
// shipped a green build that had never been played on the target device. Keep
// it honest and edit it per release.
//
// Usage:
//   node scripts/release-notes.mjs --out release-notes.md
//        [--version 0.1.5-beta.4] [--assets assets.json] [--checksums SHA256SUMS.txt]
//        [--run-url URL] [--commit SHA] [--channel prerelease|stable]

import { readFileSync, writeFileSync, existsSync } from 'node:fs';

const argv = process.argv.slice(2);
const arg = (name, fallback = null) => {
  const index = argv.indexOf(`--${name}`);
  return index === -1 ? fallback : argv[index + 1] ?? fallback;
};

const pkg = JSON.parse(readFileSync(new URL('../package.json', import.meta.url), 'utf8'));
const version = arg('version', pkg.version);
const out = arg('out', 'release-notes.md');
const assetsPath = arg('assets', 'assets.json');
const checksumsPath = arg('checksums', 'SHA256SUMS.txt');
const runUrl = arg('run-url', '');
const commit = arg('commit', '');
const channel = arg('channel', version.includes('-') ? 'prerelease' : 'stable');

function changelogSection(version) {
  const path = new URL('../CHANGELOG.md', import.meta.url);
  if (!existsSync(path)) return null;
  const lines = readFileSync(path, 'utf8').split('\n');
  // Prefer the exact version; fall back to an `## Unreleased` section, which is
  // how a feature commit describes work before the pipeline names the version.
  const match = (needle) => lines.findIndex((line) =>
    line.startsWith('## ') && line.replace(/^##\s+/, '').trim().startsWith(needle));
  const start = match(version) !== -1 ? match(version) : match('Unreleased');
  if (start === -1) return null;
  const body = [];
  for (let i = start + 1; i < lines.length; i += 1) {
    if (lines[i].startsWith('## ')) break;
    body.push(lines[i]);
  }
  return body.join('\n').trim() || null;
}

function assets() {
  if (!existsSync(assetsPath)) return [];
  try {
    const parsed = JSON.parse(readFileSync(assetsPath, 'utf8'));
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

const bytes = (n) => {
  if (!Number.isFinite(n)) return '—';
  if (n >= 1024 * 1024) return `${(n / (1024 * 1024)).toFixed(1)} MiB`;
  return `${(n / 1024).toFixed(1)} KiB`;
};

const section = changelogSection(version);
const rows = assets().map((asset) => {
  const size = Number(asset.size);
  const digest = String(asset.sha256 ?? '');
  const file = String(asset.name ?? '');
  return `| \`${file}\` | ${bytes(size)} | ${digest ? `\`${digest}\`` : '—'} |`;
});

const parts = [];
parts.push(`# Starlight Hollow ${version}`);
parts.push('');
if (section) {
  parts.push(section);
} else {
  parts.push(`_No CHANGELOG section was found for ${version}. Add one before promoting this build._`);
}
parts.push('');
parts.push('## Downloads');
parts.push('');
if (rows.length) {
  parts.push('| File | Size | SHA-256 |');
  parts.push('| --- | --- | --- |');
  parts.push(...rows);
  parts.push('');
  if (existsSync(checksumsPath)) {
    parts.push('Verify every file with:');
    parts.push('');
    parts.push('```bash');
    parts.push(`sha256sum -c ${checksumsPath.split('/').pop()}`);
    parts.push('```');
  }
} else {
  parts.push('_Assets are attached to this release by the pipeline._');
}
parts.push('');
parts.push('## How this build was made');
parts.push('');
parts.push(`- Channel: **${channel}**${channel === 'prerelease' ? ' (test builds; a stable release is promoted deliberately)' : ''}`);
parts.push('- Built and published automatically by `.github/workflows/release.yml` on a green main.');
if (commit) parts.push(`- Commit: \`${commit}\``);
if (runUrl) parts.push(`- Workflow run: ${runUrl}`);
parts.push('- Checks run before publishing: the full `node --test` suite, the production web build,');
parts.push('  the bundle budget, a headless boot-and-play smoke test, the Windows package, and the Android APK build.');
parts.push('');
parts.push('## Not checked by this pipeline');
parts.push('');
parts.push('- No physical Windows machine: the portable EXE and installer are packaged and inspected, not run.');
parts.push('- No physical Android device: the APK is built and its manifest inspected, not launched.');
parts.push('- No child playtest. Speech was not heard (the runner has no audio device).');
parts.push('- Windows packages are unsigned, so SmartScreen warns. The Android APK is debug-signed and installs');
parts.push('  beside the published app as `com.starlighthollow.game.test`.');
parts.push('');
parts.push('See `docs/PLAYTEST.md` for the device pass these builds still need.');
parts.push('');

writeFileSync(out, parts.join('\n'));
console.log(`release-notes: wrote ${out} for ${version} (${channel}, ${rows.length} asset(s))`);
