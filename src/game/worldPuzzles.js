/**
 * Puzzles that live in the world, not in a panel.
 *
 * A board asks a child to remember a picture. These ask them to *do* something
 * with what they know: read a word carved on a stone to unbind a bramble, count
 * the lilies on the brook to raise the crossing, or match a creature's call to
 * the friend who makes it so a sleeping path wakes. The reward is always the
 * same shape: the place itself changes.
 *
 * Rules only — no scene, no DOM, no save, no sound. The art lives in
 * `src/world/puzzleArt.js`, the wiring in `src/game/game.js`, and the save key is
 * `puzzles` (an array of solved ids, sanitised below).
 */

import { narrowAfter } from './progress.js';
import { phonemeGlyph, distractorFor } from './phonics.js';
import {
  countingOrder, distractorNumber, numberGlyph, skipOrder, skipDistractor,
  groupOrder, groupDistractor, countingRange,
} from './numbers.js';
import { MEASURE_GAPS, plankGlyph } from './measure.js';
import { RHYTHM_PADS, RHYTHM_ROUNDS, RHYTHM_SEQUENCE, rhythmGlyph } from './rhythm.js';
import { TRACE_LETTERS } from './trace.js';
import {
  SUNDIAL_AT, SUNDIAL_CHOICE_AT, SUNDIAL_FACE_TO, SUNDIAL_ID, SUNDIAL_POCKET,
  SUNDIAL_ROUNDS, sundialReplayLine, sundialReplaySuccess, sundialSuccess,
  sunstoneDiscovery,
} from './sundial.js';
import { STORY_ROUNDS, firstStoryChoices, LIBRARY_ROUNDS, firstLibraryChoices } from './lesson.js';

export const PUZZLE_SPARKLES = 8;

/** How close a child must be before a puzzle stirs and Pip explains it. */
export const PUZZLE_WAKE_RADIUS = 13;
/** How far a choice stone can be read and zapped. */
export const PUZZLE_AIM_RANGE = 15;

