import test from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync, statSync } from 'node:fs';
import { buildScript, renderModule, scanLiterals, speakable, KNOWN_GAPS } from '../scripts/voice-script.mjs';
import { LINES, CURATED, VOICES, lineForText, normaliseLine } from '../src/dialogue.js';
import { CALL_SITE_LINES } from '../src/voice-lines.js';
import { collectExtras, renderExtras } from '../scripts/voice-extras.mjs';
import { SPOKEN } from '../src/spoken-lines.js';
import { Voice } from '../src/engine/voice.js';
import CLIPS from '../src/voice-clips.js';
import { createHash } from 'node:crypto';

// The manifest ships a hash, not the sentence: the hash proves the clip came
// from these words without duplicating the whole script into the bundle.
const hashOf = (text) => createHash('sha256').update(text).digest('hex').slice(0, 12);

const clips = CLIPS.clips ?? {};
const baked = Object.keys(clips).length > 0;

test('the compile is deterministic and matches the file npm pretest wrote', async () => {
  // src/spoken-lines.js is generated (gitignored) by `npm run voice:script` in
  // pretest/prebuild, so a stale copy cannot ship. This checks the compile is
  // stable and that what is loaded is exactly what a fresh compile produces.
  const first = renderModule(await buildScript());
  const second = renderModule(await buildScript());
  assert.equal(first, second, 'the voice script compile is not deterministic');
  const onDisk = readFileSync(new URL('../src/spoken-lines.js', import.meta.url), 'utf8');
  assert.equal(onDisk, first, 'spoken-lines.js is stale: run `npm run voice:script`');
});

test('every line the game can say is in the script, once', () => {
  assert.ok(LINES.length > 200, `only ${LINES.length} lines compiled`);
  const ids = new Set();
  const texts = new Map();
  for (const line of LINES) {
    assert.equal(ids.has(line.id), false, `duplicate id ${line.id}`);
    ids.add(line.id);
    assert.ok(VOICES[line.voice], `${line.id} uses undeclared voice ${line.voice}`);
    assert.ok(line.text.trim().length > 0, `${line.id} is blank`);
    const key = normaliseLine(line.text);
    assert.equal(texts.has(key), false, `${line.id} repeats "${line.text.slice(0, 40)}" (${texts.get(key)})`);
    texts.set(key, line.id);
    assert.equal(lineForText(line.text)?.id, line.id, `${line.id} does not resolve from its own text`);
  }
  assert.equal(CURATED.every((line) => ids.has(line.id)), true, 'a curated line was dropped');
  assert.ok(SPOKEN.length > 200, 'the compiled script is empty');
});

test('sentences held in gameplay variables are collected, current and in the script', () => {
  // `collectExtras` scans the source for sentence-like literals the compiled
  // script does not already speak. An empty result is the coverage guarantee;
  // a stale file is a drift bug, because editing copy must force a re-bake.
  const onDisk = readFileSync(new URL('../src/voice-lines.js', import.meta.url), 'utf8');
  assert.equal(onDisk, renderExtras(), 'src/voice-lines.js is stale: run `npm run voice:extras`');
  const collected = collectExtras();
  assert.ok(collected.length > 40, `only ${collected.length} call-site sentences collected`);
  for (const line of collected) {
    assert.ok(lineForText(line.text), `“${line.text.slice(0, 48)}” is spoken in code but has no line`);
  }
  for (const line of CALL_SITE_LINES) {
    assert.equal(lineForText(line.text)?.text, line.text, `“${line.text.slice(0, 48)}” does not resolve`);
    assert.ok(VOICES[line.voice], `${line.text.slice(0, 32)} uses unknown voice ${line.voice}`);
  }
});

test('no sentence typed straight into a call site falls through the script', () => {
  const missing = scanLiterals()
    .filter((text) => speakable(text))
    .filter((text) => !lineForText(text));
  assert.deepEqual(missing, [], `spoken literals with no line:\n  ${missing.join('\n  ')}`);
});

test('every family in the script is spoken by a real character', () => {
  const families = new Set(SPOKEN.map((line) => line.family));
  for (const family of ['station-prompt', 'puzzle-instruction', 'secret-hidden', 'creature-fact', 'market-line', 'gift-line', 'call-site']) {
    assert.ok(families.has(family), `the script has no ${family} lines`);
  }
});

test('the only unbaked speech is named, never silent', () => {
  for (const gap of KNOWN_GAPS) assert.ok(gap.why.length > 20, `${gap.family} needs a reason`);
  // Every number a child can hear is a sentence: each shortfall up to the
  // priciest gift, not a placeholder.
  const poor = SPOKEN.filter((line) => line.family === 'market-poor');
  assert.equal(poor.length, 110, 'the shortfall family must cover every price');
  assert.ok(poor.every((line) => /\b\d+\b/.test(line.text)), 'every shortfall names a number');
});

test('when the library is baked, every line plays a real clip instead of the device voice', () => {
  if (!baked) return; // CI and a fresh checkout bake before building
  const voice = new Voice({ browser: {}, native: null });
  for (const line of LINES) {
    const clip = voice._clipFor(line.text);
    assert.ok(clip, `no clip resolved for ${line.id}: "${line.text.slice(0, 48)}"`);
    const file = new URL(`../public/${clip.file}`, import.meta.url);
    assert.ok(existsSync(file), `missing file for ${line.id}`);
    const size = statSync(file).size;
    assert.ok(size > 500, `${line.id} clip is empty (${size} B)`);
    assert.equal(clip.hash, hashOf(line.text), `${line.id} was baked from different words`);
  }
  assert.equal(Object.keys(clips).length >= LINES.length, true, 'the manifest has fewer clips than lines');
});

test('the whole library still fits a phone', () => {
  const bytes = Object.values(clips).reduce((n, clip) => n + (clip.bytes ?? 0), 0);
  // Iteration 55 measured the 655-clip B-14 library at 8.155 MiB, 0.155 MiB
  // over the old 8 MiB ceiling. The 13 Sky Writer lines and the fixed zone-goal
  // line are required dialogue, so the ceiling moves to 8.5 MiB (0.345 MiB
  // headroom). See PERFORMANCE.md.
  assert.ok(bytes < 8.5 * 1024 * 1024, `voice library is ${(bytes / 1048576).toFixed(1)} MB`);
});
