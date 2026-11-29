"""Iteration 40: the Hollow Word Tree, a second blending gate for `cat`."""
import io


def read(path):
    return io.open(path, encoding='utf-8').read()


def write(path, text):
    io.open(path, 'w', encoding='utf-8').write(text)


# 1. The mechanism, assembled from the two fragments.
P = 'src/world/puzzleArt.js'
s = read(P)
builder = read('patches/40-builder-1.js') + read('patches/40-builder-2.js')
ANCHOR = 'function buildRunePath('
assert s.count(ANCHOR) == 1
s = s.replace(ANCHOR, builder.strip('\n') + '\n\n' + ANCHOR, 1)

OLD_ROUTE = "  else if (def.kind === 'blend') mechanism = buildPatternLift(island, def, accent);"
assert OLD_ROUTE in s
NEW_ROUTE = (
    "  else if (def.kind === 'blend') {\n"
    "    // The arch lifts a shelf; the words tree opens a door. One mechanism\n"
    "    // family, but a child should meet a new place rather than a clone.\n"
    "    mechanism = def.mechanism === 'hollow-tree'\n"
    "      ? buildHollowWordTree(island, def, accent)\n"
    "      : buildPatternLift(island, def, accent);\n"
    "  }"
)
s = s.replace(OLD_ROUTE, NEW_ROUTE, 1)
write(P, s)
print('puzzleArt: buildHollowWordTree added and routed')

# 2. The gate.
P = 'src/game/worldPuzzles.js'
s = read(P)
GATE = '''  // The Hollow Word Tree: the second blending station, in the words woods.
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
'''
MARKER = '\n  // The Counting Steps'
assert MARKER in s
s = s.replace(MARKER, '\n' + GATE + MARKER.lstrip('\n'), 1)
write(P, s)
print('worldPuzzles: words-cat added')

# 3. Tests and their counts.
P = 'tests/blending.test.js'
s = read(P).rstrip('\n') + '\n' + read('patches/40-tests.js')
write(P, s)

P = 'tests/worldPuzzles.test.js'
s = read(P)
for old, new in [
    ("assert.equal(WORLD_PUZZLES.length, 8);", "assert.equal(WORLD_PUZZLES.length, 9);"),
    ("test('eight world challenges,", "test('nine world challenges,"),
    ('assert.equal(new Set(PUZZLE_IDS).size, 8);', 'assert.equal(new Set(PUZZLE_IDS).size, 9);'),
]:
    assert old in s, old
    s = s.replace(old, new)
write(P, s)
print('tests: tree assertions appended, world count now 9')

# 4. Changelog, player-facing.
P = 'CHANGELOG.md'
s = read(P)
PH = '_Nothing yet. The next iteration (B-02 growth: a second blending gate) adds its entry here._'
assert PH in s
ENTRY = (
    '**The Hollow Word Tree: a word hides inside an old tree.**\n\n'
    '- A new old tree stands in the whispering woods with three glass panes above\n'
    '  its door. Listen: kuh, ah, tuh! Zap those three sound stones in order and\n'
    '  the panes light up one letter at a time.\n'
    '- Build the whole word and the tree\u2019s door creaks open on a warm,\n'
    '  firefly-lit hollow you can walk into.\n'
    '- A wrong sound never takes a pane back; Pip repeats the sounds and points at\n'
    '  the next one.'
)
s = s.replace(PH, ENTRY, 1)
write(P, s)
print('CHANGELOG: Unreleased entry written')
