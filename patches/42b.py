"""Iteration 42, part B: the ferry gate, tests, smoke gate and changelog."""
import io


def read(path):
    return io.open(path, encoding='utf-8').read()


def write(path, text):
    io.open(path, 'w', encoding='utf-8').write(text)


# 4. The gate and the kind.
P = 'src/game/worldPuzzles.js'
s = read(P)
s = s.replace(
    "import { countingOrder, distractorNumber, numberGlyph, skipOrder, skipDistractor } from './numbers.js';",
    "import {\n  countingOrder, distractorNumber, numberGlyph, skipOrder, skipDistractor,\n  groupOrder, groupDistractor,\n} from './numbers.js';",
    1,
)
s = s.replace(
    "export const PUZZLE_KINDS = ['word', 'count', 'sound', 'pattern', 'add', 'blend', 'crossing', 'skip'];",
    "export const PUZZLE_KINDS = ['word', 'count', 'sound', 'pattern', 'add', 'blend', 'crossing', 'skip', 'groups'];",
    1,
)
s = s.replace(
    "    case 'skip': return 'counting by twos';",
    "    case 'skip': return 'counting by twos';\n    case 'groups': return 'counting in groups of five';",
    1,
)
GATE = read('patches/42-gate.js')
MARKER = '\n  // ------------------------------------------------------- Tallybrook Falls --'
assert MARKER in s
s = s.replace(MARKER, '\n' + GATE + MARKER.lstrip('\n'), 1)
write(P, s)
print('worldPuzzles: falls-fives added, kind groups registered')

# 5. Counts in existing tests, and the new suite.
P = 'tests/worldPuzzles.test.js'
s = read(P)
for old, new in [
    ("assert.equal(WORLD_PUZZLES.length, 10);", "assert.equal(WORLD_PUZZLES.length, 11);"),
    ("test('ten world challenges,", "test('eleven world challenges,"),
    ('assert.equal(new Set(PUZZLE_IDS).size, 10);', 'assert.equal(new Set(PUZZLE_IDS).size, 11);'),
    ("  assert.equal(puzzlesInZone('falls').length, 3, 'the falls teaches counting, crossing and skip counting');",
     "  assert.equal(puzzlesInZone('falls').length, 4, 'the falls teaches counting, crossing, skip counting and groups of five');"),
]:
    assert old in s, old
    s = s.replace(old, new)
write(P, s)

P = 'tests/number-crossing.test.js'
s = read(P)
assert 'assert.equal(HIGHEST_BAKED, 10);' in s
s = s.replace('assert.equal(HIGHEST_BAKED, 10);', 'assert.equal(HIGHEST_BAKED, 15);')
s = s.replace(
    "  for (const bad of ['11', '-1', '1.5', 'one', '', '  ', null, undefined]) {",
    "  assert.equal(countWord('15'), 'fifteen');\n"
    "  for (const bad of ['16', '-1', '1.5', 'one', '', '  ', null, undefined]) {",
    1,
)
write(P, s)
write('tests/group-fives.test.js', read('patches/42-tests.js'))
print('tests: group-fives suite added, counts updated')

# 6. The smoke gate: wait for the real state, allow one extra press, keep failing.
P = 'scripts/smoke.mjs'
s = read(P)
OLD = """await page.click('#play-btn');
await page.waitForTimeout(settleMs);"""
NEW = """await page.click('#play-btn');
// A fixed sleep is a race: a loaded runner can take longer than any guess, and
// a click can be swallowed while the renderer warms up. Wait for the real play
// state instead (bounded, so a game that cannot start still fails), and press
// Play once more only if the game is still on the title.
const playStart = Date.now();
const playState = () => (window.__starlight?.game?.state ?? null) === 'play';
let reached = await page.waitForFunction(playState, null, { timeout: 30000 })
  .then(() => true)
  .catch(() => false);
let clickRetried = false;
if (!reached) {
  clickRetried = true;
  await page.click('#play-btn').catch(() => {});
  reached = await page.waitForFunction(playState, null, { timeout: 20000 })
    .then(() => true)
    .catch(() => false);
}
await page.waitForTimeout(Math.min(settleMs, 2000));
const playWaitMs = Date.now() - playStart;"""
assert OLD in s
s = s.replace(OLD, NEW, 1)
OLD_SUM = """  loadMs,
  state: report.state,"""
NEW_SUM = """  loadMs,
  playWaitMs,
  clickRetried,
  state: report.state,"""
assert OLD_SUM in s
s = s.replace(OLD_SUM, NEW_SUM, 1)
write(P, s)
print('smoke: waits for play state, one retry click, reports timing')

# 7. Changelog.
P = 'CHANGELOG.md'
s = read(P)
PH = '_Nothing yet. The next iteration (B-12 growth: a group-of-five crossing) adds its entry here._'
assert PH in s
ENTRY = (
    '**The Crate Ferry: count in fives across the water.**\n\n'
    '- A little ferry waits at the falls with a crane and a raft. Listen: five,\n'
    '  ten, fifteen! Zap the number stones in fives and each group loads five\n'
    '  crates aboard.\n'
    '- Fill the ferry and the far bank lanterns light up.\n'
    '- A wrong number never unloads a crate; Pip counts in fives again and points\n'
    '  at the next group.'
)
s = s.replace(PH, ENTRY, 1)
write(P, s)
print('CHANGELOG: ferry entry written')
