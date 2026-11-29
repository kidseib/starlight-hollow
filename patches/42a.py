"""Iteration 42, part A: numbers, the ferry mechanism, and speech wiring."""
import io


def read(path):
    return io.open(path, encoding='utf-8').read()


def write(path, text):
    io.open(path, 'w', encoding='utf-8').write(text)


# 1. Numbers: words to fifteen, and the group-of-five rules.
P = 'src/game/numbers.js'
s = read(P)
OLD_WORDS = """export const NUMBER_WORDS = [
  'zero', 'one', 'two', 'three', 'four', 'five',
  'six', 'seven', 'eight', 'nine', 'ten',
];"""
NEW_WORDS = """export const NUMBER_WORDS = [
  'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine',
  'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen',
];"""
assert OLD_WORDS in s
s = s.replace(OLD_WORDS, NEW_WORDS, 1)
s += '''
/** The groups a child counts on the ferry: five, ten, fifteen. */
export const GROUP_OF_FIVE = ['5', '10', '15'];

/** Group-counting steps: `count` multiples of `step`. */
export function groupOrder(count = 3, step = 5) {
  return Array.from({ length: Math.max(0, count) }, (_, i) => String((i + 1) * step));
}

export function groupStep(sequence, progress = 0) {
  return sequence[Math.max(0, progress)] ?? null;
}

export function groupIsNext(sequence, progress, id) {
  return groupStep(sequence, progress) === id;
}

export function groupComplete(sequence, progress = 0) {
  return sequence.length > 0 && progress >= sequence.length;
}

/**
 * A number that is not a group of five. Counting in fives is the whole lesson,
 * so the single distractor is never a multiple of five.
 */
export function groupDistractor(sequence) {
  const used = new Set(sequence);
  for (let n = 5; n <= HIGHEST_BAKED; n += 1) {
    if (n % 5 !== 0 && !used.has(String(n))) return String(n);
  }
  return '6';
}
'''
write(P, s)
print('numbers: words to fifteen, group helpers added')

# 2. The mechanism and its route.
P = 'src/world/puzzleArt.js'
s = read(P)
builder = read('patches/42-builder.js')
ANCHOR = 'function buildRunePath('
assert s.count(ANCHOR) == 1
s = s.replace(ANCHOR, builder.strip('\n') + '\n\n' + ANCHOR, 1)
ROUTE = "  else if (def.kind === 'skip') mechanism = buildSkipSpouts(island, def, accent);"
assert ROUTE in s
s = s.replace(
    ROUTE,
    "  else if (def.kind === 'groups') mechanism = buildCrateFerry(island, def, accent);\n" + ROUTE,
    1,
)
write(P, s)
print('puzzleArt: buildCrateFerry added and routed')

# 3. Speak and demonstrate numbers for group gates.
P = 'src/game/game.js'
s = read(P)
pairs = [
    (
        "    if ((def.kind === 'blend' || def.kind === 'skip') && def.sequence) this._demoSounds(def);",
        "    if (['blend', 'skip', 'groups'].includes(def.kind) && def.sequence) this._demoSounds(def);",
    ),
    (
        "    const speak = def.kind === 'crossing' || def.kind === 'skip' ? countWord : phonemeSay;",
        "    const speak = ['crossing', 'skip', 'groups'].includes(def.kind) ? countWord : phonemeSay;",
    ),
    (
        "        : def.kind === 'crossing' || def.kind === 'skip' ? countWord(stone.id) : null;",
        "        : ['crossing', 'skip', 'groups'].includes(def.kind) ? countWord(stone.id) : null;",
    ),
    (
        "    : def.kind === 'crossing' || def.kind === 'skip' ? countWord(stone.id) : null;",
        "    : ['crossing', 'skip', 'groups'].includes(def.kind) ? countWord(stone.id) : null;",
    ),
]
for old, new in pairs:
    assert old in s, old
    s = s.replace(old, new)
write(P, s)
print('game: group gates speak and demonstrate their numbers')
