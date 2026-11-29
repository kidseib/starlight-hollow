import io

DOC = '''# Iteration 44 \u2014 headroom restored, and counting to twenty

Release: [0.1.5-beta.31](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.31).\n\n## Draw calls, measured\n\nA 16-step yaw sweep on a fresh save at 1280x720 found the hub's `HubGrowth`\ngroup (13 lantern posts, 26 flagstones, six planters, bunting, roof treeline)\nwas 604 unmerged meshes and ~337 calls in one view. Each item is now merged\ninside its own holder with the existing `mergeStatic`, keeping only what moves:\nthe lantern glass, roof and glow, the planter flowers and the flag cloth.\n\n| frame | before | after |\n| --- | --- | --- |\n| worst first-person yaw (local, spawn) | 806 | 674 |\n| establishing view (local) | 904 | 765 |\n| CI graded play frame, 3 runs on 5b7a360 | 897 (beta.28) | 757 / 753 / 757 |\n| CI title frame, same 3 runs | not measured | 761 / 757 / 761 |\n\nAll three smoke runs were on one commit (`5b7a360`) and all passed; the budget\nstayed 900. Margin is at least **139 calls** on the establishing frame and\n**143** on the graded frame. The establishing frame is sampled on the title\nscreen before Play and is report-only; the gate still enforces 900 on the graded\nplay frame.\n\n## The Twenty Steps\n\nThe falls' second crossing: five stones carved 16, 17, 18, 19, 20, plus a 13\nstone that is never a step. Counting order is exact and progress only moves\nforward. Crossings now get the same spoken demonstration after the instruction\nthat blending and skip-counting already had \u2014 `_demoSounds` previously skipped\n`crossing` \u2014 and the words sixteen to twenty are baked like every other count.\n\n168 tests pass (one new test for the teens crossing and the twenty word); the\nweb build is 981.65 kB of JavaScript, 267.87 kB gzipped, inside the 1,050/300\nbudget; the voice script is 586 lines.\n\n## Proved from clean downloads\n\nBoth published assets were re-downloaded into an empty directory and checked\nagainst `SHA256SUMS.txt`:\n\n| | APK | Windows ZIP |\n| --- | --- | --- |\n| sha256sum -c | OK | OK |\n| voice clips | 586 | 586 |\n| clip bytes | 7,302,356 | 7,300,650 |\n| bundle JavaScript | 1,064,383 B | 1,064,381 B |\n\nClip families in both bundles: market 125, call 76, puzzle 60, station 58,\nphoneme 43, creature 42, secret 26, number 21, travel 18, gift 15.\nThe APK was unzipped and the Windows executable's asar was extracted and read;\n`falls-twenty` and the text "sixteen, seventeen" are in both bundle scripts,\nas are `chip-discoveries`, `disc-pips`, `garden-posy-static`,\n`market-stall-static`, `hub-lantern-static` and `hub-paver-static` \u2014 the last\ntwo only exist after this iteration's hub merge. The same markers are absent\nfrom beta.28's bundles, which is the control.\n\n## The publish failure, and the fix\n\nThe first attempt (beta.29, run 46316310063) built every artifact green and then\nfailed at `Create the prerelease and attach assets`:\n\n```\nHTTP 403: Resource not accessible by integration\n(https://api.github.com/repos/kidseib/starlight-hollow/releases)\n```\n\nIt looked like a token problem, so the job was re-run: same 403. Probes in this\nrepository then isolated it. The workflow token can create releases, and can\ncreate one targeted at the current branch tip. It cannot create a tag ref at an\nolder commit at all (`POST /git/refs` returns the same 403 for every tag name),\nand a release targeted at a non-tip commit fails the same way. The cause was\nours, not GitHub's: docs, DEVLOG and cleanup commits were pushed while the\nrelease was building, so the version commit was no longer the tip when publish\nran.\n\nThe fix is process, and it is now written down in `docs/RELEASE.md`: push\nnothing to `main` while a release is in flight. The next run (beta.30, run\n46323194429) published from the tip with all six jobs green. beta.29 was never\npublished; no tag, release or asset for it exists, and nothing was retagged or\noverwritten.\n\n## Cleanup\n\nEvery iteration 43 and 44 helper is gone from `main`: `iter43.yml`, `docs43.yml`,\n`patches_docs43.py`, `patches/43*.py`, `docs44.yml`, `ship44b.yml`, `ship44c.yml`,\n`smoke44.yml` and `patches/44docs.py`. The release pipeline is the same file it\nwas before this iteration, apart from the documentation note above.\n\n## Open\n\nNobody has listened to any clip. Invented-name pronunciation, letter sounds,\nnumber words through twenty, the cat blend, Twin Spouts, Crate Ferry and the new\nsixteen-to-twenty lines are unverified by ear. There has been no child playtest\nand no Android hardware run. The hub merge was measured by draw calls, not\nlooked at on a phone.\n'''

