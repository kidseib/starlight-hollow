import io

def edit(path, pairs):
    s = io.open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, f'{path}: {old[:50]!r} x{s.count(old)}'
        s = s.replace(old, new, 1)
    io.open(path, 'w', encoding='utf-8').write(s)

edit('src/game/numbers.js', [
    ("  'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen',\n];",
     "  'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen',\n"
     "  'sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty',\n];"),
    ('/** Counting order for a crossing of `length` steps: "1"\u2026"5". */\nexport function countingOrder(length = 5) {\n  return Array.from({ length: Math.max(0, length) }, (_, i) => String(i + 1));\n}',
     '/** Counting order for a crossing of `length` steps: "1"\u2026"5". */\nexport function countingOrder(length = 5) {\n  return Array.from({ length: Math.max(0, length) }, (_, i) => String(i + 1));\n}\n\n'
     '/**\n * A run of counting steps that starts higher up: the teens from sixteen.\n * `countingRange(16, 5)` is "16"\u2026"20". Used by the second crossing, where the\n * child has already counted one to five and now counts the teens to twenty.\n */\nexport function countingRange(start = 1, length = 5) {\n  const first = Math.max(0, Math.floor(start));\n  return Array.from({ length: Math.max(0, length) }, (_, i) => String(first + i));\n}\n\n/** The counting steps that take a child from sixteen to twenty. */\nexport const TEENS_TO_TWENTY = countingRange(16, 5);'),
])

edit('src/game/game.js', [
    ("    if (['blend', 'skip', 'groups'].includes(def.kind) && def.sequence) this._demoSounds(def);",
     "    // The counting families speak their whole run after the instruction, so a\n"
     "    // child hears sixteen\u2026twenty before choosing. The blend arch does the same\n"
     "    // with its phonemes, and never before Pip has finished the explaining line.\n"
     "    if (['blend', 'crossing', 'skip', 'groups'].includes(def.kind) && def.sequence) this._demoSounds(def);"),
])

edit('tests/group-fives.test.js', [
    ("test('the number words reach fifteen, so 5, 10 and 15 are all spoken', () => {\n  assert.equal(NUMBER_WORDS.length, 16);\n  assert.equal(HIGHEST_BAKED, 15);\n  assert.equal(countWord('10'), 'ten');\n  assert.equal(countWord('15'), 'fifteen');\n  assert.equal(countWord('16'), null, 'no clip is baked for sixteen');\n});",
     "test('the number words reach twenty, so 5, 10 and 15 are all spoken', () => {\n  assert.equal(NUMBER_WORDS.length, 21);\n  assert.equal(HIGHEST_BAKED, 20);\n  assert.equal(countWord('10'), 'ten');\n  assert.equal(countWord('15'), 'fifteen');\n  assert.equal(countWord('16'), 'sixteen');\n  assert.equal(countWord('20'), 'twenty');\n  assert.equal(countWord('21'), null, 'no clip is baked for twenty-one');\n});"),
])

edit('tests/worldPuzzles.test.js', [
    ("test('eleven world challenges, at least one in every world, and several kinds', () => {\n  assert.equal(WORLD_PUZZLES.length, 11);\n  assert.equal(new Set(PUZZLE_IDS).size, 11);",
     "test('twelve world challenges, at least one in every world, and several kinds', () => {\n  assert.equal(WORLD_PUZZLES.length, 12);\n  assert.equal(new Set(PUZZLE_IDS).size, 12);"),
    ("  // The falls is the number world, so it holds the counting gate and the crossing.\n  assert.equal(puzzlesInZone('falls').length, 4, 'the falls teaches counting, crossing, skip counting and groups of five');",
     "  // The falls is the number world: the counting gate, the crossing, the teens\n  // crossing to twenty, skip counting and groups of five.\n  assert.equal(puzzlesInZone('falls').length, 5, 'the falls teaches counting, crossing, teens to twenty, skip counting and groups of five');"),
])
print('numbers, game and two suites patched')
