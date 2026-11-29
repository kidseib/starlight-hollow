import test from 'node:test';
import assert from 'node:assert/strict';
import { attachLifecycle } from '../src/engine/lifecycle.js';

function fakeDoc(hidden = false) {
  const handlers = new Map();
  return {
    hidden,
    addEventListener: (type, fn) => handlers.set(type, [...(handlers.get(type) ?? []), fn]),
    removeEventListener: (type, fn) => handlers.set(type, (handlers.get(type) ?? []).filter(f => f !== fn)),
    fire(type) { for (const fn of handlers.get(type) ?? []) fn(); },
    count: () => [...handlers.values()].reduce((n, list) => n + list.length, 0),
  };
}

function harness(state = 'play') {
  const calls = [];
  const game = {
    get state() { return state; },
    pause() { calls.push('pause'); state = 'paused'; },
    flushProgress() { calls.push('flush'); },
  };
  const audio = { resume: () => calls.push('audio') };
  const voice = { rearm: () => calls.push('voice') };
  const doc = fakeDoc();
  const win = fakeDoc();
  const detach = attachLifecycle({ doc, win, game, audio, voice, onHidden: () => calls.push('hidden'), onVisible: () => calls.push('visible') });
  return { calls, doc, win, game, detach, stateOf: () => state };
}

test('leaving the app pauses the game and flushes the save exactly once', () => {
  const h = harness();
  h.doc.hidden = true;
  h.doc.fire('visibilitychange');
  assert.deepEqual(h.calls, ['pause', 'flush', 'hidden']);
  // A second signal for the same departure must not pause or save again.
  h.doc.fire('freeze');
  h.win.fire('pagehide');
  assert.deepEqual(h.calls, ['pause', 'flush', 'hidden']);
  assert.equal(h.stateOf(), 'paused');
});

test('coming back restores audio and speech before the child can move', () => {
  const h = harness();
  h.doc.hidden = true;
  h.doc.fire('visibilitychange');
  h.doc.hidden = false;
  h.doc.fire('visibilitychange');
  assert.deepEqual(h.calls, ['pause', 'flush', 'hidden', 'audio', 'voice', 'visible']);
  // pageshow after visibilitychange is the same return, not a second one.
  h.win.fire('pageshow');
  assert.deepEqual(h.calls, ['pause', 'flush', 'hidden', 'audio', 'voice', 'visible']);
});

test('a background visit while paused still flushes but never double-pauses', () => {
  const h = harness('paused');
  h.doc.hidden = true;
  h.doc.fire('visibilitychange');
  assert.deepEqual(h.calls, ['flush', 'hidden']);
});

test('a failing engine cannot trap the app in the background state', () => {
  const doc = fakeDoc();
  const win = fakeDoc();
  let resumed = false;
  attachLifecycle({
    doc, win,
    game: { state: 'play', pause() { throw new Error('boom'); }, flushProgress() { throw new Error('boom'); } },
    audio: { resume() { throw new Error('boom'); } },
    voice: { rearm() { throw new Error('boom'); } },
    onVisible: () => { resumed = true; },
  });
  doc.hidden = true;
  assert.doesNotThrow(() => doc.fire('visibilitychange'));
  doc.hidden = false;
  assert.doesNotThrow(() => doc.fire('visibilitychange'));
  assert.equal(resumed, true);
});

test('detaching removes every listener', () => {
  const h = harness();
  assert.equal(h.doc.count(), 3);
  assert.equal(h.win.count(), 2);
  h.detach();
  assert.equal(h.doc.count(), 0);
  assert.equal(h.win.count(), 0);
});
