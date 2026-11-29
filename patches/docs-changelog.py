"""Cut 0.1.5-beta.20 from a known-good file, with one unambiguous replacement.

Earlier attempts matched the phrase `## Unreleased` inside the header comment.
Restore CHANGELOG.md from the release commit (cec68fd) first, then anchor on the
heading followed immediately by the Counting Steps entry.
"""
import io
import subprocess

subprocess.run(['git', 'checkout', 'cec68fd', '--', 'CHANGELOG.md'], check=True)

PATH = 'CHANGELOG.md'
s = io.open(PATH, encoding='utf-8').read()

old = '## Unreleased\n\n**The Counting Steps'
new = (
    '## Unreleased\n\n'
    '_Nothing yet. The next iteration (B-02 growth: a second blending gate) adds'
    ' its entry here._\n\n'
    '## 0.1.5-beta.20 — 29 November 2026\n\n'
    '**The Counting Steps'
)
if old not in s:
    raise SystemExit('heading is not followed by the Counting Steps entry')
s = s.replace(old, new, 1)

row = (
    '| [0.1.5-beta.20](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.20)'
    ' | 2026-11-29 | The Counting Steps: only the next number is accepted and every'
    ' count raises a real stone you can walk on; 11 baked number words among 552 clips,'
    ' and a smaller manifest that keeps the bundle in budget |\n'
)
anchor = '| [0.1.5-beta.15]'
if row not in s:
    k = s.index(anchor)
    s = s[:k] + row + s[k:]

io.open(PATH, 'w', encoding='utf-8').write(s)
print('CHANGELOG: 0.1.5-beta.20 cut from a clean base')
