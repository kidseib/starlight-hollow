"""Build the hero explorer body (piece 448): KayKit Adventurers base, reshaped.

Base: KayKit Adventurers Character Pack 2.0 (FREE), "Rogue" (CC0, Kay Lousberg),
`Characters/gltf/Rogue.glb`. The base mesh is not shipped as it comes: it is
re-posed from its T-pose into the game's arm-down rest pose, its proportions are
remapped onto the game's 22-bone rig (height 1.65 m, shorter legs than the
pack's chibi 2.18 m), the quiver is removed, the texture swatches are remapped
to the Starlight Hollow palette (teal, cream, sun gold, warm leather, starlight
aqua), and new hero pieces are modelled on top: a knitted lantern-keeper cap
with a gold star, a leather satchel with a diagonal strap and gold buckle, a
hanging belt lantern charm, gold cape hem trim and the gold star badge on the
back cape. One atlas (512x512) and one material. Rig and all 18 clips are the
exact rig and clips of tools/build_player.py, so explorer.gd and every 435
animation check keep their bones, clips, hand seat and timings.

Run:
  blender -b -P tools/build_player_448.py -- [--ranger PATH] [--shots DIR]
            [--atlas-out FILE]
"""
import sys
import math
from math import cos, sin, pi, tau, sqrt
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/models/player.glb"
DEFAULT_RANGER = Path(
    "C:/Users/error/freebuff/tools/cc0/kaykit-character-pack-adventurers/"
    "KayKit_Adventurers_2.0_FREE/Characters/gltf/Rogue.glb"
)
ATLAS_SIZE = 512
PACK_UV_SCALE = 0.75  # pack texture sits in the 384x384 bottom-left of the atlas


def _arg(flag, default=None):
    if flag in sys.argv:
        return sys.argv[sys.argv.index(flag) + 1]
    return default


RANGER = Path(_arg("--ranger", str(DEFAULT_RANGER)))
ATLAS_OUT = Path(_arg("--atlas-out", str(ROOT / "build/qa/448-work/player448_atlas.png")))


# --- custom atlas swatches (right strip of the 512 atlas, 2 cols x 8 rows) --
# index -> (top hex, bottom hex)
CUSTOM = [
    ("F7EBD0", "D9C6A0"),  # 0 cream knit / scarf
    ("3FA59E", "236A6C"),  # 1 sea-teal cloth
    ("F6BE58", "C2822D"),  # 2 sun gold
    ("A56B42", "7A4A2C"),  # 3 warm leather
    ("5E3A24", "38200F"),  # 4 dark leather
    ("FFF4C2", "FFC24D"),  # 5 lantern glow
    ("CFF6EE", "6FDCD0"),  # 6 starlight aqua
    ("2A2133", "17121E"),  # 7 ink
    ("FFFAF0", "EFE1C4"),  # 8 cream highlight
    ("FBD8B8", "E8B48D"),  # 9 warm skin
    ("2C5F6A", "183B45"),  # 10 deep teal lining
    ("F0AB45", "B77A25"),  # 11 gold shadow
    ("6E5C4A", "45372B"),  # 12 taupe
    ("8FD9A8", "4F9C74"),  # 13 leaf green
    ("C25C7A", "8A3550"),  # 14 berry rose
    ("4A3A66", "2A2140"),  # 15 dusk violet
]
CUSTOM_ROWS = 8


def custom_uv(index):
    col = index // CUSTOM_ROWS
    row = index % CUSTOM_ROWS
    u = (384 + col * 64 + 32) / ATLAS_SIZE
    v = (row * 64 + 32) / ATLAS_SIZE
    return (u, v)


def srgb_hex(hexcode):
    def channel(value):
        value /= 255.0
        return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4
    return [channel(int(hexcode[i:i + 2], 16)) for i in (0, 2, 4)]


# Target swatches for the pack's 8 columns x 4 rows (bottom-up rows).
# Bottom row (0) is the pack's grayscale ramp; row 1 = top-down row 2, row 2 =
# top-down row 1, row 3 = top-down row 0 (skin, hair, dark, metal, cream...).
ROW_TARGETS = {
    3: [("FBD8B8", "F2C8A4"), ("A65B36", "74381F"), ("25313A", "182026"),
        ("F5D27A", "C58B33"), ("8C6A38", "5D4424"), ("D99A44", "9E6726"),
        ("A65B36", "74381F"), ("5E3A24", "38200F")],
    2: [("3FA59E", "236A6C"), ("3FA59E", "236A6C"), ("F5D27A", "C58B33"),
        ("F5D27A", "C58B33"), ("8C6A38", "5D4424"), ("D99A44", "9E6726"),
        ("D99A44", "9E6726"), ("5E3A24", "38200F")],
    1: [("EFE4C6", "CDBB97"), ("3FA59E", "236A6C"), ("3FA59E", "236A6C"),
        ("A56B42", "7A4A2C"), ("A56B42", "7A4A2C"), ("A56B42", "7A4A2C"),
        ("5E3A24", "38200F"), ("A56B42", "7A4A2C")],
    0: [("CFF6EE", "6FDCD0"), ("F6BE58", "C2822D"), ("4A3A66", "2A2140"),
        ("CFF6EE", "6FDCD0"), ("C25C7A", "8A3550"), ("FBD8B8", "F2C8A4"),
        ("FBD8B8", "F2C8A4"), ("FBD8B8", "F2C8A4")],
}
GRAY_RAMP = [("241C2C", 0.0), ("5E3A24", 0.28), ("D9A441", 0.55),
             ("F7EBD0", 0.78), ("FFFBF2", 1.0)]


