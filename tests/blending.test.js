import test from 'node:test';
import assert from 'node:assert/strict';

import {
  PHONEMES, CVC_WORDS, BLEND_WORDS, DIGRAPH_WORDS, phonemeById, phonemeSay,
  phonemeGlyph, wordById, soundsOf,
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

test('the digraph word keeps three sounds and four letters', () => {
  assert.equal(DIGRAPH_WORDS.length, 1);
  const fish = DIGRAPH_WORDS[0];
  assert.equal(fish.sounds.length, 3);
  assert.deepEqual(fish.sounds, ['f', 'i', 'sh']);
  assert.equal(fish.sounds.map((id) => phonemeById(id).letter).join(''), 'FISH');
  assert.equal(spellWord('fish'), 'FISH');
  assert.ok(BLEND_WORDS.includes(fish), 'the digraph word is missing from the bank');
  assert.equal(BLEND_WORDS.length, CVC_WORDS.length + DIGRAPH_WORDS.length);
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

const TREE = 'words-cat';
const tree = puzzleFor(TREE);

test('the Hollow Word Tree is a real second blending gate in a new place', () => {
  assert.ok(tree, 'the words woods need a second blending gate');
  assert.equal(tree.kind, 'blend');
  assert.equal(tree.zone, 'words');
  assert.notEqual(tree.zone, arch.zone, 'a second arch in another clearing is a clone');
  assert.equal(tree.mechanism, 'hollow-tree', 'the tree must not reuse the arch presentation');
  assert.equal(tree.word, 'cat');
  assert.deepEqual(tree.sequence, soundsOf('cat'));
  assert.deepEqual(tree.sequence, ['c', 'a', 't']);
  assert.deepEqual(
    tree.sequence.map(phonemeSay),
    ['kuh', 'ah', 'tuh'],
    'the cat sounds are not the sounds of cat',
  );
  assert.equal(tree.answer, 'c');
  const ids = tree.choices.map((c) => c.id);
  for (const id of tree.sequence) assert.ok(ids.includes(id), `no stone for /${id}/`);
  assert.equal(ids.filter((id) => !tree.sequence.includes(id)).length, 1, 'exactly one distractor');
  for (const choice of tree.choices) {
    assert.equal(choice.glyph.kind, 'word', `${choice.id} has no letter`);
    assert.ok(Number.isFinite(choice.at.x) && Number.isFinite(choice.at.z), `${choice.id} has no place`);
  }
  for (const field of ['instruction', 'hint', 'success', 'wrong']) {
    assert.ok(tree[field].length > 40, `${field} is too thin to teach`);
  }
  assert.match(tree.instruction, /cat/);
  assert.match(tree.instruction, /kuh\.\.\. ah\.\.\. tuh/);
  assert.match(successLine(tree), /cat/i);
  assert.match(wrongLine(tree), /kuh/);
});

test('the tree takes only the next sound and never gives progress back', () => {
  for (let progress = 0; progress < tree.sequence.length; progress += 1) {
    const next = blendStep(tree.word, progress);
    for (const choice of tree.choices) {
      const advanced = blendIsNext(tree.word, progress, choice.id) ? progress + 1 : progress;
      assert.ok(advanced >= progress, 'progress went backwards');
      if (choice.id === next) assert.equal(advanced, progress + 1, `/${choice.id}/ did not advance`);
      else assert.equal(advanced, progress, `/${choice.id}/ advanced a step it should not`);
    }
  }
  assert.equal(blendComplete(tree.word, 0), false);
  assert.equal(blendComplete(tree.word, tree.sequence.length), true);
});

test('the tree narrows like a gate, never like a quiz', () => {
  assert.deepEqual(dimmedChoices(tree, 12, 'gentle', 0), ['p']);
  for (let progress = 0; progress <= tree.sequence.length; progress += 1) {
    const dim = dimmedChoices(tree, 12, 'gentle', progress);
    for (const id of tree.sequence.slice(progress)) {
      assert.equal(dim.includes(id), false, `/${id}/ was dimmed while still needed`);
    }
  }
  assert.equal(puzzleSkill(tree), puzzleSkill(arch), 'both stations teach the same skill');
  assert.ok(PUZZLE_KINDS.includes('blend'));
});

const TIDE = 'cove-tide';
const tide = puzzleFor(TIDE);

test('the Whispering Tide Pool is a third blending gate with a digraph', () => {
  assert.ok(tide, 'the cove needs the third blending word');
  assert.equal(tide.kind, 'blend');
  assert.equal(tide.zone, 'cove');
  assert.notEqual(tide.zone, arch.zone);
  assert.notEqual(tide.zone, tree.zone, 'a third gate in a third place, not a reskin');
  assert.equal(tide.mechanism, 'tide-pool');
  assert.equal(tide.word, 'fish');
  assert.deepEqual(tide.sequence, soundsOf('fish'));
  assert.deepEqual(tide.sequence, ['f', 'i', 'sh']);
  assert.deepEqual(
    tide.sequence.map(phonemeSay),
    ['fff', 'ih', 'shh'],
    'the fish sounds are not the sounds of fish',
  );
  // `sh` is two letters and one sound: the point of the third word.
  assert.equal(phonemeGlyph('sh').text, 'SH');
  assert.equal(spellWord('fish'), 'FISH');
  assert.equal(tide.answer, 'f');
  const ids = tide.choices.map((c) => c.id);
  for (const id of tide.sequence) assert.ok(ids.includes(id), `no stone for /${id}/`);
  const extras = ids.filter((id) => !tide.sequence.includes(id));
  assert.equal(extras.length, 1, 'exactly one distractor');
  for (const id of extras) {
    assert.equal(tide.sequence.includes(id), false, `/${id}/ is both distractor and step`);
    assert.ok(phonemeById(id), `/${id}/ is not a real sound`);
  }
  for (const choice of tide.choices) {
    assert.equal(choice.glyph.kind, 'word', `${choice.id} has no letter`);
    assert.ok(Number.isFinite(choice.at.x) && Number.isFinite(choice.at.z), `${choice.id} has no place`);
    assert.ok(Math.hypot(choice.at.x - tide.at.x, choice.at.z - tide.at.z) < 12, `${choice.id} is out of aim range of the pool`);
  }
  assert.match(tide.instruction, /fish/);
  assert.match(tide.instruction, /fff\.\.\. ih\.\.\. shh/);
  assert.match(tide.hint, /fish/);
  assert.match(successLine(tide), /fish/i);
  assert.match(wrongLine(tide), /fff/);
  assert.equal(puzzleSkill(tide), puzzleSkill(arch), 'all three stations teach blending');
});

test('the tide pool takes only the next sound and keeps its decoy dead', () => {
  for (let progress = 0; progress < tide.sequence.length; progress += 1) {
    const next = blendStep(tide.word, progress);
    for (const choice of tide.choices) {
      const advanced = blendIsNext(tide.word, progress, choice.id) ? progress + 1 : progress;
      assert.ok(advanced >= progress, 'progress went backwards');
      if (choice.id === next) assert.equal(advanced, progress + 1, `/${choice.id}/ did not advance`);
      else assert.equal(advanced, progress, `/${choice.id}/ advanced a step it should not`);
    }
  }
  assert.equal(blendComplete(tide.word, 0), false);
  assert.equal(blendComplete(tide.word, tide.sequence.length), true);
  const decoy = tide.choices.find((c) => !tide.sequence.includes(c.id)).id;
  assert.deepEqual(dimmedChoices(tide, 12, 'gentle', 0), [decoy]);
});
