import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import {
  STORY_ROUNDS, LIBRARY_ROUNDS, SIGHT_WORDS, firstLibraryChoices,
  libraryRound, libraryComplete, libraryAnswer,
} from '../src/game/lesson.js';
import { WORLD_PUZZLES, dimmedChoices, puzzlesInZone } from '../src/game/worldPuzzles.js';
import { ZONE_BY_ID } from '../src/content.js';
import { lineForText } from '../src/dialogue.js';

const read = (path) => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const library = WORLD_PUZZLES.find((p) => p.id === 'words-library');
const ids = (round) => round.choices.map((c) => c.id);
const answerOf = (round) => round.choices.find((c) => c.id === round.answer);

// Every grapheme the curriculum names in sets 4–7. The first tree teaches four
// of them; the Library must finish the rest without repeating a page.
const GRAPHEMES = ['h', 'll', 'x', 'sh', 'e', 'u', 'r', 'b', 'f', 'l', 'ck', 'ss', 'ff', 'j', 'v', 'w', 'y', 'z', 'ch', 'th', 'ng'];
const SOUND = {
  h: 'huh', ll: 'lll', x: 'ks', sh: 'shh', e: 'eh', u: 'uh', r: 'rrr', b: 'buh',
  f: 'fff', l: 'lll', ck: 'kuh', ss: 'sss', ff: 'fff', j: 'juh', v: 'vvv',
  w: 'wuh', y: 'yuh', z: 'zzz', ch: 'chuh', th: 'thh', ng: 'ngg',
};
const SIGHT = ['the', 'and', 'I', 'to', 'go', 'see', 'my', 'you'];

// The first Library playtest had two creatures sitting inside the aim cone of
// the front stones: aiming at e or a scanned a Song Puff or grump instead. The
// stones are the interaction, so no creature may own that cone from the front
// approach (local camera at -38,13; the same 24 m creature range as the game).
test('no words creature steals the Library aim from its front approach', () => {
  const words = ZONE_BY_ID.words;
  const origin = words.origin;
  const cam = { x: -38, z: 13 };
  const stones = library.choices.map((choice) => ({ x: choice.at.x, z: choice.at.z }));
  const angle = (a, b) => Math.acos(Math.max(-1, Math.min(1, (a.x * b.x + a.z * b.z) / (Math.hypot(a.x, a.z) * Math.hypot(b.x, b.z)))));
  for (const creature of words.creatures) {
    const c = { x: creature.x - cam.x, z: creature.z - cam.z };
    if (Math.hypot(c.x, c.z) > 24) continue;
    for (const stone of stones) {
      const s = { x: stone.x - cam.x, z: stone.z - cam.z };
      assert.ok(angle(s, c) >= 0.26, `${creature.species ?? creature.kind} at ${creature.x},${creature.z} blocks a Library stone`);
    }
  }
  assert.equal(origin.x, 1680);
});

test('the Library is twenty-seven pages in three nine-page books, and the tree stays nine', () => {
  assert.equal(LIBRARY_ROUNDS.length, 27);
  assert.equal(STORY_ROUNDS.length, 9);
  assert.deepEqual(LIBRARY_ROUNDS.map((r) => r.book).reduce((counts, book) => {
    counts[book] = (counts[book] ?? 0) + 1;
    return counts;
  }, {}), { 1: 9, 2: 9, 3: 9 });
  assert.equal(new Set(LIBRARY_ROUNDS.map((r) => r.id)).size, 27, 'every page id is unique');
  assert.equal(new Set([...STORY_ROUNDS, ...LIBRARY_ROUNDS].map((r) => r.id)).size, 36, 'the two banks never share a page id');
});

test('sets 4–7 are covered exactly once across the tree and the Library', () => {
  const taught = [...STORY_ROUNDS, ...LIBRARY_ROUNDS]
    .filter((round) => round.subject === 'letters')
    .map((round) => round.answer);
  assert.deepEqual([...taught].sort(), [...GRAPHEMES].sort(), 'all 21 graphemes and no invented ones');
  assert.equal(new Set(taught).size, 21, 'no grapheme is taught twice');
});