def make_atlas():
    pack = bpy.data.images.load(str(RANGER.parent / "rogue_texture.png"))
    w, h = pack.size
    src = np.array(pack.pixels[:], dtype=np.float32).reshape(h, w, 4)
    atlas = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 4), dtype=np.float32)
    atlas[:, :, 3] = 1.0
    # Downsample the recoloured pack to 384x384 into the bottom-left corner.
    dst = 384
    yi = (np.arange(dst) * h // dst)
    xi = (np.arange(dst) * w // dst)
    sub = src[yi][:, xi].copy()
    # Rows in bottom-up coordinates: pack cells are 256 rows tall.
    cell_h, cell_w = dst // 4, dst // 8
    for row in range(4):
        y0, y1 = row * cell_h, (row + 1) * cell_h
        seg = sub[y0:y1, :, :]
        targets = ROW_TARGETS[row]
        for col in range(8):
            x0, x1 = col * cell_w, (col + 1) * cell_w
            cell = seg[:, x0:x1, :]
            t = np.linspace(0.0, 1.0, cell_h, dtype=np.float32)[:, None]
            top = np.array(srgb_hex(targets[col][0]), dtype=np.float32)
            bot = np.array(srgb_hex(targets[col][1]), dtype=np.float32)
            grad = (bot[None, :] + (top - bot)[None, :] * (1.0 - t))[:, None, :]
            target = np.broadcast_to(grad, (cell_h, cell_w, 3)).copy()
            out = np.zeros_like(cell)
            out[:, :, :3] = target
            out[:, :, 3] = 1.0
            sub[y0:y1, x0:x1, :] = out
    atlas[0:dst, 0:dst, :] = sub
    # Custom swatches in the right strip (64x64 cells, 2 columns x 8 rows).
    for index, (top_hex, bot_hex) in enumerate(CUSTOM):
        col = index // CUSTOM_ROWS
        row = index % CUSTOM_ROWS
        x0 = 384 + col * 64
        y0 = row * 64
        top = np.array(srgb_hex(top_hex), dtype=np.float32)
        bot = np.array(srgb_hex(bot_hex), dtype=np.float32)
        t = np.linspace(0.0, 1.0, 64, dtype=np.float32)[:, None, None]
        grad = top[None, None, :] * (1.0 - t) + bot[None, None, :] * t
        atlas[y0:y0 + 64, x0:x0 + 64, :3] = grad
        atlas[y0:y0 + 64, x0:x0 + 64, 3] = 1.0
    image = bpy.data.images.new("ExplorerAtlas", width=ATLAS_SIZE, height=ATLAS_SIZE, alpha=True)
    image.pixels = atlas.reshape(-1).tolist()
    image.pack()
    ATLAS_OUT.parent.mkdir(parents=True, exist_ok=True)
    image.filepath_raw = str(ATLAS_OUT)
    image.file_format = "PNG"
    image.save()
    return image


# --- new mesh accumulators ---------------------------------------------------
verts = []
faces = []
face_uvs = []
vertex_weights = []


def add_face(corners, vw):
    faces.append(tuple(corners))


def add_part(part_verts, part_faces, part_uvs, part_weights):
    base = len(verts)
    verts.extend(part_verts)
    vertex_weights.extend(part_weights)
    for face, uvs in zip(part_faces, part_uvs):
        faces.append(tuple(base + i for i in face))
        face_uvs.append(uvs)


def cell_uv(index):
    uv = custom_uv(index)
    return [uv] * 4


def add_ellipsoid(centre, radii, cell, weight_fn, segments=16, rings=10, keep=None):
    cx, cy, cz = centre
    rx, ry, rz = radii
    pts = []
    for ring in range(1, rings):
        theta = pi * ring / rings
        z = cos(theta)
        r = sin(theta)
        for i in range(segments):
            angle = tau * i / segments
            pts.append((cx + rx * r * cos(angle), cy + ry * r * sin(angle), cz + rz * z))
    top = len(pts)
    pts.append((cx, cy, cz + rz))
    bottom = len(pts)
    pts.append((cx, cy, cz - rz))
    fs = []
    for ring in range(rings - 2):
        for i in range(segments):
            a = ring * segments + i
            b = ring * segments + (i + 1) % segments
            fs.append((a, b, b + segments, a + segments))
    for i in range(segments):
        a = i
        b = (i + 1) % segments
        fs.append((b, a, top))
        a = (rings - 2) * segments + i
        b = (rings - 2) * segments + (i + 1) % segments
        fs.append((a, b, bottom))
    if keep is not None:
        kept = []
        for f in fs:
            c = [sum(pts[i][k] for i in f) / len(f) for k in range(3)]
            if keep(c):
                kept.append(f)
        fs = kept
    add_part(pts, fs, [cell_uv(cell)] * len(fs), [weight_fn(p) for p in pts])


def add_tube(levels, sides, cell, weight_fn, cap_bottom=True, cap_top=True):
    pts = []
    for z, cx, cy, rx, ry in levels:
        for i in range(sides):
            angle = tau * i / sides
            pts.append((cx + rx * cos(angle), cy + ry * sin(angle), z))
    fs = []
    for ring in range(len(levels) - 1):
        for i in range(sides):
            a = ring * sides + i
            b = ring * sides + (i + 1) % sides
            fs.append((a, b, b + sides, a + sides))
    if cap_bottom:
        bottom = len(pts)
        pts.append((levels[0][1], levels[0][2], levels[0][0]))
        for i in range(sides):
            a = i
            b = (i + 1) % sides
            fs.append((b, a, bottom))
    if cap_top:
        top = len(pts)
        pts.append((levels[-1][1], levels[-1][2], levels[-1][0]))
        for i in range(sides):
            a = (len(levels) - 1) * sides + i
            b = (len(levels) - 1) * sides + (i + 1) % sides
            fs.append((a, b, top))
    add_part(pts, fs, [cell_uv(cell)] * len(fs), [weight_fn(p) for p in pts])


def add_ring(centre, axis, radius, thickness, cell, weight_fn, segments=20, sides=6):
    c = Vector(centre)
    n = Vector(axis).normalized()
    up = Vector((0, 0, 1)) if abs(n.z) < 0.9 else Vector((1, 0, 0))
    u = n.cross(up).normalized()
    v = n.cross(u).normalized()
    pts = []
    for i in range(segments):
        a = tau * i / segments
        rad = u * cos(a) + v * sin(a)
        for j in range(sides):
            b = tau * j / sides
            p = c + rad * (radius + thickness * cos(b)) + n * (thickness * sin(b))
            pts.append(tuple(p))
    fs = []
    for i in range(segments):
        for j in range(sides):
            a = i * sides + j
            b = i * sides + (j + 1) % sides
            cc = ((i + 1) % segments) * sides + (j + 1) % sides
            d = ((i + 1) % segments) * sides + j
            fs.append((a, b, cc, d))
    add_part(pts, fs, [cell_uv(cell)] * len(fs), [weight_fn(p) for p in pts])


def add_stroke(points, radius, cell, weight_fn, sides=6):
    pts3 = [Vector(p) for p in points]
    rings = []
    for index, point in enumerate(pts3):
        ahead = pts3[min(index + 1, len(pts3) - 1)]
        behind = pts3[max(index - 1, 0)]
        direction = ahead - behind
        if direction.length < 1e-6:
            direction = Vector((0, 1, 0))
        direction.normalize()
        up = Vector((0, 0, 1))
        if abs(direction.dot(up)) > 0.95:
            up = Vector((0, 1, 0))
        right = direction.cross(up).normalized()
        up = right.cross(direction).normalized()
        ring = []
        for i in range(sides):
            angle = tau * i / sides
            offset = right * (radius * cos(angle)) + up * (radius * sin(angle))
            ring.append(tuple(point + offset))
        rings.append(ring)
    pts = [v for ring in rings for v in ring]
    fs = []
    for index in range(len(rings) - 1):
        for i in range(sides):
            a = index * sides + i
            b = index * sides + (i + 1) % sides
            fs.append((a, b, b + sides, a + sides))
    add_part(pts, fs, [cell_uv(cell)] * len(fs), [weight_fn(p) for p in pts])


def add_star(centre, radius, inner, normal_y, cell, weight_fn, two_sided=True):
    cx, cy, cz = centre
    pts = []
    for i in range(10):
        angle = -pi / 2 + tau * i / 10
        r = radius if i % 2 == 0 else inner
        pts.append((cx + cos(angle) * r, cy, cz + sin(angle) * r))
    pts.append((cx, cy, cz))
    c = 10
    fs = []
    for i in range(10):
        if normal_y < 0:
            fs.append((c, i, (i + 1) % 10))
        else:
            fs.append((c, (i + 1) % 10, i))
    if two_sided:
        pts2 = [(x, cy - normal_y * 0.004, z) for (x, _, z) in pts]
        base = len(pts)
        pts = pts + pts2
        for i in range(10):
            if normal_y < 0:
                fs.append((base + c, base + (i + 1) % 10, base + i))
            else:
                fs.append((base + c, base + i, base + (i + 1) % 10))
    add_part(pts, fs, [cell_uv(cell)] * len(fs), [weight_fn(p) for p in pts])


# --- weights (exact thresholds of the old builder) ---------------------------
def _clamp01(v):
    return max(0.0, min(1.0, v))


def w_body(p):
    z = p[2]
    if z <= 0.90:
        return {"hips": 1.0}
    if z < 0.99:
        t = _clamp01((z - 0.90) / 0.09)
        return {"hips": 1.0 - t, "spine": t}
    if z <= 1.07:
        return {"spine": 1.0}
    if z < 1.16:
        t = _clamp01((z - 1.07) / 0.09)
        return {"spine": 1.0 - t, "chest": t}
    return {"chest": 1.0}


def w_cape(p):
    z = p[2]
    if z >= 1.12:
        return {"chest": 1.0}
    if z >= 1.04:
        t = _clamp01((1.12 - z) / 0.08)
        return {"chest": 1.0 - t, "cape_a": t}
    if z >= 0.94:
        t = _clamp01((1.04 - z) / 0.10)
        return {"cape_a": 1.0 - t, "cape_b": t}
    return {"cape_b": 1.0}


def w_arm(side):
    suffix = ".L" if side < 0 else ".R"
    def weights(p):
        z = p[2]
        if z > 1.17:
            t = _clamp01((z - 1.17) / 0.06)
            return {"upper_arm" + suffix: 1.0 - 0.35 * t, "shoulder" + suffix: 0.35 * t}
        if z > 1.02:
            return {"upper_arm" + suffix: 1.0}
        if z > 0.92:
            t = _clamp01((1.02 - z) / 0.10)
            return {"upper_arm" + suffix: 1.0 - t, "forearm" + suffix: t}
        if z > 0.79:
            return {"forearm" + suffix: 1.0}
        return {"hand" + suffix: 1.0}
    return weights


def w_leg(side):
    suffix = ".L" if side < 0 else ".R"
    def weights(p):
        z = p[2]
        if z > 0.51:
            return {"thigh" + suffix: 1.0}
        if z > 0.41:
            t = _clamp01((0.51 - z) / 0.10)
            return {"thigh" + suffix: 1.0 - t, "shin" + suffix: t}
        if z > 0.19:
            return {"shin" + suffix: 1.0}
        if z > 0.14:
            t = _clamp01((0.19 - z) / 0.05)
            return {"shin" + suffix: 1.0 - t, "foot" + suffix: t}
        return {"foot" + suffix: 1.0}
    return weights


def w_head(_p):
    return {"head": 1.0}


def w_hips(_p):
    return {"hips": 1.0}


def w_chest(_p):
    return {"chest": 1.0}


# --- import the CC0 base and reshape it --------------------------------------
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(RANGER))


def rot180(v):
    return Vector((-v.x, -v.y, v.z))


HEAD_SCALE = 0.40
HEAD_Z0 = 1.200


def xform_body(v):
    p = rot180(v)
    return Vector(((p.x - 0.046) * 0.400, p.y * 0.410, 0.80 + (p.z - 0.375) * (0.445 / 0.873)))


def xform_head(v):
    p = rot180(v)
    return Vector(((p.x + 0.012) * HEAD_SCALE, (p.y - 0.009) * HEAD_SCALE,
                   HEAD_Z0 + (p.z - 1.052) * HEAD_SCALE))


def xform_leg(side):
    def f(v):
        p = rot180(v)
        x = side * 0.095 + (p.x - side * 0.1685) * 0.653
        y = -0.085 + (p.y + 0.128) * 0.600
        z = 0.004 + (p.z + 0.002) * 1.620
        return Vector((x, y, z))
    return f


def xform_cape(v):
    p = rot180(v)
    return Vector((p.x * 0.52, -0.15 + (p.y + 0.044) * 0.351,
                   0.72 + (p.z - 0.094) * 0.424))


def xform_arm(side):
    theta = math.radians(side * 81.0)
    ct, st = cos(theta), sin(theta)
    def f(v):
        p = rot180(v)
        local = Vector((p.x - side * 0.089, p.y, p.z - 1.107))
        lx = local.x * 0.618
        ly = local.y * 0.56
        lz = local.z * 0.56
        rx = ct * lx + st * lz
        rz = -st * lx + ct * lz
        return Vector((side * 0.176 + rx, ly + 0.010, 1.20 + rz))
    return f


PACK_PARTS = [
    ("Rogue_Body", xform_body, w_body),
    ("Rogue_Head", xform_head, w_head),
    ("Rogue_LegLeft", xform_leg(-1), w_leg(-1)),
    ("Rogue_LegRight", xform_leg(1), w_leg(1)),
    ("Rogue_ArmLeft", xform_arm(-1), w_arm(-1)),
    ("Rogue_ArmRight", xform_arm(1), w_arm(1)),
    ("Rogue_Cape", xform_cape, w_cape),
]

for obj_name, transform, weight_fn in PACK_PARTS:
    obj = bpy.data.objects[obj_name]
    mesh = obj.data
    mw = obj.matrix_world
    uv_data = mesh.uv_layers.active.data
    vmap = {}
    for poly in mesh.polygons:
        corners = []
        uvs = []
        for li in poly.loop_indices:
            vi = mesh.loops[li].vertex_index
            if vi not in vmap:
                p = transform(mw @ mesh.vertices[vi].co)
                vmap[vi] = len(verts)
                verts.append(tuple(p))
                vertex_weights.append(weight_fn(p))
            corners.append(vmap[vi])
            uv = uv_data[li].uv
            uvs.append((uv.x * PACK_UV_SCALE, uv.y * PACK_UV_SCALE))
        faces.append(tuple(corners))
        face_uvs.append(uvs)

# --- hero pieces -------------------------------------------------------------

# 1. Knitted lantern-keeper cap: soft dome, folded teal band, gold pom, front star.
add_ellipsoid((0.0, 0.008, 1.615), (0.234, 0.224, 0.150), 0, w_head,
              segments=22, rings=10, keep=lambda c: c[2] > 1.612)
add_ring((0.0, 0.008, 1.596), (0, 0, 1), 0.237, 0.027, 1, w_head, segments=26, sides=8)
add_ellipsoid((0.0, 0.008, 1.780), (0.034, 0.034, 0.034), 2, w_head, segments=14, rings=8)
add_star((0.0, 0.281, 1.600), 0.046, 0.020, -1, 2, w_head, two_sided=False)
# knitted ear flaps (two small teal pads at the sides of the cap)
for side in (-1, 1):
    add_ellipsoid((side * 0.216, 0.006, 1.560), (0.030, 0.050, 0.066), 1, w_head,
                  segments=12, rings=7)
    add_ellipsoid((side * 0.222, 0.006, 1.492), (0.017, 0.018, 0.018), 2, w_head,
                  segments=10, rings=6)

# 2. Scarf tail hanging at the front-left (the pack scarf is painted; this adds
#    a modelled tail with a gold tip).
add_stroke([(-0.085, 0.150, 1.205), (-0.105, 0.163, 1.140),
            (-0.118, 0.160, 1.070), (-0.120, 0.150, 1.010)], 0.020, 0, w_body, sides=6)
add_stroke([(-0.120, 0.150, 1.015), (-0.121, 0.148, 0.980)], 0.021, 2, w_body, sides=6)

# 3. Leather satchel on the right-back hip with a diagonal strap and gold buckle.
add_tube([
    (0.790, 0.226, -0.010, 0.026, 0.034),
    (0.812, 0.232, -0.010, 0.042, 0.058),
    (0.870, 0.236, -0.010, 0.048, 0.068),
    (0.930, 0.232, -0.010, 0.044, 0.062),
    (0.956, 0.226, -0.010, 0.028, 0.040),
], 12, 3, w_hips)
add_ellipsoid((0.236, -0.010, 0.930), (0.052, 0.068, 0.058), 4, w_hips,
              segments=12, rings=8, keep=lambda c: c[0] > 0.250 or c[2] > 0.948)
add_ellipsoid((0.294, -0.010, 0.902), (0.012, 0.024, 0.020), 2, w_hips,
              segments=10, rings=6)
add_stroke([
    (-0.138, 0.138, 1.185), (-0.020, 0.158, 1.085), (0.105, 0.140, 0.975),
    (0.186, 0.062, 0.920), (0.205, -0.040, 0.912), (0.120, -0.145, 1.000),
    (-0.030, -0.158, 1.090), (-0.140, -0.125, 1.175), (-0.165, 0.000, 1.205),
    (-0.138, 0.138, 1.185),
], 0.015, 4, w_body, sides=5)

# 4. Hanging belt lantern charm on the left hip: ring, brass cap, glowing glass,
#    brass foot and a little bead.
LX, LY = -0.176, 0.092
add_ring((LX, LY, 0.838), (0, 1, 0), 0.022, 0.005, 2, w_hips, segments=12, sides=5)
add_ring((LX, LY, 0.815), (0, 1, 0), 0.014, 0.004, 2, w_hips, segments=10, sides=5)
add_tube([(0.795, LX, LY, 0.008, 0.008), (0.782, LX, LY, 0.042, 0.042),
          (0.770, LX, LY, 0.036, 0.036)], 8, 2, w_hips)
add_tube([(0.712, LX, LY, 0.032, 0.032), (0.768, LX, LY, 0.032, 0.032)],
         6, 5, w_hips, cap_bottom=True, cap_top=True)
add_tube([(0.692, LX, LY, 0.038, 0.038), (0.712, LX, LY, 0.038, 0.038)],
         8, 11, w_hips)
add_ellipsoid((LX, LY, 0.680), (0.012, 0.012, 0.014), 2, w_hips, segments=8, rings=5)

# 4b. Cape clasp at the collar: two gold beads joined by a short chain.
for side in (-1, 1):
    add_ellipsoid((side * 0.074, 0.152, 1.196), (0.023, 0.020, 0.023), 2, w_chest,
                  segments=12, rings=7)
add_stroke([(-0.074, 0.156, 1.194), (0.0, 0.164, 1.186), (0.074, 0.156, 1.194)],
           0.006, 2, w_chest, sides=5)
# 4c. Small buttoned belt purse on the right front and four lantern cage bars.
add_ellipsoid((0.122, 0.132, 0.856), (0.038, 0.030, 0.046), 4, w_hips,
              segments=12, rings=8)
add_ellipsoid((0.122, 0.160, 0.862), (0.013, 0.010, 0.013), 2, w_hips, segments=8, rings=5)
for ang in (0.0, 90.0, 180.0, 270.0):
    a = math.radians(ang)
    bx = LX + cos(a) * 0.035
    by = LY + sin(a) * 0.035
    add_stroke([(bx, by, 0.714), (bx, by, 0.768)], 0.0055, 11, w_hips, sides=4)

# 5. Gold hem trim along the cape's lower edge.
hem = []
for i in range(13):
    angle = math.radians(-72.0 + 144.0 * i / 12.0)
    hem.append((sin(angle) * 0.252, -0.150 - cos(angle) * 0.120, 0.724))
add_stroke(hem, 0.013, 2, w_cape, sides=5)

# 6. Gold star badge on the back cape.
add_star((0.0, -0.286, 1.020), 0.098, 0.042, 1, 2, w_cape, two_sided=True)

# --- mesh --------------------------------------------------------------------
geometry = bpy.data.meshes.new("PlayerBody")
geometry.from_pydata(verts, [], faces)
geometry.update()
body = bpy.data.objects.new("PlayerBody", geometry)
bpy.context.collection.objects.link(body)

atlas_image = make_atlas()
material = bpy.data.materials.new("Explorer atlas")
material.use_nodes = True
material.use_backface_culling = False
nodes = material.node_tree.nodes
shader = nodes["Principled BSDF"]
shader.inputs["Roughness"].default_value = 0.86
shader.inputs["Specular IOR Level"].default_value = 0.25
texture = nodes.new("ShaderNodeTexImage")
texture.image = atlas_image
texture.interpolation = "Linear"
material.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
geometry.materials.append(material)

uv_layer = geometry.uv_layers.new(name="Atlas")
for polygon in geometry.polygons:
    uvs = face_uvs[polygon.index]
    for k, loop in enumerate(polygon.loop_indices):
        uv_layer.data[loop].uv = uvs[k]
    polygon.use_smooth = True

# Clean up the imported pack objects/armature/textures; only the game rig and the
# new body remain.
for obj in list(bpy.data.objects):
    if obj is not body and obj not in [body]:
        bpy.data.objects.remove(obj, do_unlink=True)
for arm in list(bpy.data.armatures):
    bpy.data.armatures.remove(arm)
for img in list(bpy.data.images):
    if img is not atlas_image and img.users == 0:
        bpy.data.images.remove(img)

# # --- rig -------------------------------------------------------------------
rig_data = bpy.data.armatures.new("PlayerRig")
rig = bpy.data.objects.new("PlayerRig", rig_data)
bpy.context.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode="EDIT")

