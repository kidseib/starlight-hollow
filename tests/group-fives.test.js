import test from 'node:test';
import assert from 'node:assert/strict';

import {
  NUMBER_WORDS, HIGHEST_BAKED, GROUP_OF_FIVE, groupOrder, groupStep, groupIsNext,
  groupComplete, groupDistractor, countWord,
} from '../src/game/numbers.js';
import {
  puzzleFor, puzzlesInZone, dimmedChoices, successLine, wrongLine, puzzleSkill,
  PUZZLE_KINDS,
} from '../src/game/worldPuzzles.js';
import { lineForText } from '../src/dialogue.js';

const fives = puzzleFor('falls-fives');

test('the number words reach twenty, so 5, 10 and 15 are all spoken', () => {
  assert.equal(NUMBER_WORDS.length, 21);
  assert.equal(HIGHEST_BAKED, 20);
  assert.equal(countWord('10'), 'ten');
  assert.equal(countWord('15'), 'fifteen');
  assert.equal(countWord('16'), 'sixteen');
  assert.equal(countWord('20'), 'twenty');
  assert.equal(countWord('21'), null, 'no clip is baked for twenty-one');
});

test('the group-of-five sequence is exact: 5, 10, 15', () => {
  assert.deepEqual(GROUP_OF_FIVE, ['5', '10', '15']);
  assert.deepEqual(groupOrder(), GROUP_OF_FIVE);
  for (const [i, id] of GROUP_OF_FIVE.entries()) {
    assert.equal(Number(id), (i + 1) * 5, `${id} is not the next multiple of five`);
    assert.ok(countWord(id), `no baked word for ${id}`);
  }
  const distractor = groupDistractor(GROUP_OF_FIVE);
  assert.notEqual(Number(distractor) % 5, 0, 'a distractor that is a multiple of five would teach a false step');
  assert.equal(GROUP_OF_FIVE.includes(distractor), false);
});

test('the Crate Ferry is a real group-of-five station in the falls', () => {
  assert.ok(fives, 'the falls need a group-of-five station');
  assert.equal(fives.kind, 'groups');
  assert.equal(fives.zone, 'falls');
  assert.equal(fives.mechanism, 'crate-ferry');
  assert.equal(fives.subject, 'numbers');
  assert.deepEqual(fives.sequence, GROUP_OF_FIVE);
  assert.equal(fives.answer, '5');
  assert.ok(puzzlesInZone('falls').length >= 4, 'the falls holds more than the old three stations');
  const ids = fives.choices.map((c) => c.id);
  for (const id of fives.sequence) assert.ok(ids.includes(id), `no stone for ${id}`);
  const extra = ids.filter((id) => !fives.sequence.includes(id));
  assert.equal(extra.length, 1, 'exactly one distractor');
  assert.equal(extra[0], groupDistractor(GROUP_OF_FIVE));
  for (const choice of fives.choices) {
    assert.equal(choice.glyph.kind, 'number', `${choice.id} has no number face`);
    assert.ok(Number.isFinite(choice.at.x) && Number.isFinite(choice.at.z), `${choice.id} has no place`);
  }
  for (const field of ['instruction', 'hint', 'success', 'wrong']) {
    assert.ok(fives[field].length > 40, `${field} is too thin to teach`);
  }
  assert.match(fives.instruction, /five, ten, fifteen/);
  assert.match(fives.success, /fifteen/);
  assert.match(fives.wrong, /five/i);
  assert.match(successLine(fives), /fifteen/i);
  assert.match(wrongLine(fives), /five/i);
  assert.equal(puzzleSkill(fives), 'counting in groups of five');
  assert.ok(PUZZLE_KINDS.includes('groups'));
  for (const field of ['instruction', 'hint', 'success', 'wrong']) {
    assert.ok(lineForText(fives[field]), `${field} has no baked line`);
  }
});

test('the ferry only accepts the next group and never gives progress back', () => {
  for (let progress = 0; progress < fives.sequence.length; progress += 1) {
    const next = groupStep(fives.sequence, progress);
    for (const choice of fives.choices) {
      const advanced = groupIsNext(fives.sequence, progress, choice.id) ? progress + 1 : progress;
      assert.ok(advanced >= progress, 'progress went backwards');
      if (choice.id === next) assert.equal(advanced, progress + 1, `${choice.id} did not advance`);
      else assert.equal(advanced, progress, `${choice.id} advanced a step it should not`);
    }
  }
  assert.equal(groupComplete(fives.sequence, 0), false);
  assert.equal(groupComplete(fives.sequence, 3), true);
});

test('narrowing never dims a multiple of five still needed', () => {
  assert.deepEqual(dimmedChoices(fives, 12, 'gentle', 0), [groupDistractor(GROUP_OF_FIVE)]);
  for (let progress = 0; progress <= fives.sequence.length; progress += 1) {
    const dim = dimmedChoices(fives, 12, 'gentle', progress);
    for (const id of fives.sequence.slice(progress)) {
      assert.equal(dim.includes(id), false, `${id} was dimmed while still needed`);
    }
  }
});
