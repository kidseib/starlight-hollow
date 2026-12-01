import test from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, statSync } from 'node:fs';
import { CURATED, LINES, VOICES, lineForText, lineForId, normaliseLine } from '../src/dialogue.js';
import CLIPS from '../src/voice-clips.js';
import { createHash } from 'node:crypto';

// The manifest ships a hash, not the sentence: the hash proves the clip came
// from these words without duplicating the whole script into the bundle.
const hashOf = (text) => createHash('sha256').update(text).digest('hex').slice(0, 12);

const clips = CLIPS.clips ?? {};
const baked = Object.keys(clips).length > 0;

test('the authored script has unique ids, real voices and speakable sentences', () => {
  // The compiled lines (src/spoken-lines.js) come from content the content tests
  // already validate; this rule is about the sentences written by hand.
  const ids = new Set();
  for (const line of CURATED) {
    assert.equal(ids.has(line.id), false, `duplicate id ${line.id}`);
    ids.add(line.id);
    assert.ok(VOICES[line.voice], `${line.id} uses unknown voice ${line.voice}`);
    assert.ok(line.text.length > 8, `${line.id} is too short to be a line`);
    assert.ok(/[.!?]$/.test(line.text), `${line.id} should end like a sentence`);
    assert.ok(!line.text.includes('  '), `${line.id} has a double space`);
  }
});

test('a spoken string finds its line however it is typed', () => {
  assert.equal(lineForText('  HELLO!   I am Pip. I am so glad you came. ')?.id, 'pip-hello');
  assert.equal(lineForText('Hello! I am Pip. I am so glad you came.')?.id, 'pip-hello');
  assert.equal(lineForId('pip-hello')?.voice, 'pip');
  assert.equal(normaliseLine('Pip\u2019s  lantern'), "pip's lantern");
  assert.equal(normaliseLine('"Yes!"'), '"yes!"');
  assert.equal(lineForText('something nobody wrote'), null);
  assert.equal(lineForId('no-such-line'), null);
});

test('the manifest never points at lines that do not exist', () => {
  for (const [id, clip] of Object.entries(clips)) {
    assert.ok(lineForId(id), `orphan clip ${id}`);
    assert.equal(clip.id, id);
    assert.equal(clip.file, `voice/${id}.ogg`);
    assert.equal(clip.hash, hashOf(lineForId(id).text), `${id} was baked from different words`);
    assert.ok(clip.ms > 250, `${id} is implausibly short`);
    assert.ok(clip.bytes > 500, `${id} is implausibly small`);
  }
  if (baked) assert.equal(CLIPS.engine.includes('Kokoro'), true);
});

test('when the library is baked, every voice line has a real clip file', () => {
  if (!baked) return; // this checkout has the placeholder: CI bakes before building
  for (const line of LINES) {
    const clip = clips[line.id];
    assert.ok(clip, `no clip for ${line.id}`);
    const file = new URL(`../public/${clip.file}`, import.meta.url);
    assert.ok(existsSync(file), `missing file for ${line.id}`);
    assert.ok(statSync(file).size > 500, `${line.id} clip is empty`);
  }
});

test('the whole library stays small enough to ship inside an APK', () => {
  const bytes = Object.values(clips).reduce((n, clip) => n + (clip.bytes ?? 0), 0);
  // Iteration 57 raised this from 8.5 MiB to 9.5 MiB: the measured 749-clip
  // library is 9,583,463 B (9.14 MiB). All 63 net-new clips are required
  // curriculum dialogue: 27 Library questions, 27 successes, five Library site
  // lines, two sight words and four corrected phonics successes.
  // scripts/check-budget.mjs carries the same ceiling; PERFORMANCE.md records
  // the measured 378,009 B headroom.
  assert.ok(bytes < 9.5 * 1024 * 1024, `voice library is ${(bytes / 1048576).toFixed(1)} MB`);
});