BONES = [
    ("root", (0, 0, 0), (0, 0, 0.12), None),
    ("hips", (0, 0, 0.86), (0, 0, 0.96), "root"),
    ("spine", (0, 0, 0.96), (0, 0, 1.08), "hips"),
    ("chest", (0, 0, 1.08), (0, 0, 1.22), "spine"),
    # Two cape bones so the cloth trails in the run and lifts in the glide. They
    # sit inside the cape's back, not on its surface, so a swing never tears it.
    ("cape_a", (0, -0.17, 1.10), (0, -0.19, 0.98), "chest"),
    ("cape_b", (0, -0.19, 0.98), (0, -0.21, 0.86), "cape_a"),
    ("neck", (0, 0, 1.22), (0, 0, 1.32), "chest"),
    ("head", (0, 0, 1.32), (0, 0, 1.57), "neck"),
]
for side, suffix in ((-1, ".L"), (1, ".R")):
    BONES += [
        ("shoulder" + suffix, (side * 0.055, 0, 1.21), (side * 0.176, 0, 1.20), "chest"),
        ("upper_arm" + suffix, (side * 0.176, 0, 1.20), (side * 0.221, 0.009, 0.965), "shoulder" + suffix),
        ("forearm" + suffix, (side * 0.221, 0.009, 0.965), (side * 0.250, 0.018, 0.775), "upper_arm" + suffix),
        ("hand" + suffix, (side * 0.250, 0.018, 0.775), (side * 0.262, 0.020, 0.655), "forearm" + suffix),
        ("thigh" + suffix, (side * 0.086, 0, 0.855), (side * 0.094, 0.003, 0.465), "hips"),
        ("shin" + suffix, (side * 0.094, 0.003, 0.465), (side * 0.100, 0.010, 0.145), "thigh" + suffix),
        ("foot" + suffix, (side * 0.100, 0.010, 0.145), (side * 0.101, 0.150, 0.055), "shin" + suffix),
    ]
