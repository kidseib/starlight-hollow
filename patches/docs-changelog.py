"""Repair and finish the 0.1.5-beta.20 cut.

The first run matched the phrase `## Unreleased` inside the header comment and
inserted the placeholder there. Restore that sentence, then cut at the real
heading (a whole line).
"""
import io
import re

PATH = 'CHANGELOG.md'
s = io.open(PATH, encoding='utf-8').read()

broken = '## 0.1.5-beta.20 — 29 November 2026` while the work is fresh.'
if broken in s:
    s = s.replace(broken, '## Unreleased` while the work is fresh.')
    print('restored the header comment')

placeholder = (
    '\n\n_Nothing yet. The next iteration (B-02 growth: a second blending gate)'
    ' adds its entry here._\n\n## 0.1.5-beta.20 — 29 November 2026'
)

if '_Nothing yet. The next iteration (B-02 growth' in s:
    print('placeholder already present')
else:
    m = re.search(r'(?m)^## Unreleased$', s)
    if not m:
        raise SystemExit('no real Unreleased heading')
    s = s[:m.end()] + placeholder + s[m.end():]
    print('cut the heading at the real Unreleased line')

io.open(PATH, 'w', encoding='utf-8').write(s)
print('CHANGELOG repaired')
