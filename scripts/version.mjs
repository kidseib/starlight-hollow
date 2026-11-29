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
//   --version-code N   force a value (default: derived, and never below the
//                      versionCode already in android/app/build.gradle)
//   --github-output    append version/tag/prerelease/version_code to $GITHUB_OUTPUT
//   --dry-run          print what would change without writing

import { readFileSync, writeFileSync, existsSync, appendFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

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

/** Does a tag exist in this clone? */
function tagExists(tag) {
  try {
    execFileSync('git', ['rev-parse', '--verify', '--quiet', `refs/tags/${tag}`], {
      stdio: 'ignore',
      cwd: fileURLToPath(ROOT),
    });
    return true;
  } catch {
    return false;
  }
}

/**
 * Bump, but never hand back a version whose tag is already there. Cancelling a
 * run can leave a tag behind with no release; `gh release create` would attach
 * the next release to that tag's old commit, so the pipeline refuses it and the
 * pipeline deadlocks on a version nobody can publish. Skipping to the first free
 * build number keeps a cancelled run from blocking the next one.
 */
export function bumpPastTags(version, kind) {
  let next = bump(version, kind);
  if (kind !== 'prerelease') return next;
  let guard = 0;
  while (tagExists(`v${next}`) && (guard += 1) < 500) next = bump(next, 'prerelease');
  return next;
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

/**
 * Android needs a monotonically increasing integer, and a lower one cannot
 * install over a higher one already on the device. The version itself encodes a
 * safe ordering (0.1.5-beta.5 -> 10505), and `setVersion` additionally refuses
 * to go below whatever build.gradle already holds, so a mis-numbered CI run
 * cannot strand testers on an old code.
 */
export function defaultVersionCode(version) {
  const { major, minor, patch, channel, build } = parse(version);
  const beta = channel ? (build ?? 0) : 0;
  return major * 1000000 + minor * 10000 + patch * 100 + beta;
}

function readGradleVersionCode() {
  if (!existsSync(gradlePath)) return null;
  const match = /versionCode\s+(\d+)/.exec(readFileSync(gradlePath, 'utf8'));
  return match ? Number(match[1]) : null;
}

/** Keep the two "version" fields in the lockfile aligned without re-resolving deps. */
function syncLock(version, dryRun) {
  const lockPath = new URL('package-lock.json', ROOT);
  if (!existsSync(lockPath)) return null;
  const lock = JSON.parse(readFileSync(lockPath, 'utf8'));
  const previous = lock.version;
  lock.version = version;
  if (lock.packages && lock.packages['']) lock.packages[''].version = version;
  if (!dryRun) writeFileSync(lockPath, `${JSON.stringify(lock, null, 2)}\n`);
  return { previous, version };
}

/** versionName/versionCode in the Android project, so the APK matches the tag. */
function syncGradle(version, versionCode, dryRun) {
  if (!existsSync(gradlePath)) return null;
  const source = readFileSync(gradlePath, 'utf8');
  const before = /versionName\s+"([^"]+)"/.exec(source)?.[1] ?? null;
  const updated = source
    .replace(/versionName\s+"[^"]+"/, `versionName "${version}"`)
    .replace(/versionCode\s+\d+/, `versionCode ${versionCode}`);
  if (!dryRun) writeFileSync(gradlePath, updated);
  return { previous: before, version };
}

/** Write the version everywhere it is advertised. */
export function setVersion(version, versionCode = null, { dryRun = false } = {}) {
  parse(version);
  const previousCode = readGradleVersionCode();
  const code = Math.max(
    Number.isFinite(requestedCode) ? requestedCode : defaultVersionCode(version),
    (previousCode ?? 0) + 1,
  );
  const pkg = JSON.parse(readFileSync(pkgPath, 'utf8'));
  const previous = pkg.version;
  pkg.version = version;
  if (!dryRun) {
    writeFileSync(pkgPath, `${JSON.stringify(pkg, null, 2)}\n`);
  }
  const gradle = syncGradle(version, versionCode, dryRun);
  const lock = syncLock(version, dryRun);
  return { previous, version, versionCode, gradle, lock, previousCode };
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
  if (result.previousCode != null) console.log(`previous_version_code=${result.previousCode}`);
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
    const next = bumpPastTags(readVersion(), kind);
    const requested = flag('version-code');
    const result = setVersion(next, requested == null ? null : Number(requested), { dryRun: has('dry-run') });
    emit(result, has('github-output'));
  } else if (command === 'set') {
    const next = argv[1];
    if (!next) throw new Error('set needs a version');
    const requested = flag('version-code');
    const result = setVersion(next, requested == null ? null : Number(requested), { dryRun: has('dry-run') });
    emit(result, has('github-output'));
  } else {
    throw new Error(`Unknown command: ${command}`);
  }
} catch (error) {
  console.error(`version: ${error.message}`);
  process.exit(1);
}