test('every sound page speaks the true phoneme and four different sounds', () => {
  for (const round of [...STORY_ROUNDS, ...LIBRARY_ROUNDS].filter((r) => r.subject === 'letters')) {
    assert.equal(round.choices.length, 4, `${round.id} has four stones`);
    assert.equal(new Set(ids(round)).size, 4, `${round.id} stone ids are distinct`);
    assert.equal(answerOf(round)?.say, SOUND[round.answer], `${round.id} answer says its sound`);
    assert.equal(new Set(round.choices.map((c) => c.say)).size, 4,
      `${round.id} must not offer two stones that sound the same`);
    assert.ok(round.line.toLowerCase().includes(SOUND[round.answer]),
      `${round.id} asks for the sound it teaches`);
    // A letter's name is not its sound. Success lines should never put a bare
    // letter in front of the child, because Kokoro would read its name.
    assert.doesNotMatch(round.success, /\b[B-HJ-Z]\b/, `${round.id} names a sound, not a letter`);
    assert.doesNotMatch(round.success, /\b[a-z]\s+and\s+[a-z]\b/i, `${round.id} does not spell the sound out`);
  }
});

test('all eight sight words have a page, and every page is a whole spoken word', () => {
  const pageWords = [...STORY_ROUNDS, ...LIBRARY_ROUNDS]
    .filter((round) => round.subject === 'words')
    .map((round) => round.answer);
  assert.deepEqual(SIGHT_WORDS, SIGHT);
  assert.deepEqual(pageWords.sort(), SIGHT.slice().sort(), 'each sight word is asked once');
  for (const round of [...STORY_ROUNDS, ...LIBRARY_ROUNDS].filter((r) => r.subject === 'words')) {
    assert.equal(round.choices.length, 4, `${round.id} has four printed words`);
    assert.equal(new Set(ids(round)).size, 4, `${round.id} words are distinct`);
    assert.equal(answerOf(round)?.say, round.answer, `${round.id} speaks the whole word`);
    assert.ok(round.page.picture === 'book', `${round.id} uses the storybook page`);
  }
});

test('the four Library number pages are correct, within twenty and fraction-free', () => {
  const numbers = LIBRARY_ROUNDS.filter((round) => round.subject === 'numbers');
  assert.equal(numbers.length, 4);
  for (const round of numbers) {
    assert.doesNotMatch(`${round.line} ${round.success}`, /[½¼¾]|fraction|\d\/\d/);
    if (round.page.kind === 'bond') {
      assert.equal(round.page.have + Number(round.answer), round.page.total, round.id);
      assert.ok(round.page.have > 0 && round.page.have < 20, round.id);
    } else {
      assert.equal(round.page.kind, 'place', round.id);
      assert.equal(round.page.tens * 10 + round.page.ones, Number(round.answer), round.id);
      assert.equal(round.page.tens, 1, 'one bundle of ten, never a second bundle the painter cannot show');
      assert.ok(round.page.ones > 0 && round.page.ones < 10, round.id);
    }
    assert.ok(Number(round.answer) <= 20, round.id);
    assert.ok(answerOf(round)?.say, `${round.id} answer speaks its number`);
  }
});

test('the Library owns its page answers when narrowing, not the first tree’s', () => {
  for (let progress = 0; progress < LIBRARY_ROUNDS.length; progress += 1) {
    const dim = dimmedChoices(library, 8, 'gentle', progress);
    assert.equal(dim.includes(libraryAnswer(progress)), false,
      `Library page ${progress} keeps its own answer tappable`);
    assert.ok(dim.every((id) => LIBRARY_ROUNDS[progress].choices.some((choice) => choice.id === id)),
      `Library page ${progress} only dims current stones`);
  }
  // Regression: answer 0 of the first tree is h; answer 0 of the Library is e.
  // A shared storyAnswer() would consider h needed and dim e on the first page.
  assert.notEqual(STORY_ROUNDS[0].answer, LIBRARY_ROUNDS[0].answer);
  assert.equal(dimmedChoices(library, 8, 'gentle', 0).includes('e'), false);
});

