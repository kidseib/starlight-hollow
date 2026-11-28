import test from 'node:test';
import assert from 'node:assert/strict';
import { Voice } from '../src/engine/voice.js';

const tick = () => new Promise((resolve) => setImmediate(resolve));

test('native speech completes a line, but an interrupted line cannot advance the story', async () => {
  const pending = [];
  const native = {
    stop: async () => {},
    speak: () => new Promise((resolve) => pending.push(resolve)),
  };
  const voice = new Voice({ native, browser: {} });
  const completed = [];
  voice.say('First line', { onEnd: () => completed.push('first') });
  voice.say('Second line', { onEnd: () => completed.push('second') });
  pending[0]();
  await tick();
  assert.deepEqual(completed, []);
  assert.equal(voice.busy, true);
  pending[1]();
  await tick();
  assert.deepEqual(completed, ['second']);
  assert.equal(voice.busy, false);
});

test('missing offline Android voice keeps subtitles and reports the problem once', async () => {
  const native = {
    stop: async () => {},
    speak: async () => { throw { code: 'VOICE_UNAVAILABLE' }; },
  };
  const voice = new Voice({ native, browser: {} });
  let warnings = 0;
  let completed = 0;
  voice.onUnavailable = () => { warnings++; };
  voice.say('One', { onEnd: () => { completed++; } });
  await tick();
  voice.say('Two', { onEnd: () => { completed++; } });
  await tick();
  assert.equal(warnings, 1);
  assert.equal(completed, 2);
});
