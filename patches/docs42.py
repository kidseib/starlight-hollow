import io

s = io.open('CHANGELOG.md', encoding='utf-8').read()
assert '## Unreleased\n\n**The Crate Ferry' in s
s = s.replace('## Unreleased\n\n**The Crate Ferry', '## 0.1.5-beta.24 \u2014 29 November 2026\n\n**The Crate Ferry', 1)
row = '| [0.1.5-beta.24](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.24) | 2026-11-29 | The Crate Ferry: count in fives (5, 10, 15) to load a raft with crates; the far-bank lanterns light when it is full; 575 clips |\n'
assert s.count('| [0.1.5-beta.22]') == 1
s = s.replace('| [0.1.5-beta.22]', row + '| [0.1.5-beta.22]', 1)
io.open('CHANGELOG.md', 'w', encoding='utf-8').write(s)

r = io.open('ROADMAP.md', encoding='utf-8').read()
old_now = '''## Now \u2014 M4 mechanic families

1. **B-12 growth: a group-of-five crossing** in the falls, reusing the crossing
   mechanism with a `step: 5` field (5, 10, 15).
2. **B-08/B-09**: HUD reduction and pad art through the shape painter, so the
   screen reads as a place rather than a dashboard.
3. **A third blending word** once the two stations have been heard by a human.
'''
assert old_now in r
new_now = '''- **B-12 growth \u2014 counting in fives** (iteration 42, beta.24): The Crate Ferry.
  5/10/15 loads groups of five crates onto a raft; a full load lights the
  far-bank lanterns. Numbers reach fifteen; 575 clips, 161 tests, and both CI
  gates root-caused (smoke batching, Windows model cache).

## Now \u2014 M4 mechanic families

1. **B-08/B-09**: HUD reduction and pad art through the shape painter, so the
   screen reads as a place rather than a dashboard.
2. **A third blending word** once the two stations have been heard by a human.
3. **B-12 growth**: a count-then-choose gate to twenty (bake the words
   sixteen\u2013twenty first).
'''
r = r.replace(old_now, new_now, 1)

old_ear = '''- **No human has listened to the 564 clips.** The Twin Spouts lines are newest,
  then the Hollow Word Tree lines and *cat*, the number words, phoneme clips,
  invented names, letter sounds.'''
assert old_ear in r
r = r.replace(old_ear, '''- **No human has listened to the 575 clips.** The Crate Ferry lines and the new
  number words eleven\u2013fifteen are newest, then the Twin Spouts lines, the Hollow
  Word Tree lines and *cat*, the phoneme clips, invented names, letter sounds.''', 1)

old_gate = '''- The boot-and-play CI gate failed once (run 46276587262 attempt 1) and passed
  unchanged on re-run. Watch for a pattern.'''
assert old_gate in r
r = r.replace(old_gate, '''- The boot-and-play CI gate was measuring the scenery batcher, not the game:
  the same build reports ~980 draw calls before batching and ~95 after. Run
  46276587262 attempt 1 failed on that timing and passed on re-run. The gate now
  waits for batching to settle and judges the median of 60 frames; five
  consecutive fresh boots passed (94\u201398 draw calls).''', 1)

io.open('ROADMAP.md', 'w', encoding='utf-8').write(r)
print('docs updated')
