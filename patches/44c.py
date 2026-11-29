import io

def edit(path, pairs):
    s = io.open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, f'{path}: {old[:50]!r} x{s.count(old)}'
        s = s.replace(old, new, 1)
    io.open(path, 'w', encoding='utf-8').write(s)

PUZZLE = """  // The Twenty Steps: the counting family's second crossing, further up the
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
    icon: '\U0001fa9c',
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

"""

edit('src/game/worldPuzzles.js', [
    ("  countingOrder, distractorNumber, numberGlyph, skipOrder, skipDistractor,\n  groupOrder, groupDistractor,\n} from './numbers.js';",
     "  countingOrder, distractorNumber, numberGlyph, skipOrder, skipDistractor,\n  groupOrder, groupDistractor, countingRange,\n} from './numbers.js';"),
    ("  // The Twin Spouts: the falls' skip-counting station.",
     PUZZLE + "  // The Twin Spouts: the falls' skip-counting station."),
])

TEST = """
test('the second crossing counts the teens from sixteen to twenty', () => {
  const twenty = puzzleFor('falls-twenty');
  assert.ok(twenty, 'the world has the twenty step crossing');
  assert.equal(twenty.zone, 'falls');
  assert.equal(twenty.kind, 'crossing');
  assert.equal(twenty.subject, 'numbers');
  assert.deepEqual(twenty.sequence, ['16', '17', '18', '19', '20']);
  assert.equal(twenty.answer, '16');

  // Every stone it asks for has a real baked word, and the order is exact.
  for (const id of twenty.sequence) assert.ok(countWord(id), `no baked word for ${id}`);
  let progress = 0;
  for (const id of twenty.sequence) {
    assert.equal(isNextCount(twenty.sequence, progress, id), true, `${id} was not accepted`);
    progress += 1;
  }
  assert.equal(crossingComplete(twenty.sequence, progress), true);

  // The extra stone is a teen that never appears as a step, so no tap on it
  // can skip ahead.
  const ids = twenty.choices.map((c) => c.id);
  assert.equal(new Set(ids).size, ids.length);
  const extra = ids.find((id) => !twenty.sequence.includes(id));
  assert.equal(extra, '13');
  assert.equal(isNextCount(twenty.sequence, 0, extra), false);
  assert.match(twenty.instruction, /sixteen, seventeen, eighteen, nineteen, twenty/i);
  assert.match(twenty.success, /twenty/i);
  assert.match(twenty.instruction, /zap/i);
});
"""

edit('tests/number-crossing.test.js', [
    ("import { WORLD_PUZZLES, PUZZLE_KINDS, puzzleSkill } from '../src/game/worldPuzzles.js';",
     "import { WORLD_PUZZLES, PUZZLE_KINDS, puzzleSkill, puzzleFor } from '../src/game/worldPuzzles.js';"),
    ("  assert.equal(HIGHEST_BAKED, 15);", "  assert.equal(HIGHEST_BAKED, 20);"),
    ("  assert.equal(countWord('10'), 'ten');\n  // Anything that is not a count must not become a number word by accident.\n  assert.equal(countWord('15'), 'fifteen');\n  for (const bad of ['16', '-1', '1.5', 'one', '', '  ', null, undefined]) {",
     "  assert.equal(countWord('10'), 'ten');\n"
     "  // The teens now have words, all the way to twenty.\n"
     "  assert.deepEqual(NUMBER_WORDS.slice(16), ['sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty']);\n"
     "  assert.equal(countWord('15'), 'fifteen');\n  assert.equal(countWord('16'), 'sixteen');\n  assert.equal(countWord('20'), 'twenty');\n"
     "  // Anything that is not a count must not become a number word by accident.\n"
     "  for (const bad of ['21', '-1', '1.5', 'one', '', '  ', null, undefined]) {"),
    ("  assert.equal(isNextCount(crossing.sequence, 0, extra), false);\n});",
     "  assert.equal(isNextCount(crossing.sequence, 0, extra), false);\n});\n" + TEST),
])
print('twenty steps patched')
