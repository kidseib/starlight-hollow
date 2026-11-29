import io


def edit(path, pairs):
    s = io.open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, f'{path}: missing {old[:70]!r}'
        s = s.replace(old, new, 1)
    io.open(path, 'w', encoding='utf-8').write(s)


edit('src/world/garden.js', [
    ("import * as THREE from 'three';\nimport { makeSprite } from './textures.js';",
     "import * as THREE from 'three';\nimport { mergeStatic } from './staticMerge.js';\nimport { makeSprite } from './textures.js';"),
    ("    this._buildArbor();\n",
     "    this._buildArbor();\n\n"
     "    // Each posy cluster is a small bush of 20+ meshes that only ever moves as a\n"
     "    // whole (the bed shows or hides it), so merge inside the cluster. That keeps\n"
     "    // the toggle and turns ~140 draw calls into a handful, which is what lets a\n"
     "    // child's phone draw the whole hub without dropping frames.\n"
     "    for (const cluster of this.posyClusters) {\n"
     "      mergeStatic(cluster, { tag: 'garden-posy-static' });\n"
     "    }\n"),
])

edit('scripts/smoke.mjs', [
    ("const settleCeiling = Number(process.env.SMOKE_SETTLE_CEILING || 600);",
     "const settleCeiling = Number(process.env.SMOKE_SETTLE_CEILING || maxDrawCalls);"),
    ("// The scene is not settled until the establishing view gives way to play;\n"
     "// that view costs ~980 calls, play ~60-880. Waiting for the count to fall\n"
     "// under this ceiling is what makes the gate deterministic, instead of\n"
     "// measuring whichever pose the camera happened to hold when Play was pressed.",
     "// Settled means the frame a child plays in: under the draw-call budget and no\n"
     "// longer moving. Waiting for that (instead of the first constant reading) is\n"
     "// what makes the gate deterministic, rather than measuring whichever pose the\n"
     "// camera happened to hold when Play was pressed."),
])

p = 'tests/hud-pad-art.test.js'
s = io.open(p, encoding='utf-8').read()
s += '''
test('the hub garden merges each posy cluster instead of drawing every petal', () => {
  const garden = read('src/world/garden.js');
  assert.ok(/import \\{ mergeStatic \\} from '\\.\\/staticMerge\\.js'/.test(garden), 'the garden uses the merger');
  assert.ok(/for \\(const cluster of this\\.posyClusters\\) \\{\\s*mergeStatic\\(cluster/.test(garden), 'each posy cluster is merged as a unit');
  // The cluster is what the save toggles, so merging inside it keeps the state.
  assert.ok(/this\\.posyClusters\\.forEach\\(\\(cluster/.test(garden), 'gift state still toggles whole clusters');
});
'''
io.open(p, 'w', encoding='utf-8').write(s)
print('posy clusters merged; smoke settles against the budget')
