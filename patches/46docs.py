import io

p = 'CHANGELOG.md'
s = io.open(p, encoding='utf-8').read()
anchor = '## 0.1.5-beta.33 — 30 November 2026'
assert anchor in s
entry = '''## 0.1.5-beta.34 — 30 November 2026

**The cairn that counts with you.**

- New at Tallybrook Falls: a stack of worn stones plays a counting game. Pip says
a number, and the child zaps the stone carrying the number that comes next —
fifteen, sixteen, seventeen, eighteen, nineteen, twenty.
- Every stone shows a numeral and says its own number when tapped. Each right
answer lifts one more slab into a spiral stair; at twenty the cairn's lantern
lights and the stair is whole to climb.
- A wrong stone never takes a step away: Pip repeats the question, then offers a
hint that counts up one at a time.
- New spoken prompts: one sentence per round (“Sixteen. Which stone comes
next?”), so the number and the question arrive in one breath.

'''
s = s.replace(anchor, entry + anchor, 1)
io.open(p, 'w', encoding='utf-8').write(s)
print('changelog entry added')
