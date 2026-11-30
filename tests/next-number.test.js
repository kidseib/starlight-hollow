import test from 'node:test';
import assert from 'node:assert/strict';

import {
  PUZZLE_KINDS, puzzleFor, puzzlesInZone, puzzleSkill,
  isSequenceCorrect, patternComplete, dimmedChoices,
} from '../src/game/worldPuzzles.js';
import { countWord, countingRange } from '../src/game/numbers.js';
import { numberDots } from '../src/world/textures.js';

const cairn = puzzleFor('falls-cairn');

test('the cairn asks for the number after the one it says, all the way to twenty', () => {
  assert.ok(cairn, 'the falls has a counting cairn');
  assert.equal(cairn.kind, 'next');
  assert.ok(PUZZLE_KINDS.includes('next'), 'the next-number gate is a kind of its own');
  assert.equal(cairn.zone, 'falls');
  assert.equal(cairn.subject, 'numbers');
  assert.equal(cairn.mechanism, 'number-cairn');
  assert.equal(puzzleSkill(cairn), 'counting on to the next number');

  // Five questions, each exactly one more than the last, ending on twenty.
  assert.deepEqual(cairn.sequence, countingRange(16, 5));
  assert.equal(cairn.sequence.length, cairn.rounds.length);
  for (const [i, round] of cairn.rounds.entries()) {
    assert.equal(round.next, Number(cairn.sequence[i]));
    assert.equal(round.from + 1, round.next, 'every round is one step up');
  }
  assert.equal(cairn.rounds[0].from, 15);
  assert.equal(cairn.rounds.at(-1).next, 20);

  // Each spoken prompt names the number the child counts up from, as a question.
  for (const round of cairn.rounds) {
    assert.match(round.line, /\?$/, 'the prompt is a question');
    assert.ok(
      round.line.toLowerCase().startsWith(countWord(String(round.from))),
      `the prompt says ${countWord(String(round.from))}`,
    );
  }
});

test('every stone can say its own number, and the decoy is never a step', () => {
  const ids = cairn.choices.map((choice) => choice.id);
  assert.equal(new Set(ids).size, ids.length, 'no duplicate stones');
  // Nothing is read: every numeral has a baked word, including the decoy.
  for (const id of ids) {
    assert.ok(countWord(id), `${id} has a spoken number`);
  }
  for (const choice of cairn.choices) {
    assert.equal(choice.glyph.kind, 'number', 'the stones show numerals');
    assert.equal(choice.glyph.text, choice.id);
  }

  assert.equal(cairn.answer, '16');
  assert.ok(ids.includes(cairn.answer), 'the answer is a real stone');
  const extras = ids.filter((id) => !cairn.sequence.includes(id));
  assert.deepEqual(extras, ['14'], 'one decoy, and only one');
  assert.ok(!cairn.rounds.some((r) => r.next === 14 || r.from === 14), 'the decoy is never asked for');
});

test('the stair only accepts the exact next number, and never moves backwards', () => {
  let progress = 0;
  for (const bad of ['14', '18', '20', '19']) {
    assert.equal(isSequenceCorrect(cairn, progress, bad), false, `${bad} is not the first step`);
  }
  for (const id of cairn.sequence) {
    assert.equal(isSequenceCorrect(cairn, progress, id), true, `${id} is the next step`);
    progress += 1;
    assert.equal(isSequenceCorrect(cairn, progress, id), false, `${id} cannot be entered twice`);
  }
  assert.equal(progress, 5);
  assert.equal(patternComplete(cairn, progress), true);

  // Narrowing never takes away a stone the remaining rounds still need.
  for (let p = 0; p <= 5; p += 1) {
    for (let misses = 0; misses < 20; misses += 1) {
      const dim = dimmedChoices(cairn, misses, 'normal', p);
      for (const needed of cairn.sequence.slice(p)) {
        assert.equal(dim.includes(needed), false, 'a needed stone never dims');
      }
    }
  }
});

test('the cairn is a place on the falls with a reward worth walking to', () => {
  assert.ok(puzzlesInZone('falls').includes(cairn));
  const at = cairn.at;
  assert.ok(Math.hypot(at.x, at.z) < 58 - 8, 'inside the island, away from the rim');
  for (const choice of cairn.choices) {
    assert.ok(Math.hypot(choice.at.x - at.x, choice.at.z - at.z) < 11,
      `${choice.id} stands within a few steps of the cairn`);
  }
  assert.ok(cairn.success.toLowerCase().includes('twenty'), 'the reward names the whole count');
  assert.ok(cairn.success.toLowerCase().includes('stair'), 'the cairn really changes shape');

  // The falls' plateau ends east of x = 40 and the ground drops away. A stone
  // past that edge sinks below the crest; twenty once hid behind nineteen.
  for (const choice of cairn.choices) {
    assert.ok(choice.at.x < 40, `${choice.id} stands on the flat shelf, not the cliff`);
    assert.ok(choice.at.z > -26, `${choice.id} stays on the shelf`);
    assert.ok(Math.hypot(choice.at.x - at.x, choice.at.z - at.z) <= 7,
      `${choice.id} rings the cairn closely enough to read together`);
  }
  const zs = cairn.choices.map((c) => c.at.z);
  assert.ok(Math.max(...zs) - Math.min(...zs) <= 10, 'the fan fits one view');
});

test('a teen numeral never carries single-digit counting dots', () => {
  // A pad's dots are a counting aid, not decoration. Nine dots under "16"
  // would tell a child the number is nine.
  assert.equal(numberDots('16'), 0);
  assert.equal(numberDots('20'), 0);
  assert.equal(numberDots('14'), 0);
  assert.equal(numberDots('7'), 7);
  assert.equal(numberDots('1'), 1);
  assert.equal(numberDots('0'), 0);
  for (const choice of cairn.choices) assert.equal(numberDots(choice.glyph.text), 0);
});
