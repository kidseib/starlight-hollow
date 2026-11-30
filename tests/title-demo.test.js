import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import {
  cueAt, startKey, padStartEdge, padStartHeld,
  TitleDemo, DEMO_LINES, DEMO_PERIOD, DEMO_ACTION_SECONDS, DEMO_CUES,
} from '../src/ui/titleDemo.js';
import { lineForId } from '../src/dialogue.js';

const html = readFileSync(new URL('../index.html', import.meta.url), 'utf8');

test('the title demonstrates walk, look and zap inside three seconds, then rests', () => {
  assert.equal(DEMO_ACTION_SECONDS, 3);
  assert.deepEqual(DEMO_CUES, ['walk', 'look', 'zap']);
  assert.equal(cueAt(0), 'walk');
  assert.equal(cueAt(0.99), 'walk');
  assert.equal(cueAt(1), 'look');
  assert.equal(cueAt(2.4), 'zap');
  assert.equal(cueAt(2.99), 'zap');
  assert.equal(cueAt(3), null, 'the demonstration rests after three seconds');
  assert.equal(cueAt(DEMO_PERIOD - 0.01), null);
});

test('the demonstration loop wraps instead of drifting', () => {
  assert.equal(cueAt(DEMO_PERIOD), 'walk');
  assert.equal(cueAt(DEMO_PERIOD + 1.2), 'look');
  assert.equal(cueAt(-3.5), 'zap', 'a negative time wraps into the loop');
  assert.equal(cueAt(-1), null, 'one second before the loop is its rest');
  assert.equal(cueAt(Number.NaN), 'walk');
});

test('the silent loop advances the pose class and never leaves two poses on', () => {
  const classes = new Set();
  const stage = {
    classList: {
      add: (...names) => names.forEach((n) => classes.add(n)),
      remove: (...names) => names.forEach((n) => classes.delete(n)),
    },
  };
  const demo = new TitleDemo({ stage });
  demo.start();
  demo.update(0.2);
  assert.equal(demo.cue, 'walk');
  assert.ok(classes.has('is-walk'));
  demo.update(1.0);
  assert.equal(demo.cue, 'look');
  assert.equal(classes.has('is-walk'), false);
  assert.equal([...classes].filter((c) => c.startsWith('is-')).length, 1);
  demo.update(1.0);
  assert.equal(demo.cue, 'zap');
  demo.update(1.0);
  assert.equal(demo.cue, null, 'the rest pose has no action cue');
  assert.ok(classes.has('is-point'), 'the rest pose points at the Play button');
  demo.stop();
  assert.equal(classes.size, 0);
});

test('Enter, Space and movement keys start the game; other keys do not', () => {
  assert.equal(startKey({ code: 'Enter' }), true);
  assert.equal(startKey({ code: 'Space' }), true);
  assert.equal(startKey({ code: 'KeyW' }), true);
  assert.equal(startKey({ code: 'ArrowLeft' }), true);
  assert.equal(startKey({ code: 'KeyM' }), false, 'the mute key must not start the game');
  assert.equal(startKey({ code: 'KeyR' }), false);
  assert.equal(startKey({ code: 'Escape' }), false);
  assert.equal(startKey({ code: 'Tab' }), false);
  assert.equal(startKey({ code: 'Enter', repeat: true }), false);
  assert.equal(startKey({ code: 'Enter', ctrlKey: true }), false);
});

test('a key event without a physical code still starts, so nothing can block Play', () => {
  assert.equal(startKey({ code: '', key: 'Enter' }), true);
  assert.equal(startKey({ code: '', key: ' ' }), true);
  assert.equal(startKey({ code: '', key: 'w' }), true);
  assert.equal(startKey({ code: '', key: 'ArrowUp' }), true);
  assert.equal(startKey({ code: '', key: 'm' }), false, 'mute stays mute');
  assert.equal(startKey({ code: '', key: 'r' }), false);
  assert.equal(startKey({ code: '', key: 'Tab' }), false);
  assert.equal(startKey({ code: '', key: 'Enter', repeat: true }), false);
});

