import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

import { puzzleFor, PUZZLE_KINDS } from '../src/game/worldPuzzles.js';
import {
  TRACE_LETTERS,
  TRACE_PATH_TOLERANCE,
  createTraceState,
  traceEndPoint,
  traceGuide,
  traceNearest,
  tracePointAt,
  traceProgress,
  traceRelease,
  traceSample,
  traceStartPoint,
} from '../src/game/trace.js';

const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');

function follow(state, letterIndex, strokeIndex, steps = 16) {
  const guide = traceGuide(letterIndex);
  const stroke = guide.strokes[strokeIndex];
  let last = null;
  for (let i = 0; i <= steps; i += 1) {
    const point = tracePointAt(letterIndex, strokeIndex, (i / steps) * stroke.total);
    last = traceSample(state, point);
    if (i < steps) assert.equal(last.strokeDone ?? false, false, 'the stroke ends only at its end');
  }
  return last;
}

test('B-14 is a real air-trace puzzle on the Peaks sky shelf', () => {
  const puzzle = puzzleFor('peaks-trace');
  assert.ok(puzzle, 'peaks-trace exists');
  assert.equal(puzzle.zone, 'peaks');
  assert.equal(puzzle.kind, 'trace');
  assert.equal(puzzle.mechanism, 'sky-writer');
  assert.equal(puzzle.subject, 'letters');
  assert.equal(puzzle.title, 'The Sky Writer');
  assert.ok(PUZZLE_KINDS.includes('trace'));
  assert.equal(puzzle.choices.length, 1);
  assert.equal(puzzle.choices[0].id, 'trace');
  assert.deepEqual(puzzle.rounds.map((r) => r.id), ['L', 'T']);
  assert.ok(Math.hypot(puzzle.at.x, puzzle.at.z) < 58 - 6);
  assert.ok(Math.hypot(puzzle.at.x - 0, puzzle.at.z - 32) > 18);
});

test('the capital L is taught top-to-bottom, then left-to-right', () => {
  const letter = TRACE_LETTERS[0];
  assert.equal(letter.id, 'L');
  assert.equal(letter.strokes.length, 2);
  const first = letter.strokes[0].points;
  const second = letter.strokes[1].points;
  assert.ok(first[0][1] > first[first.length - 1][1], 'the down stroke starts at the top');
  assert.equal(first[0][0], first[first.length - 1][0], 'the down stroke is vertical');
  assert.ok(second[0][0] < second[second.length - 1][0], 'the across stroke goes left to right');
  assert.equal(second[0][1], second[second.length - 1][1], 'the across stroke is horizontal');
  assert.ok(traceStartPoint('L', 0).y > traceEndPoint('L', 0).y);
});

test('the capital T is taught across the top first, then down the middle', () => {
  const letter = TRACE_LETTERS[1];
  assert.equal(letter.id, 'T');
  const first = letter.strokes[0].points;
  const second = letter.strokes[1].points;
  assert.ok(first[0][0] < first[first.length - 1][0], 'the top stroke goes left to right');
  assert.equal(first[0][1], first[first.length - 1][1]);
  assert.ok(second[0][1] > second[second.length - 1][1], 'the middle stroke goes top to bottom');
  assert.equal(second[0][0], second[second.length - 1][0]);
});

test('tracing L completes its two strokes only after a lift between them', () => {
  const state = createTraceState(0);
  const first = follow(state, 0, 0);
  assert.equal(first.strokeDone, true);
  assert.equal(state.done, false);
  assert.equal(traceProgress(state), 0.5);
  assert.deepEqual(traceRelease(state), { nextStroke: true, letterDone: false });
  assert.equal(state.strokeIndex, 1);
  const second = follow(state, 0, 1);
  assert.equal(second.strokeDone, true);
  assert.equal(traceRelease(state).letterDone, true);
  assert.equal(state.done, true);
  assert.equal(traceProgress(state), 1);
});

test('tracing T completes its two strokes in the taught order', () => {
  const state = createTraceState(1);
  follow(state, 1, 0);
  traceRelease(state);
  follow(state, 1, 1);
  assert.equal(traceRelease(state).letterDone, true);
  assert.equal(state.done, true);
});

test('a wrong-direction start and a backwards drag never erase progress or count a miss', () => {
  const wrongStart = createTraceState(0);
  const end = traceEndPoint('L', 0);
  const atEnd = traceSample(wrongStart, end);
  assert.equal(atEnd.wrongDirection, true);
  assert.equal(wrongStart.progress, 0);
  assert.equal(wrongStart.strokeDone, false);
  assert.equal(traceProgress(wrongStart), 0);

  const backwards = createTraceState(0);
  const mid = tracePointAt('L', 0, 0.55);
  traceSample(backwards, traceStartPoint('L', 0));
  traceSample(backwards, mid);
  const earned = backwards.progress;
  assert.ok(earned > 0);
  const back = traceSample(backwards, traceStartPoint('L', 0));
  assert.equal(back.wrongDirection, true);
  assert.equal(backwards.progress, earned, 'a backwards move never removes earned progress');
  assert.equal(backwards.done, false);
});

