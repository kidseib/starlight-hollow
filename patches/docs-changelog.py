"""Turn the Unreleased entry into 0.1.5-beta.20 and index it."""
import io

PATH = 'CHANGELOG.md'
s = io.open(PATH, encoding='utf-8').read()

if '## 0.1.5-beta.20' in s:
    print('already cut')
    raise SystemExit(0)

head = '## Unreleased'
i = s.index(head) + len(head)
placeholder = (
    '\n\n_Nothing yet. The next iteration (B-02 growth: a second blending gate)'
    ' adds its entry here._\n\n## 0.1.5-beta.20 — 29 November 2026'
)
s = s[:i] + placeholder + s[i:]

row = (
    '| [0.1.5-beta.20](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.20)'
    ' | 2026-11-29 | The Counting Steps: only the next number is accepted and every'
    ' count raises a real stone you can walk on; 11 baked number words among 552 clips,'
    ' and a smaller manifest that keeps the bundle in budget |\n'
)
anchor = '| [0.1.5-beta.15]'
k = s.index(anchor)
s = s[:k] + row + s[k:]

io.open(PATH, 'w', encoding='utf-8').write(s)
print('CHANGELOG: 0.1.5-beta.20 section and index row added')
