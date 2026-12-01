/**
 * B-18: the curriculum story.
 *
 * One place, nine pages. Each page asks one thing a five-to-seven-year-old is
 * ready for, and the answer is always a thing in the world rather than a test:
 *
 *   sets 4–7   one grapheme from each phonics set, heard as a sound
 *   sight words the and and, printed as whole words
 *   bonds       10 + ? = 20 and 12 + ? = 20
 *   place value one bundle of ten and four ones
 *
 * Rules only — no DOM, no scene, no save. The story tree's art lives in
 * `src/world/puzzleArt.js`; the aim-and-zap wiring is `Game._answerLesson`.
 * Every question and every success is a whole sentence so a slow tap can never
 * cut one in half.
 */

import { phonemeSay } from './phonics.js';

export const STORY_ROUNDS = [
  {
    id: 'set4-h',
    subject: 'letters',
    line: 'New sound! Which letter says huh? Huh, huh, hen.',
    success: 'Huh! Hen begins with huh. You found it.',
    page: { kind: 'picture', picture: 'ear' },
    answer: 'h',
    choices: [
      { id: 'e', glyph: { kind: 'letter', text: 'e' }, say: 'eh' },
      { id: 'u', glyph: { kind: 'letter', text: 'u' }, say: 'uh' },
      { id: 'h', glyph: { kind: 'letter', text: 'h' }, say: 'huh' },
      { id: 'b', glyph: { kind: 'letter', text: 'b' }, say: 'buh' },
    ],
  },
  {
    id: 'set5-ll',
    subject: 'letters',
    line: 'Which spelling says lll at the end? Bell ends with lll.',
    success: 'Bell ends with lll. Two letters, one lll sound. You found it.',
    page: { kind: 'picture', picture: 'ear' },
    answer: 'll',
    choices: [
      { id: 'ck', glyph: { kind: 'word', text: 'ck' }, say: 'kuh' },
      { id: 'ss', glyph: { kind: 'word', text: 'ss' }, say: 'sss' },
      { id: 'ff', glyph: { kind: 'word', text: 'ff' }, say: 'fff' },
      { id: 'll', glyph: { kind: 'word', text: 'll' }, say: 'lll' },
    ],
  },
  {
    id: 'set6-x',
    subject: 'letters',
    line: 'Which letter says ks? Fox ends with ks.',
    success: 'Fox ends with ks. You found the ks sound.',
    page: { kind: 'picture', picture: 'ear' },
    answer: 'x',
    choices: [
      { id: 'j', glyph: { kind: 'letter', text: 'j' }, say: 'juh' },
      { id: 'v', glyph: { kind: 'letter', text: 'v' }, say: 'vvv' },
      { id: 'x', glyph: { kind: 'letter', text: 'x' }, say: 'ks' },
      { id: 'z', glyph: { kind: 'letter', text: 'z' }, say: 'zzz' },
    ],
  },
  {
    id: 'set7-sh',
    subject: 'letters',
    line: 'Which two letters say shh? Ship starts with shh.',
    success: 'Ship starts with shh. Two letters, one shh sound.',
    page: { kind: 'picture', picture: 'ear' },
    answer: 'sh',
    choices: [
      { id: 'sh', glyph: { kind: 'word', text: 'sh' }, say: 'shh' },
      { id: 'ch', glyph: { kind: 'word', text: 'ch' }, say: 'chuh' },
      { id: 'th', glyph: { kind: 'word', text: 'th' }, say: 'thh' },
      { id: 'ng', glyph: { kind: 'word', text: 'ng' }, say: 'ngg' },
    ],
  },
  {
    id: 'sight-the',
    subject: 'words',
    line: 'A story word! Find the word the.',
    success: 'The! You found the word the.',
    page: { kind: 'picture', picture: 'book' },
    answer: 'the',
    choices: [
      { id: 'the', glyph: { kind: 'word', text: 'the' }, say: 'the' },
      { id: 'and', glyph: { kind: 'word', text: 'and' }, say: 'and' },
      { id: 'you', glyph: { kind: 'word', text: 'you' }, say: 'you' },
      { id: 'see', glyph: { kind: 'word', text: 'see' }, say: 'see' },
    ],
  },
  {
    id: 'sight-and',
    subject: 'words',
    line: 'Another story word! Find the word and.',
    success: 'And! You found the word and.',
    page: { kind: 'picture', picture: 'book' },
    answer: 'and',
    choices: [
      { id: 'and', glyph: { kind: 'word', text: 'and' }, say: 'and' },
      { id: 'the', glyph: { kind: 'word', text: 'the' }, say: 'the' },
      { id: 'my', glyph: { kind: 'word', text: 'my' }, say: 'my' },
      { id: 'go', glyph: { kind: 'word', text: 'go' }, say: 'go' },
    ],
  },
  {
    id: 'bond-ten',
    subject: 'numbers',
    line: 'Ten fireflies are glowing. How many more fireflies make twenty?',
    success: 'Ten and ten make twenty. The whole frame is glowing!',
    page: { kind: 'bond', have: 10, total: 20 },
    answer: '10',
    choices: [
      { id: '5', glyph: { kind: 'number', text: '5' }, say: 'five' },
      { id: '10', glyph: { kind: 'number', text: '10' }, say: 'ten' },
      { id: '15', glyph: { kind: 'number', text: '15' }, say: 'fifteen' },
      { id: '20', glyph: { kind: 'number', text: '20' }, say: 'twenty' },
    ],
  },
  {
    id: 'bond-twelve',
    subject: 'numbers',
    line: 'Twelve fireflies are glowing. How many more make twenty?',
    success: 'Twelve and eight make twenty. Every firefly is home!',
    page: { kind: 'bond', have: 12, total: 20 },
    answer: '8',
    choices: [
      { id: '2', glyph: { kind: 'number', text: '2' }, say: 'two' },
      { id: '6', glyph: { kind: 'number', text: '6' }, say: 'six' },
      { id: '8', glyph: { kind: 'number', text: '8' }, say: 'eight' },
      { id: '10', glyph: { kind: 'number', text: '10' }, say: 'ten' },
    ],
  },
  {
    id: 'place-fourteen',
    subject: 'numbers',
    line: 'One bundle of ten pebbles, and four more pebbles. How many pebbles altogether?',
    success: 'One bundle of ten and four more makes fourteen. Fourteen pebbles!',
    page: { kind: 'place', tens: 1, ones: 4 },
    answer: '14',
    choices: [
      { id: '4', glyph: { kind: 'number', text: '4' }, say: 'four' },
      { id: '10', glyph: { kind: 'number', text: '10' }, say: 'ten' },
      { id: '14', glyph: { kind: 'number', text: '14' }, say: 'fourteen' },
      { id: '20', glyph: { kind: 'number', text: '20' }, say: 'twenty' },
    ],
  },
];