export const WORLD_PUZZLES = [
  // ------------------------------------------------------- Sunbeam Meadow --
  // B-15: the one hub puzzle, a deliberate exception to the themed-world rule.
  // The Sun Clock is a world object in the meadow the child already explores,
  // not a station in a menu. The child holds the zap trigger on its golden
  // handle and sweeps the reticle to turn the shadow to the sun Pip names.
  // All three suns open a gate behind the dial onto a sunlit terrace.
  {
    id: SUNDIAL_ID,
    zone: 'meadow',
    kind: 'sundial',
    mechanism: 'sun-clock',
    subject: 'time',
    hubException: true,
    replayable: true,
    title: 'The Sun Clock',
    at: SUNDIAL_AT,
    faceTo: SUNDIAL_FACE_TO,
    pocket: SUNDIAL_POCKET,
    icon: '☀️',
    instruction:
      'This is the Sun Clock. Three suns are carved around it: sunrise, midday and sunset. Hold your spark on the golden handle and turn the shadow to the sun I name.',
    hint:
      'Hold your spark on the golden handle. Turn the shadow until it points at the sun I named. Take all the time you like.',
    success: sundialSuccess(),
    discovery: sunstoneDiscovery(),
    replay: sundialReplayLine(),
    replaySuccess: sundialReplaySuccess(),
    wrong:
      'The shadow is still between the suns. Turn it a little more. Nothing is lost.',
    rounds: SUNDIAL_ROUNDS,
    choices: [
      { id: 'dial', glyph: { kind: 'picture', picture: 'sun' }, at: SUNDIAL_CHOICE_AT },
    ],
    answer: 'dial',
  },

  // ------------------------------------------------------- Letterleaf Grove --
  {
    id: 'grove-bramble',
    zone: 'grove',
    kind: 'word',
    subject: 'words',
    title: 'The Sleepy Bramble',
    at: { x: 36, z: 16 },
    faceTo: { x: 0, z: 0 },
    icon: '🌿',
    instruction:
      'This sleepy bramble only opens for a word. Listen: mmm... oss... moss. Zap the stone that says moss.',
    hint: 'Mmm... oss... moss. Say it with me, then zap the stone with that word.',
    success: 'Moss! You read the word, and the bramble curled away. The path is open!',
    wrong: 'Almost! Try another stone. Listen again: mmm... oss... moss.',
    choices: [
      { id: 'moss', glyph: { kind: 'word', text: 'moss' }, at: { x: 30.6, z: 12.8 } },
      { id: 'milk', glyph: { kind: 'word', text: 'milk' }, at: { x: 33.8, z: 10.2 } },
      { id: 'mud', glyph: { kind: 'word', text: 'mud' }, at: { x: 37.4, z: 11.4 } },
    ],
    answer: 'moss',
    // The gate hides a real dell: a hedge ring with the arch as its only way in.
    pocket: { x: 42.4, z: 18.8, r: 7 },
  },

  // The Sound Arch: the blending gate (B-11). Three empty sockets wait on the
  // arch; each sound stone carries one letter. Zap them in the order you hear
  // them and the word paints itself into the arch, which lifts a little sky
  // shelf into reach. Nothing is read: the child hears /sss/ /uh/ /nnn/, taps
  // the stones that make those sounds, and the place changes. `sequence` is
  // deliberate reuse — the shared pattern machinery already gives
  // step-by-step progress, forgiving retries and narrowing.
  {
    id: 'grove-sounds',
    zone: 'grove',
    kind: 'blend',
    subject: 'letters',
    title: 'The Sound Arch',
    at: { x: -8, z: -40 },
    faceTo: { x: 0, z: 0 },
    icon: '🎨',
    word: 'sun',
    instruction:
      'This arch has three empty sockets. Listen: sss... uhh... nnn. Three sounds! Zap the stones in that order and the arch will paint the word for you.',
    hint: 'Sss... uhh... nnn. That is sun! Zap the stone that says sss first, then uhh, then nnn.',
    success: 'Sss... uhh... nnn... sun! You blended the sounds yourself, and the arch is full of light!',
    wrong: 'That sound is not next. Listen again: sss... uhh... nnn. Try the first sound.',
    pattern: [],
    sequence: ['s', 'u', 'n'],
    choices: [
      { id: 's', glyph: phonemeGlyph('s'), at: { x: -13.4, z: -33.6 } },
      { id: 'u', glyph: phonemeGlyph('u'), at: { x: -9.4, z: -32.4 } },
      { id: 'n', glyph: phonemeGlyph('n'), at: { x: -5.4, z: -33.8 } },
      { id: 'p', glyph: phonemeGlyph(distractorFor('sun')), at: { x: -2.4, z: -35.6 } },
    ],
    answer: 's',
    // The reward is reachable only by the arch: it lifts a shelf once the
    // word is built, and the shelf is where the sparkle cache sits.
    shelf: { x: -9.6, z: -48, r: 5 },
  },

  // The Hollow Word Tree: the second blending station, in the words woods.
  // The arch waits behind a plinth and lifts; the tree is a door that opens
  // when the word is whole.
  {
    id: 'words-cat',
    zone: 'words',
    kind: 'blend',
    mechanism: 'hollow-tree',
    subject: 'letters',
    title: 'The Hollow Word Tree',
    at: { x: -14, z: -30 },
    faceTo: { x: 0, z: 0 },
    icon: '🌳',
    word: 'cat',
    instruction:
      'This old tree is holding a word inside. Listen: kuh... ah... tuh. Three sounds make cat! Zap the sound stones in that order and the tree will open its door.',
    hint: 'Kuh... ah... tuh. That is cat! Zap the stone that says kuh first, then ah, then tuh.',
    success: 'Kuh... ah... tuh... cat! You built the word yourself, and the old tree is opening its door. Go and see inside!',
    wrong: 'That sound is not next. Listen again: kuh... ah... tuh. Try the first sound, kuh.',
    pattern: [],
    sequence: ['c', 'a', 't'],
    choices: [
      { id: 'c', glyph: phonemeGlyph('c'), at: { x: -10.5, z: -25.5 } },
      { id: 'a', glyph: phonemeGlyph('a'), at: { x: -16.5, z: -24.5 } },
      { id: 't', glyph: phonemeGlyph('t'), at: { x: -8.5, z: -28.5 } },
      { id: 'p', glyph: phonemeGlyph(distractorFor('cat')), at: { x: -17.5, z: -28.5 } },
    ],
    answer: 'c',
  },
  // The Counting Steps: the number-crossing family (B-12). Five stones sleep
  // under a brook; the child zaps the number stones in counting order and each
  // correct count raises one more stone out of the water, until the crossing is
  // walkable. Counting, not choosing: the next stone is always the next number.
  {
    id: 'falls-steps',
    zone: 'falls',
    kind: 'crossing',
    subject: 'numbers',
    title: 'The Counting Steps',
    at: { x: -4, z: -30 },
    faceTo: { x: 0, z: 0 },
    icon: '🪨',
    instruction:
      'Five stones are sleeping under the water. Count with me and zap the number stones in order: one, two, three, four, five. Each one you get right rises up for you to step on.',
    hint: 'Count with me: one, two, three, four, five. Zap number one first, then two, then three.',
    success: 'One, two, three, four, five! Every stone rose out of the water and made a path across the brook. Walk over!',
    wrong: 'That is not the next number. Start at one and count up: one, two, three...',
    sequence: countingOrder(5),
    choices: [
      { id: '1', glyph: numberGlyph('1'), at: { x: -9.0, z: -24.8 } },
      { id: '2', glyph: numberGlyph('2'), at: { x: -6.0, z: -23.6 } },
      { id: '3', glyph: numberGlyph('3'), at: { x: -3.0, z: -24.6 } },
      { id: '4', glyph: numberGlyph('4'), at: { x: 0.0, z: -25.6 } },
      { id: '5', glyph: numberGlyph('5'), at: { x: 3.0, z: -26.8 } },
      { id: distractorNumber(countingOrder(5)), glyph: numberGlyph(distractorNumber(countingOrder(5))), at: { x: 5.6, z: -28.0 } },
    ],
    answer: '1',
  },

  // The Twenty Steps: the counting family's second crossing, further up the
  // brook. The first five stones teach one to five; these are the teens, and
  // the last one is twenty. Pip counts the whole run aloud after explaining
  // (the crossing demonstration in game.js), so the child hears the order
  // before they have to choose it.
  {
    id: 'falls-twenty',
    zone: 'falls',
    kind: 'crossing',
    subject: 'numbers',
    title: 'The Twenty Steps',
    at: { x: 14, z: -32 },
    faceTo: { x: 0, z: 0 },
    icon: '🪜',
    instruction:
      'Five more stones sleep further up the brook, and they are the teen numbers. Count with me: sixteen, seventeen, eighteen, nineteen, twenty! Zap them in that order and each stone will rise for you.',
    hint: 'Count with me: sixteen, seventeen, eighteen, nineteen, twenty. Zap sixteen first, then seventeen.',
    success: 'Sixteen, seventeen, eighteen, nineteen, twenty! Five stones rose and the far path is open. You counted all the way to twenty!',
    wrong: 'That is not the next teen number. Count with me: sixteen, seventeen, eighteen... Try sixteen first.',
    sequence: countingRange(16, 5),
    choices: [
      { id: '16', glyph: numberGlyph('16'), at: { x: 9.5, z: -30.2 } },
      { id: '17', glyph: numberGlyph('17'), at: { x: 12.5, z: -28.8 } },
      { id: '18', glyph: numberGlyph('18'), at: { x: 15.5, z: -29.6 } },
      { id: '19', glyph: numberGlyph('19'), at: { x: 18.5, z: -31.0 } },
      { id: '20', glyph: numberGlyph('20'), at: { x: 21.5, z: -33.0 } },
      // A teen far below the run: plausible beside the others, never a step.
      { id: '13', glyph: numberGlyph('13'), at: { x: 7.5, z: -33.6 } },
    ],
    answer: '16',
  },

  // The Twin Spouts: the falls' skip-counting station. The Counting Steps
  // raise flat stones; these are five spouts on a cliff, opened two numbers at
  // a time, and the reward is water running down into a lantern-lit pool.
  {
    id: 'falls-spouts',
    zone: 'falls',
    kind: 'skip',
    mechanism: 'spout-ladder',
    subject: 'numbers',
    title: 'The Twin Spouts',
    at: { x: 26, z: -8 },
    faceTo: { x: 0, z: 0 },
    icon: '💧',
    instruction:
      'Five spouts are sleeping in the falls, and each one wakes on a number you count by twos. Count with me: two, four, six, eight, ten! Zap the number stones in that order and every spout will pour.',
    hint: 'Count by twos with me: two, four, six, eight, ten. Zap two first, then four, then six.',
    success: 'Two, four, six, eight, ten! Every spout is pouring, the water is running down the flume, and the little lantern boat is sailing into the pool. Watch it go!',
    wrong: 'That number is not next. Count by twos: two... four... six... Try two first.',
    sequence: skipOrder(2, 5),
    choices: [
      { id: '2', glyph: numberGlyph('2'), at: { x: 22, z: -4 } },
      { id: '4', glyph: numberGlyph('4'), at: { x: 25, z: -2.5 } },
      { id: '6', glyph: numberGlyph('6'), at: { x: 28, z: -3.5 } },
      { id: '8', glyph: numberGlyph('8'), at: { x: 31, z: -5.5 } },
      { id: '10', glyph: numberGlyph('10'), at: { x: 33.5, z: -8.5 } },
      { id: skipDistractor(skipOrder(2, 5)), glyph: numberGlyph(skipDistractor(skipOrder(2, 5))), at: { x: 24, z: -9.5 } },
    ],
    answer: '2',
  },
  // The Crate Ferry: group counting in fives. The spouts count by twos on a
  // cliff; the ferry loads a stack of five crates per group and edges further
  // across the water until fifteen lights the far bank.
  {
    id: 'falls-fives',
    zone: 'falls',
    kind: 'groups',
    mechanism: 'crate-ferry',
    subject: 'numbers',
    title: 'The Crate Ferry',
    at: { x: -26, z: -4 },
    faceTo: { x: 0, z: 0 },
    icon: '⛴️',
    instruction:
      'The ferry carries crates in groups of five. Count with me: five, ten, fifteen! Zap the number stones in that order and each group of five will load onto the raft.',
    hint: 'Count in fives with me: five, ten, fifteen. Zap five first, then ten, then fifteen.',
    success: 'Five, ten, fifteen! Three groups of five is fifteen crates, all the way across. The far bank lanterns are lit!',
    wrong: 'That is not the next group. Count in fives: five... ten... fifteen. Try five first.',
    sequence: groupOrder(3, 5),
    choices: [
      { id: '5', glyph: numberGlyph('5'), at: { x: -21, z: -1 } },
      { id: '10', glyph: numberGlyph('10'), at: { x: -24, z: 1.5 } },
      { id: '15', glyph: numberGlyph('15'), at: { x: -27, z: 0 } },
      { id: groupDistractor(groupOrder(3, 5)), glyph: numberGlyph(groupDistractor(groupOrder(3, 5))), at: { x: -22, z: -4.5 } },
    ],
    answer: '5',
  },
  // ------------------------------------------------------- Tallybrook Falls --
  {
    id: 'falls-bridge',
    zone: 'falls',
    kind: 'count',
    subject: 'numbers',
    title: 'The Sunken Crossing',
    at: { x: 30, z: 20 },
    faceTo: { x: 0, z: 0 },
    icon: '🪷',
    instruction:
      'The stones are sleeping under the water. How many lily flowers are floating? Count them, then zap the stone with your number.',
    hint: 'Count with me: one, two, three, four, five, six. Six lilies! Zap the stone with six.',
    success: 'Six lilies! The stones heard you and rose up out of the water. Walk across!',
    wrong: 'Not that one yet. Count the lilies slowly, then try again.',
    lilyCount: 6,
    choices: [
      { id: '5', glyph: { kind: 'number', text: '5' }, at: { x: 26.4, z: 16.4 } },
      { id: '6', glyph: { kind: 'number', text: '6' }, at: { x: 30.0, z: 15.2 } },
      { id: '7', glyph: { kind: 'number', text: '7' }, at: { x: 33.6, z: 16.4 } },
    ],
    answer: '6',
  },

  // The Counting Cairn: the falls' *choose* gate (B-12's other half). The
  // crossings ask a child to count a run in order; here Pip says one number and
  // the child finds the stone with the number that comes next. Five rounds walk
  // fifteen to twenty. Nothing is read: the number is spoken, every stone
  // carries a numeral and says itself when tapped, and the cairn builds a
  // spiral stair out of the numbers the child gets right.
  {
    id: 'falls-cairn',
    zone: 'falls',
    kind: 'next',
    mechanism: 'number-cairn',
    subject: 'numbers',
    title: 'The Counting Cairn',
    // On the flat shelf west of the falls lip. The first placement sat on the
    // cliff edge, so the last two stones sank below the crest and twenty hid
    // behind nineteen; the whole cairn moved into the clear.
    at: { x: 35, z: -22 },
    faceTo: { x: 0, z: 0 },
    icon: '🪨',
    instruction:
      'This cairn loves a counting game. I will say a number, and you zap the stone with the number that comes next. Count up with me and we will climb all the way to twenty!',
    hint: 'Count up one at a time from the number I said. After fifteen comes sixteen, after sixteen comes seventeen. Zap the stone with the number that comes next.',
    success:
      'Fifteen, sixteen, seventeen, eighteen, nineteen, twenty! You found every next number, and the cairn has stacked itself into a spiral stair. Climb up and look!',
    wrong:
      'That one is not next. Count up from the number I said: fifteen... sixteen... seventeen. Try the stone after mine.',
    rounds: [
      { from: 15, next: 16, line: 'Fifteen. Which stone comes next?' },
      { from: 16, next: 17, line: 'Sixteen. Which stone comes next?' },
      { from: 17, next: 18, line: 'Seventeen. Which stone comes next?' },
      { from: 18, next: 19, line: 'Eighteen. Which stone comes next?' },
      { from: 19, next: 20, line: 'Nineteen. Which stone comes next?' },
    ],
    sequence: ['16', '17', '18', '19', '20'],
    choices: [
      // Fourteen is the one stone that is never a step: close enough to look
      // plausible beside the teens, and it has a real spoken word when tapped.
      // A fan around the cairn's open face: three stones either side of the
      // approach, so the mound and its rising stair stay in view between them.
      { id: '14', glyph: numberGlyph('14'), at: { x: 31.4, z: -16.6 } },
      { id: '16', glyph: numberGlyph('16'), at: { x: 33.0, z: -15.8 } },
      { id: '17', glyph: numberGlyph('17'), at: { x: 34.8, z: -15.5 } },
      { id: '18', glyph: numberGlyph('18'), at: { x: 28.6, z: -21.1 } },
      { id: '19', glyph: numberGlyph('19'), at: { x: 28.6, z: -22.9 } },
      { id: '20', glyph: numberGlyph('20'), at: { x: 29.1, z: -24.6 } },
    ],
    answer: '16',
  },

  // ------------------------------------------------------ Storysong Glade ---
  {
    id: 'words-path',
    zone: 'words',
    kind: 'sound',
    subject: 'letters',
    title: 'The Listening Path',
    at: { x: -34, z: 26 },
    faceTo: { x: 0, z: 0 },
    icon: '🐸',
    instruction:
      'The path is fast asleep. Listen to the sound... which friend makes it? Zap that friend to wake the path.',
    hint: 'Croak... croak! It is the frog. Zap the frog and the path will wake.',
    success: 'You matched the call! The rune stones woke up one by one and lit the way.',
    wrong: 'That friend is still sleeping. Listen once more... croak, croak!',
    call: 'frog',
    callLine: 'Croak... croak...',
    choices: [
      { id: 'frog', glyph: { kind: 'picture', picture: 'frog' }, at: { x: -30.2, z: 22.0 } },
      { id: 'bird', glyph: { kind: 'picture', picture: 'bird' }, at: { x: -34.0, z: 20.4 } },
      { id: 'owl', glyph: { kind: 'picture', picture: 'owl' }, at: { x: -37.8, z: 22.0 } },
    ],
    answer: 'frog',
  },

  // B-13: the Clapping Glade. Pip plays a short rhythm on three drums; the
  // child copies it. The first rhythm is three beats, the second four, and both
  // are answered on the same aim-and-zap stones. The reward is the glade itself:
  // lanterns light and the sleeping flowers open around the bandstand.
  {
    id: 'words-rhythm',
    zone: 'words',
    kind: 'rhythm',
    mechanism: 'rhythm-glade',
    subject: 'words',
    title: 'The Clapping Glade',
    at: { x: 35, z: -18 },
    faceTo: { x: 0, z: 0 },
    icon: '🥁',
    instruction:
      'This is the Clapping Glade. I will say a word and play one beat for each part. Listen, then copy my beats on the three drums. Each drum makes its own sound. Watch the beat lights, then zap the drums in the same order.',
    hint:
      'Listen again. I will play the word parts slowly. Watch each beat light up, then zap the drums in the same order. You can try as many times as you like.',
    success:
      'You copied both rhythms! Starberry has three parts, and Starlight Hollow has four. The Clapping Glade is awake. Every lantern is glowing, and the flowers are dancing!',
    wrong:
      'That drum is not next. Listen to the word parts again and watch the glowing beat. Then try the drum that matches it.',
    rounds: RHYTHM_ROUNDS,
    sequence: RHYTHM_SEQUENCE,
    choices: RHYTHM_PADS.map((pad) => ({
      id: pad.id,
      glyph: rhythmGlyph(pad.beat),
      at: pad.at,
    })),
    answer: 'clap',
  },

  // B-18: the curriculum story. One tree, nine pages: a grapheme from each
  // phonics set 4–7, two sight words, two bonds to twenty and a place-value
  // bundle. Each page is heard in one whole sentence, and every page lights a
  // real lantern on the Storykeeper's Tree.
  {
    id: 'words-story',
    zone: 'words',
    kind: 'lesson',
    mechanism: 'story-tree',
    subject: 'words',
    title: "The Storykeeper's Tree",
    at: { x: 34, z: 26 },
    faceTo: { x: 18, z: 20 },
    icon: '📖',
    instruction:
      "This is the Storykeeper's Tree. Listen to the page, then zap the stone that answers it. Every page lights a lantern.",
    travel:
      'Its pages are waiting.',
    hint:
      'Listen again. The question tells you the sound, the word or the number. Try the stone that matches, and take all the time you need.',
    success:
      "Every page is turned! The Storykeeper's Tree is glowing, and the whole story is yours.",
    wrong:
      'Not that one. Listen again, then try another stone. Nothing you have lit will go out.',
    rounds: STORY_ROUNDS,
    answer: STORY_ROUNDS[0].answer,
    choices: firstStoryChoices().map((choice, index) => ({
      ...choice,
      at: [
        { x: 29.8, z: 23.2 },
        { x: 32.6, z: 21.8 },
        { x: 35.4, z: 21.8 },
        { x: 38.2, z: 23.2 },
      ][index],
    })),
  },

  // B-18 breadth: the rest of the curriculum in one sister story place. The
  // first tree taught one page from each set; the Library finishes sets 4–7,
  // every sight word, and four more pages of bonds and place value. It is three
  // nine-page books so a child reaches a real ending three times and can stop
  // between them; the same aim-and-zap stones, page art and lantern rule are
  // unchanged. Its own answers make it independent of the first tree's page
  // order (see dimmedChoices).
  {
    id: 'words-library',
    zone: 'words',
    kind: 'lesson',
    mechanism: 'story-tree',
    subject: 'words',
    title: "The Storykeeper's Library",
    at: { x: -40, z: 12 },
    faceTo: { x: 0, z: 12 },
    icon: '📚',
    library: true,
    coverColour: 0x2f6f7a,
    ribbonColour: 0xffd166,
    lampTint: 0xffe08a,
    instruction:
      "This is the Storykeeper's Library. Three little books are waiting. Listen to each page, then zap the stone that answers it. Every page lights a lantern.",
    travel:
      'Three little books are waiting inside.',
    hint:
      'Listen once more. Each page says its sound, word or number. Choose the stone that matches. There is no hurry, and no page is ever lost.',
    success:
      "Every book is open! The Storykeeper's Library is glowing, and every page is yours.",
    wrong:
      'That stone is not the answer. Listen once more, then try another. Every lantern you lit stays bright.',
    rounds: LIBRARY_ROUNDS,
    answer: LIBRARY_ROUNDS[0].answer,
    choices: firstLibraryChoices().map((choice, index) => ({
      ...choice,
      at: [
        { x: -35.2, z: 8.8 },
        { x: -34.8, z: 10.9 },
        { x: -34.8, z: 13.1 },
        { x: -35.2, z: 15.2 },
      ][index],
    })),
  },

  // --------------------------------------------------------- Pattern Peaks --
  // B-17: measure bridge. The ravine needs two planks, not one guess. The near
  // gap is three painted steps, the far gap five; three loose planks carry two,
  // three and five marks. The first matching plank stays in the bridge and the
  // remaining planks re-arm for the far gap, so the child measures twice.
  {
    id: 'peaks-bridge',
    zone: 'peaks',
    kind: 'measure',
    mechanism: 'measure-bridge',
    subject: 'numbers',
    title: 'The Broken Span',
    at: { x: -40, z: 4 },
    // Face straight south down the island. The generic choice stones are built
    // in island space rather than under the bridge's rotated art group; keeping
    // this rotation at zero is what puts the loose planks beside the approach.
    faceTo: { x: -40, z: 5 },
    icon: '🌉',
    gapSteps: MEASURE_GAPS,
    instruction:
      'This bridge has two broken spans. The near gap is three steps wide, and the far gap is five. Each loose plank has painted steps too. Zap the plank that is the same length as the gap in front of you.',
    hint:
      'Count the glowing steps across the gap, then count the step marks on each plank. The near gap is three steps and the far gap is five. Match the plank to the gap you are crossing.',
    success:
      'Three steps, then five! Both planks fit, and the bridge is whole. Walk across the ravine and look at the view!',
    wrong:
      'That plank does not match this gap. Count the steps across the gap, then count the step marks painted on the plank.',
    sequence: ['three', 'five'],
    choices: [
      { id: 'two', steps: 2, glyph: plankGlyph(2), at: { x: -34, z: 9 } },
      { id: 'three', steps: 3, glyph: plankGlyph(3), at: { x: -37, z: 12 } },
      { id: 'five', steps: 5, glyph: plankGlyph(5), at: { x: -33, z: 13 } },
    ],
    answer: 'three',
  },

  // B-14: air-trace letter formation. The Sky Writer is a standing slate on a
  // little sky shelf. The child traces a capital L and then a capital T with the
  // reticle: start at the glowing star, follow the stroke, lift between strokes.
  // A demonstration draws the path first; a wrong direction only brings the
  // hint back. The slate art lives in `buildTraceWriter`; the rules in
  // `src/game/trace.js`.
  {
    id: 'peaks-trace',
    zone: 'peaks',
    kind: 'trace',
    mechanism: 'sky-writer',
    subject: 'letters',
    title: 'The Sky Writer',
    at: { x: -20, z: -10 },
    faceTo: { x: 0, z: 0 },
    icon: '✨',
    instruction:
      'This is the Sky Writer. Watch the star draw a capital L. Start at the top, straight down, then across to the right. Copy it with your spark.',
    hint: TRACE_LETTERS[0].hint,
    success:
      'A capital L and a capital T, shining in the sky! The Sky Writer lit the whole shelf.',
    rounds: TRACE_LETTERS,
    letters: TRACE_LETTERS,
    choices: [
      { id: 'trace', glyph: { kind: 'letter', text: 'L' }, at: { x: -20, z: -10 } },
    ],
    answer: 'trace',
  },

  {
    id: 'peaks-lift',
    zone: 'peaks',
    kind: 'pattern',
    subject: 'patterns',
    title: 'The Humming Lift',
    at: { x: 34, z: 24 },
    faceTo: { x: 0, z: 0 },
    icon: '🎶',
    instruction:
      'Look at the shapes on the arch: moon, star, moon, star, moon. Which three shapes come next? Zap them in order, and the Humming Lift will carry you up.',
    hint: 'The row goes moon, star, moon, star, moon. So next comes star, then moon, then star. Zap star, then moon, then star!',
    success: 'Star, moon, star! The lift hums a happy note. Step on and ride up to the sky shelf!',
    wrong: 'That shape is not next in the row. Look at the pattern again, then try.',
    pattern: [
      { kind: 'picture', picture: 'moon' },
      { kind: 'picture', picture: 'star' },
      { kind: 'picture', picture: 'moon' },
      { kind: 'picture', picture: 'star' },
      { kind: 'picture', picture: 'moon' },
    ],
    sequence: ['star', 'moon', 'star'],
    choices: [
      { id: 'star', glyph: { kind: 'picture', picture: 'star' }, at: { x: 33.3, z: 18.0 } },
      { id: 'moon', glyph: { kind: 'picture', picture: 'moon' }, at: { x: 31.6, z: 20.5 } },
      { id: 'sun', glyph: { kind: 'picture', picture: 'sun' }, at: { x: 29.8, z: 22.9 } },
      { id: 'leaf', glyph: { kind: 'picture', picture: 'leaf' }, at: { x: 28.1, z: 25.4 } },
    ],
    answer: 'star',
    shelf: { x: 40.7, z: 28.7, r: 6 },
  },

  // -------------------------------------------------------- Pebblecount Cove --
  {
    id: 'cove-pebbles',
    zone: 'cove',
    kind: 'add',
    subject: 'numbers',
    title: 'The Great Shell',
    at: { x: 32, z: 6 },
    faceTo: { x: 0, z: 0 },
    icon: '🐚',
    instruction:
      'Three pebbles sit on the round rock, and two more on the flat rock. How many pebbles altogether? Zap the stone with your answer.',
    hint: 'Count every pebble: one, two, three, four, five. Five pebbles! Zap the stone with five.',
    success: 'Five pebbles! The great shell heard you and creaked open. A little tidepool is waiting inside.',
    wrong: 'Not that one yet. Count every pebble, on both rocks, then try again.',
    pebbles: [3, 2],
    choices: [
      { id: '4', glyph: { kind: 'number', text: '4' }, at: { x: 30.0, z: 12.3 } },
      { id: '5', glyph: { kind: 'number', text: '5' }, at: { x: 28.9, z: 13.9 } },
      { id: '6', glyph: { kind: 'number', text: '6' }, at: { x: 27.8, z: 15.6 } },
    ],
    answer: '5',
    pocket: { x: 36.3, z: 6.8, r: 4.4 },
  },

  // The Whispering Tide Pool: the third blending station, and the first with a
  // digraph. A child who has built sun and cat meets `sh`: two letters that are
  // still one sound. Nothing is read — /fff/ /ih/ /shh/ are spoken, the shells
  // carry the letters, and the sleeping pool wakes when the word is whole. The
  // 13 stone in the falls taught decoys; here the `p` shell is never a step.
  {
    id: 'cove-tide',
    zone: 'cove',
    kind: 'blend',
    mechanism: 'tide-pool',
    subject: 'letters',
    title: 'The Whispering Tide Pool',
    at: { x: -12, z: -34 },
    faceTo: { x: 0, z: 0 },
    icon: '🐟',
    word: 'fish',
    instruction:
      'This tide pool is fast asleep. Listen: fff... ih... shh. Three sounds make fish! Zap the shells in that order and the pool will wake up.',
    hint: 'Fff... ih... shh. That is fish! Zap the shell that says fff first, then ih, then shh.',
    success: 'Fff... ih... shh... fish! The tide pool woke up with a splash, and a little fish came home. Watch it swim!',
    wrong: 'That sound is not next. Listen again: fff... ih... shh. Try the first sound, fff.',
    pattern: [],
    sequence: ['f', 'i', 'sh'],
    choices: [
      { id: 'f', glyph: phonemeGlyph('f'), at: { x: -16.6, z: -29.4 } },
      { id: 'i', glyph: phonemeGlyph('i'), at: { x: -12.4, z: -28.2 } },
      { id: 'sh', glyph: phonemeGlyph('sh'), at: { x: -8.2, z: -29.8 } },
      { id: 'p', glyph: phonemeGlyph(distractorFor('fish')), at: { x: -20.2, z: -33.2 } },
    ],
    answer: 'f',
  },

  // ---------------------------------------------------------- Lantern Hollow --
  {
    id: 'hollow-moon',
    zone: 'hollow',
    kind: 'word',
    subject: 'words',
    title: 'The Moonword',
    at: { x: -18, z: 22 },
    faceTo: { x: 0, z: 0 },
    icon: '🌕',
    instruction:
      'A word is carved on the moonstone: mmm... ooo... nnn. Moon. Zap the stone that says moon, and the moth curtain will lift.',
    hint: 'Sound it out with me: mmm... ooo... nnn... moon! Zap the stone that says moon.',
    success: 'Moon! The moth curtain shivered and lifted. A little moon garden is open.',
    wrong: 'Almost. Listen again: mmm... ooo... nnn... moon.',
    veil: 'moths',
    choices: [
      { id: 'moon', glyph: { kind: 'word', text: 'moon' }, at: { x: -12.4, z: 21.4 } },
      { id: 'moth', glyph: { kind: 'word', text: 'moth' }, at: { x: -15.7, z: 19.3 } },
      { id: 'moss', glyph: { kind: 'word', text: 'moss' }, at: { x: -18.6, z: 16.1 } },
    ],
    answer: 'moon',
    pocket: { x: -21.4, z: 26.2, r: 5.2 },
  },
];