for name, head, tail, parent in BONES:
    bone = rig_data.edit_bones.new(name)
    bone.head = head
    bone.tail = tail
    if parent:
        bone.parent = rig_data.edit_bones[parent]
bpy.ops.object.mode_set(mode="OBJECT")

body.parent = rig
modifier = body.modifiers.new("Armature", "ARMATURE")
modifier.object = rig

groups = {name: body.vertex_groups.new(name=name) for name, _, _, _ in BONES}
for index, weights in enumerate(vertex_weights):
    total = sum(weights.values())
    for name, weight in weights.items():
        if weight > 0.0001:
            groups[name].add([index], weight / total, "REPLACE")

triangles = sum(len(polygon.vertices) - 2 for polygon in geometry.polygons)
print("PLAYER_STATS tris=%d verts=%d polys=%d bones=%d materials=%d uv=%d" % (
    triangles, len(geometry.vertices), len(geometry.polygons), len(rig_data.bones),
    len(geometry.materials), len(geometry.uv_layers)))

# --- animation -------------------------------------------------------------
# Bone space notes: the up bones (spine, chest, head) lean forward on -X; the
# down bones (thigh, upper arm) swing forward on +X; the shin flexes back on
# -X. The hips bone's local Y is world +Z, so a vertical drop is location.y.
FPS = 30
bpy.context.scene.render.fps = FPS
for _bone in rig.pose.bones:
    _bone.rotation_mode = "XYZ"