/**
 * B-18 breadth: the Library's three little books.
 *
 * The tree in the glade is the first nine pages. The Library is the rest of the
 * curriculum, split into three books a child can stop between:
 *
 *   book one   the remaining set 4 letters, then ck/ss/ff from set 5
 *   book two   the remaining set 6 letters, then ch/th/ng from set 7, plus I
 *   book three to/go/see/my/you, two more bonds to twenty, two more tens
 *
 * Every page is a whole spoken question and a whole spoken success. The choice
 * faces are the same carved letters, sight words and number stones the rest of
 * the glade uses, so no page needs reading to understand its controls.
 *
 * Sound spellings are the ones already baked for the phoneme pack: "eh" for
 * short e, "uh" for short u, "rrr" for r, and so on. The success lines never
 * print a bare letter: a letter's name ("aitch") is not its sound ("huh"), and
 * the child should hear the phoneme, not the alphabet.
 */
const LIBRARY_SOUND_PAGES = [
  { id: 'e', word: 'Egg', sound: 'eh', where: 'begins', slot: 1, distractors: ['a', 'i', 'o'], book: 1,
    line: 'Book one. Egg begins with eh. Which letter says eh?',
    success: 'Eh! Egg begins with eh. You found it.' },
  { id: 'u', word: 'Umbrella', sound: 'uh', where: 'begins', slot: 0, distractors: ['e', 'o', 'a'], book: 1,
    line: 'Umbrella begins with uh. Which letter says uh?',
    success: 'Uh! Umbrella begins with uh. You found it.' },
  { id: 'r', word: 'Rabbit', sound: 'rrr', where: 'begins', slot: 2, distractors: ['l', 'n', 'm'], book: 1,
    line: 'Rabbit begins with rrr. Which letter says rrr?',
    success: 'Rrr! Rabbit begins with rrr. You found it.' },
  { id: 'b', word: 'Bug', sound: 'buh', where: 'begins', slot: 1, distractors: ['d', 'p', 't'], book: 1,
    line: 'Bug begins with buh. Which letter says buh?',
    success: 'Buh! Bug begins with buh. You found it.' },
  { id: 'f', word: 'Fish', sound: 'fff', where: 'begins', slot: 3, distractors: ['v', 's', 'z'], book: 1,
    line: 'Fish begins with fff. Which letter says fff?',
    success: 'Fff! Fish begins with fff. You found it.' },
  { id: 'l', word: 'Leaf', sound: 'lll', where: 'begins', slot: 0, distractors: ['r', 'n', 'm'], book: 1,
    line: 'Leaf begins with lll. Which letter says lll?',
    success: 'Lll! Leaf begins with lll. You found it.' },
  { id: 'ck', word: 'Duck', sound: 'kuh', where: 'ends', slot: 2, distractors: ['sh', 'ch', 'th'], book: 1,
    line: 'Duck ends with kuh. Which two letters say kuh?',
    success: 'Duck ends with kuh. Two letters make one kuh sound. You found it.' },
  { id: 'ss', word: 'Mess', sound: 'sss', where: 'ends', slot: 0, distractors: ['sh', 'th', 'ng'], book: 1,
    line: 'Mess ends with sss. Which two letters say sss?',
    success: 'Mess ends with sss. Two letters make one sss sound. You found it.' },
  { id: 'ff', word: 'Puff', sound: 'fff', where: 'ends', slot: 1, distractors: ['v', 'th', 'sh'], book: 1,
    line: 'Puff ends with fff. Which two letters say fff?',
    success: 'Puff ends with fff. Book one is finished! A new book is opening.' },
  { id: 'j', word: 'Jam', sound: 'juh', where: 'begins', slot: 3, distractors: ['ch', 'z', 's'], book: 2,
    line: 'Book two. Jam begins with juh. Which letter says juh?',
    success: 'Juh! Jam begins with juh. You found it.' },
  { id: 'v', word: 'Van', sound: 'vvv', where: 'begins', slot: 0, distractors: ['f', 'w', 'b'], book: 2,
    line: 'Van begins with vvv. Which letter says vvv?',
    success: 'Vvv! Van begins with vvv. You found it.' },
  { id: 'w', word: 'Web', sound: 'wuh', where: 'begins', slot: 2, distractors: ['r', 'y', 'l'], book: 2,
    line: 'Web begins with wuh. Which letter says wuh?',
    success: 'Wuh! Web begins with wuh. You found it.' },
  { id: 'y', word: 'Yak', sound: 'yuh', where: 'begins', slot: 1, distractors: ['w', 'j', 'l'], book: 2,
    line: 'Yak begins with yuh. Which letter says yuh?',
    success: 'Yuh! Yak begins with yuh. You found it.' },
  { id: 'z', word: 'Zip', sound: 'zzz', where: 'begins', slot: 2, distractors: ['s', 'v', 'j'], book: 2,
    line: 'Zip begins with zzz. Which letter says zzz?',
    success: 'Zzz! Zip begins with zzz. You found it.' },
  { id: 'ch', word: 'Chip', sound: 'chuh', where: 'begins', slot: 0, distractors: ['sh', 'th', 'j'], book: 2,
    line: 'Chip begins with chuh. Which two letters say chuh?',
    success: 'Chuh! Chip begins with chuh. Two letters, one sound.' },
  { id: 'th', word: 'Thin', sound: 'thh', where: 'begins', slot: 1, distractors: ['f', 's', 'sh'], book: 2,
    line: 'Thin begins with thh. Which two letters say thh?',
    success: 'Thh! Thin begins with thh. Two letters, one sound.' },
  { id: 'ng', word: 'Ring', sound: 'ngg', where: 'ends', slot: 3, distractors: ['n', 'm', 'l'], book: 2,
    line: 'Ring ends with ngg. Which two letters say ngg?',
    success: 'Ngg! Ring ends with ngg. Two letters, one sound.' },
];