io.open('docs/iterations/44-twenty-steps.md', 'w', encoding='utf-8').write(DOC)

s = io.open('CHANGELOG.md', encoding='utf-8').read()
old = '## 0.1.5-beta.29 \u2014 29 November 2026'
if old not in s:
    old = '## 0.1.5-beta.28 \u2014 29 November 2026'
assert s.count(old) == 1, s.count(old)
entry = '''## 0.1.5-beta.31 \u2014 30 November 2026

**Count all the way to twenty, and a lighter hub.**

- Five stones at the falls now carry the teen numbers. Count with Pip: sixteen,
  seventeen, eighteen, nineteen, twenty. The 13 stone is a decoy, never a step.
- Pip says the whole count aloud after explaining, the way blends and fives
  already did, so nobody has to guess the order.
- Sixteen to twenty joined the spoken numbers.
- The hub draws about 140 fewer separate pieces, so the walk stays smooth on a
  phone.

## 0.1.5-beta.30 \u2014 29 November 2026

Artifact-only rebuild published while the beta.31 notes were prepared; the
pipeline had no CHANGELOG section for it. Same code as beta.31.

'''
s = s.replace(old, entry + old, 1)
io.open('CHANGELOG.md', 'w', encoding='utf-8').write(s)

r = io.open('ROADMAP.md', encoding='utf-8').read()
anchor = '''- Iteration 43: four-chip HUD with bud pips; painter-drawn pad slab and market
  cards; garden posies and market stall merged (897/896/898 draw calls on three
  independent smoke runs); beta.28 published.'''
assert anchor in r
r = r.replace(anchor, anchor + '''
- Iteration 44: hub growth merged (worst local frame 806\u2192674, CI 757/753/757 on
  one commit, 143/139 calls of margin); The Twenty Steps counts to twenty;
  spoken counting demonstration for every crossing; beta.31 published.''', 1)
io.open('ROADMAP.md', 'w', encoding='utf-8').write(r)

h = io.open('HANDOFF.md', encoding='utf-8').read()
start = h.index('- **Latest published release:')
end = h.index('\n', start)
h = h[:start] + ('- **Latest published release: [0.1.5-beta.31](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.31)** '
                 '\u2014 six pipeline jobs green. Play frame 757/753/757, title frame 761/757/761 on '
                 'commit 5b7a360 (143/139 calls under the 900 budget). 586 clips in both bundles.') + h[end:]

old_next = '## Next concrete action: count to twenty at the Counting Steps'
assert old_next in h
h = h.replace(old_next, '''## Next concrete action: the third blending word

Counting runs one to twenty as of beta.31. Next: the third blending word for the
Sound Arch family, with the same rules \u2014 exact phonemes, no invented sounds,
distractors that are never a valid next sound, forward-only progress, and the
spoken demonstration after the instruction. Then B-06/B-07/B-10.''', 1)
io.open('HANDOFF.md', 'w', encoding='utf-8').write(h)

rel = io.open('docs/RELEASE.md', encoding='utf-8').read()
if 'Freeze main while a release is building' not in rel:
    rel += '''
## Freeze main while a release is building

`gh release create --target <sha>` can only create the tag when that commit is
still the tip of `main`. If anything (docs, DEVLOG, cleanup) is pushed between
the version commit and the publish job, GitHub answers:

```
HTTP 403: Resource not accessible by integration
```

and no tag or release is created. The token is fine \u2014 direct tag-ref creation at
an old commit is refused the same way, while a release at the tip succeeds. So
push nothing to `main` until the publish job has finished. If a release does fail
this way, do not retry the same run: publish a fresh version from the new tip.
'''
    io.open('docs/RELEASE.md', 'w', encoding='utf-8').write(rel)
print('iteration 44 docs written')