THIGH_LEN = 0.39
SHIN_LEN = 0.32
HIP_REST = 0.855
ANKLE_REST = 0.145


def _clamp(value, low, high):
    return max(low, min(high, value))


def _leg(forward, drop, toe):
    """Sagittal two-bone solve: thigh forward, knee flex, foot counter (deg)."""
    span = math.hypot(drop, forward)
    # A leg at full stretch must solve to exactly zero, or every "neutral" pose
    # would carry a few degrees of knee bend and no one-shot would blend clean.
    if span >= THIGH_LEN + SHIN_LEN - 0.0004:
        return math.degrees(math.atan2(forward, drop)), 0.0, 0.0
    d = min(span, THIGH_LEN + SHIN_LEN - 0.0015)
    psi = math.atan2(forward, drop)
    alpha = math.acos(_clamp(
        (THIGH_LEN * THIGH_LEN + d * d - SHIN_LEN * SHIN_LEN) / (2.0 * THIGH_LEN * d),
        -1.0, 1.0))
    inner = math.acos(_clamp(
        (THIGH_LEN * THIGH_LEN + SHIN_LEN * SHIN_LEN - d * d) / (2.0 * THIGH_LEN * SHIN_LEN),
        -1.0, 1.0))
    thigh = math.degrees(psi + alpha)
    knee = math.degrees(math.pi - inner)
    return thigh, knee, knee - thigh + toe


def _pose():
    return {}


def _bone(pose, name, x=0.0, y=0.0, z=0.0, lx=0.0, ly=0.0, lz=0.0):
    pose[name] = (x, y, z, lx, ly, lz)


def _hips(pose, drop=0.0):
    # The hips bone points up: its local Y is world +Z.
    pose["hips"] = (0.0, 0.0, 0.0, 0.0, drop, 0.0)


def _leg_side(pose, side, forward, hip_drop, lift, toe):
    drop = (HIP_REST + hip_drop) - (ANKLE_REST + lift)
    thigh, knee, foot = _leg(forward, drop, toe)
    suffix = ".L" if side < 0 else ".R"
    _bone(pose, "thigh" + suffix, x=thigh)
    _bone(pose, "shin" + suffix, x=-knee)
    _bone(pose, "foot" + suffix, x=foot)


def _cape(pose, a=0.0, b=0.0, side=0.0):
    _bone(pose, "cape_a", x=a, z=side)
    _bone(pose, "cape_b", x=b, z=side * 0.6)


def _arm_side(pose, side, swing=0.0, lift=0.0, elbow=0.0, shoulder=0.0):
    suffix = ".L" if side < 0 else ".R"
    _bone(pose, "shoulder" + suffix, x=shoulder)
    _bone(pose, "upper_arm" + suffix, x=swing, z=-side * lift)
    _bone(pose, "forearm" + suffix, x=elbow)


def _apply(pose):
    for pb in rig.pose.bones:
        value = pose.get(pb.name)
        if value is None:
            pb.rotation_euler = (0.0, 0.0, 0.0)
            pb.location = (0.0, 0.0, 0.0)
        else:
            pb.rotation_euler = (math.radians(value[0]), math.radians(value[1]), math.radians(value[2]))
            pb.location = (value[3], value[4], value[5])


def _smooth(k):
    k = _clamp(k, 0.0, 1.0)
    return k * k * (3.0 - 2.0 * k)


def _row(rows, u, index):
    """Smoothstep through a table of (phase, value...) rows."""
    for i in range(len(rows) - 1):
        first, second = rows[i], rows[i + 1]
        if u <= second[0] or i == len(rows) - 2:
            span = second[0] - first[0]
            k = 0.0 if span <= 0.0 else _smooth((u - first[0]) / span)
            return first[index] + (second[index] - first[index]) * k
    return rows[-1][index]


def idle(u):
    p = _pose()
    breath = sin(tau * u)
    shift = sin(tau * u + 1.9)
    drop = -0.004 + 0.004 * cos(tau * u)
    _hips(p, drop)
    _leg_side(p, -1, 0.0, drop, 0.0, 0.0)
    _leg_side(p, 1, 0.0, drop, 0.0, 0.0)
    _bone(p, "spine", x=-1.0 - 0.6 * breath, y=0.8 * sin(tau * u + 0.7), z=1.2 * shift)
    _bone(p, "chest", x=-0.8 - 1.1 * breath, y=-0.6 * sin(tau * u + 0.7), z=0.8 * shift)
    _bone(p, "neck", x=0.6 * breath, y=1.2 * sin(tau * u + 0.4))
    _bone(p, "head", x=-0.8 + 0.7 * breath, y=2.4 * sin(tau * u + 1.1), z=-0.8 * shift)
    _arm_side(p, -1, swing=1.6 * breath, lift=1.0 + 0.8 * shift, elbow=6.0 + 2.0 * breath)
    _arm_side(p, 1, swing=-1.2 * breath, lift=1.0 - 0.8 * shift, elbow=6.0 - 1.6 * breath)
    _cape(p, a=-2.0 + 1.2 * sin(tau * u + 0.5), b=-1.0 + 0.8 * sin(tau * u + 1.0),
        side=1.5 * sin(tau * u + 1.9))
    return p


