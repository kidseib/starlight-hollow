import assert from 'node:assert/strict';
import test from 'node:test';

import {
  NUMBER_WORDS, HIGHEST_BAKED, countWord, countingOrder, distractorNumber,
  numberGlyph, crossingStep, crossingIsNext, crossingComplete, isNextCount,
} from '../src/game/numbers.js';
import { WORLD_PUZZLES, PUZZLE_KINDS, puzzleSkill, puzzleFor } from '../src/game/worldPuzzles.js';

const crossing = WORLD_PUZZLES.find((p) => p.kind === 'crossing');

test('every count a five-year-old needs has a spoken word, and no count invents one', () => {
  assert.deepEqual(NUMBER_WORDS.slice(0, 6), ['zero', 'one', 'two', 'three', 'four', 'five']);
  assert.equal(HIGHEST_BAKED, 20);
  assert.equal(countWord('0'), 'zero');
  assert.equal(countWord('7'), 'seven');
  assert.equal(countWord('10'), 'ten');
  // The teens now have words, all the way to twenty.
  assert.deepEqual(NUMBER_WORDS.slice(16), ['sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty']);
  assert.equal(countWord('15'), 'fifteen');
  assert.equal(countWord('16'), 'sixteen');
  assert.equal(countWord('20'), 'twenty');
  // Anything that is not a count must not become a number word by accident.
  for (const bad of ['21', '-1', '1.5', 'one', '', '  ', null, undefined]) {
    assert.equal(countWord(bad), null, `countWord(${JSON.stringify(bad)})`);
  }
});

test('the crossing asks for counting order, one stone at a time', () => {
  assert.deepEqual(countingOrder(5), ['1', '2', '3', '4', '5']);

  // The gate is not a quiz: only the next number is accepted.
  let progress = 0;
  assert.equal(isNextCount(countingOrder(5), progress, '1'), true);
  assert.equal(isNextCount(countingOrder(5), progress, '3'), false);
  assert.equal(isNextCount(countingOrder(5), progress, '0'), false);
  progress = 1;
  assert.equal(isNextCount(countingOrder(5), progress, '2'), true);
  assert.equal(isNextCount(countingOrder(5), progress, '1'), false);
  assert.equal(isNextCount(countingOrder(5), progress, '5'), false);

  // Progress only ever moves forward, and finishes exactly once.
  assert.equal(crossingComplete(countingOrder(5), 4), false);
  assert.equal(crossingComplete(countingOrder(5), 5), true);
  assert.equal(crossingComplete(countingOrder(5), 9), true);
  assert.equal(crossingStep(countingOrder(5), 5), null);
  assert.equal(crossingIsNext(countingOrder(5), 5, '1'), false);
});

test('a wrong tap can never advance the crossing or take a stone back', () => {
  const sequence = countingOrder(5);
  let progress = 0;
  // Tap the whole wrong set repeatedly, the way a child explores.
  for (const id of ['6', '3', '5', '2', '4', '0']) {
    if (isNextCount(sequence, progress, id)) progress += 1;
    assert.equal(progress, 0, `wrong tap ${id} moved progress`);
  }
  // Correct taps move exactly one step each, and never backwards.
  for (const id of sequence) {
    if (isNextCount(sequence, progress, id)) progress += 1;
  }
  assert.equal(progress, 5);
  assert.equal(crossingComplete(sequence, progress), true);
});

test('the crossing is a real gate in the falls, with the numbers it needs', () => {
  assert.ok(crossing, 'world has a crossing gate');
  assert.ok(PUZZLE_KINDS.includes('crossing'));
  assert.equal(crossing.zone, 'falls');
  assert.equal(crossing.subject, 'numbers');
  assert.equal(crossing.answer, '1');
  assert.deepEqual(crossing.sequence, ['1', '2', '3', '4', '5']);
  assert.equal(puzzleSkill(crossing), 'counting in order');

  const ids = crossing.choices.map((c) => c.id);
  assert.equal(new Set(ids).size, ids.length, 'no duplicate stones');
  for (const n of crossing.sequence) assert.ok(ids.includes(n), `missing stone ${n}`);
  // One extra stone, and it is never the next number.
  assert.equal(ids.length, crossing.sequence.length + 1);
  const extra = ids.find((id) => !crossing.sequence.includes(id));
  assert.equal(extra, distractorNumber(crossing.sequence));
  assert.equal(isNextCount(crossing.sequence, 0, extra), false);
});

test('the second crossing counts the teens from sixteen to twenty', () => {
  const twenty = puzzleFor('falls-twenty');
  assert.ok(twenty, 'the world has the twenty step crossing');
  assert.equal(twenty.zone, 'falls');
  assert.equal(twenty.kind, 'crossing');
  assert.equal(twenty.subject, 'numbers');
  assert.deepEqual(twenty.sequence, ['16', '17', '18', '19', '20']);
  assert.equal(twenty.answer, '16');

  // Every stone it asks for has a real baked word, and the order is exact.
  for (const id of twenty.sequence) assert.ok(countWord(id), `no baked word for ${id}`);
  let progress = 0;
  for (const id of twenty.sequence) {
    assert.equal(isNextCount(twenty.sequence, progress, id), true, `${id} was not accepted`);
    progress += 1;
  }
  assert.equal(crossingComplete(twenty.sequence, progress), true);

  // The extra stone is a teen that never appears as a step, so no tap on it
  // can skip ahead.
  const ids = twenty.choices.map((c) => c.id);
  assert.equal(new Set(ids).size, ids.length);
  const extra = ids.find((id) => !twenty.sequence.includes(id));
  assert.equal(extra, '13');
  assert.equal(isNextCount(twenty.sequence, 0, extra), false);
  assert.match(twenty.instruction, /sixteen, seventeen, eighteen, nineteen, twenty/i);
  assert.match(twenty.success, /twenty/i);
  assert.match(twenty.instruction, /zap/i);
});


test('the crossing speaks to a child who cannot read', () => {
  // Every line a child hears is a real sentence, not a label.
  for (const key of ['instruction', 'hint', 'success', 'wrong']) {
    assert.ok(crossing[key].length > 40, `${key} is a spoken sentence`);
  }
  // The instruction teaches the objective without any reading: count and zap.
  assert.match(crossing.instruction, /one, two, three, four, five/);
  assert.match(crossing.instruction, /zap/i);
  assert.match(crossing.success, /one, two, three, four, five/i);
  assert.match(crossing.wrong, /not the next number/i);
  // Stones show their number as a glyph, so the face says what the voice says.
  for (const stone of crossing.choices) {
    assert.equal(stone.glyph.kind, 'number');
    assert.equal(stone.glyph.text, stone.id);
    assert.equal(countWord(stone.id), NUMBER_WORDS[Number(stone.id)], 'tap says its own number');
  }
  assert.equal(numberGlyph('4').text, '4');
});
