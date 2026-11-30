import io

doc = io.open('docs/iterations/45-tide-pool.md', encoding='utf-8').read()
pairs = [
    ('| graded play frame | 757 / 753 / 757 | **755** |', '| graded play frame | 757 / 753 / 757 | **757** |'),
    ('| title frame | 761 / 757 / 761 | **759** |', '| title frame | 761 / 757 / 761 | **760** |'),
    ('| margin under 900 | 143 / 139 | **145** |', '| margin under 900 | 143 / 139 | **143** |'),
]
for old, new in pairs:
    assert old in doc, old
    doc = doc.replace(old, new, 1)
note = ('These are the released beta.33 run\'s own numbers (run 46332334787, smoke job\n'
        '141565004757). The beta.32 run on the same code measured 755 play and 759 title;\n'
        'both are under the unchanged 900 budget.\n\n')
anchor = 'The gate still fails at 900'
assert anchor in doc
doc = doc.replace(anchor, note + anchor, 1)
io.open('docs/iterations/45-tide-pool.md', 'w', encoding='utf-8').write(doc)

h = io.open('HANDOFF.md', encoding='utf-8').read()
old = 'Play frame 755, title frame 759 (145 calls under the 900 budget)'
assert old in h
h = h.replace(old, 'Play frame 757, title frame 760 (143 calls under the 900 budget)', 1)
io.open('HANDOFF.md', 'w', encoding='utf-8').write(h)

r = io.open('ROADMAP.md', encoding='utf-8').read()
old = 'word and the first digraph (`fish`); 755/759 draw calls (145 under 900), 171'
assert old in r
r = r.replace(old, 'word and the first digraph (`fish`); 757/760 draw calls (143 under 900), 171', 1)
io.open('ROADMAP.md', 'w', encoding='utf-8').write(r)

io.open('docs/iterations/45-smoke-correction.md', 'w', encoding='utf-8').write('''# Iteration 45 \u2014 smoke correction

The iteration-45 entry above quotes 755 play and 759 title as beta.33's smoke
numbers. Those were beta.32's, measured on the same code; the entry was written
from the earlier run before beta.33 finished.

The released beta.33 run (46332334787, smoke job 141565004757) measured:

- graded play frame **757** (peak 757)
- title frame **760**

Both are 143 calls under the unchanged 900 budget, and the gate still fails at
900. Nothing else in the entry changes: 171 tests, 593 clips in both bundles,
7,465,794 bytes of clips in the APK and 7,463,401 in the Windows asar, the
`cove-tide` / `tide-pool` markers in both bundles, and the human-ear gap.
''')
print('smoke numbers corrected')