RUN_STANCE = 0.2315   # of the 0.4 s cycle: 0.0926 s at 6.8 m/s = 0.63 m of foot travel
# The ball of the boot, measured from the ankle along the foot bone: 0.0841 m
# forward and 0.0541 m down. The ball is the contact point, not the ankle: the
# heel lifts 38 degrees through stance, so the ankle travels slower than the
# ground while the ball stays planted.
BALL_FORWARD = 0.0841
BALL_DOWN = 0.0541


def _ball_offset(toe):
    angle = math.radians(toe)
    return BALL_FORWARD * cos(angle) + BALL_DOWN * sin(angle)


def _foot_cycle(u):
    """Ankle forward, lift and toe roll for one leg over one run cycle.

    In stance the ball of the boot moves backwards at exactly 6.8 m/s relative
    to the body, which is the speed the game slides the body forward, so the
    contact point is planted while the heel rolls up. Stance lasts 0.0926 s and
    covers 0.63 m, inside the leg's reach.
    """
    if u < RUN_STANCE:
        s = u / RUN_STANCE
        ball = 0.30 - 0.63 * s
        toe = 6.0 - 38.0 * s
        forward = ball - _ball_offset(toe)
        lift = 0.0
    else:
        s = (u - RUN_STANCE) / (1.0 - RUN_STANCE)
        toe = -32.0 + 38.0 * (s ** 1.2)
        # From the stance-end ankle (-0.3726) to the stance-start ankle (0.2107).
        forward = -0.3726 + 0.5833 * _smooth(s)
        lift = 0.28 * sin(pi * s) ** 0.9
    return forward, lift, toe


def run(u):
    p = _pose()
    drop = -0.105 - 0.040 * cos(2.0 * tau * (u - 0.125))
    _hips(p, drop)
    left = _foot_cycle(u)
    right = _foot_cycle((u + 0.5) % 1.0)
    _leg_side(p, -1, left[0], drop, left[1], left[2])
    _leg_side(p, 1, right[0], drop, right[1], right[2])
    # A chase camera sees almost no sagittal motion: the lean, the elbows out
    # and the heel lift are what make the sprint read from 4 m.
    _bone(p, "spine", x=-10.0 - 2.0 * cos(2.0 * tau * u), y=6.0 * cos(tau * u), z=2.5 * sin(tau * u))
    _bone(p, "chest", x=-8.0 - 2.0 * cos(2.0 * tau * u + 0.6), y=10.0 * cos(tau * u), z=-2.0 * sin(tau * u))
    _bone(p, "neck", x=5.0)
    _bone(p, "head", x=8.0 + 1.5 * cos(2.0 * tau * u), y=-7.0 * cos(tau * u), z=1.2 * sin(tau * u))
    swing = 48.0 * cos(tau * u)
    _arm_side(p, -1, swing=-swing, lift=18.0, elbow=85.0 + 10.0 * cos(tau * u + 0.5),
        shoulder=-3.0 * cos(tau * u))
    _arm_side(p, 1, swing=swing, lift=18.0, elbow=85.0 - 10.0 * cos(tau * u + 0.5),
        shoulder=3.0 * cos(tau * u))
    _bone(p, "hand.L", x=-6.0)
    _bone(p, "hand.R", x=-6.0)
    _cape(p, a=-16.0 - 4.0 * cos(2.0 * tau * u), b=-8.0 - 3.0 * cos(2.0 * tau * u + 0.5),
        side=3.0 * sin(tau * u))
    return p


def jump_up(u):
    """0.50 s to the apex: crouch, push, reach, then settle arms for the blend."""
    p = _pose()
    if u < 0.2:
        e = _smooth(u / 0.2)
        drop, lean, swing, elbow, toe = -0.10 * e, 10.0 * e, -30.0 * e, 20.0 * e, 0.0
        lift = 6.0 * e
    elif u < 0.5:
        e = _smooth((u - 0.2) / 0.3)
        drop = -0.10 + 0.10 * e
        lean = 10.0 - 18.0 * e
        swing = -30.0 + 150.0 * e
        elbow = 20.0 - 10.0 * e
        toe = -25.0 * e
        lift = 6.0 * e
    else:
        e = _smooth((u - 0.5) / 0.5)
        drop = 0.0
        lean = -8.0 + 8.0 * e
        swing = 120.0 - 120.0 * e
        elbow = 10.0 - 10.0 * e
        toe = -25.0 + 25.0 * e
        lift = 6.0 * (1.0 - e)
    _hips(p, drop)
    _leg_side(p, -1, 0.0, drop, 0.0, toe)
    _leg_side(p, 1, 0.0, drop, 0.0, toe)
    _bone(p, "spine", x=-lean, z=0.0)
    _bone(p, "chest", x=-lean * 0.7)
    _bone(p, "neck", x=lean * 0.5)
    _bone(p, "head", x=lean * 0.6)
    _arm_side(p, -1, swing=swing, lift=lift, elbow=elbow)
    _arm_side(p, 1, swing=swing, lift=lift, elbow=elbow)
    _cape(p, a=-22.0 * sin(pi * u), b=-12.0 * sin(pi * u))
    return p


def fall(u):
    p = _pose()
    drop = -0.02
    _hips(p, drop)
    _bone(p, "spine", x=-4.0 - 1.0 * sin(tau * u), z=1.5 * sin(tau * u + 0.6))
    _bone(p, "chest", x=-3.0, y=2.0 * sin(tau * u + 0.3))
    _bone(p, "neck", x=2.0)
    _bone(p, "head", x=4.0 + 1.0 * sin(tau * u + 1.2), y=-3.0 * sin(tau * u + 0.4))
    _arm_side(p, -1, swing=-8.0, lift=62.0 + 3.0 * sin(tau * u), elbow=18.0 + 4.0 * sin(tau * u + 1.0))
    _arm_side(p, 1, swing=-8.0, lift=62.0 - 3.0 * sin(tau * u), elbow=18.0 - 4.0 * sin(tau * u + 1.0))
    _leg_side(p, -1, 0.16, drop, 0.03, 16.0)
    _leg_side(p, 1, -0.14, drop, 0.05, 20.0)
    _cape(p, a=-26.0 + 3.0 * sin(tau * u), b=-14.0 + 2.0 * sin(tau * u + 0.6))
    return p


