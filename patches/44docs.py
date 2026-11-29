import io

MAIN = 'main'

def edit(path, pairs, once=True):
    s = io.open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert old in s, f'{path}: missing {old[:50]!r}'
        if once:
            assert s.count(old) == 1, f'{path}: ambiguous {old[:50]!r} x{s.count(old)}'
        s = s.replace(old, new, 1)
    io.open(path, 'w', encoding='utf-8').write(s)

DOC = '''# Iteration 44 \u2014 headroom restored, and counting to twenty

Release: [0.1.5-beta.29](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.29).\nPipeline run 46316310063, all six jobs green.\n\n## Draw calls, measured\n\nA 16-step yaw sweep on a fresh save at 1280x720 found the hub's `HubGrowth`\ngroup (13 lantern posts, 26 flagstones, six planters, bunting, roof treeline)\nwas 604 unmerged meshes and ~337 calls in one view. Each item is now merged\ninside its own holder with the existing `mergeStatic`, keeping only what moves:\nthe lantern glass, roof and glow, the planter flowers and the flag cloth.\n\n| frame | before | after |\n| --- | --- | --- |\n| worst first-person yaw (local, spawn) | 806 | 674 |\n| establishing view (local) | 904 | 765 |\n| CI graded play frame, 3 runs | 897 (beta.28) | 757 / 753 / 757 |\n| CI title frame, 3 runs | not measured | 761 / 757 / 761 |\n\nAll three smoke runs were on one commit (`5b7a360`) and all passed; the budget\nstayed 900. Margin is now at least **139 calls** on the establishing frame and\n143 on the graded frame. The establishing frame is sampled on the title screen\nbefore Play and is report-only; the gate still enforces 900 on the graded play\nframe.\n\n## The Twenty Steps\n\nThe falls' second crossing: five stones carved 16, 17, 18, 19, 20, plus a 13\nstone that is never a step. Counting order is exact and progress only moves\nforward. Crossings now get the same spoken demonstration after the instruction\nthat blending and skip-counting already had \u2014 `_demoSounds` previously skipped\n`crossing` \u2014 and the words sixteen to twenty are baked like every other count.\n\n168 tests pass (one new test for the teens crossing and the twenty word), the\nbundle is 981.65 kB / 267.87 kB gzip inside the 1,050/300 budget, and the voice\nscript is 586 lines.\n\n## Cleanup\n\nThe iteration 43 helper workflows and patch scripts are gone from `main`\n(`iter43.yml`, `docs43.yml`, `patches_docs43.py`, `patches/43*.py`) together\nwith this iteration's helpers. The release pipeline is untouched.\n\n## Open\n\nNobody has listened to any clip: invented-name pronunciation, letter sounds,\nnumber words through twenty, the cat blend, Twin Spouts, Crate Ferry and the\nnew sixteen-to-twenty lines are unverified by ear. No child playtest and no\nAndroid hardware run.\n'''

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

edit('ROADMAP.md', [('''- Iteration 43: four-chip HUD with bud pips; painter-drawn pad slab and market
  cards; garden posies and market stall merged (897/896/898 draw calls on three
  independent smoke runs); beta.28 published.''', '''- Iteration 43: four-chip HUD with bud pips; painter-drawn pad slab and market
  cards; garden posies and market stall merged (897/896/898 draw calls on three
  independent smoke runs); beta.28 published.
- Iteration 44: hub growth merged (worst local frame 806\u2192674, CI 757/753/757 on
  one commit); The Twenty Steps counts to twenty; spoken counting demonstration
  for every crossing; beta.29 published.''')])

HAND = io.open('HANDOFF.md', encoding='utf-8').read()
old_release = '- **Latest published release: [0.1.5-beta.28]'
assert old_release in HAND
start = HAND.index(old_release)
line_end = HAND.index('\n', start)
HAND = HAND[:start] + ('- **Latest published release: [0.1.5-beta.29](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.29)** '
                       '\u2014 run 46316310063, all six jobs green. CI play frame 757/753/757 and title frame '
                       '761/757/761 on commit 5b7a360 (143/139 calls of margin under 900).') + HAND[line_end:]

old_next = '## Next concrete action: count to twenty at the Counting Steps'
assert old_next in HAND
HAND = HAND.replace(old_next, '''## Next concrete action: the third blending word

Counting now runs one to twenty (beta.29). Next: the third blending word for the
Sound Arch family, with the same rules \u2014 exact phonemes, no invented sounds,
distractors that are never a valid next sound, forward-only progress, and the
spoken demonstration after the instruction. Then B-06/B-07/B-10.''', 1)
if '43-hud-pads.md' not in HAND:
    HAND = HAND.replace('docs/iterations/44-twenty-steps.md', 'docs/iterations/44-twenty-steps.md, docs/iterations/43-hud-pads.md', 1)
io.open('HANDOFF.md', 'w', encoding='utf-8').write(HAND)
print('docs written')