test('a gamepad A or Start starts once per press, never repeatedly while held', () => {
  const a = [{ pressed: true, value: 1 }];
  const start = [{ pressed: false, value: 0 }, { pressed: false, value: 0 }, { pressed: false, value: 0 },
    { pressed: false, value: 0 }, { pressed: false, value: 0 }, { pressed: false, value: 0 },
    { pressed: false, value: 0 }, { pressed: false, value: 0 }, { pressed: false, value: 0 },
    { pressed: true, value: 1 }];
  const none = [{ pressed: false, value: 0 }];
  assert.equal(padStartHeld(a), true);
  assert.equal(padStartHeld(start), true);
  assert.equal(padStartHeld(none), false);
  assert.equal(padStartEdge(false, a), true, 'the first press starts');
  assert.equal(padStartEdge(true, a), false, 'holding it does not start again');
  assert.equal(padStartEdge(true, none), false);
  assert.equal(padStartEdge(false, none), false);
  assert.equal(padStartEdge(undefined, []), false);
});

test('the guided narration speaks walk, look, zap and the invitation in order', (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const classes = new Set();
  const stage = {
    classList: {
      add: (...names) => names.forEach((n) => classes.add(n)),
      remove: (...names) => names.forEach((n) => classes.delete(n)),
    },
  };
  const said = [];
  const voice = { say: (text, opts = {}) => { said.push(text); opts.onEnd?.(); } };
  const demo = new TitleDemo({ stage, voice });
  demo.start();
  assert.equal(demo.narrate(), true);
  assert.deepEqual(said, [lineForId('title-walk').text]);
  assert.ok(classes.has('is-walk'));
  t.mock.timers.tick(80);
  assert.ok(classes.has('is-look'));
  t.mock.timers.tick(80);
  assert.ok(classes.has('is-zap'));
  t.mock.timers.tick(80);
  assert.equal(said.length, 4);
  assert.equal(said[3], lineForId('title-play').text);
  t.mock.timers.tick(80);
  assert.equal(demo.narrating, false);
  assert.ok(classes.has('is-point'), 'after speaking Pip points at Play');
  demo.update(1);
  assert.ok(classes.has('is-point'), 'the invitation holds for a beat');
  demo.update(3.5);
  demo.update(0.2);
  assert.ok(classes.has('is-walk'), 'then the hands-off loop resumes');
  demo.stop();
});

test('a silent device still advances the demonstration on the floor timer', (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const classes = new Set();
  const stage = {
    classList: {
      add: (...names) => names.forEach((n) => classes.add(n)),
      remove: (...names) => names.forEach((n) => classes.delete(n)),
    },
  };
  // Voice that never calls back: the demo must not freeze on the walk pose.
  const voice = { say: () => {} };
  const demo = new TitleDemo({ stage, voice });
  demo.start();
  demo.narrate();
  assert.ok(classes.has('is-walk'));
  t.mock.timers.tick(6100);
  assert.ok(classes.has('is-look'), 'the pose moved on without speech finishing');
  t.mock.timers.tick(6100);
  assert.ok(classes.has('is-zap'));
  demo.stop();
});

test('every guided line is authored for Pip and resolves to a unique script entry', () => {
  assert.deepEqual(DEMO_LINES, ['title-walk', 'title-look', 'title-zap', 'title-play']);
  const seen = new Set();
  for (const id of DEMO_LINES) {
    const line = lineForId(id);
    assert.ok(line, `${id} is missing from dialogue.js`);
    assert.equal(line.voice, 'pip', `${id} should be spoken by Pip`);
    assert.equal(lineForId(id).id, id);
    assert.equal(seen.has(line.text), false, `${id} repeats another line`);
    seen.add(line.text);
  }
});

test('the title markup shows the demo and one giant Play, with no key-name card', () => {
  assert.match(html, /id="demo-stage"/);
  assert.match(html, /id="play-btn"/);
  assert.match(html, /class="big-btn play-btn"/);
  assert.doesNotMatch(html, /controls-card/, 'the reading-based controls card is gone');
  assert.doesNotMatch(html, /W A S D or arrow keys/, 'no key names are shown to a pre-reader');
});
