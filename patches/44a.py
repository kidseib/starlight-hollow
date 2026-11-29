import io

def edit(path, pairs):
    s = io.open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, f'{path}: {old[:50]!r} x{s.count(old)}'
        s = s.replace(old, new, 1)
    io.open(path, 'w', encoding='utf-8').write(s)

g = 'src/world/growth.js'
edit(g, [
    ("import { makeSprite } from './textures.js';",
     "import { makeSprite } from './textures.js';\nimport { mergeStatic } from './staticMerge.js';"),
    ("      finial.position.set(cageX, 1.5, 0);\n      post.add(finial);\n      this.group.add(post);",
     "      finial.position.set(cageX, 1.5, 0);\n      post.add(finial);\n"
     "      // The pole, frame and finial never move; only the glass, roof and glow\n"
     "      // change when a keepsake lights the lamp. Bake the rest of the post into\n"
     "      // one buffer so thirteen lamps cost ten calls instead of a hundred.\n"
     "      mergeStatic(post, { keep: [cage, roof, glow], tag: 'hub-lantern-static' });\n"
     "      this.group.add(post);"),
    ("      cloth.position.set(0.27, 1.45, 0);\n      holder.add(cloth);",
     "      cloth.position.set(0.27, 1.45, 0);\n      holder.add(cloth);\n"
     "      mergeStatic(holder, { keep: [cloth], tag: 'hub-flag-static' });"),
    ("      bed.add(plant);\n      this.group.add(bed);",
     "      bed.add(plant);\n"
     "      // The bed itself is still; only the flowers fill in, so the whole planter\n"
     "      // can share one buffer and keep its per-stem reveal.\n"
     "      mergeStatic(bed, { keep: [plant], tag: 'hub-bed-static' });\n"
     "      this.group.add(bed);"),
    ("      holder.visible = false;\n      this.group.add(holder);\n      this.pavers.push({ holder, base, top, caps });",
     "      holder.visible = false;\n"
     "      // A flagstone is five meshes that always appear together; one buffer per\n"
     "      // stone keeps the pair-at-a-time reveal without the draw calls.\n"
     "      mergeStatic(holder, { tag: 'hub-paver-static' });\n"
     "      this.group.add(holder);\n      this.pavers.push({ holder, base, top, caps });"),
    ("    const wood = mat(0x8b6b4a);\n    const [x0, x1, z, top] = [1.3, 7.3, 19.9, 2.45];\n    for (const px of [x0, x1]) {",
     "    const wood = mat(0x8b6b4a);\n    const [x0, x1, z, top] = [1.3, 7.3, 19.9, 2.45];\n"
     "    const frame = new THREE.Group();\n    for (const px of [x0, x1]) {"),
    ("      post.position.set(px, y + top / 2, z);\n      this.group.add(post);",
     "      post.position.set(px, y + top / 2, z);\n      frame.add(post);"),
    ("      knob.position.set(px, y + top + 0.04, z);\n      this.group.add(knob);",
     "      knob.position.set(px, y + top + 0.04, z);\n      frame.add(knob);"),
    ("    const rope = new THREE.Mesh(new THREE.TubeGeometry(curve, 26, 0.018, 4, false), mat(0xe8d9b8, { roughness: 0.9 }));\n    this.group.add(rope);",
     "    const rope = new THREE.Mesh(new THREE.TubeGeometry(curve, 26, 0.018, 4, false), mat(0xe8d9b8, { roughness: 0.9 }));\n"
     "    frame.add(rope);\n    mergeStatic(frame, { tag: 'hub-bunting-static' });\n    this.group.add(frame);"),
    ("        blob.scale.y = 0.85;\n        tree.add(blob);\n      }\n      this.group.add(tree);",
     "        blob.scale.y = 0.85;\n        tree.add(blob);\n      }\n"
     "      mergeStatic(tree, { tag: 'hub-treeline-static' });\n      this.group.add(tree);"),
    ("    // A worn approach: scattered stones and tufts between path and arch.",
     "    // A worn approach: scattered stones and tufts between path and arch.\n    const flora = new THREE.Group();"),
    ("      pebble.scale.y = 0.55;\n      this.group.add(pebble);",
     "      pebble.scale.y = 0.55;\n      flora.add(pebble);"),
    ("          tuft.rotation.z = (f - 1) * 0.3;\n          this.group.add(tuft);",
     "          tuft.rotation.z = (f - 1) * 0.3;\n          flora.add(tuft);"),
    ("      bush.scale.y = 0.8;\n      this.group.add(bush);\n    }\n  }",
     "      bush.scale.y = 0.8;\n      flora.add(bush);\n    }\n"
     "    mergeStatic(flora, { tag: 'hub-flora-static' });\n    this.group.add(flora);\n  }"),
])
print('growth merged')