def land(u):
    """0.10 s squash, then a settle that returns exactly to neutral."""
    p = _pose()
    if u <= 0.27:
        e = (u / 0.27) ** 2
        drop = -0.14 * e
        lean = 16.0 * e
        swing = 34.0 * e
        elbow = 26.0 * e
        lift = 10.0 * e
    else:
        k = (u - 0.27) / 0.73
        e = cos(k * pi * 0.5)
        drop = -0.14 * e + 0.012 * sin(k * pi)
        lean = 16.0 * e
        swing = 34.0 * e
        elbow = 26.0 * e
        lift = 10.0 * e
    _hips(p, drop)
    _leg_side(p, -1, 0.0, drop, 0.0, 0.0)
    _leg_side(p, 1, 0.0, drop, 0.0, 0.0)
    _bone(p, "spine", x=-lean)
    _bone(p, "chest", x=-lean * 0.6)
    _bone(p, "neck", x=lean * 0.4)
    _bone(p, "head", x=lean * 0.5)
    _arm_side(p, -1, swing=swing, lift=lift, elbow=elbow)
    _arm_side(p, 1, swing=swing, lift=lift, elbow=elbow)
    _cape(p, a=10.0 * e, b=5.0 * e)
    return p


def glide(u):
    p = _pose()
    drop = -0.02
    _hips(p, drop)
    _bone(p, "spine", x=-12.0 + 1.5 * sin(tau * u), z=1.5 * sin(tau * u + 0.9))
    _bone(p, "chest", x=-8.0 + 1.0 * sin(tau * u + 0.4), y=2.0 * sin(tau * u))
    _bone(p, "neck", x=6.0)
    _bone(p, "head", x=8.0 + 1.0 * sin(tau * u + 1.3), y=-2.0 * sin(tau * u))
    _arm_side(p, -1, swing=-6.0, lift=78.0 + 3.0 * sin(tau * u), elbow=8.0)
    _arm_side(p, 1, swing=-6.0, lift=78.0 - 3.0 * sin(tau * u), elbow=8.0)
    _leg_side(p, -1, -0.10, drop, 0.04, 22.0)
    _leg_side(p, 1, -0.26, drop, 0.10, 26.0)
    _cape(p, a=-52.0 + 3.0 * sin(tau * u), b=-26.0 + 2.0 * sin(tau * u + 0.4))
    return p


def grab(u):
    """Neutral to the hang under the lip: hands at 1.32 m above the feet."""
    p = _pose()
    e = _smooth(u)
    drop = -0.12 * e
    _hips(p, drop)
    _leg_side(p, -1, 0.06 * e, drop, 0.02 * e, 20.0 * e)
    _leg_side(p, 1, 0.06 * e, drop, 0.02 * e, 20.0 * e)
    _bone(p, "spine", x=-4.0 * e)
    _bone(p, "chest", x=-2.0 * e)
    _bone(p, "neck", x=2.0 * e)
    _bone(p, "head", x=4.0 * e)
    _arm_side(p, -1, swing=150.0 * e, lift=10.0 * e, elbow=18.0 * e)
    _arm_side(p, 1, swing=150.0 * e, lift=10.0 * e, elbow=18.0 * e)
    _cape(p, a=-6.0 * e, b=-4.0 * e)
    return p


# phase, hip drop, arm swing, elbow, foot forward, foot lift, toe, spine, chest, neck, head
PULL_ROWS = [
    (0.00, -0.12, 150.0, 18.0, 0.06, 0.02, 20.0, -4.0, -2.0, 2.0, 4.0),
    (0.45, 0.18, 70.0, 80.0, 0.42, 0.44, 16.0, -22.0, -14.0, 8.0, 12.0),
    (0.80, 0.10, 28.0, 34.0, 0.26, 0.30, 8.0, -12.0, -8.0, 4.0, 6.0),
    (1.00, 0.00, 0.0, 0.0, 0.00, 0.00, 0.0, 0.0, 0.0, 0.0, 0.0),
]


def pull_up(u):
    """0.433 s: hang, pull to a knee tuck, then stand neutral for the blend."""
    p = _pose()
    drop = _row(PULL_ROWS, u, 1)
    _hips(p, drop)
    _leg_side(p, -1, _row(PULL_ROWS, u, 4), drop, _row(PULL_ROWS, u, 5), _row(PULL_ROWS, u, 6))
    _leg_side(p, 1, _row(PULL_ROWS, u, 4), drop, _row(PULL_ROWS, u, 5), _row(PULL_ROWS, u, 6))
    _bone(p, "spine", x=_row(PULL_ROWS, u, 7))
    _bone(p, "chest", x=_row(PULL_ROWS, u, 8))
    _bone(p, "neck", x=_row(PULL_ROWS, u, 9))
    _bone(p, "head", x=_row(PULL_ROWS, u, 10))
    lift = 10.0 * (1.0 - _smooth(u))
    _arm_side(p, -1, swing=_row(PULL_ROWS, u, 2), lift=lift, elbow=_row(PULL_ROWS, u, 3))
    _arm_side(p, 1, swing=_row(PULL_ROWS, u, 2), lift=lift, elbow=_row(PULL_ROWS, u, 3))
    _cape(p, a=-6.0 * (1.0 - u), b=-4.0 * (1.0 - u))
    return p


def interact(u):
    """A small reach with the right hand, then back to neutral."""
    p = _pose()
    if u < 0.45:
        e = _smooth(u / 0.45)
    elif u < 0.62:
        e = 1.0
    else:
        e = 1.0 - _smooth((u - 0.62) / 0.38)
    drop = -0.03 * e
    _hips(p, drop)
    _leg_side(p, -1, 0.0, drop, 0.0, 0.0)
    _leg_side(p, 1, 0.0, drop, 0.0, 0.0)
    _bone(p, "spine", x=-9.0 * e, y=-4.0 * e)
    _bone(p, "chest", x=-5.0 * e, y=-5.0 * e)
    _bone(p, "neck", x=-4.0 * e)
    _bone(p, "head", x=-8.0 * e)
    _arm_side(p, 1, swing=62.0 * e, lift=6.0 * e, elbow=24.0 * e)
    _arm_side(p, -1, swing=-10.0 * e, lift=4.0 * e, elbow=8.0 * e)
    _bone(p, "hand.R", x=-20.0 * e)
    _cape(p, a=-3.0 * e, b=-2.0 * e)
    return p


# --- the hold pose -----------------------------------------------------------
# The child carried the Starbolt on `hand.R` while the clips kept swinging that
# arm, so the tool floated in front of a hand that was not holding it. Each
# animated clip now gets a twin with the right arm locked in a hold: upper arm
# down and a little in, forearm bent across the body, fist at hip height. The
# left arm, the legs, the hips and the cape come from the same clip, so the body
# still moves like the same child.
HOLD = dict(shoulder=0.0, upper_x=-12.0, upper_z=9.0, elbow=64.0, hand_x=6.0)


def _hold_arm(pose):
    """Replace the right arm with the hold shape, whatever the clip did."""
    _bone(pose, "shoulder.R", x=HOLD["shoulder"])
    _bone(pose, "upper_arm.R", x=HOLD["upper_x"], z=HOLD["upper_z"])
    _bone(pose, "forearm.R", x=HOLD["elbow"])
    _bone(pose, "hand.R", x=HOLD["hand_x"])
    return pose