const LIBRARY_SIGHT_PAGES = [
  { word: 'I', slot: 2, distractors: ['to', 'go', 'see'], book: 2,
    line: 'A story word! Find the word I.',
    success: 'Yes! You found the word I. Book two is finished! One more book is opening.' },
  { word: 'to', slot: 1, distractors: ['I', 'my', 'you'], book: 3,
    line: 'Book three. A story word! Find the word to.',
    success: 'Yes! You found the word to.' },
  { word: 'go', slot: 3, distractors: ['see', 'the', 'and'], book: 3,
    line: 'Another story word! Find the word go.',
    success: 'Yes! You found the word go.' },
  { word: 'see', slot: 0, distractors: ['go', 'my', 'you'], book: 3,
    line: 'Another story word! Find the word see.',
    success: 'Yes! You found the word see.' },
  { word: 'my', slot: 2, distractors: ['to', 'go', 'see'], book: 3,
    line: 'Another story word! Find the word my.',
    success: 'Yes! You found the word my.' },
  { word: 'you', slot: 1, distractors: ['the', 'and', 'my'], book: 3,
    line: 'Another story word! Find the word you.',
    success: 'Yes! You found the word you.' },
];

const LIBRARY_MATH_PAGES = [
  {
    id: 'bond-nine', book: 3, subject: 'numbers',
    line: 'Nine fireflies are glowing. How many more make twenty?',
    success: 'Nine and eleven make twenty. Every firefly is home!',
    page: { kind: 'bond', have: 9, total: 20 },
    answer: '11',
    choices: [
      { id: '1', glyph: { kind: 'number', text: '1' }, say: 'one' },
      { id: '9', glyph: { kind: 'number', text: '9' }, say: 'nine' },
      { id: '11', glyph: { kind: 'number', text: '11' }, say: 'eleven' },
      { id: '19', glyph: { kind: 'number', text: '19' }, say: 'nineteen' },
    ],
  },
  {
    id: 'bond-fifteen', book: 3, subject: 'numbers',
    line: 'Fifteen fireflies are glowing. How many more make twenty?',
    success: 'Fifteen and five make twenty. The whole frame is glowing!',
    page: { kind: 'bond', have: 15, total: 20 },
    answer: '5',
    choices: [
      { id: '5', glyph: { kind: 'number', text: '5' }, say: 'five' },
      { id: '10', glyph: { kind: 'number', text: '10' }, say: 'ten' },
      { id: '15', glyph: { kind: 'number', text: '15' }, say: 'fifteen' },
      { id: '20', glyph: { kind: 'number', text: '20' }, say: 'twenty' },
    ],
  },
  {
    id: 'place-twelve', book: 3, subject: 'numbers',
    line: 'One bundle of ten pebbles, and two more pebbles. How many pebbles altogether?',
    success: 'One bundle of ten and two more makes twelve. Twelve pebbles!',
    page: { kind: 'place', tens: 1, ones: 2 },
    answer: '12',
    choices: [
      { id: '2', glyph: { kind: 'number', text: '2' }, say: 'two' },
      { id: '10', glyph: { kind: 'number', text: '10' }, say: 'ten' },
      { id: '12', glyph: { kind: 'number', text: '12' }, say: 'twelve' },
      { id: '20', glyph: { kind: 'number', text: '20' }, say: 'twenty' },
    ],
  },
  {
    id: 'place-seventeen', book: 3, subject: 'numbers',
    line: 'One bundle of ten pebbles, and seven more pebbles. How many pebbles altogether?',
    success: 'One bundle of ten and seven more makes seventeen. Seventeen pebbles!',
    page: { kind: 'place', tens: 1, ones: 7 },
    answer: '17',
    choices: [
      { id: '7', glyph: { kind: 'number', text: '7' }, say: 'seven' },
      { id: '11', glyph: { kind: 'number', text: '11' }, say: 'eleven' },
      { id: '17', glyph: { kind: 'number', text: '17' }, say: 'seventeen' },
      { id: '20', glyph: { kind: 'number', text: '20' }, say: 'twenty' },
    ],
  },
];