export const PUZZLE_IDS = WORLD_PUZZLES.map((p) => p.id);

export const PUZZLE_KINDS = ['word', 'count', 'sound', 'pattern', 'add', 'blend', 'crossing', 'skip', 'groups', 'next', 'measure', 'rhythm', 'trace', 'lesson', 'sundial'];

export function puzzleFor(id) {
  return WORLD_PUZZLES.find((p) => p.id === id) ?? null;
}

export function puzzlesInZone(zoneId) {
  return WORLD_PUZZLES.filter((p) => p.zone === zoneId);
}

export function puzzleAt(zoneId, x, z, radius = 6) {
  return puzzlesInZone(zoneId).find((p) => Math.hypot(p.at.x - x, p.at.z - z) <= radius) ?? null;
}

export function sanitizePuzzles(raw) {
  if (!Array.isArray(raw)) return [];
  const out = [];
  for (const id of raw) {
    if (typeof id === 'string' && PUZZLE_IDS.includes(id) && !out.includes(id)) out.push(id);
  }
  return out;
}

export function isSolvedIn(list, id) {
  return sanitizePuzzles(list).includes(id);
}

export function choiceById(puzzle, id) {
  return puzzle?.choices.find((c) => c.id === id) ?? null;
}

/** The choices a child can still try. Solved puzzles have none left. */
export function activeChoices(puzzle, solved = false) {
  if (!puzzle || solved) return [];
  return puzzle.choices;
}

