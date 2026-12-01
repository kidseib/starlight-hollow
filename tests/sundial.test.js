import test from 'node:test';
import assert from 'node:assert/strict';

import {
  shadowAngleFromPoint, shadowPoint, sundialComplete, sundialHint, sundialLine,
  sundialNearest, sundialNextRound, sundialRound, sundialSeat, sundialTarget,
  SUNDIAL_DWELL, SUNDIAL_ID, SUNDIAL_LIMIT, SUNDIAL_ROUNDS, SUNDIAL_TOLERANCE,
} from '../src/game/sundial.js';
import { WORLD_PUZZLES, puzzlesInZone } from '../src/game/worldPuzzles.js';
import { sanitizeDifficulty } from '../src/game/progress.js';
import { Game } from '../src/game/game.js';

const sundial = () => WORLD_PUZZLES.find((puzzle) => puzzle.id === SUNDIAL_ID);

test('the three suns run sunrise, midday, sunset and are all real targets', () => {
  assert.equal(SUNDIAL_ROUNDS.length, 3);
  assert.deepEqual(SUNDIAL_ROUNDS.map((round) => round.id), ['sunrise', 'midday', 'sunset']);
  assert.ok(SUNDIAL_ROUNDS[0].angle < 0, 'sunrise sits to the left');
  assert.equal(SUNDIAL_ROUNDS[1].angle, 0, 'midday sits at the top');
  assert.ok(SUNDIAL_ROUNDS[2].angle > 0, 'sunset sits to the right');
  assert.deepEqual(SUNDIAL_ROUNDS.map((round) => sundialTarget(SUNDIAL_ROUNDS.indexOf(round))), [-0.86, 0, 0.86]);
  assert.ok(SUNDIAL_DWELL > 0.3 && SUNDIAL_DWELL < 0.8, 'a child gets a forgiving hold');
  assert.ok(SUNDIAL_TOLERANCE >= 0.18, 'the seat is wider than twitchy precision');
  assert.equal(sundialRound(99).id, 'sunset');
  assert.equal(sundialRound(-4).id, 'sunrise');
});

test('the reticle angle maps the visible part of the dial, and its centre is not a turn', () => {
  assert.equal(shadowAngleFromPoint(null), null);
  assert.equal(shadowAngleFromPoint({ x: 0, y: 0 }), null, 'the handle centre is a grab, not a direction');
  assert.equal(shadowAngleFromPoint({ x: 0.02, y: 0.03 }), null);
  assert.equal(shadowAngleFromPoint({ x: 0, y: 1 }), 0);
  assert.ok(shadowAngleFromPoint({ x: -0.9, y: 0.3 }) < 0);
  assert.ok(shadowAngleFromPoint({ x: 0.9, y: 0.3 }) > 0);
  assert.equal(shadowAngleFromPoint({ x: 0, y: -1 }), SUNDIAL_LIMIT, 'below the handle clamps to the dial rim');
  assert.ok(Math.abs(shadowPoint(SUNDIAL_ROUNDS[0].angle).x + 0.757) < 0.01);
});

test('seating is forgiving and only three seats finish the day', () => {
  for (const round of SUNDIAL_ROUNDS) {
    assert.equal(sundialSeat(round.angle, round), true);
    assert.equal(sundialSeat(round.angle + SUNDIAL_TOLERANCE - 0.001, round), true);
    assert.equal(sundialSeat(round.angle - SUNDIAL_TOLERANCE + 0.001, round), true);
    assert.equal(sundialSeat(round.angle + SUNDIAL_TOLERANCE + 0.01, round), false);
  }
  assert.equal(sundialSeat(0, SUNDIAL_ROUNDS[0]), false);
  assert.equal(sundialComplete(0), false);
  assert.equal(sundialComplete(2), false);
  assert.equal(sundialComplete(3), true);
  assert.equal(sundialNextRound(0).id, 'sunrise');
  assert.equal(sundialNextRound(3), null);
  assert.equal(sundialNearest(0.1).id, 'midday');
  assert.equal(sundialNearest(-0.9).id, 'sunrise');
  assert.equal(sundialNearest(0.9).id, 'sunset');
});