const SOUND_SAY = { ck: 'kuh', ss: 'sss', ff: 'fff' };

function soundGlyph(id) {
  return id.length === 1
    ? { kind: 'letter', text: id }
    : { kind: 'word', text: id };
}

function soundStone(id) {
  return {
    id,
    glyph: soundGlyph(id),
    say: SOUND_SAY[id] ?? phonemeSay(id),
  };
}

function soundRound(page) {
  const ids = [...page.distractors];
  ids.splice(page.slot, 0, page.id);
  return {
    id: `lib-${page.id}`,
    subject: 'letters',
    book: page.book,
    line: page.line,
    success: page.success,
    page: { kind: 'picture', picture: 'ear' },
    answer: page.id,
    choices: ids.map(soundStone),
  };
}

function sightRound(page) {
  const ids = [...page.distractors];
  ids.splice(page.slot, 0, page.word);
  return {
    id: `lib-sight-${page.word.toLowerCase()}`,
    subject: 'words',
    book: page.book,
    line: page.line,
    success: page.success,
    page: { kind: 'picture', picture: 'book' },
    answer: page.word,
    choices: ids.map((word) => ({
      id: word,
      glyph: { kind: 'word', text: word },
      say: word,
    })),
  };
}

/** The Library's twenty-seven pages, in three nine-page books. */
export const LIBRARY_ROUNDS = [
  ...LIBRARY_SOUND_PAGES.map(soundRound),
  ...LIBRARY_SIGHT_PAGES.map(sightRound),
  ...LIBRARY_MATH_PAGES,
];

