// One-off edit script for iteration 39 (the Counting Steps, B-12), part b.
import { readFileSync, writeFileSync } from 'node:fs';

const NEW_GATE =
  "  // The Counting Steps: the number-crossing family (B-12). Five stones sleep\n" +
  "  // under a brook; the child zaps the number stones in counting order and each\n" +
  "  // correct count raises one more stone out of the water, until the crossing is\n" +
  "  // walkable. Counting, not choosing: the next stone is always the next number.\n" +
  "  {\n" +
  "    id: 'falls-steps',\n" +
  "    zone: 'falls',\n" +
  "    kind: 'crossing',\n" +
  "    subject: 'numbers',\n" +
  "    title: 'The Counting Steps',\n" +
  "    at: { x: -4, z: -30 },\n" +
  "    faceTo: { x: 0, z: 0 },\n" +
  "    icon: '🪨',\n" +
  "    instruction:\n" +
  "      'Five stones are sleeping under the water. Count with me and zap the number stones in order: one, two, three, four, five. Each one you get right rises up for you to step on.',\n" +
  "    hint: 'Count with me: one, two, three, four, five. Zap number one first, then two, then three.',\n" +
  "    success: 'One, two, three, four, five! Every stone rose out of the water and made a path across the brook. Walk over!',\n" +
  "    wrong: 'That is not the next number. Start at one and count up: one, two, three...',\n" +
  "    sequence: countingOrder(5),\n" +
  "    choices: [\n" +
  "      { id: '1', glyph: numberGlyph('1'), at: { x: -9.0, z: -24.8 } },\n" +
  "      { id: '2', glyph: numberGlyph('2'), at: { x: -6.0, z: -23.6 } },\n" +
  "      { id: '3', glyph: numberGlyph('3'), at: { x: -3.0, z: -24.6 } },\n" +
  "      { id: '4', glyph: numberGlyph('4'), at: { x: 0.0, z: -25.6 } },\n" +
  "      { id: '5', glyph: numberGlyph('5'), at: { x: 3.0, z: -26.8 } },\n" +
  "      { id: distractorNumber(countingOrder(5)), glyph: numberGlyph(distractorNumber(countingOrder(5))), at: { x: 5.6, z: -28.0 } },\n" +
  "    ],\n" +
  "    answer: '1',\n" +
  "  },\n" +
  "\n" +
  "  // ------------------------------------------------------- Tallybrook Falls --\n";

const EDITS = {
  'src/game/worldPuzzles.js': [
    [
      "import { phonemeGlyph, distractorFor } from './phonics.js';",
      "import { phonemeGlyph, distractorFor } from './phonics.js';\n" +
      "import { countingOrder, distractorNumber, numberGlyph } from './numbers.js';",
    ],
    [
      "    shelf: { x: -9.6, z: -48, r: 5 },\n" +
      "  },\n" +
      "\n" +
      "  // ------------------------------------------------------- Tallybrook Falls --\n",
      "    shelf: { x: -9.6, z: -48, r: 5 },\n" +
      "  },\n" +
      "\n" +
      NEW_GATE,
    ],
    [
      "export const PUZZLE_KINDS = ['word', 'count', 'sound', 'pattern', 'add', 'blend'];",
      "export const PUZZLE_KINDS = ['word', 'count', 'sound', 'pattern', 'add', 'blend', 'crossing'];",
    ],
    [
      "    case 'blend': return 'blending sounds into a word';",
      "    case 'blend': return 'blending sounds into a word';\n" +
      "    case 'crossing': return 'counting in order';",
    ],
  ],

  'scripts/voice-script.mjs': [
    [
      "import { PHONEMES, CVC_WORDS } from '../src/game/phonics.js';",
      "import { PHONEMES, CVC_WORDS } from '../src/game/phonics.js';\n" +
      "import { NUMBER_WORDS } from '../src/game/numbers.js';",
    ],
    [
      "  for (const word of CVC_WORDS) add('blend-word', word.word, VOICE_OF.pip, { force: true });",
      "  for (const word of CVC_WORDS) add('blend-word', word.word, VOICE_OF.pip, { force: true });\n" +
      "\n" +
      "  // B-12. Number words are baked for every count the crossing can ask for, so\n" +
      "  // \"seven\" is the same seven in every build and needs no installed voice.\n" +
      "  for (const word of NUMBER_WORDS) add('number-word', word, VOICE_OF.pip, { force: true });",
    ],
  ],

  'tests/worldPuzzles.test.js': [
    [
      "test('seven world challenges, at least one in every world, and several kinds', () => {\n" +
      "  assert.equal(WORLD_PUZZLES.length, 7);\n" +
      "  assert.equal(new Set(PUZZLE_IDS).size, 7);",
      "test('eight world challenges, at least one in every world, and several kinds', () => {\n" +
      "  assert.equal(WORLD_PUZZLES.length, 8);\n" +
      "  assert.equal(new Set(PUZZLE_IDS).size, 8);",
    ],
    [
      "  assert.equal(puzzlesInZone('grove').length, 2, 'the grove teaches reading and blending');",
      "  assert.equal(puzzlesInZone('grove').length, 2, 'the grove teaches reading and blending');\n" +
      "  // The falls is the number world, so it holds the counting gate and the crossing.\n" +
      "  assert.equal(puzzlesInZone('falls').length, 2, 'the falls teaches counting and crossing');",
    ],
  ],

  'CHANGELOG.md': [
    [
      "## Unreleased\n\n_Nothing yet. The next iteration (B-12, the number-crossing family) adds its\nentry here._\n",
      "## Unreleased\n\n" +
      "**The Counting Steps: count your way across the brook.**\n\n" +
      "- A new crossing at Tallybrook Falls is asleep under the water. Pip counts\n" +
      "  with you: one, two, three, four, five. Zap the number stones in counting\n" +
      "  order and each right number lifts a real stepping stone out of the brook.\n" +
      "- Every number you touch says its own name, so you can hear what you are\n" +
      "  counting. A number that is not next never takes back the steps you built.\n" +
      "- Count all five and the whole path rises: walk across on the stones you made.\n" +
      "- The game can now say every number from zero to ten.\n",
    ],
  ],
};

let files = 0;
for (const [path, pairs] of Object.entries(EDITS)) {
  let src = readFileSync(path, 'utf8');
  for (const [from, to] of pairs) {
    if (!src.includes(from)) throw new Error(`${path}: anchor not found: ${from.split('\n')[0].slice(0, 70)}`);
    src = src.replace(from, to);
  }
  writeFileSync(path, src);
  files += 1;
  console.log(`edited ${path}`);
}
console.log(`apply-39b: ${files} files edited`);
