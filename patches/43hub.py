import io

p = 'src/game/shop.js'
s = io.open(p, encoding='utf-8').read()
assert s.count("import * as THREE from 'three';") == 1
s = s.replace("import * as THREE from 'three';", "import * as THREE from 'three';\nimport { mergeStatic } from '../world/staticMerge.js';", 1)
old = """    this._buildStall();
    this._buildMomo();"""
new = """    this._buildStall();
    // The stall itself is rigid; the jars, lanterns and Momo move. Merge the
    // structure into its material buckets so the market costs a handful of
    // draw calls instead of ~60 on the frame a child walks up to it.
    mergeStatic(this.group, {
      keep: [...this.jars.map((j) => j.group), ...this.lanterns.map((l) => l.group)],
      tag: 'market-stall-static',
    });
    this._buildMomo();"""
assert s.count(old) == 1
s = s.replace(old, new, 1)
io.open(p, 'w', encoding='utf-8').write(s)

p = 'src/world/garden.js'
s = io.open(p, encoding='utf-8').read()
old = """    this.setGifts(gifts);
    this.setArbor(arbor, wishes);
  }"""
new = """    this.setGifts(gifts);
    this.setArbor(arbor, wishes);

    // Everything outside the gift clusters, the arbor and the butterfly is
    // rigid scenery: merge it once so the bed, bowl and lantern post cost a
    // few draws rather than dozens.
    mergeStatic(this.group, {
      keep: [...this.posyClusters, this.arborGroup, this.wingsLeft?.parent].filter(Boolean),
      tag: 'garden-static',
    });
  }"""
assert s.count(old) == 1
s = s.replace(old, new, 1)
io.open(p, 'w', encoding='utf-8').write(s)
print('market and garden statics merged')
