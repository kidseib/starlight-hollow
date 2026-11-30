import test from 'node:test';
import assert from 'node:assert/strict';
import { chmodSync, mkdirSync, mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';

const script = new URL('../scripts/verify-release.sh', import.meta.url);

function fixture({ checksum = true } = {}) {
  const root = mkdtempSync(join(tmpdir(), 'release-verify-'));
  const bin = join(root, 'bin');
  const release = join(root, 'fixture');
  mkdirSync(bin);
  mkdirSync(release);
  const asset = 'Starlight-Hollow-Test.zip';
  const bytes = Buffer.from('published bytes\n');
  writeFileSync(join(release, asset), bytes);
  const digest = createHash('sha256').update(bytes).digest('hex');
  const sums = `${checksum ? digest : '0'.repeat(64)}  ${asset}\n`;
  writeFileSync(join(release, 'SHA256SUMS.txt'), sums);
  const gh = join(bin, 'gh');
  writeFileSync(gh, `#!/usr/bin/env bash
set -euo pipefail
count_file="\${FAKE_COUNT:?}"
n=$(( $(cat "$count_file" 2>/dev/null || echo 0) + 1 ))
echo "$n" > "$count_file"
if [ "$n" -le "\${FAKE_FAILS:-0}" ]; then
  echo "stream error: stream ID 3; PROTOCOL_ERROR; received from peer" >&2
  exit 1
fi
dest=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --dir) dest="$2"; shift 2 ;;
    *) shift ;;
  esac
done
: "\${dest:=verified}"
mkdir -p "$dest"
cp "$FIXTURE_DIR"/* "$dest"/
`);
  chmodSync(gh, 0o755);
  return { root, bin, release, count: join(root, 'count') };
}

function run({ failFirst = 0, attempts = 4, checksum = true } = {}) {
  const f = fixture({ checksum });
  const result = spawnSync('bash', [script.pathname, 'v0.1.5-beta.test', 'verified'], {
    cwd: f.root,
    env: {
      ...process.env,
      PATH: `${f.bin}:${process.env.PATH}`,
      FIXTURE_DIR: f.release,
      FAKE_COUNT: f.count,
      FAKE_FAILS: String(failFirst),
      RELEASE_VERIFY_ATTEMPTS: String(attempts),
      RELEASE_VERIFY_DELAY_SECONDS: '0',
    },
    encoding: 'utf8',
  });
  const downloads = Number(readFileSync(f.count, 'utf8').trim() || 0);
  return { ...result, downloads };
}

test('a transient download failure is retried and then verifies', () => {
  const result = run({ failFirst: 2, attempts: 4 });
  assert.equal(result.status, 0, result.stderr);
  assert.equal(result.downloads, 3, 'the third download is the first clean one');
  assert.match(result.stdout, /OK on attempt 3/);
});

test('a genuinely missing asset still fails loudly after every attempt', () => {
  const result = run({ failFirst: 999, attempts: 3 });
  assert.notEqual(result.status, 0);
  assert.equal(result.downloads, 3, 'bounded: exactly three downloads');
  assert.match(`${result.stdout}${result.stderr}`, /failed asset verification after 3 attempts/);
});

test('a bad checksum still fails loudly after every attempt', () => {
  const result = run({ failFirst: 0, attempts: 3, checksum: false });
  assert.notEqual(result.status, 0);
  assert.equal(result.downloads, 3, 'a checksum failure is retried but never hidden');
  assert.match(`${result.stdout}${result.stderr}`, /FAILED|did NOT match|failed asset verification/);
});
