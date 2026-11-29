"""Iteration 41: the Twin Spouts, a skip-counting-by-twos station in the falls."""
import io


def read(path):
    return io.open(path, encoding='utf-8').read()


def write(path, text):
    io.open(path, 'w', encoding='utf-8').write(text)


# 1. Rules: the skip-twos helpers.
P = 'src/game/numbers.js'
s = read(P)
s += '''
/** The even numbers a child skip-counts in the falls: 2, 4, 6, 8, 10. */
export const SKIP_BY_TWOS = ['2', '4', '6', '8', '10'];

/** Skip-counting steps: `count` numbers, each `step` beyond the last. */
export function skipOrder(step = 2, count = 5) {
  return Array.from({ length: Math.max(0, count) }, (_, i) => String((i + 1) * step));
}

/** The next number a skip-counting station waits for, or null when done. */
export function skipStep(sequence, progress = 0) {
  return sequence[Math.max(0, progress)] ?? null;
}

export function skipIsNext(sequence, progress, id) {
  return skipStep(sequence, progress) === id;
}

export function skipComplete(sequence, progress = 0) {
  return sequence.length > 0 && progress >= sequence.length;
}

/**
 * A number that is not a step of this sequence. For a multiples-of-two walk it
 * is always odd, so a distractor can never look like a valid next step.
 */
export function skipDistractor(sequence) {
  const used = new Set(sequence);
  for (let n = 1; n <= HIGHEST_BAKED; n += 2) {
    if (!used.has(String(n))) return String(n);
  }
  return '1';
}
'''
write(P, s)
print('numbers: skip helpers added')

# 2. The mechanism and its route.
P = 'src/world/puzzleArt.js'
s = read(P)
builder = read('patches/41-builder.js')
ANCHOR = 'function buildRunePath('
assert s.count(ANCHOR) == 1
s = s.replace(ANCHOR, builder.strip('\n') + '\n\n' + ANCHOR, 1)
ROUTE_ANCHOR = "  else if (def.kind === 'crossing') mechanism = buildCountCrossing(island, def, accent, palette);"
assert ROUTE_ANCHOR in s
s = s.replace(
    ROUTE_ANCHOR,
    "  else if (def.kind === 'skip') mechanism = buildSkipSpouts(island, def, accent);\n" + ROUTE_ANCHOR,
    1,
)
write(P, s)
print('puzzleArt: buildSkipSpouts added and routed')

# 3. Speak and demonstrate numbers for skip gates.
P = 'src/game/game.js'
s = read(P)
replacements = [
    (
        "    if (def.kind === 'blend' && def.sequence) this._demoSounds(def);",
        "    if ((def.kind === 'blend' || def.kind === 'skip') && def.sequence) this._demoSounds(def);",
    ),
    (
        "    const speak = def.kind === 'crossing' ? countWord : phonemeSay;",
        "    const speak = def.kind === 'crossing' || def.kind === 'skip' ? countWord : phonemeSay;",
    ),
    (
        "        : def.kind === 'crossing' ? countWord(stone.id) : null;",
        "        : def.kind === 'crossing' || def.kind === 'skip' ? countWord(stone.id) : null;",
    ),
    (
        "    : def.kind === 'crossing' ? countWord(stone.id) : null;",
        "    : def.kind === 'crossing' || def.kind === 'skip' ? countWord(stone.id) : null;",
    ),
]
for old, new in replacements:
    assert old in s, old
    s = s.replace(old, new)
write(P, s)
print('game: skip gates speak and demonstrate their numbers')

# 4. The gate.
P = 'src/game/worldPuzzles.js'
s = read(P)
s = s.replace(
    "import { countingOrder, distractorNumber, numberGlyph } from './numbers.js';",
    "import { countingOrder, distractorNumber, numberGlyph, skipOrder, skipDistractor } from './numbers.js';",
    1,
)
s = s.replace(
    "export const PUZZLE_KINDS = ['word', 'count', 'sound', 'pattern', 'add', 'blend', 'crossing'];",
    "export const PUZZLE_KINDS = ['word', 'count', 'sound', 'pattern', 'add', 'blend', 'crossing', 'skip'];",
    1,
)
s = s.replace(
    "    case 'crossing': return 'counting in order';",
    "    case 'crossing': return 'counting in order';\n    case 'skip': return 'counting by twos';",
    1,
)
GATE = read('patches/41-gate.js')
MARKER = '\n  // ------------------------------------------------------- Tallybrook Falls --'
assert MARKER in s
s = s.replace(MARKER, '\n' + GATE + MARKER.lstrip('\n'), 1)
write(P, s)
print('worldPuzzles: falls-spouts added, kind skip registered')

# 5. Tests.
P = 'tests/worldPuzzles.test.js'
s = read(P)
for old, new in [
    ("assert.equal(WORLD_PUZZLES.length, 9);", "assert.equal(WORLD_PUZZLES.length, 10);"),
    ("test('nine world challenges,", "test('ten world challenges,"),
    ('assert.equal(new Set(PUZZLE_IDS).size, 9);', 'assert.equal(new Set(PUZZLE_IDS).size, 10);'),
    ("  assert.equal(puzzlesInZone('falls').length, 2, 'the falls teaches counting and crossing');",
     "  assert.equal(puzzlesInZone('falls').length, 3, 'the falls teaches counting, crossing and skip counting');"),
]:
    assert old in s, old
    s = s.replace(old, new)
write(P, s)
write('tests/skip-counting.test.js', read('patches/41-tests.js'))
print('tests: skip-counting suite added, counts updated')

# 6. Changelog.
P = 'CHANGELOG.md'
s = read(P)
PH = '_Nothing yet. The next iteration (B-12 growth: skip counting by twos) adds its entry here._'
assert PH in s
ENTRY = (
    '**The Twin Spouts: count by twos and wake the falls.**\n\n'
    '- Five spouts sleep on the cliff above a wooden flume. Listen: two, four,\n'
    '  six, eight, ten! Zap the number stones in twos and each spout pours.\n'
    '- Count every spout awake and the streams join, the flume fills, and a\n'
    '  little lantern boat sails down into a glowing pool.\n'
    '- A wrong number never closes a spout; Pip counts by twos again and points\n'
    '  at the next one.'
)
s = s.replace(PH, ENTRY, 1)
write(P, s)
print('CHANGELOG: skip-count entry written')