test('a wobble off the guide is ignored, and a partial stroke can be resumed', () => {
  const state = createTraceState(0);
  traceSample(state, traceStartPoint('L', 0));
  traceSample(state, tracePointAt('L', 0, 0.12));
  const earned = state.progress;
  const near = tracePointAt('L', 0, 0.4);
  const off = { x: near.x + TRACE_PATH_TOLERANCE * 1.6, y: near.y };
  const result = traceSample(state, off);
  assert.equal(result.offPath, true);
  assert.equal(state.progress, earned, 'off-guide motion does not earn the stroke');
  traceRelease(state);
  const resume = tracePointAt('L', 0, 0.25);
  const resumed = traceSample(state, { x: resume.x, y: resume.y });
  assert.equal(resumed.started, true);
  assert.equal(resumed.resumed, true);
  const nearest = traceNearest(state, traceEndPoint('L', 0));
  assert.ok(nearest.distance < 0.01);
});

test('every B-14 spoken line is whole, readable-aloud and fraction-free', () => {
  const puzzle = puzzleFor('peaks-trace');
  const lines = [
    puzzle.instruction,
    puzzle.hint,
    puzzle.success,
    ...TRACE_LETTERS.flatMap((letter) => [letter.line, letter.turn, letter.hint, letter.success]),
  ];
  for (const line of lines) {
    assert.ok(line.length > 20, `line is too terse: ${line}`);
    assert.match(line, /[.!?]$/, `line ends cleanly: ${line}`);
    assert.ok(!/\d/.test(line), `no numeral is read aloud: ${line}`);
    assert.ok(!line.includes('/'), `no fraction is spoken: ${line}`);
    assert.ok(!/one half|two thirds/i.test(line), `no fraction phrase: ${line}`);
  }
  assert.match(puzzle.instruction, /capital L/);
  assert.match(TRACE_LETTERS[1].line, /Capital T/);
});

test('the trace is wired to the shared held trigger, aim path, slate and art', () => {
  const input = read('src/engine/input.js');
  assert.ok(input.includes('get traceHeld()'), 'one held trigger for mouse, keys, pad and touch');
  assert.ok(input.includes('this.firingHeld || this.dragging'));
  const game = read('src/game/game.js');
  for (const marker of [
    "import { createTraceState, traceRelease, traceSample } from './trace.js'",
    "this.aimPuzzle?.def.kind === 'trace'",
    'this._updateTrace(dt)',
    'this.input.traceHeld',
    'trace.site.tracePoint?.(this.camera)',
    'traceSample(trace.state, point)',
    'traceRelease(trace.state)',
    'this._finishTraceLetter(trace)',
    'this._demoTrace(def, site, 0)',
    'this._beginTraceDemo(def, site, index)',
    'demo.site.traceArt?.setDemo',
    'trace.site.traceArt?.setState',
    'this.puzzleDemoLock.set(trace.def.id, true)',
    'if (def.kind === \'trace\') return false;',
  ]) {
    assert.ok(game.includes(marker), `game wiring missing: ${marker}`);
  }
  const art = read('src/world/puzzleArt.js');
  assert.ok(
    art.includes("solved ? -1 : 0"),
    'after a demonstration or walk-away the next stroke still has a glowing start star',
  );
  for (const marker of [
    'buildTraceSheet',
    'buildTraceWriter',
    "def.kind === 'trace'",
    'traceArt',
    'tracePoint(camera)',
    'traceRaycaster',
    'sky-writer',
  ]) {
    assert.ok(art.includes(marker), `sky writer art missing: ${marker}`);
  }
  const voice = read('scripts/voice-script.mjs');
  assert.ok(voice.includes("add('puzzle-round', round.turn"), 'turn lines are baked');
  assert.ok(voice.includes("add('puzzle-hint', round.hint"), 'round hints are baked');
});

test('the phone pause screen can reach Continue and gives keyboard focus back', () => {
  const css = read('src/style.css');
  assert.ok(css.includes('overflow-y: auto'), 'the pause overlay can scroll on a phone');
  assert.ok(css.includes('#pause-screen > .panel'), 'the panel is the scrolling child');
  const main = read('src/main.js');
  assert.ok(main.includes('resumeBtn?.blur()'), 'Continue does not strand focus on a hidden button');
});
