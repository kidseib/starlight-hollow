import test from 'node:test';
import assert from 'node:assert/strict';

import {
  SKIP_BY_TWOS, skipOrder, skipStep, skipIsNext, skipComplete, skipDistractor,
  countWord, HIGHEST_BAKED,
} from '../src/game/numbers.js';
import {
  puzzleFor, puzzlesInZone, dimmedChoices, successLine, wrongLine, puzzleSkill,
  PUZZLE_KINDS,
} from '../src/game/worldPuzzles.js';
import { lineForText } from '../src/dialogue.js';

const skip = puzzleFor('falls-spouts');

test('skip counting by twos is exact: 2, 4, 6, 8, 10', () => {
  assert.deepEqual(SKIP_BY_TWOS, ['2', '4', '6', '8', '10']);
  assert.deepEqual(skipOrder(), SKIP_BY_TWOS);
  assert.deepEqual(skipOrder(2, 3), ['2', '4', '6']);
  for (const [i, id] of SKIP_BY_TWOS.entries()) {
    assert.equal(Number(id), (i + 1) * 2, `${id} is not the next multiple of two`);
    assert.equal(Number(id) <= HIGHEST_BAKED, true, `${id} has no baked number word`);
    assert.ok(countWord(id), `no word for ${id}`);
  }
  const distractor = skipDistractor(SKIP_BY_TWOS);
  assert.equal(Number(distractor) % 2, 1, 'a distractor that is a multiple of two would teach a false step');
  assert.equal(SKIP_BY_TWOS.includes(distractor), false);
});

test('the Twin Spouts is a real skip-counting station in the falls', () => {
  assert.ok(skip, 'the falls need a skip-counting station');
  assert.equal(skip.kind, 'skip');
  assert.equal(skip.zone, 'falls');
  assert.equal(skip.mechanism, 'spout-ladder');
  assert.equal(skip.subject, 'numbers');
  assert.deepEqual(skip.sequence, SKIP_BY_TWOS);
  assert.equal(skip.answer, '2');
  assert.ok(puzzlesInZone('falls').length >= 3, 'the falls holds more than the old two stations');
  assert.equal(skip.sequence.includes(skipDistractor(SKIP_BY_TWOS)), false);
  const ids = skip.choices.map((c) => c.id);
  for (const id of skip.sequence) assert.ok(ids.includes(id), `no stone for ${id}`);
  const extra = ids.filter((id) => !skip.sequence.includes(id));
  assert.equal(extra.length, 1, 'exactly one distractor');
  assert.equal(extra[0], skipDistractor(SKIP_BY_TWOS));
  for (const choice of skip.choices) {
    assert.equal(choice.glyph.kind, 'number', `${choice.id} has no number face`);
    assert.ok(Number.isFinite(choice.at.x) && Number.isFinite(choice.at.z), `${choice.id} has no place`);
  }
  for (const field of ['instruction', 'hint', 'success', 'wrong']) {
    assert.ok(skip[field].length > 40, `${field} is too thin to teach`);
  }
  assert.match(skip.instruction, /two, four, six, eight, ten/);
  assert.match(skip.hint, /two/);
  assert.match(successLine(skip), /ten/i);
  assert.match(wrongLine(skip), /two/i);
  assert.equal(puzzleSkill(skip), 'counting by twos');
  assert.ok(PUZZLE_KINDS.includes('skip'));
  for (const field of ['instruction', 'hint', 'success', 'wrong']) {
    assert.ok(lineForText(skip[field]), `${field} has no baked line`);
  }
});

test('the spouts take only the next multiple of two and never go back', () => {
  for (let progress = 0; progress < skip.sequence.length; progress += 1) {
    const next = skipStep(skip.sequence, progress);
    for (const choice of skip.choices) {
      const advanced = skipIsNext(skip.sequence, progress, choice.id) ? progress + 1 : progress;
      assert.ok(advanced >= progress, 'progress went backwards');
      if (choice.id === next) assert.equal(advanced, progress + 1, `${choice.id} did not advance`);
      else assert.equal(advanced, progress, `${choice.id} advanced a step it should not`);
    }
  }
  assert.equal(skipComplete(skip.sequence, 0), false);
  assert.equal(skipComplete(skip.sequence, 5), true);
});

test('narrowing never dims a multiple of two still needed', () => {
  assert.deepEqual(dimmedChoices(skip, 12, 'gentle', 0), [skipDistractor(SKIP_BY_TWOS)]);
  for (let progress = 0; progress <= skip.sequence.length; progress += 1) {
    const dim = dimmedChoices(skip, 12, 'gentle', progress);
    for (const id of skip.sequence.slice(progress)) {
      assert.equal(dim.includes(id), false, `${id} was dimmed while still needed`);
    }
  }
});