/** The words the sight-word pages print and speak. Baked in voice-script. */
export const SIGHT_WORDS = ['the', 'and', 'I', 'to', 'go', 'see', 'my', 'you'];

/** A fresh copy for the puzzle's first page. */
export function firstStoryChoices() {
  return STORY_ROUNDS[0].choices.map((choice) => ({ ...choice }));
}

export function storyRound(index) {
  return STORY_ROUNDS[Math.max(0, Math.min(STORY_ROUNDS.length - 1, Math.trunc(Number(index) || 0)))] ?? null;
}

export function storyComplete(progress = 0) {
  return progress >= STORY_ROUNDS.length;
}

/** The answer on the page a child is looking at, never a later page. */
export function storyAnswer(progress = 0) {
  return STORY_ROUNDS[progress]?.answer ?? null;
}

/** A wrong choice on this page, for narrowing; never the answer. */
export function storyWrongChoices(progress = 0) {
  const answer = storyAnswer(progress);
  return STORY_ROUNDS[progress]?.choices.filter((choice) => choice.id !== answer).map((choice) => choice.id) ?? [];
}

/** The whole spoken question, kept in one clip rather than stitched. */
export function storyLine(progress = 0) {
  return STORY_ROUNDS[progress]?.line ?? null;
}

/** A fresh copy of the Library's first page for the puzzle definition. */
export function firstLibraryChoices() {
  return LIBRARY_ROUNDS[0].choices.map((choice) => ({ ...choice }));
}

export function libraryRound(index) {
  return LIBRARY_ROUNDS[Math.max(0, Math.min(LIBRARY_ROUNDS.length - 1, Math.trunc(Number(index) || 0)))] ?? null;
}

export function libraryComplete(progress = 0) {
  return progress >= LIBRARY_ROUNDS.length;
}

/** The answer on the Library page a child is looking at. */
export function libraryAnswer(progress = 0) {
  return LIBRARY_ROUNDS[progress]?.answer ?? null;
}
