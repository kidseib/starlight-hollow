import io

def edit(path, pairs):
    s = io.open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, f'{path}: {old[:40]!r}'
        s = s.replace(old, new, 1)
    io.open(path, 'w', encoding='utf-8').write(s)

DOC = '''# Iteration 44 \u2014 headroom restored, and counting to twenty

Release: v0.1.5-beta.29 (published from a green release run).\n\n## Draw calls, measured\n\nA 16-step yaw sweep on a fresh save at 1280x720 found the hub's `HubGrowth`\ngroup (13 lantern posts, 26 flagstones, six planters, bunting, treeline) was\n604 unmerged meshes and ~337 calls in one view. Each item is now merged inside\nits own holder with `mergeStatic`, keeping only what animates (lantern glass,\nroof and glow; planter flowers; flag cloth).\n\n| frame | before | after |\n| --- | --- | --- |\n| worst first-person yaw (local, spawn) | 806 | 674 |\n| establishing view (local) | 904 | 765 |\n| CI graded play frame (3 runs) | 897 | 757 / 753 / 757 |\n| CI title frame (3 runs) | n/a | 761 / 757 / 761 |\n\nAll three smoke runs were on one commit (5b7a360) and all passed; the budget\nstayed 900. Margin is now at least **139 calls** on both frames, and the\nestablishing shot is measured on the title screen before Play (report-only, it\nnever gates).\n\n## The Twenty Steps\n\nThe falls' second crossing: five stones carved 16, 17, 18, 19 and 20, with a\n13 stone that is never a step. Counting order is enforced exactly, progress\nonly moves forward, and Pip now speaks the whole run after the instruction for\n**crossings** as well as blends and skip-counting, so the child hears\nsixteen\u2026twenty before choosing. Voice words sixteen to twenty are baked, with\nthe same clip for every count everywhere.\n\n168 tests pass (one new test for the teens crossing and the twenty word), the\nbundle is 981.65 kB / 267.87 kB gzip inside the 1,050/300 budget, and the voice\nscript is 586 lines.\n\n## Open\n\nNobody has listened to any clip: invented-name pronunciation, letter sounds,\nnumber words through twenty, the cat blend, Twin Spouts, Crate Ferry and the\nnew sixteen-to-twenty lines are all unverified by ear. No child playtest and no\nAndroid hardware run.\n'''
io.open('docs/iterations/44-twenty-steps.md', 'w', encoding='utf-8').write(DOC)

edit('CHANGELOG.md', [('## 0.1.5-beta.28 \u2014 29 November 2026', '''## 0.1.5-beta.29 \u2014 29 November 2026

**Count all the way to twenty, and a lighter hub.**

- Five new stones at the falls carry the teen numbers. Count with Pip:
  sixteen, seventeen, eighteen, nineteen, twenty! Each correct stone rises.
- Pip now says the whole count aloud after explaining, so nobody has to guess
  the order.
- The hub draws about 140 fewer little pieces, which keeps the walk smooth on
  a phone.

## 0.1.5-beta.28 \u2014 29 November 2026''')])

s = io.open('HANDOFF.md', encoding='utf-8').read()
old = '## Next concrete action: count to twenty at the Counting Steps'
assert s.count(old) == 1
new = '''## Next concrete action: the third blending word

Counting now runs one to twenty (beta.29). Next: the third blending word for the\nSound Arch family, with the same rules \u2014 exact phonemes, no invented sounds,\ndistractors that are never a valid next sound, forward-only progress, and the\nspoken demonstration after the instruction. Then B-06/B-07/B-10.'''
s = s.replace(old, new, 1)
s = s.replace('docs/iterations/43-hud-pads.md', 'docs/iterations/44-twenty-steps.md (iteration 44), docs/iterations/43-hud-pads.md', 1)
io.open('HANDOFF.md', 'w', encoding='utf-8').write(s)

edit('ROADMAP.md', [('## Done\n', '''## Done

- Iteration 44: hub growth merged (worst frame 806\u2192674, CI 757/753/757 on
  one commit), The Twenty Steps to twenty, spoken counting demonstration.
''')])
print('docs written')
