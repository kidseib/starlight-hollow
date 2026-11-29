"""Strip every field the game does not read from the shipped clip manifest.

A manifest restored from the CI cache still carries `text`; copying cached clip
objects verbatim puts that duplicate text straight back into the bundle. This
builds each shipped entry explicitly instead.
"""
import io

PATH = 'scripts/bake-voice.mjs'
s = io.open(PATH, encoding='utf-8').read()

if 'ordered[line.id] = {' in s:
    print('already applied')
else:
    old = (
        '      const clip = clips[line.id];\n'
        '      if (!clip) continue;\n'
        '      ordered[line.id] = clip;'
    )
    new = (
        '      const clip = clips[line.id];\n'
        '      if (!clip) continue;\n'
        '      // Build the shipped entry explicitly: a manifest restored from the cache\n'
        '      // may still carry `text`, and copying the cached object verbatim would\n'
        '      // copy that duplicate text straight back into the bundle.\n'
        '      ordered[line.id] = {\n'
        '        id: clip.id, file: clip.file, ms: clip.ms, voice: clip.voice, hash: clip.hash, bytes: clip.bytes,\n'
        '      };'
    )
    if old not in s:
        raise SystemExit('manifest entry anchor missing')
    s = s.replace(old, new)
    io.open(PATH, 'w', encoding='utf-8').write(s)
    print('bake-voice: shipped entries are built explicitly, without text')
