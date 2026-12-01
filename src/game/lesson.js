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

export const STORY_ROUNDS = [
  {
    id: 'set4-h',
    subject: 'letters',
    line: 'New sound! Which letter says huh? Huh, huh, hen.',
    success: 'Huh! H! Hen begins with h.',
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
    success: 'Bell ends with l and l. Two letters, one lll sound.',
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
    success: 'Fox ends with x. X says ks.',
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
    success: 'Ship starts with s and h. Two letters, one shh sound.',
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

/** The words the sight-word pages print and speak. Baked in voice-script. */
export const SIGHT_WORDS = ['the', 'and', 'you', 'see', 'my', 'go'];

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