/**
 * Narrowing. After enough misses some wrong stones lie back down and stop
 * answering, so the question gets smaller instead of repeating. The right stone
 * never dims, and nothing is ever hidden that could not be tapped.
 */
export function dimmedChoices(puzzle, misses = 0, level = 'normal', progress = 0) {
  if (!puzzle) return [];
  const threshold = narrowAfter(level);
  // A pattern sequence may still need a stone several steps from now, so the
  // "wrong" list is everything not in the remaining sequence. That keeps every
  // stone the child still needs, even one that has already been used.
  // A lesson owns its own page bank. The glade's first tree and the Library
  // have different answers at the same progress index, so narrowing must read
  // the page of the puzzle in hand, never a shared first book.
  const answer = puzzle.kind === 'lesson'
    ? puzzle.rounds?.[progress]?.answer
    : puzzle.answer;
  const needed = new Set(
    puzzle.sequence ? puzzle.sequence.slice(Math.max(0, progress)) : [answer]
  );
  // A story page replaces both the glyphs and the ids on the same four stones.
  // Narrow the current page's choices, never the first page's stale ids.
  const pool = puzzle.kind === 'lesson'
    ? puzzle.rounds?.[progress]?.choices ?? []
    : puzzle.choices;
  const wrong = pool.filter((c) => !needed.has(c.id));
  if (!wrong.length) return [];
  // Gentle: one wrong stone lies down on the first miss. Normal: second miss.
  // Stretch waits until the third. Each further miss dims one more, never a
  // stone that is still needed, and the child still taps the answer.
  const count = Math.max(0, Math.min(wrong.length, misses - threshold + 1));
  return wrong.slice(0, count).map((c) => c.id);
}

