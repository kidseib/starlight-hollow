#!/usr/bin/env node
// Version arithmetic for Starlight Hollow.
//
// One source of truth: package.json. Everything else (the tag, the Android
// versionName/versionCode, the release notes) is derived from it, so a build can
// never advertise a version different from the one that was tagged.
//
// Commands
//   node scripts/version.mjs show
//   node scripts/version.mjs bump <prerelease|patch|minor|major> [--version-code N] [--github-output]
//   node scripts/version.mjs set <x.y.z[-beta.N]> [--version-code N] [--github-output]
//
// Flags
//   --version-code N   value for android versionCode (CI passes the run number)
//   --github-output    append version/tag/prerelease/version_code to $GITHUB_OUTPUT
//   --dry-run          print what would change without writing

import { readFileSync, writeFileSync, existsSync, appendFileSync } from 'node:fs';

const ROOT = new URL('..', import.meta.url);
const pkgPath = new URL('package.json', ROOT);
const gradlePath = new URL('android/app/build.gradle', ROOT);

const SEMVER = /^(\d+)\.(\d+)\.(\d+)(?:-([a-z]+)\.(\d+))?$/i;

function readVersion() {
  return JSON.parse(readFileSync(pkgPath, 'utf8')).version;
}

function parse(version) {
  const match = SEMVER.exec(version);
  if (!match) throw new Error(`Not a supported version: ${version}`);
  return {
    major: Number(match[1]),
    minor: Number(match[2]),
    patch: Number(match[3]),
    channel: match[4] ? match[4].toLowerCase() : null,
    build: match[5] ? Number(match[5]) : null,
  };
}

function format({ major, minor, patch, channel, build }) {
  const base = `${major}.${minor}.${patch}`;
  return channel ? `${base}-${channel}.${build}` : base;
}

export function bump(version, kind) {
  const parts = parse(version);
  if (kind === 'prerelease') {
    if (parts.channel) return format({ ...parts, build: parts.build + 1 });
    return format({ ...parts, channel: 'beta', build: 1 });
  }
  if (kind === 'patch') return format({ ...parts, patch: parts.patch + 1, channel: null, build: null });
  if (kind === 'minor') return format({ ...parts, minor: parts.minor + 1, patch: 0, channel: null, build: null });
  if (kind === 'major') return format({ ...parts, major: parts.major + 1, minor: 0, patch: 0, channel: null, build: null });
  throw new Error(`Unknown bump: ${kind}`);
}

/** Android wants a monotonically increasing integer; CI passes the run number. */
export function defaultVersionCode(version) {
  const { major, minor, patch } = parse(version);
  return major * 100000 + minor * 1000 + patch * 10;
}

/** Keep the two "version" fields in the lockfile aligned without re-resolving deps. */
function syncLock(version, dryRun) {
  const lockPath = new URL('package-lock.json', ROOT);
  if (!existsSync(lockPath)) return null;
  const raw = readFileSync(lockPath, 'utf8');
  const lock = JSON.parse(raw);
  let changed = false;
  if (lock.version !== version) { lock.version = version; changed = true; }
  if (lock.packages?.[''] && lock.packages[''].version !== version) {
    lock.packages[''].version = version;
    changed = true;
  }
  if (!changed) return { changed: false, path: 'package-lock.json' };
  if (!dryRun) writeFileSync(lockPath, `${JSON.stringify(lock, null, 2)}\n`);
  return { changed: true, path: 'package-lock.json' };
}

function syncGradle(version, versionCode, dryRun) {
  if (!existsSync(gradlePath)) return null;
  const before = readFileSync(gradlePath, 'utf8');
  let after = before.replace(/versionCode\s+\d+/, `versionCode ${versionCode}`);
  after = after.replace(/versionName\s+"[^"]*"/, `versionName "${version}"`);
  if (after === before) return { changed: false, path: 'android/app/build.gradle' };
  if (!dryRun) writeFileSync(gradlePath, after);
  return { changed: true, path: 'android/app/build.gradle' };
}

function setVersion(version, versionCode, { dryRun = false } = {}) {
  parse(version);
  const pkg = JSON.parse(readFileSync(pkgPath, 'utf8'));
  const previous = pkg.version;
  pkg.version = version;
  if (!dryRun) {
    writeFileSync(pkgPath, `${JSON.stringify(pkg, null, 2)}\n`);
  }
  const gradle = syncGradle(version, versionCode, dryRun);
  const lock = syncLock(version, dryRun);
  return { previous, version, versionCode, gradle, lock };
}

function emit(result, githubOutput) {
  const tag = `v${result.version}`;
  const prerelease = result.version.includes('-');
  const lines = [
    `version=${result.version}`,
    `tag=${tag}`,
    `prerelease=${prerelease}`,
    `version_code=${result.versionCode}`,
  ];
  console.log(lines.join('\n'));
  if (githubOutput && process.env.GITHUB_OUTPUT) {
    appendFileSync(process.env.GITHUB_OUTPUT, `${lines.join('\n')}\n`);
  }
  if (result.previous) console.log(`previous=${result.previous}`);
}

const argv = process.argv.slice(2);
const command = argv[0] ?? 'show';
const flag = (name) => {
  const index = argv.indexOf(`--${name}`);
  return index === -1 ? null : argv[index + 1] ?? true;
};
const has = (name) => argv.includes(`--${name}`);

try {
  if (command === 'show') {
    const version = readVersion();
    emit({ version, versionCode: defaultVersionCode(version) }, has('github-output'));
  } else if (command === 'bump') {
    const kind = argv[1] ?? 'prerelease';
    const next = bump(readVersion(), kind);
    const versionCode = Number(flag('version-code') ?? defaultVersionCode(next));
    const result = setVersion(next, versionCode, { dryRun: has('dry-run') });
    emit(result, has('github-output'));
  } else if (command === 'set') {
    const next = argv[1];
    if (!next) throw new Error('set needs a version');
    const versionCode = Number(flag('version-code') ?? defaultVersionCode(next));
    const result = setVersion(next, versionCode, { dryRun: has('dry-run') });
    emit(result, has('github-output'));
  } else {
    throw new Error(`Unknown command: ${command}`);
  }
} catch (error) {
  console.error(`version: ${error.message}`);
  process.exit(1);
}
