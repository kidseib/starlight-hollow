"""Iteration 39: shrink the clip manifest and make a cache hit rewrite it.

Run on the runner (see .github/workflows/run-fix.yml) because the file is over
the size the contents API can write safely.
"""
import io

PATH = 'scripts/bake-voice.mjs'
s = io.open(PATH, encoding='utf-8').read()

# 1. The sentences already live in the spoken script; copying them into the
#    shipped manifest cost ~50 kB of duplicate JavaScript at 552 clips.
old = '      bytes: statSync(outPath).size,\n      text: line.text,\n    };'
new = (
    '      bytes: statSync(outPath).size,\n'
    '      // No `text` here on purpose: the manifest ships to every device, and the\n'
    '      // sentences already live in the spoken script. At 552 clips the copied\n'
    '      // text alone was ~50 kB of duplicate JavaScript, enough to break the\n'
    '      // bundle budget for no benefit. Change detection uses `hash`.\n'
    '    };'
)
if old not in s:
    raise SystemExit('clip shape anchor missing')
s = s.replace(old, new)

# 2. Compact, not pretty-printed: indentation for every field of 552 clips is
#    paid for on every child's download.
old = 'export default ${JSON.stringify(data, null, 2)};'
if old not in s:
    raise SystemExit('manifest anchor missing')
s = s.replace(old, 'export default ${JSON.stringify(data)};')

# 3. A cache hit must still rewrite the manifest, or an older manifest format
#    survives the cache (this is how beta.16 and beta.17 both shipped an
#    over-budget bundle).
early = (
    '  if (!stale.length) {\n'
    '    console.log(`bake-voice: all ${LINES.length} clips are current`);\n'
    '    return;\n'
    '  }\n'
)
if early not in s:
    raise SystemExit('early return anchor missing')
s = s.replace(early, '', 1)

anchor = '    return { totalMs, totalBytes };\n  };\n'
if anchor not in s:
    raise SystemExit('save anchor missing')
moved = (
    anchor
    + '\n'
    + '  // Rewrite the manifest even when every clip is current: a cache hit\n'
    + '  // must never keep an older manifest format alive.\n'
    + '  if (!stale.length) {\n'
    + '    console.log(`bake-voice: all ${LINES.length} clips are current`);\n'
    + '    save();\n'
    + '    return;\n'
    + '  }\n'
)
s = s.replace(anchor, moved, 1)

io.open(PATH, 'w', encoding='utf-8').write(s)
print('bake-voice: compact manifest, no duplicated text, always rewritten')