export function choiceIsDim(puzzle, id, misses = 0, level = 'normal', progress = 0) {
  return dimmedChoices(puzzle, misses, level, progress).includes(id);
}

/** How many shapes a pattern lift asks for. */
export function patternLength(puzzle) {
  return puzzle?.sequence?.length ?? 0;
}

/** The shape the pattern is waiting for right now, or null when finished. */
export function patternStep(puzzle, progress = 0) {
  if (!puzzle?.sequence) return null;
  return puzzle.sequence[Math.max(0, progress)] ?? null;
}

export function patternComplete(puzzle, progress = 0) {
  return patternLength(puzzle) > 0 && progress >= patternLength(puzzle);
}

/** One correct step advances the sequence; it never resets progress. */
export function isSequenceCorrect(puzzle, progress, choiceId) {
  return patternStep(puzzle, progress) === choiceId;
}

/** Every shape not needed by the rest of the sequence, for narrowing and tests. */
export function remainingPatternChoices(puzzle, progress = 0) {
  if (!puzzle?.sequence) return [];
  const needed = new Set(puzzle.sequence.slice(Math.max(0, progress)));
  return puzzle.choices.filter((c) => !needed.has(c.id)).map((c) => c.id);
}

/** True only for the stone the puzzle is waiting for. */
export function isCorrect(puzzle, choiceId) {
  return !!puzzle && choiceId === puzzle.answer;
}

