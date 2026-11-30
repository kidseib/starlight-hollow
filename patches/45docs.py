import io, os

DOC = '''# Iteration 45 \u2014 the Whispering Tide Pool

Release: [0.1.5-beta.33](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.33).\nThe third blending word is playable at Pebblecount Cove; the run id and the\nclean-download clip counts are recorded in `DEVELOPMENT_LOG.md`.\n\n## What was built\n\nThree sounds, three shells, one very sleepy pool. The child hears fff \u2014 ih \u2014 shh,\nzaps the shells in that order, and the water rises with each sound. When *fish*\nis whole the pool brims over, a small orange fish rises and swims a slow circle,\nand drops fall back into the basin. The reward is the place itself waking up,\nplus the usual sparkles and banner.\n\nThis is also the first word with a digraph. `sh` is two letters and one sound,\nso a child who has already built *sun* and *cat* meets a new idea by listening\nrather than reading. The sound pack already had `sh` as one of the 44 phonemes;\nthe word bank gained a `DIGRAPH_WORDS` list next to the pure CVC words so the\n"three letters, three sounds" invariant of the CVC bank stays true and tested.\n\nSame rules as the other two gates: exact phonemes, a decoy (`p`) that can never\nadvance a step, forward-only progress, a spoken demonstration after the\ninstruction, a hint that repeats the sounds, and the shared aim-and-press input\npath for keyboard, mouse, controller and touch. No reading is needed to start.\n\n## Measured\n\n| | before (beta.31) | after (beta.33) |\n| --- | --- | --- |\n| graded play frame | 757 / 753 / 757 | **755** |\n| title frame | 761 / 757 / 761 | **759** |\n| margin under 900 | 143 / 139 | **145** |\n| tests | 168 | **171** |\n| web bundle | 981.65 kB / 267.87 kB gz | **986.33 kB / 269.11 kB gz** |\n| voice script | 586 lines | **593 lines** |\n| clips per package | 586 | **593** |\n\nThe gate still fails at 900 on the graded play frame; the budget is unchanged.\nNew lines baked for this station: the instruction, hint, success, wrong and\ntravel line, plus the word *fish*. The new mechanism adds no measurable cost to\nthe graded frame because it lives in the cove, but its meshes are counted in the\ncove itself: a stone rim, a basin, three shell sockets, a fish and seven splash\ndrops.\n\n## The release-notes gap\n\nbeta.32 was built and published green from the same source, but its notes said\nthere was no CHANGELOG section: the entry is written before the version is\nchosen, and beta.32's run started before the entry existed. It was not retagged\nor edited. beta.33 exists solely to publish the same code with real notes. Both\nstay published; this is the second time that ordering bit, so the release\nchecklist in `docs/RELEASE.md` now says: the CHANGELOG entry for the next\nversion goes in *before* the release is dispatched.\n\n## Open\n\nNobody has listened to any clip. The new lines that need your ear are the\ninstruction ("This tide pool is fast asleep..."), the hint, the success line,\nthe wrong line, the travel line, and the word clip *fish* \u2014 in particular\nwhether "fff... ih... shh" reads as three sounds rather than one run-on, and\nwhether Kokoro makes *shh* a single sound instead of "ess-aitch". No child\nplaytest and no Android hardware run.\n'''

io.open('docs/iterations/45-tide-pool.md', 'w', encoding='utf-8').write(DOC)

s = io.open('CHANGELOG.md', encoding='utf-8').read()
anchor = '## 0.1.5-beta.31 \u2014 30 November 2026'
assert s.count(anchor) == 1, s.count(anchor)
entry = '''## 0.1.5-beta.33 \u2014 30 November 2026

**A tide pool that wakes up when you build its word.**

- New at Pebblecount Cove: three shells, three sounds. Zap fff, ih and shh in
  order and the sleeping pool brims over \u2014 a little fish pops up and swims a
  happy circle.
- `sh` is the first sound made of two letters, so children who know sun and cat
  meet a digraph by listening, not by reading.
- Pip says the sounds, repeats them as a hint, and celebrates when the word is
  whole, like the other two word stations.

## 0.1.5-beta.32 \u2014 30 November 2026

Artifact-only build of the same code, published while the beta.33 notes were
prepared; the pipeline had no CHANGELOG section for it.

'''
s = s.replace(anchor, entry + anchor, 1)
io.open('CHANGELOG.md', 'w', encoding='utf-8').write(s)

r = io.open('ROADMAP.md', encoding='utf-8').read()
anchor = ('- Iteration 44: hub growth merged (worst local frame 806\u2192674, CI 757/753/757 on\n'
          '  one commit, 143/139 calls of margin); The Twenty Steps counts to twenty;\n'
          '  spoken counting demonstration for every crossing; beta.31 published.')
assert anchor in r
r = r.replace(anchor, anchor + '''

- Iteration 45: The Whispering Tide Pool at Pebblecount Cove, the third blending
  word and the first digraph (`fish`); 755/759 draw calls (145 under 900), 171
  tests, 593 clips; beta.33 published.''', 1)
r = r.replace('''2. **A third blending word** once the two stations have been heard by a human.
3. **B-12 growth**: a count-then-choose gate to twenty (bake the words
   sixteen\u2013twenty first).''', '''2. **B-12 growth**: a count-then-choose gate to twenty \u2014 hear a number, then
   choose which number comes next from stones, rather than tapping a sequence.
3. **B-09 remainder**: paint the rest of the animal picture pads.''', 1)
io.open('ROADMAP.md', 'w', encoding='utf-8').write(r)

h = io.open('HANDOFF.md', encoding='utf-8').read()
start = h.index('- **Latest published release:')
end = h.index('\n', start)
h = h[:start] + ('- **Latest published release: [0.1.5-beta.33](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.33)** '
                 '\u2014 six jobs green. Play frame 755, title frame 759 (145 calls '
                 'under the 900 budget). 171 tests, 593 clips in both bundles. Detail: '
                 '`docs/iterations/45-tide-pool.md`.') + h[end:]

a = h.index('## Next concrete action')
b = h.index('## Things that will bite you')
h = h[:a] + '''## Next concrete action: a count-then-choose gate to twenty

Three blending words now exist (sun, cat, fish), so blending is done for this
milestone. The open number task is the *other* half of B-12: a gate that asks
which number comes next, with stones as the answer pad, instead of the sequence
crossings that ask the child to tap numbers in order. It should reuse the
counting crossings' spoken number words (they run to twenty already) and the
shared blend/sequence machinery, with these rules:

1. Speak a number; the child chooses the stone with the number that comes next.
   Every accepted value exact, the decoy never the answer, forward-only.
2. No reading: stones show numerals and speak themselves when tapped, and the
   demonstration plays after the instruction.
3. A world change worth walking to \u2014 a thing that opens, rises or wakes.
4. New tests alongside the existing 171; a measured smoke run under 900.
5. Then the B-09 remainder (animal picture pads) and B-06/B-07 once hardware
   exists for them.

''' + h[b:]
io.open('HANDOFF.md', 'w', encoding='utf-8').write(h)

for path in ['patches/45a.patch.b64', 'patches/45b.patch.b64', 'patches/45docs.py',
             '.github/workflows/ship45.yml', '.github/workflows/peek45.yml']:
    if os.path.exists(path):
        os.remove(path)
print('iteration 45 docs written; scaffolding removed')
