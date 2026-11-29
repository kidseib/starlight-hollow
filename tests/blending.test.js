import test from 'node:test';
import assert from 'node:assert/strict';

import {
  PHONEMES, CVC_WORDS, phonemeById, phonemeSay, wordById, soundsOf,
  blendStep, blendIsNext, blendComplete, distractorFor, spellWord,
} from '../src/game/phonics.js';
import {
  puzzleFor, dimmedChoices, successLine, wrongLine, puzzleSkill, PUZZLE_KINDS,
} from '../src/game/worldPuzzles.js';
import { lineForText } from '../src/dialogue.js';

const ARCH = 'grove-sounds';
const arch = puzzleFor(ARCH);

test('the phoneme pack has all 44 sounds, each with an id and a spoken spelling', () => {
  assert.equal(PHONEMES.length, 44, 'the pack must stay at 44 sounds');
  const ids = new Set(PHONEMES.map((sound) => sound.id));
  assert.equal(ids.size, 44, 'two sounds share an id');
  for (const sound of PHONEMES) {
    assert.ok(sound.letter.length >= 1, `${sound.id} has no letter`);
    assert.ok(sound.say.length >= 2, `${sound.id} has no spoken spelling`);
    assert.equal(sound.say.trim(), sound.say, `${sound.id} has stray whitespace`);
  }
  for (const id of 's a t p i n m d g o c k e u r h b f l j v w x y z'.split(' ')) {
    assert.equal(ids.has(id), true, `missing the sound /${id}/`);
  }
  for (const id of ['qu', 'ch', 'sh', 'th', 'ng', 'ai', 'ee', 'igh', 'oa', 'oo', 'ar', 'or', 'ur', 'ow', 'oi', 'ear', 'air', 'er']) {
    assert.equal(ids.has(id), true, `missing the sound /${id}/`);
  }
});

test('every sound and every word is registered in the voice script', () => {
  // The gate that matters: a sound the arch can ask for must resolve to a real
  // line, whether or not the library has been baked on this machine.
  for (const sound of PHONEMES) {
    assert.ok(lineForText(sound.say), `/${sound.id}/ is spoken as "${sound.say}" but has no line`);
  }
  for (const word of CVC_WORDS) {
    assert.ok(lineForText(word.word), `the word "${word.word}" has no line`);
  }
});

test('the word bank is three known sounds that say the word', () => {
  assert.ok(CVC_WORDS.length >= 8, 'the bank is too small to be a bank');
  for (const word of CVC_WORDS) {
    assert.equal(word.sounds.length, 3, `${word.id} is not a three-sound word`);
    assert.equal(new Set(word.sounds).size, 3, `${word.id} repeats a sound`);
    for (const id of word.sounds) {
      assert.ok(phonemeById(id), `${word.id} uses unknown sound ${id}`);
    }
    const letters = word.sounds.map((id) => phonemeById(id).letter).join('');
    assert.equal(letters.length, 3, `${word.id} does not spell three letters`);
    assert.equal(spellWord(word.id), word.word.toUpperCase(), `${word.id} paints a different word`);
  }
  assert.equal(wordById('nope'), null);
});

test('blending only advances, and a wrong sound never takes progress back', () => {
  assert.deepEqual(soundsOf('sun'), ['s', 'u', 'n']);
  assert.equal(blendStep('sun', 0), 's');
  assert.equal(blendStep('sun', 2), 'n');
  assert.equal(blendStep('sun', 3), null);
  assert.equal(blendIsNext('sun', 0, 's'), true);
  assert.equal(blendIsNext('sun', 0, 'u'), false);
  assert.equal(blendIsNext('sun', 1, 'u'), true);
  assert.equal(blendComplete('sun', 2), false);
  assert.equal(blendComplete('sun', 3), true);
  assert.equal(blendComplete('sun', 9), true);
  assert.equal(blendStep('nope', 0), null);
  for (const word of CVC_WORDS) {
    const extra = distractorFor(word.id);
    assert.ok(phonemeById(extra), `${word.id} got an unknown distractor`);
    assert.equal(word.sounds.includes(extra), false, `${word.id} distractor ${extra} is in the word`);
  }
});

test('the Sound Arch is a real gate, not a question', () => {
  assert.ok(arch, 'the blending arch is missing from the world');
  assert.equal(arch.kind, 'blend');
  assert.ok(PUZZLE_KINDS.includes('blend'));
  assert.equal(puzzleSkill(arch), 'blending sounds into a word');
  assert.equal(arch.zone, 'grove');
  assert.deepEqual(arch.sequence, soundsOf(arch.word), 'the sockets do not match the word');
  const ids = arch.choices.map((c) => c.id);
  for (const id of arch.sequence) assert.ok(ids.includes(id), `no stone for /${id}/`);
  const extra = ids.filter((id) => !arch.sequence.includes(id));
  assert.equal(extra.length, 1, 'the arch should offer exactly one non-word sound');
  assert.equal(arch.sequence.includes(arch.answer), true, 'the answer must be the first sound');
  assert.ok(arch.shelf && arch.shelf.r > 0, 'the arch lifts nothing');
  for (const field of ['instruction', 'hint', 'success', 'wrong']) {
    assert.ok(arch[field].length > 40, `${field} is too thin to teach`);
  }
  assert.match(arch.instruction, /sss/);
  assert.match(successLine(arch), /sun/i);
  assert.match(wrongLine(arch), /sss/);
});

test('narrowing never lies down a stone the child still needs', () => {
  for (let progress = 0; progress <= 3; progress += 1) {
    const dim = dimmedChoices(arch, 12, 'gentle', progress);
    for (const id of arch.sequence.slice(progress)) {
      assert.equal(dim.includes(id), false, `/${id}/ was dimmed while still needed`);
    }
  }
  assert.ok(dimmedChoices(arch, 12, 'gentle', 0).includes('p'));
});