def _hold(base):
    def clip(u):
        return _hold_arm(base(u))
    return clip


CLIPS = [
    ("idle", 90, idle),
    ("run", 12, run),
    ("jump_up", 15, jump_up),
    ("fall", 18, fall),
    ("land", 11, land),
    ("glide", 24, glide),
    ("grab", 8, grab),
    ("pull_up", 13, pull_up),
    ("interact", 14, interact),
    # The hold twins: same body, same timing, a still right arm.
    ("idle_hold", 90, _hold(idle)),
    ("run_hold", 12, _hold(run)),
    ("jump_hold", 15, _hold(jump_up)),
    ("fall_hold", 18, _hold(fall)),
    ("land_hold", 11, _hold(land)),
    ("glide_hold", 24, _hold(glide)),
    ("grab_hold", 8, _hold(grab)),
    ("pull_up_hold", 13, _hold(pull_up)),
    ("interact_hold", 14, _hold(interact)),
]
CLIP_ACTIONS = {}

rig.animation_data_create()
actions = []
for name, frames, clip in CLIPS:
    action = bpy.data.actions.new(name)
    action.use_fake_user = True
    rig.animation_data.action = action
    for frame in range(frames + 1):
        _apply(clip(frame / frames))
        for pb in rig.pose.bones:
            pb.keyframe_insert("rotation_euler", frame=frame, group=pb.name)
            pb.keyframe_insert("location", frame=frame, group=pb.name)
    for curve in action.fcurves:
        for point in curve.keyframe_points:
            point.interpolation = "LINEAR"
    try:
        action.use_frame_range = True
        action.frame_start = 0.0
        action.frame_end = float(frames)
    except AttributeError:
        pass
    actions.append(action)
    CLIP_ACTIONS[name] = action
    print("PLAYER_CLIP %-8s frames=%d length=%.3fs" % (name, frames, frames / FPS))

rig.animation_data.action = None
_apply({})
print("PLAYER_CLIPS %s" % ",".join(action.name for action in actions))

# --- export ----------------------------------------------------------------
bpy.ops.object.select_all(action="DESELECT")
rig.select_set(True)
body.select_set(True)
bpy.context.view_layer.objects.active = rig
bpy.ops.export_scene.gltf(
    filepath=str(OUT),
    export_format="GLB",
    use_selection=True,
    export_animations=True,
    export_animation_mode="ACTIONS",
    export_frame_range=False,
    export_force_sampling=True,
    export_optimize_animation_size=False,
    export_anim_slide_to_zero=True,
    export_skins=True,
    export_yup=True,
)
print("PLAYER_EXPORT %s" % OUT)

# --- stills ----------------------------------------------------------------
if "--shots" in sys.argv:
    shots = Path(sys.argv[sys.argv.index("--shots") + 1])
    shots.mkdir(parents=True, exist_ok=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 24
    scene.cycles.use_denoising = True
    scene.render.film_transparent = False
    scene.render.resolution_x = 900
    scene.render.resolution_y = 1300
    scene.render.image_settings.file_format = "PNG"
    world = bpy.data.worlds.new("Studio")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.64, 0.66, 0.68, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.55
    scene.world = world
    bpy.ops.mesh.primitive_plane_add(size=8, location=(0, 0, 0))
    floor = bpy.context.object
    floor.name = "Studio floor"
    floor_material = bpy.data.materials.new("Studio floor")
    floor_material.use_nodes = True
    floor_material.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.72, 0.70, 0.64, 1)
    floor_material.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.95
    floor.data.materials.append(floor_material)

    def area(name, location, energy, size):
        light = bpy.data.lights.new(name, "AREA")
        light.energy = energy
        light.size = size
        obj = bpy.data.objects.new(name, light)
        bpy.context.collection.objects.link(obj)
        obj.location = location
        direction = Vector((0, 0, 0.95)) - obj.location
        obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
        return obj

    area("Key", (2.4, 3.2, 3.4), 420, 3.0)
    area("Fill", (-3.0, 2.2, 1.8), 150, 3.5)
    area("Rim", (0.4, -3.6, 3.0), 300, 2.5)

    camera_data = bpy.data.cameras.new("Sheet")
    camera_data.type = "ORTHO"
    camera_data.ortho_scale = 1.95
    camera = bpy.data.objects.new("Sheet", camera_data)
    bpy.context.collection.objects.link(camera)
    scene.camera = camera
    target = Vector((0, 0, 0.82))
    for name, location in [
        ("front", (0, 4.6, 0.82)),
        ("back", (0, -4.6, 0.82)),
        ("side", (4.6, 0, 0.82)),
        ("three-quarter", (3.3, 3.3, 1.35)),
    ]:
        camera.location = location
        camera.rotation_euler = (target - Vector(location)).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = str(shots / (name + ".png"))
        bpy.ops.render.render(write_still=True)
        print("PLAYER_SHOT %s" % scene.render.filepath)

# --- pose sheet (debug) ------------------------------------------------------
# Workbench side renders of the key animation poses. Fast enough to iterate on
# and enough to see whether a knee or elbow bends the wrong way.
if "--poses" in sys.argv:
    pose_dir = Path(sys.argv[sys.argv.index("--poses") + 1])
    pose_dir.mkdir(parents=True, exist_ok=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    scene.display.shading.show_shadows = False
    scene.display.shading.show_cavity = True
    scene.render.resolution_x = 520
    scene.render.resolution_y = 760
    scene.render.film_transparent = False
    pose_camera = bpy.data.objects.get("Sheet")
    if pose_camera is None:
        camera_data = bpy.data.cameras.new("Sheet")
        camera_data.type = "ORTHO"
        camera_data.ortho_scale = 1.95
        pose_camera = bpy.data.objects.new("Sheet", camera_data)
        bpy.context.collection.objects.link(pose_camera)
    pose_camera.data.type = "ORTHO"
    pose_camera.data.ortho_scale = 2.1
    scene.camera = pose_camera
    pose_camera.location = (4.6, 1.6, 1.0)
    pose_camera.rotation_euler = (Vector((0, 0, 0.85)) - Vector(pose_camera.location)).to_track_quat("-Z", "Y").to_euler()
    poses = [
        ("run", 0), ("run", 2), ("run", 3), ("run", 5), ("run", 6), ("run", 9),
        ("jump_up", 2), ("jump_up", 8), ("fall", 0), ("land", 3),
        ("glide", 0), ("grab", 8), ("pull_up", 5), ("interact", 7),
        ("idle_hold", 0), ("run_hold", 3), ("run_hold", 9), ("jump_hold", 8),
        ("glide_hold", 12), ("grab_hold", 4), ("interact_hold", 7),
    ]
    for name, frame in poses:
        rig.animation_data.action = CLIP_ACTIONS[name]
        scene.frame_set(frame)
        scene.render.filepath = str(pose_dir / ("%s-%02d.png" % (name, frame)))
        bpy.ops.render.render(write_still=True)
        print("PLAYER_POSE %s" % scene.render.filepath)
    rig.animation_data.action = None
    _apply({})