test('every round and the replay have their own whole spoken sentence', () => {
  const lines = new Set([
    sundial().instruction, sundial().success, sundial().replay,
    sundial().replaySuccess, sundial().discovery,
  ]);
  for (const round of SUNDIAL_ROUNDS) {
    for (const text of [round.line, round.hint, round.success]) {
      assert.ok(text.length > 24, `${round.id} line is a sentence: ${text}`);
      assert.equal(lines.has(text), false);
      lines.add(text);
    }
    assert.equal(sundialLine(round.id === 'sunrise' ? 0 : round.id === 'midday' ? 1 : 2), round.line);
    assert.equal(sundialHint(round.id === 'sunrise' ? 0 : round.id === 'midday' ? 1 : 2), round.hint);
  }
  assert.match(sundial().replay, /again/i);
  assert.match(sundial().replaySuccess, /again/i);
  assert.match(sundial().discovery, /Sunstone|sunshine/i);
});

test('the Sun Clock is the one documented meadow exception, with one live handle', () => {
  const puzzle = sundial();
  assert.ok(puzzle);
  assert.equal(puzzle.zone, 'meadow');
  assert.equal(puzzle.kind, 'sundial');
  assert.equal(puzzle.mechanism, 'sun-clock');
  assert.equal(puzzle.subject, 'time');
  assert.equal(puzzle.hubException, true);
  assert.equal(puzzle.replayable, true);
  assert.equal(puzzle.choices.length, 1);
  assert.equal(puzzle.choices[0].id, 'dial');
  assert.equal(puzzlesInZone('meadow').length, 1);
});

test('time migration fills a missing strand without changing existing choices', () => {
  assert.deepEqual(sanitizeDifficulty({ time: 'gentle' }).time, 'gentle');
  const old = sanitizeDifficulty({ letters: 'stretch', memory: 'gentle' });
  assert.equal(old.letters, 'stretch');
  assert.equal(old.memory, 'gentle');
  assert.equal(old.time, 'auto');
  assert.equal(Object.keys(old).length, 6);
});

function practiceGame(progress) {
  let solved = 0;
  const site = {
    setRound() {}, setShadow() {}, centerWorld() { return { x: 0, y: 0, z: 0 }; },
  };
  const game = Object.assign(Object.create(Game.prototype), {
    solvedPuzzles: new Set([SUNDIAL_ID]),
    puzzleProgress: new Map([[SUNDIAL_ID, progress]]),
    timers: [],
    audio: { sunSeal() {}, star() {} },
    fx: { burst() {} },
    hud: { showBubble() {} },
    voice: { say() {} },
    sundial: {
      def: sundial(), site, practice: true, progress, angle: 0.86, dwell: 0, hold: 0, hintCooldown: 0,
    },
  });
  game._clearSundial = Game.prototype._clearSundial;
  game._solvePuzzle = () => { solved += 1; };
  return { game, count: () => solved };
}

test('a solved Sun Clock practices again without ever paying a second reward', () => {
  const last = practiceGame(2);
  last.game._advanceSundial();
  assert.equal(last.count(), 0, 'the final practice seat must not call the solve path');
  assert.equal(last.game.sundial.progress, 0, 'practice loops back to sunrise');
  assert.equal(last.game.sundial.site.setRound, last.game.sundial.site.setRound);
  assert.equal(last.game.sundial.practice, true);

  const first = practiceGame(0);
  first.game._advanceSundial();
  assert.equal(first.count(), 0);
  assert.equal(first.game.sundial.progress, 1);
  assert.equal(first.game.timers.length, 1, 'the next sun is asked after the praise');
});

test('an untouched clock is one solve away from the saved reward, not a repeat', () => {
  let solved = 0;
  const site = {
    setRound() {}, setShadow() {}, centerWorld() { return { x: 0, y: 0, z: 0 }; },
    id: SUNDIAL_ID,
  };
  const game = Object.assign(Object.create(Game.prototype), {
    solvedPuzzles: new Set(),
    puzzleProgress: new Map([[SUNDIAL_ID, 2]]),
    timers: [],
    audio: { sunSeal() {} },
    fx: { burst() {} },
    hud: { showBubble() {} },
    voice: { say() {} },
    sundial: {
      def: sundial(), site, practice: false, progress: 2, angle: 0.86, dwell: 0, hold: 0, hintCooldown: 0,
    },
  });
  game._clearSundial = Game.prototype._clearSundial;
  game._solvePuzzle = () => { solved += 1; };
  assert.equal(game._advanceSundial(), undefined);
  assert.equal(solved, 1);
  assert.equal(game.sundial, null);
});
