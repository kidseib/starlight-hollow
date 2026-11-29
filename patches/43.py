import io, re


def edit(path, pairs):
    s = io.open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert old in s, f'{path}: missing {old[:60]!r}'
        s = s.replace(old, new, 1)
    io.open(path, 'w', encoding='utf-8').write(s)


def sub(path, pattern, repl, count=0):
    s = io.open(path, encoding='utf-8').read()
    s2, n = re.subn(pattern, repl, s, count=count) if count else re.subn(pattern, repl, s)
    assert n, f'{path}: no match for {pattern}'
    io.open(path, 'w', encoding='utf-8').write(s2)
    print(f'{path}: {n} substitutions')


edit('src/world/ornaments.js', [
    ("  rainbow: { fill: '#a9e0ff', edge: '#3f80c8', shine: '#f0fbff' },\n}",
     "  rainbow: { fill: '#a9e0ff', edge: '#3f80c8', shine: '#f0fbff' },\n"
     "  // The stone every answer pad sits on, drawn by this painter rather than\n"
     "  // assembled from primitives, so pads match the world on every platform.\n"
     "  pad: { fill: '#3a4766', edge: '#161d33', shine: '#6c7ba3' },\n}"),
    ("  } else if (shape === 'magnet') {",
     "  } else if (shape === 'pad') {\n"
     "    // A soft, slightly irregular slab: ink outline, rounded corners, a warm\n"
     "    // inner face and a rim that catches the light.\n"
     "    ctx.moveTo(20, 26);\n"
     "    ctx.quadraticCurveTo(64, 14, 108, 26);\n"
     "    ctx.quadraticCurveTo(118, 62, 108, 102);\n"
     "    ctx.quadraticCurveTo(64, 116, 20, 102);\n"
     "    ctx.quadraticCurveTo(10, 62, 20, 26);\n"
     "    ctx.closePath();\n"
     "  } else if (shape === 'magnet') {"),
    ("  if (shape === 'bell') {",
     "  if (shape === 'pad') {\n"
     "    ctx.save();\n"
     "    ctx.beginPath();\n"
     "    ctx.moveTo(28, 32);\n"
     "    ctx.quadraticCurveTo(64, 24, 100, 32);\n"
     "    ctx.quadraticCurveTo(108, 62, 100, 96);\n"
     "    ctx.quadraticCurveTo(64, 106, 28, 96);\n"
     "    ctx.quadraticCurveTo(20, 62, 28, 32);\n"
     "    ctx.closePath();\n"
     "    ctx.fillStyle = 'rgba(255, 250, 240, 0.10)';\n"
     "    ctx.fill();\n"
     "    ctx.restore();\n"
     "  }\n"
     "  if (shape === 'bell') {"),
])

edit('src/world/pads.js', [
    ("import { glyphTexture, makeSprite } from './textures.js';",
     "import { glyphTexture, makeSprite } from './textures.js';\nimport { paintShape } from './ornaments.js';"),
    ("    this.backing = new THREE.Mesh(\n"
     "      new THREE.CircleGeometry(0.83, 44),\n"
     "      new THREE.MeshBasicMaterial({ color: 0x1b2340, transparent: true, opacity: 0.55, depthWrite: false })\n"
     "    );\n"
     "    this.backing.position.z = 0.012;",
     "    // The slab is one painter-drawn texture, not a stack of primitives: the\n"
     "    // same ink outline and warm face the world uses, on every platform.\n"
     "    this.backing = new THREE.Mesh(\n"
     "      new THREE.PlaneGeometry(2.02, 2.02),\n"
     "      new THREE.MeshBasicMaterial({ map: padTileTexture(), transparent: true, depthWrite: false })\n"
     "    );\n"
     "    this.backing.position.z = 0.012;"),
])
s = io.open('src/world/pads.js', encoding='utf-8').read()
anchor = "export const PAD_STATE_COLORS = {"
tile = """// One texture shared by every pad: 256 px, drawn once by the shape painter.
let PAD_TILE = null;
function padTileTexture() {
  if (PAD_TILE) return PAD_TILE;
  const canvas = document.createElement('canvas');
  canvas.width = 256;
  canvas.height = 256;
  paintShape(canvas.getContext('2d'), 'pad', 256);
  PAD_TILE = new THREE.CanvasTexture(canvas);
  PAD_TILE.colorSpace = THREE.SRGBColorSpace;
  PAD_TILE.needsUpdate = true;
  return PAD_TILE;
}

"""
assert anchor in s
s = s.replace(anchor, tile + anchor, 1)
io.open('src/world/pads.js', 'w', encoding='utf-8').write(s)

sub('src/game/worldPuzzles.js', r", marker: '[^']*'", '')
sub('src/content.js', r", marker: '[^']*'", '')
edit('src/world/textures.js', [
    ("  if (kind === 'letter') {\n"
     "    if (spec.marker) {\n"
     "      // Letter plus a picture card, so a child who cannot read still knows\n"
     "      // which letter is which. The letter stays the pad's key.\n"
     "      drawText(ctx, spec.text, 122, CREAM, INK, 13, 74);\n"
     "      ctx.beginPath();\n"
     "      ctx.arc(128, 182, 64, 0, Math.PI * 2);\n"
     "      ctx.fillStyle = '#fff6e2';\n"
     "      ctx.fill();\n"
     "      ctx.lineWidth = 6;\n"
     "      ctx.strokeStyle = 'rgba(38,49,79,0.55)';\n"
     "      ctx.stroke();\n"
     "      drawEmoji(ctx, spec.marker, 128, 185, 88);\n"
     "    } else {\n"
     "      drawText(ctx, spec.text, 190);\n"
     "    }\n"
     "  } else if (kind === 'number') {",
     "  if (kind === 'letter') {\n"
     "    // No borrowed emoji pictures: the letter is the learning, and the spoken\n"
     "    // line names the sound. One big hand-lettered glyph reads at any size.\n"
     "    drawText(ctx, spec.text, 190);\n"
     "  } else if (kind === 'number') {"),
])

sub('src/game/shop.js', r"\n    icon: '[^']*',", '')
print('done')
