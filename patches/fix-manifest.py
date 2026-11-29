"""Iteration 39: shrink the clip manifest and make a cache hit rewrite it.

Idempotent: each step skips what a previous run already applied. Run on the
runner (see .github/workflows/run-fix.yml) because the file is over the size the
contents API can write safely.
"""
import io

PATH = 'scripts/bake-voice.mjs'
s = io.open(PATH, encoding='utf-8').read()
before = s

# 1. The sentences already live in the spoken script; copying them into the
#    shipped manifest cost ~50 kB of duplicate JavaScript at 552 clips.
if '      text: line.text,\n' in s:
    old = '      bytes: statSync(outPath).size,\n      text: line.text,\n    };'
    if old not in s:
        raise SystemExit('clip shape anchor missing')
    new = (
        '      bytes: statSync(outPath).size,\n'
        '      // No `text` here on purpose: the manifest ships to every device, and the\n'
        '      // sentences already live in the spoken script. At 552 clips the copied\n'
        '      // text alone was ~50 kB of duplicate JavaScript, enough to break the\n'
        '      // bundle budget for no benefit. Change detection uses `hash`.\n'
        '    };'
    )
    s = s.replace(old, new)
    print('step 1: the manifest no longer duplicates sentence text')
else:
    print('step 1: already applied')

# 2. Compact, not pretty-printed.
if 'JSON.stringify(data, null, 2)' in s:
    s = s.replace(
        'export default ${JSON.stringify(data, null, 2)};',
        'export default ${JSON.stringify(data)};',
    )
    print('step 2: manifest is written compact')
else:
    print('step 2: already applied')

# 3. A cache hit must still rewrite the manifest, or an older manifest format
#    survives the cache (this is how beta.16 and beta.17 both shipped an
#    over-budget bundle).
early = (
    '  if (!stale.length) {\n'
    '    console.log(`bake-voice: all ${LINES.length} clips are current`);\n'
    '    return;\n'
    '  }\n'
)
anchor = '    return { totalMs, totalBytes };\n  };\n'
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
if early in s:
    if anchor not in s:
        raise SystemExit('save anchor missing')
    s = s.replace(early, '', 1).replace(anchor, moved, 1)
    print('step 3: the manifest is rewritten even when every clip is cached')
elif 'save();\n    return;' in s:
    print('step 3: already applied')
else:
    raise SystemExit('could not find the cache-hit return to move')

if s == before:
    print('bake-voice: nothing to do')
else:
    io.open(PATH, 'w', encoding='utf-8').write(s)
    print('bake-voice: updated')
