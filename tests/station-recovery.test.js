import test from 'node:test';
import assert from 'node:assert/strict';
import * as THREE from 'three';
import { Station } from '../src/game/station.js';

const makePad = (key, index) => ({
  key,
  state: 'active',
  basePosition: new THREE.Vector3(index * 2, 2, 0),
  group: { position: new THREE.Vector3(index * 2, 2, 0) },
  setState(state) {
    this.state = state;
  },
  moveTo(position) {
    this.basePosition.copy(position);
    this.group.position.copy(position);
  },
});

function makeStation(def, keys) {
  return Object.assign(Object.create(Station.prototype), {
    def,
    pads: keys.map(makePad),
    mistakes: 0,
    roundMisses: 0,
    retryLock: 0,
    retryEpoch: 0,
    timers: [],
    level: 'normal',
    active: true,
    solved: false,
    ctx: { hud: { showFeedback() {}, showBubble() {} }, audio: { pop() {}, wrong() {}, whoosh() {} }, fx: { burst() {} } },
  });
}

const states = (station) => station.pads.map((p) => p.state);

test('first miss keeps every choice, the answer is never dimmed', () => {
  const station = makeStation({ type: 'pick', answerKey: 'circle' }, ['square', 'triangle', 'circle']);
  station._narrowChoices();
  assert.deepEqual(states(station), ['active', 'active', 'active']);
  station.mistakes = 1;
  station.roundMisses = 1;
  station._narrowChoices();
  assert.deepEqual(states(station), ['active', 'active', 'active']);
  assert.equal(station.pads.find((p) => p.key === 'circle').state, 'active');
});

test('a second miss leaves the answer and one simpler choice', () => {
  const station = makeStation({ type: 'pattern', answerKey: 'triangle' }, ['square', 'triangle', 'circle']);
  station.mistakes = 2;
  station.roundMisses = 2;
  station._narrowChoices();
  const active = station.pads.filter((p) => p.state === 'active');
  assert.equal(active.length, 2);
  assert.ok(active.some((p) => p.key === 'triangle'));
  assert.equal(station.pads.filter((p) => p.state === 'dim').length, 1);
});

test('wider pick signs narrow one pad at a time down to two', () => {
  const station = makeStation({ type: 'pick', answerKey: 'b' }, ['a', 'b', 'c', 'd']);
  station.mistakes = 2;
  station.roundMisses = 2;
  station._narrowChoices();
  assert.equal(station.pads.filter((p) => p.state === 'active').length, 3);
  station.mistakes = 3;
  station.roundMisses = 3;
  station._narrowChoices();
  assert.equal(station.pads.filter((p) => p.state === 'active').length, 2);
  assert.equal(station.pads.find((p) => p.key === 'b').state, 'active');
  station.mistakes = 9;
  station.roundMisses = 9;
  station._narrowChoices();
  assert.equal(station.pads.filter((p) => p.state === 'active').length, 2);
});

test('a sign with only two choices is left alone', () => {
  const station = makeStation({ type: 'pick', answerKey: 'yes' }, ['yes', 'no']);
  station.mistakes = 5;
  station.roundMisses = 5;
  station._narrowChoices();
  assert.deepEqual(states(station), ['active', 'active']);
});

test('three wrong choices move every pad, restore the options, and pause rapid retries', () => {
  const station = makeStation({ type: 'pick', answerKey: 'b', hint: 'Look for B.' }, ['a', 'b', 'c']);
  const original = station.pads.map((pad) => pad.basePosition.x);
  for (const key of ['a', 'a', 'c']) {
    const pad = station.pads.find((p) => p.key === key);
    station._wrong([pad]);
    assert.equal(station.onPadHit(station.pads.find((p) => p.key === 'b')), 'wait');
    const reveal = station.timers.find((entry) => entry.t === 0.75);
    reveal.fn();
    station.timers.length = 0;
    station.retryLock = 0;
  }
  assert.equal(station.mistakes, 3, 'learning still records the full number of misses');
  assert.equal(station.roundMisses, 0, 'the new round starts fresh');
  assert.deepEqual(states(station), ['active', 'active', 'active']);
  assert.ok(station.pads.every((pad, index) => pad.basePosition.x !== original[index]));
  assert.equal(station.pads.find((pad) => pad.key === 'b').state, 'active');
});

test('order and memory signs keep every pad, because the order is the puzzle', () => {
  for (const type of ['sequence', 'memory']) {
    const station = makeStation({ type, answerKeys: ['a', 'b'] }, ['a', 'b', 'c', 'd']);
    station.mistakes = 4;
    station._narrowChoices();
    assert.deepEqual(states(station), ['active', 'active', 'active', 'active']);
  }
});