test('the Library is a real fifth puzzle in the glade, clear of signs and secrets', () => {
  assert.ok(library, 'words-library is registered');
  assert.equal(library.zone, 'words');
  assert.equal(library.kind, 'lesson');
  assert.equal(library.icon, '📚');
  assert.equal(library.library, true);
  assert.equal(library.rounds.length, 27);
  assert.equal(library.answer, LIBRARY_ROUNDS[0].answer);
  assert.equal(puzzlesInZone('words').length, 5);
  assert.equal(puzzlesInZone('words').filter((p) => p.kind === 'lesson').length, 2);
  assert.deepEqual(firstLibraryChoices().map((c) => c.id), ids(LIBRARY_ROUNDS[0]));
  assert.deepEqual(library.choices.map((c) => [c.at.x, c.at.z]), [
    [-35.2, 8.8], [-34.8, 10.9], [-34.8, 13.1], [-35.2, 15.2],
  ]);
  assert.ok(Math.hypot(library.at.x, library.at.z) < 58 - 6);
  for (const choice of library.choices) {
    assert.ok(Math.hypot(choice.at.x, choice.at.z) < 58 - 4);
    assert.ok(Math.hypot(choice.at.x - library.at.x, choice.at.z - library.at.z) < 12);
  }
  const travel = `Follow Pip to ${library.title}. ${library.travel ?? library.instruction}`;
  assert.equal((travel.match(/Follow Pip/g) ?? []).length, 1);
  assert.equal((travel.match(/Storykeeper's Library/g) ?? []).length, 1);
  assert.match(travel, /Three little books are waiting inside\.$/);
});

test('every Library question, success and tap resolves to a baked spoken line', () => {
  for (const round of LIBRARY_ROUNDS) {
    assert.ok(lineForText(round.line), `no line for ${round.id} question`);
    assert.ok(lineForText(round.success), `no line for ${round.id} success`);
    for (const choice of round.choices) {
      assert.ok(lineForText(choice.say), `no line for ${round.id}/${choice.id} tap`);
    }
  }
  for (const word of SIGHT_WORDS) assert.ok(lineForText(word), `no line for sight word ${word}`);
});

test('Library progress is monotonic and the final page is the only completion', () => {
  assert.equal(libraryRound(0).id, LIBRARY_ROUNDS[0].id);
  assert.equal(libraryRound(26).id, LIBRARY_ROUNDS[26].id);
  assert.equal(libraryRound(27).id, LIBRARY_ROUNDS[26].id, 'clamped, not undefined');
  assert.equal(libraryRound(-3).id, LIBRARY_ROUNDS[0].id);
  assert.equal(libraryAnswer(0), 'e');
  assert.equal(libraryAnswer(26), '17');
  assert.equal(libraryAnswer(27), null);
  assert.equal(libraryComplete(26), false);
  assert.equal(libraryComplete(27), true);
});

test('the story art fills nine lanterns across any page count and paints all 27 pages', () => {
  const art = read('src/world/puzzleArt.js');
  for (const marker of [
    'const last = Math.max(0, (def.rounds?.length ?? 1) - 1);',
    'const total = Math.max(1, def.rounds?.length ?? 1);',
    'Math.ceil((answered / total) * 9)',
    'if (def.library)',
    'def.coverColour',
    'def.ribbonColour',
    'def.lampTint',
  ]) {
    assert.ok(art.includes(marker), `story art missing: ${marker}`);
  }
  // The three books end on real sentences, not silent page turns.
  assert.match(LIBRARY_ROUNDS[8].success, /Book one is finished/);
  assert.match(LIBRARY_ROUNDS[17].success, /Book two is finished/);
  assert.match(LIBRARY_ROUNDS[26].success, /Seventeen pebbles/);
  assert.match(library.success, /Every book is open/);
});