/** Pip's line when a stone answers. `last` is the only remaining stone. */
export function wrongLine(puzzle, { last = false, miss = 1, reshuffle = false } = {}) {
  if (!puzzle) return 'Try again!';
  if (reshuffle) return `The stones are moving. Look again! ${puzzle.hint ?? puzzle.instruction}`;
  if (miss === 2) return puzzle.hint ?? puzzle.wrong ?? 'Try once more!';
  if (last) return puzzle.hint ?? puzzle.wrong ?? 'Try once more!';
  return puzzle.wrong ?? 'Try again!';
}

/** The line spoken when the world changes. */
export function successLine(puzzle) {
  return puzzle?.success ?? 'You did it!';
}

/**
 * A gentle nudge for the grown-up corner and tests: what this puzzle is really
 * checking, in words a report can use.
 */
export function puzzleSkill(puzzle) {
  switch (puzzle?.kind) {
    case 'word': return 'reading a word';
    case 'count': return 'counting a group';
    case 'sound': return 'matching a sound to its animal';
    case 'pattern': return 'completing a pattern';
    case 'add': return 'adding two groups';
    case 'blend': return 'blending sounds into a word';
    case 'crossing': return 'counting in order';
    case 'skip': return 'counting by twos';
    case 'groups': return 'counting in groups of five';
    case 'next': return 'counting on to the next number';
    case 'measure': return 'counting and comparing lengths';
    case 'rhythm': return 'listening and copying a rhythm';
    case 'trace': return 'forming letters with the right stroke order';
    case 'lesson': return 'listening to pages of sounds, words and numbers';
    case 'sundial': return 'ordering sunrise, midday and sunset';
    default: return 'problem solving';
  }
}
