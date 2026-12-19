"""Build the two hero props for piece 450: the Starbolt blaster and the Leafwhisk.

Both props are reshaped from the approved CC0 packs and rebuilt to the Starlight
Hollow style, the way the child was in piece 448. Neither is shipped as it comes.

Blaster (assets/models/blaster.glb):
  base geometry from KayKit Adventurers 2.0 (FREE) `mug_empty.gltf` (teal
  lacquered housing with its brass hoops, reshaped into the body) and
  `smokebomb.gltf` (round glass starlight core chamber on top), plus modelled
  brass muzzle bell with its dark bore at the exact shot point, gold stars,
  brass lantern cage and bail ring, teal leaf fins, wooden grip with leather
  wrap, trigger guard and rear cap. One atlas (512x512), one material.

Leafwhisk (assets/models/leafwhisk.glb):
  base geometry from Quaternius Stylized Nature MegaKit `Mushroom_Common.gltf`
  (one cap reshaped into the leaf hat) and `Fern_1.gltf` (fronds reshaped into
  the two leaf ears and the five-blade spinning intake fan), plus modelled
  round body, cream face mask and belly, big soft eyes with glints, gold beak,
  rosy cheeks, cream/teal fur ruff, paws, twig grip stem, gold forehead star,
  chest starlight bead and glowing aqua fan. The intake fan is its own child
  object `IntakeFan` under the root `Leafwhisk` (same atlas and material) so
  explorer.gd can spin it. One atlas (512x512), one material.

Muzzle contract (kept exactly):
  glTF forward is -Z (Blender +Y). The blaster's muzzle face sits at glTF
  z = -0.65 with the barrel axis at glTF y = 0.005, so the runtime muzzle spark
  at blaster-local (0, 0.005, -0.71) and the aqua ring at (0, 0.005, -0.655)
  frame the modelled mouth; the grip point (0, -0.17, 0) lies inside the
  handle. The Leafwhisk brush fan reaches glTF z = -0.55 where its particles
  emit, and its grip point (0, -0.16, 0) lies inside the twig stem.

Run:
  blender -b -P godot/tools/build_hero_tools_450.py -- [--out-dir DIR]
"""
import math
import sys
from math import cos, sin, pi, tau
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
CC0 = Path("C:/Users/error/freebuff/tools/cc0")
KAYKIT_ADV = CC0 / "kaykit-character-pack-adventurers/KayKit_Adventurers_2.0_FREE/Assets/gltf"
QUAT_NATURE = CC0 / "quaternius-stylized-nature-megakit/glTF"
ATLAS_SIZE = 512
WORK = ROOT / "build/qa/450-work"


def _arg(flag, default=None):
    if flag in sys.argv:
        return sys.argv[sys.argv.index(flag) + 1]
    return default


OUT_DIR = Path(_arg("--out-dir", str(WORK)))


def srgb_hex(hexcode):
    def channel(value):
        value /= 255.0
        return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4
    return [channel(int(hexcode[i:i + 2], 16)) for i in (0, 2, 4)]


# --- palettes (top light, bottom dark), 8 columns x 8 rows of 64 px ----------
BLASTER_CELLS = [
    ("brass_hi", "FFE7A6", "D9A241"), ("brass", "F3C45E", "B87A26"),
    ("brass_dark", "C8933A", "7C4E18"), ("gold_star", "FFF0B8", "F0A93A"),
    ("glass_top", "F3FFFB", "8EF0E2"), ("glass_mid", "9BF4E8", "2E9C98"),
    ("glass_deep", "2E9C98", "12484F"), ("glint", "FFFFFF", "D6FFF8"),
    ("teal_body", "3FA59E", "1C5C60"), ("teal_fin", "5FC7BB", "2A7E7C"),
    ("teal_dark", "2B7E7C", "123C45"), ("wood", "B07846", "6C4324"),
    ("wood_dark", "7A4E2C", "432716"), ("leather", "5E3A24", "2E1A0E"),
    ("ink", "221A2A", "0F0B16"), ("steel", "B9C4CC", "5E6A76"),
    ("aqua_glow", "CFF6EE", "55CDBF"), ("aqua_bright", "F2FFFC", "7DEBE0"),
    ("rose", "D98A8A", "9C5158"), ("cream", "F7EBD0", "C9B48C"),
    ("gold", "FFE08A", "C2852B"),
]
WHISK_CELLS = [
    ("cream", "FFF6E0", "D8C59E"), ("cream_hi", "FFFDF4", "EFE0C0"),
    ("teal_fur", "62CBBE", "2A7E7C"), ("teal_fur_dk", "3A918C", "184A50"),
    ("leaf", "9BE3B0", "469A72"), ("leaf_teal", "7ADCC6", "2D8F8A"),
    ("leaf_dark", "3F8F6E", "1D4E42"), ("leaf_aqua", "D6FFF4", "5FD6C6"),
    ("cap_teal", "7AD9C4", "2F8479"), ("gold", "FFE08A", "C2852B"),
    ("gold_hi", "FFF3C4", "F0B048"), ("ink", "221A2A", "0F0B16"),
    ("white", "FFFFFF", "E4FBF4"), ("aqua_glow", "E8FFF9", "7DE6D8"),
    ("aqua_bright", "FFFFFF", "B6F8EA"), ("rose", "E79AA2", "B25E6C"),
    ("auburn", "C06A3E", "7C3A20"), ("wood", "A9754A", "5E3A24"),
    ("wood_dark", "7C4E2C", "432716"), ("belly", "FFE9C4", "E0C28E"),
]


def make_atlas(cells, image_name, out_png):
    atlas = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 4), dtype=np.float32)
    atlas[:, :, 3] = 1.0
    for index, (_name, top_hex, bot_hex) in enumerate(cells):
        col = index // 8
        row = index % 8
        x0, y0 = col * 64, row * 64
        top = np.array(srgb_hex(top_hex), dtype=np.float32)
        bot = np.array(srgb_hex(bot_hex), dtype=np.float32)
        t = np.linspace(0.0, 1.0, 64, dtype=np.float32)[:, None, None]
        grad = bot[None, None, :] * (1.0 - t) + top[None, None, :] * t
        atlas[y0:y0 + 64, x0:x0 + 64, :3] = grad
        atlas[y0:y0 + 64, x0:x0 + 64, 3] = 1.0
    image = bpy.data.images.new(image_name, width=ATLAS_SIZE, height=ATLAS_SIZE, alpha=True)
    image.pixels = atlas.reshape(-1).tolist()
    image.pack()
    image.name = "atlas450"
    out_png.parent.mkdir(parents=True, exist_ok=True)
    image.filepath_raw = str(out_png)
    image.file_format = "PNG"
    image.save()
    image.name = "atlas450"
    return image


class Mesh:
    """Accumulates vertices, triangles and per-corner UVs for one object."""

    def __init__(self, cells):
        self.cells = {name: (i // 8, i % 8) for i, (name, _t, _b) in enumerate(cells)}
        self.verts = []
        self.faces = []
        self.uvs = []

    def uv(self, cell, u_frac=0.5, v_frac=None):
        if v_frac is None:
            v_frac = u_frac
        col, row = self.cells[cell]
        u = (col * 64 + 8 + 48 * max(0.0, min(1.0, u_frac))) / ATLAS_SIZE
        v = (row * 64 + 6 + 52 * max(0.0, min(1.0, v_frac))) / ATLAS_SIZE
        return (u, v)

    def add(self, pts, tris, cell, v_fracs=None):
        base = len(self.verts)
        self.verts.extend(tuple(p) for p in pts)
        for tri in tris:
            self.faces.append(tuple(base + i for i in tri))
            for i in tri:
                self.uvs.append(self.uv(cell, 0.5, None if v_fracs is None else v_fracs[i]))

    def ellipsoid(self, centre, radii, cell, segs=12, rings=8, rot=None, v_span=(0.0, 1.0),
                  keep=None):
        cx, cy, cz = centre
        rx, ry, rz = radii
        pts = []
        for ring in range(1, rings):
            theta = pi * ring / rings
            z = cos(theta)
            r = sin(theta)
            for i in range(segs):
                a = tau * i / segs
                p = Vector((rx * r * cos(a), ry * r * sin(a), rz * z))
                if rot is not None:
                    p = rot @ p
                pts.append((cx + p.x, cy + p.y, cz + p.z))
        top = len(pts)
        p = rot @ Vector((0, 0, rz)) if rot is not None else Vector((0, 0, rz))
        pts.append((cx + p.x, cy + p.y, cz + p.z))
        bottom = len(pts)
        p = rot @ Vector((0, 0, -rz)) if rot is not None else Vector((0, 0, -rz))
        pts.append((cx + p.x, cy + p.y, cz + p.z))
        vf = []
        for ring in range(1, rings):
            theta = pi * ring / rings
            z = (cos(theta) + 1.0) * 0.5
            for i in range(segs):
                vf.append(v_span[0] + (v_span[1] - v_span[0]) * z)
        vf.append(v_span[1])
        vf.append(v_span[0])
        tris = []
        for ring in range(rings - 2):
            for i in range(segs):
                a = ring * segs + i
                b = ring * segs + (i + 1) % segs
                tris.append((a, b, b + segs))
                tris.append((a, b + segs, a + segs))
        for i in range(segs):
            a = i
            b = (i + 1) % segs
            tris.append((b, a, top))
            a = (rings - 2) * segs + i
            b = (rings - 2) * segs + (i + 1) % segs
            tris.append((a, b, bottom))
        if keep is not None:
            kept = []
            for tri in tris:
                c = [sum(pts[i][k] for i in tri) / 3.0 for k in range(3)]
                if keep(c):
                    kept.append(tri)
            tris = kept
        self.add(pts, tris, cell, vf)

    def tube(self, points, radii, cell, sides=10, cap0=True, cap1=True, v_span=(0.0, 1.0),
             squash=None):
        """Tube through a list of 3D centres with one radius per centre."""
        centres = [Vector(p) for p in points]
        rings = []
        n = len(centres)
        for index, c in enumerate(centres):
            ahead = centres[min(index + 1, n - 1)]
            behind = centres[max(index - 1, 0)]
            tangent = ahead - behind
            if tangent.length < 1e-7:
                tangent = Vector((0, 0, 1))
            tangent.normalize()
            ref = Vector((0, 0, 1)) if abs(tangent.z) < 0.92 else Vector((0, 1, 0))
            side = tangent.cross(ref).normalized()
            up = side.cross(tangent).normalized()
            r = radii[index] if isinstance(radii, (list, tuple)) else radii
            ring = []
            for i in range(sides):
                a = tau * i / sides
                off = side * (r * cos(a)) + up * (r * sin(a))
                if squash is not None:
                    off = side * (off.dot(side) * squash[0]) + up * (off.dot(up) * squash[1])
                ring.append(tuple(c + off))
            rings.append(ring)
        pts = [v for ring in rings for v in ring]
        vf = []
        for index in range(n):
            t = index / max(1, n - 1)
            vf.extend([v_span[0] + (v_span[1] - v_span[0]) * t] * sides)
        tris = []
        for index in range(n - 1):
            for i in range(sides):
                a = index * sides + i
                b = index * sides + (i + 1) % sides
                tris.append((a, b, b + sides))
                tris.append((a, b + sides, a + sides))
        if cap0:
            c0 = len(pts)
            pts.append(tuple(centres[0]))
            vf.append(v_span[0])
            for i in range(sides):
                tris.append((i, c0, (i + 1) % sides))
        if cap1:
            c1 = len(pts)
            pts.append(tuple(centres[-1]))
            vf.append(v_span[1])
            base = (n - 1) * sides
            for i in range(sides):
                tris.append((base + i, base + (i + 1) % sides, c1))
        self.add(pts, tris, cell, vf)

    def torus(self, centre, axis, big_r, small_r, cell, segs=16, sides=6):
        c = Vector(centre)
        n = Vector(axis).normalized()
        ref = Vector((0, 0, 1)) if abs(n.z) < 0.92 else Vector((1, 0, 0))
        u = n.cross(ref).normalized()
        v = n.cross(u).normalized()
        pts = []
        vf = []
        for i in range(segs):
            a = tau * i / segs
            radial = u * cos(a) + v * sin(a)
            for j in range(sides):
                b = tau * j / sides
                p = c + radial * (big_r + small_r * cos(b)) + n * (small_r * sin(b))
                pts.append(tuple(p))
                vf.append(0.5 + 0.5 * sin(b))
        tris = []
        for i in range(segs):
            for j in range(sides):
                a = i * sides + j
                b = i * sides + (j + 1) % sides
                cc = ((i + 1) % segs) * sides + (j + 1) % sides
                d = ((i + 1) % segs) * sides + j
                tris.append((a, b, cc))
                tris.append((a, cc, d))
        self.add(pts, tris, cell, vf)

    def leaf(self, base, direction, length, width, thick, cell, bend=(0.0, 0.0, 0.0),
             steps=5, v_span=(0.15, 0.95)):
        """A double-sided tapered leaf blade sweeping from base along direction."""
        b = Vector(base)
        d = Vector(direction).normalized()
        ref = Vector((0, 0, 1)) if abs(d.z) < 0.92 else Vector((1, 0, 0))
        side = d.cross(ref).normalized()
        up = side.cross(d).normalized()
        bend = Vector(bend)
        pts = []
        vf = []
        for s in range(steps):
            t = s / (steps - 1)
            c = b + d * (length * t) + bend * (t * t)
            half = width * (sin(pi * min(1.0, 0.08 + t * 0.92)) ** 0.7) * (0.55 + 0.45 * (1.0 - t))
            th = thick * (1.0 - 0.75 * t)
            pts.append(tuple(c - side * half))
            pts.append(tuple(c - up * th))
            pts.append(tuple(c + side * half))
            pts.append(tuple(c + up * th))
            for _ in range(4):
                vf.append(v_span[0] + (v_span[1] - v_span[0]) * t)
        tris = []
        for s in range(steps - 1):
            a0 = s * 4
            b0 = (s + 1) * 4
            for i in range(4):
                p = a0 + i
                q = a0 + (i + 1) % 4
                r = b0 + (i + 1) % 4
                k = b0 + i
                tris.append((p, r, q))
                tris.append((p, k, r))
        tip = len(pts)
        pts.append(tuple(b + d * length + bend))
        vf.append(v_span[1])
        base_i = (steps - 1) * 4
        for i in range(4):
            tris.append((base_i + i, tip, base_i + (i + 1) % 4))
        self.add(pts, tris, cell, vf)

    def star(self, centre, axis, radius, inner, cell, thickness=0.006):
        """Two-sided five-point star disc facing axis."""
        c = Vector(centre)
        n = Vector(axis).normalized()
        ref = Vector((0, 0, 1)) if abs(n.z) < 0.92 else Vector((1, 0, 0))
        u = n.cross(ref).normalized()
        v = n.cross(u).normalized()
        ring = []
        for i in range(10):
            a = pi * 0.5 + tau * i / 10
            r = radius if i % 2 == 0 else inner
            ring.append(u * cos(a) * r + v * sin(a) * r)
        for sign, shift in ((1.0, thickness), (-1.0, -thickness * 0.2)):
            pts = [tuple(c + p + n * shift) for p in ring]
            pts.append(tuple(c + n * (shift + sign * thickness * 0.5)))
            vf = [0.75] * 10 + [0.95]
            tris = []
            for i in range(10):
                if sign > 0:
                    tris.append((10, i, (i + 1) % 10))
                else:
                    tris.append((10, (i + 1) % 10, i))
            self.add(pts, tris, cell, vf)


# --- pack geometry helpers ---------------------------------------------------
def import_pack_mesh(path):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(path))
    new = [o for o in bpy.data.objects if o not in before]
    obj = next(o for o in new if o.type == "MESH")
    me = obj.data
    mw = obj.matrix_world.copy()
    verts = [mw @ v.co for v in me.vertices]
    tris = []
    for poly in me.polygons:
        vs = list(poly.vertices)
        for i in range(1, len(vs) - 1):
            tris.append((vs[0], vs[i], vs[i + 1]))
    return verts, tris


def components(verts, tris):
    parent = list(range(len(verts)))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for a, b, c in tris:
        ra, rb, rc = find(a), find(b), find(c)
        parent[rb] = ra
        parent[rc] = ra
    comps = {}
    for ti, (a, _b, _c) in enumerate(tris):
        comps.setdefault(find(a), []).append(ti)
    return list(comps.values())


def comp_bounds(verts, tris, tri_ids):
    pts = [verts[i] for ti in tri_ids for i in tris[ti]]
    mn = [min(p[k] for p in pts) for k in range(3)]
    mx = [max(p[k] for p in pts) for k in range(3)]
    return pts, mn, mx


def append_pack(mesh, verts, tris, tri_ids, xform, cell, v_axis=2, v_span=(0.05, 0.95),
                face_cell_fn=None, v_range=None):
    """Copy chosen pack triangles through xform into mesh, recoloured into cell."""
    used = {}
    pts = []
    tri_out = []
    vf = []
    for ti in tri_ids:
        tri = tris[ti]
        ids = []
        for vi in tri:
            if vi not in used:
                used[vi] = len(pts)
                pts.append(tuple(xform(verts[vi])))
            ids.append(used[vi])
        tri_out.append(tuple(ids))
    vals = [p[v_axis] for p in pts]
    lo, hi = (min(vals), max(vals)) if v_range is None else v_range
    span = max(1e-6, hi - lo)
    vf = [v_span[0] + (v_span[1] - v_span[0]) * max(0.0, min(1.0, (p[v_axis] - lo) / span)) for p in pts]
    if face_cell_fn is None:
        mesh.add(pts, tri_out, cell, vf)
    else:
        base = len(mesh.verts)
        mesh.verts.extend(pts)
        for tri in tri_out:
            cen = [sum(pts[i][k] for i in tri) / 3.0 for k in range(3)]
            cname = face_cell_fn(verts, tris, tri, cen)
            mesh.faces.append(tuple(base + i for i in tri))
            for i in tri:
                mesh.uvs.append(mesh.uv(cname, 0.5, vf[i]))


def frond_local(verts, tris, tri_ids):
    """Put one pack frond in local space: base at origin, tip along +Y, up +Z."""
    pts, mn, mx = comp_bounds(verts, tris, tri_ids)
    base = min(pts, key=lambda p: p.x * p.x + p.y * p.y + (p.z - 0.0) ** 2)
    tip = max(pts, key=lambda p: (p - base).length)
    axis = (tip - base).normalized()
    up = Vector((0, 0, 1))
    if abs(axis.z) > 0.9:
        up = Vector((0, 1, 0))
    side = axis.cross(up).normalized()
    up = side.cross(axis).normalized()
    length = max(1e-5, (tip - base).length)
    out = {}
    for ti in tri_ids:
        for vi in tris[ti]:
            if vi not in out:
                d = verts[vi] - base
                out[vi] = Vector((d.dot(side) / length, d.dot(axis) / length, d.dot(up) / length))
    return out, length


def frond_xform(local, origin, yaw, pitch, scale, roll=0.0):
    o = Vector(origin)
    cy, sy = cos(yaw), sin(yaw)
    cp, sp = cos(pitch), sin(pitch)
    cr, sr = cos(roll), sin(roll)

    def f(local_p):
        x, y, z = local_p
        # roll about Y (the frond axis)
        x, z = x * cr + z * sr, -x * sr + z * cr
        # pitch about X: tip up
        y, z = y * cp - z * sp, y * sp + z * cp
        # yaw about Z (Blender up)
        x, y = x * cy - y * sy, x * sy + y * cy
        return o + Vector((x, y, z)) * scale
    return f


def append_frond(mesh, local_map, tris, tri_ids, origin, yaw, pitch, scale, cell, roll=0.0,
                 v_span=(0.2, 0.95)):
    xf = frond_xform(local_map, origin, yaw, pitch, scale, roll)
    used = {}
    pts = []
    tri_out = []
    for ti in tri_ids:
        ids = []
        for vi in tris[ti]:
            if vi not in used:
                used[vi] = len(pts)
                pts.append(tuple(xf(local_map[vi])))
            ids.append(used[vi])
        tri_out.append(tuple(ids))
    # v runs along the frond length: use local y (tip at 1)
    vf = []
    for vi in used:
        t = max(0.0, min(1.0, local_map[vi].y))
        vf.append(v_span[0] + (v_span[1] - v_span[0]) * t)
    mesh.add(pts, tri_out, cell, vf)


def finish_object(name, mesh_acc, material, parent=None):
    me = bpy.data.meshes.new(name)
    me.from_pydata(mesh_acc.verts, [], mesh_acc.faces)
    me.update()
    uv_layer = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        poly.use_smooth = True
        for loop_index in poly.loop_indices:
            uv_layer.data[loop_index].uv = mesh_acc.uvs[loop_index]
    obj = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(obj)
    me.materials.append(material)
    if parent is not None:
        obj.parent = parent
    return obj


def make_material(name, image):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    bsdf = nodes.get("Principled BSDF")
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = image
    mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.72
    bsdf.inputs["Metallic"].default_value = 0.0
    return mat


def export_glb(path, objects):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        use_selection=True,
        export_animations=False,
        export_yup=True,
        export_materials="EXPORT",
        export_apply=False,
    )
    print("TOOL_EXPORT", path)


def count_tris(mesh_acc):
    return len(mesh_acc.faces)


# --- BLAlSTER ----------------------------------------------------------------
def build_blaster():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    cells = BLASTER_CELLS
    atlas_png = OUT_DIR / "atlas_src" / "blaster" / "450_atlas.png"
    image = make_atlas(cells, "450_atlas", atlas_png)
    mat = make_material("Starbolt atlas", image)
    m = Mesh(cells)
    print("BL654 cells", len(cells))

    # Pack mug -> teal lacquered housing with its brass hoops.
    mug_v, mug_t = import_pack_mesh(KAYKIT_ADV / "mug_empty.gltf")
    mug_comps = components(mug_v, mug_t)
    band_z = [-0.144, -0.069, 0.082, 0.152, 0.24]

    def mug_xform(v):
        # mug axis (+Z) -> forward (+Y); centre on the barrel axis z=0.005.
        return Vector((v.x * 0.40, v.z * 0.94 + 0.115, v.y * 0.42 + 0.005))

    def mug_cell(verts, tris, tri, cen):
        # determine the original z band from the transformed y
        oy = (cen[1] - 0.115) / 0.94
        if any(abs(oy - bz) < 0.022 for bz in band_z):
            return "brass"
        return "teal_body"

    for ids in mug_comps:
        append_pack(m, mug_v, mug_t, ids, mug_xform, "teal_body", v_axis=1,
                    v_span=(0.25, 0.85), face_cell_fn=mug_cell)

    # Pack smokebomb -> glass starlight core on top, cap as its brass socket.
    bomb_v, bomb_t = import_pack_mesh(KAYKIT_ADV / "smokebomb.gltf")
    bomb_comps = components(bomb_v, bomb_t)
    orb_c = Vector((0.0, 0.105, 0.155))

    def bomb_xform(v):
        return Vector((v.x * 0.40, v.y * 0.40, v.z * 0.40)) + orb_c - Vector((0.0, 0.0, 0.0))

    def bomb_cell(verts, tris, tri, cen):
        if cen[2] > orb_c.z + 0.060:
            return "brass_hi"
        return "glass_mid"

    for ids in bomb_comps:
        append_pack(m, bomb_v, bomb_t, ids, bomb_xform, "glass_mid", v_axis=2,
                    v_span=(0.10, 0.92), face_cell_fn=bomb_cell, v_range=(orb_c.z - 0.075, orb_c.z + 0.075))

    # Brass lantern cage around the glass orb.
    for ang in (-55.0, 0.0, 55.0):
        a = math.radians(ang)
        rx, rz = 0.083 * sin(a), 0.083 * cos(a)
        pts = []
        for k in range(5):
            t = -1.0 + 2.0 * k / 4.0
            pts.append((rx * cos(t * 0.9), orb_c.y + 0.083 * sin(t * 0.9) * 0.95,
                        orb_c.z + rz * cos(t * 0.9) * 1.05))
        m.tube(pts, 0.008, "brass_hi", sides=6)
    m.torus((orb_c.x, orb_c.y, orb_c.z), (0, 0, 1), 0.086, 0.007, "brass", segs=16, sides=6)
    m.torus((orb_c.x, orb_c.y, orb_c.z + 0.070), (0, 0, 1), 0.040, 0.010, "brass_hi", segs=12, sides=6)
    # gold star finial on top of the core
    m.tube([(0, 0.105, orb_c.z + 0.070), (0, 0.105, orb_c.z + 0.100)], [0.014, 0.010], "gold", sides=6)
    m.ellipsoid((0, 0.105, orb_c.z + 0.112), (0.020, 0.020, 0.022), "gold_star", segs=8, rings=5)

    # Rear cap and lantern bail ring.
    m.tube([(0, -0.10, 0.005), (0, -0.175, 0.005), (0, -0.195, 0.005)], [0.075, 0.062, 0.050],
           "brass", sides=12)
    m.ellipsoid((0, -0.205, 0.005), (0.028, 0.026, 0.028), "gold_star", segs=8, rings=5)
    m.torus((0, -0.085, 0.105), (1, 0, 0), 0.048, 0.011, "brass_hi", segs=14, sides=6)
    m.torus((0, -0.085, 0.150), (1, 0, 0), 0.022, 0.008, "brass", segs=10, sides=5)

    # Muzzle: brass collar, tapered barrel, teal band, flared bell, dark bore.
    m.tube([(0, 0.30, 0.005), (0, 0.40, 0.005)], [0.078, 0.074], "brass", sides=12, v_span=(0.3, 0.8))
    m.tube([(0, 0.40, 0.005), (0, 0.50, 0.005)], [0.070, 0.058], "brass_dark", sides=12)
    m.tube([(0, 0.50, 0.005), (0, 0.535, 0.005)], [0.064, 0.064], "teal_dark", sides=12)
    m.tube([(0, 0.535, 0.005), (0, 0.585, 0.005), (0, 0.625, 0.005), (0, 0.650, 0.005)],
           [0.060, 0.082, 0.104, 0.108], "brass", sides=14, cap1=False, v_span=(0.2, 0.95))
    # inner bore wall, slightly recessed, facing the shot origin
    m.tube([(0, 0.650, 0.005), (0, 0.625, 0.005), (0, 0.565, 0.005)],
           [0.092, 0.080, 0.050], "ink", sides=14, cap0=False, cap1=False, v_span=(0.1, 0.6))
    m.tube([(0, 0.565, 0.005), (0, 0.585, 0.005)], [0.048, 0.040], "aqua_glow", sides=12, v_span=(0.1, 0.9))
    m.torus((0, 0.648, 0.005), (0, 1, 0), 0.104, 0.009, "gold_star", segs=16, sides=6)
    m.torus((0, 0.612, 0.005), (0, 1, 0), 0.095, 0.007, "aqua_bright", segs=16, sides=5)
    m.torus((0, 0.562, 0.005), (0, 1, 0), 0.062, 0.008, "gold", segs=14, sides=5)
    # front sight bead
    m.ellipsoid((0, 0.50, 0.082), (0.011, 0.018, 0.014), "gold_star", segs=8, rings=5)

    # Grip: wooden handle with leather wrap, brass pommel, at the grip point (0, 0, -0.17).
    m.tube([(0, -0.040, -0.330), (0, -0.022, -0.230), (0, 0.000, -0.110), (0, 0.010, -0.020)],
           [0.042, 0.044, 0.047, 0.050], "wood", sides=10, v_span=(0.15, 0.85))
    for gz, gy in ((-0.235, -0.023), (-0.175, -0.011), (-0.115, -0.001)):
        m.torus((0, gy, gz), (0, 0.06, 1), 0.047, 0.008, "leather", segs=12, sides=5)
    m.ellipsoid((0, -0.042, -0.342), (0.050, 0.050, 0.030), "brass_hi", segs=10, rings=6)
    m.ellipsoid((0, -0.046, -0.362), (0.024, 0.024, 0.022), "gold_star", segs=8, rings=5)

    # Trigger guard and trigger.
    m.tube([(0, 0.030, -0.030), (0, 0.050, -0.078), (0, 0.095, -0.086), (0, 0.125, -0.045),
            (0, 0.135, -0.015)], 0.008, "brass", sides=6)
    m.tube([(0, 0.075, -0.035), (0, 0.082, -0.062)], [0.012, 0.008], "gold", sides=6)

    # Teal leaf fins on both sides.
    for sx in (-1.0, 1.0):
        m.leaf((sx * 0.075, 0.040, 0.020), (sx * 0.72, -0.55, 0.42), 0.150, 0.045, 0.012,
               "teal_fin", bend=(sx * 0.02, -0.01, 0.03), steps=5)
        m.leaf((sx * 0.072, 0.240, 0.015), (sx * 0.75, 0.15, 0.35), 0.110, 0.034, 0.010,
               "teal_body", bend=(0, 0.0, 0.025), steps=4)

    # Gold star badges on both sides of the housing.
    for sx in (-1.0, 1.0):
        m.star((sx * 0.092, 0.115, 0.005), (sx, 0, 0), 0.042, 0.019, "gold_star")

    print("BL654_STATS tris=%d verts=%d" % (count_tris(m), len(m.verts)))
    body = finish_object("StarBlaster", m, mat)
    export_glb(ROOT / "assets/models/blaster.glb", [body])
    return atlas_png


# --- LEAFWHISK ---------------------------------------------------------------
def build_leafwhisk():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    cells = WHISK_CELLS
    atlas_png = OUT_DIR / "atlas_src" / "leafwhisk" / "450_atlas.png"
    image = make_atlas(cells, "450_atlas", atlas_png)
    mat = make_material("Leafwhisk atlas", image)
    m = Mesh(cells)
    fan = Mesh(cells)

    # Pack fern fronds: pick one, normalise it, reuse for ears and the intake fan.
    fern_v, fern_t = import_pack_mesh(QUAT_NATURE / "Fern_1.gltf")
    fern_comps = components(fern_v, fern_t)
    best = max(fern_comps, key=lambda ids: max((comp_bounds(fern_v, fern_t, ids)[2][k] -
                                                comp_bounds(fern_v, fern_t, ids)[1][k]) for k in range(2)))
    local_map, frond_len = frond_local(fern_v, fern_t, best)
    frond_tris = [fern_t[ti] for ti in best]

    # Pack mushroom cap -> leaf hat on top of the head.
    mushroom_v, mushroom_t = import_pack_mesh(QUAT_NATURE / "Mushroom_Common.gltf")
    mushroom_comps = components(mushroom_v, mushroom_t)
    cap_ids = None
    cap_score = -1.0
    for ids in mushroom_comps:
        pts, mn, mx = comp_bounds(mushroom_v, mushroom_t, ids)
        if (mn[2] + mx[2]) * 0.5 < 0.2:
            continue
        score = (mx[0] - mn[0]) + (mx[1] - mn[1])
        if score > cap_score:
            cap_score = score
            cap_ids = ids
    cap_pts, cap_mn, cap_mx = comp_bounds(mushroom_v, mushroom_t, cap_ids)
    cap_cx = (cap_mn[0] + cap_mx[0]) * 0.5
    cap_cy = (cap_mn[1] + cap_mx[1]) * 0.5
    cap_span = max(cap_mx[0] - cap_mn[0], cap_mx[1] - cap_mn[1])
    cap_z0 = cap_mn[2]

    def cap_xform(v):
        x = (v.x - cap_cx) / cap_span * 0.50
        y = (v.y - cap_cy) / cap_span * 0.48 - 0.015
        z = (v.z - cap_z0) / cap_span * 0.235 + 0.218
        return Vector((x, y, z))

    append_pack(m, mushroom_v, mushroom_t, cap_ids, cap_xform, "cap_teal", v_axis=2,
                v_span=(0.15, 0.85), v_range=(0.218, 0.382))

    # Body and cream belly.
    m.ellipsoid((0, 0.03, 0.10), (0.185, 0.165, 0.190), "teal_fur", segs=16, rings=10)
    m.ellipsoid((0, 0.130, 0.055), (0.138, 0.085, 0.132), "belly", segs=14, rings=8,
                keep=lambda c: c[1] > 0.11)
    # Cream face mask.
    m.ellipsoid((0, 0.150, 0.150), (0.142, 0.052, 0.100), "cream", segs=14, rings=8,
                keep=lambda c: c[1] > 0.135)

    # Big soft eyes: dark eye, aqua lower iris, two white glints, gold brow.
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * 0.070, 0.176, 0.152), (0.046, 0.030, 0.055), "ink", segs=14, rings=8)
        m.ellipsoid((sx * 0.070, 0.196, 0.132), (0.027, 0.010, 0.016), "leaf_aqua", segs=10, rings=5)
        m.ellipsoid((sx * 0.058, 0.196, 0.170), (0.015, 0.010, 0.017), "white", segs=8, rings=5)
        m.ellipsoid((sx * 0.088, 0.193, 0.136), (0.008, 0.007, 0.009), "white", segs=6, rings=4)
        m.tube([(sx * 0.030, 0.190, 0.212), (sx * 0.070, 0.188, 0.222), (sx * 0.110, 0.178, 0.206)],
               [0.008, 0.010, 0.008], "leaf_dark", sides=5)
        # rosy cheek
        m.ellipsoid((sx * 0.124, 0.164, 0.086), (0.030, 0.012, 0.023), "rose", segs=8, rings=5)

    # Gold beak and small smile.
    m.ellipsoid((0, 0.193, 0.104), (0.030, 0.036, 0.024), "gold", segs=10, rings=6)
    m.tube([(-0.026, 0.187, 0.076), (0.000, 0.193, 0.068), (0.026, 0.187, 0.076)], 0.006,
           "ink", sides=5)

    # Gold forehead star and cap rim band + cap spots.
    # Place a gold star on the cap front, facing forward.
    m.star((0, 0.175, 0.290), (0, 1, 0.50), 0.042, 0.019, "gold_hi")
    m.torus((0, -0.028, 0.232), (0, 0.10, 1), 0.198, 0.011, "gold", segs=20, sides=6)
    for ang in (-150.0, -90.0, -30.0, 30.0, 90.0, 150.0):
        a = math.radians(ang)
        m.ellipsoid((0.128 * cos(a), -0.020 + 0.122 * sin(a), 0.300 + 0.028 * sin(a)), (0.020, 0.020, 0.011),
                    "gold_hi", segs=7, rings=4)

    # Leaf ears made from the pack fern frond: one each side, sweeping up and out.
    for sx in (-1.0, 1.0):
        append_frond(m, local_map, fern_t, best, (sx * 0.132, -0.015, 0.232),
                     -sx * 0.42, 0.55, 0.270, "leaf_teal", roll=sx * 0.25,
                     v_span=(0.2, 0.95))

    # Fur ruff around the neck and a small tail tuft.
    for k in range(8):
        a = pi * 0.12 + pi * 0.76 * (k / 7.0) * 2.0
        # sweep the visible front and sides
        ang = pi * (0.5 + (k - 3.5) * 0.20)
        cx = 0.150 * cos(ang)
        cy = 0.03 + 0.135 * sin(ang)
        cz = 0.010 + 0.012 * (k % 2)
        cell = "belly" if k % 2 == 0 else "teal_fur"
        m.ellipsoid((cx, cy, cz), (0.052, 0.052, 0.034), cell, segs=8, rings=5)
    for i, (ang_x, ang_y) in enumerate(((0.0, -0.16), (-0.45, -0.14), (0.45, -0.14))):
        m.leaf((ang_x * 0.05, -0.145, 0.135), (ang_x, -0.55, 0.72), 0.155, 0.050, 0.012,
               "auburn" if i == 0 else "leaf_teal", bend=(ang_x * 0.03, -0.03, 0.02), steps=4)

    # Twig stem grip with teal wrap and gold bead.
    m.tube([(0, 0.028, -0.360), (0, 0.028, -0.240), (0, 0.028, -0.120), (0, 0.032, -0.020)],
           [0.026, 0.030, 0.034, 0.040], "wood", sides=8, v_span=(0.15, 0.85))
    m.torus((0, 0.028, -0.195), (0, 0.05, 1), 0.036, 0.010, "leaf_teal", segs=10, sides=5)
    m.ellipsoid((0, 0.028, -0.382), (0.034, 0.034, 0.030), "gold", segs=8, rings=5)

    # Paws holding the stem, with three gold toes each.
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * 0.082, 0.150, -0.035), (0.056, 0.062, 0.046), "cream", segs=10, rings=6)
        for dx in (-0.026, 0.0, 0.026):
            m.ellipsoid((sx * 0.082 + dx, 0.204, -0.050), (0.017, 0.020, 0.017), "gold_hi", segs=7, rings=4)

    # Chest starlight bead in a small gold setting.
    m.torus((0, 0.204, 0.022), (0, 1, 0), 0.030, 0.007, "gold", segs=12, sides=5)
    m.ellipsoid((0, 0.206, 0.022), (0.024, 0.018, 0.024), "aqua_bright", segs=10, rings=6)

    # IntakeFan: five glowing leaf blades from the pack fern in a pinwheel around +Y.
    hub = Vector((0.0, 0.285, 0.020))
    for k in range(5):
        yaw = tau * k / 5.0
        # frond local +Y is the blade axis; tilt each blade out and forward
        origin = hub + Vector((0.012 * cos(yaw), 0.0, 0.012 * sin(yaw)))
        cy, sy = cos(yaw), sin(yaw)
        for layer, (pitch, scale, cell) in enumerate(((1.14, 0.265, "leaf_aqua"), (0.86, 0.220, "leaf_teal"))):
            # rotate the frond's local +Y into the fan plane: build a custom transform
            def blade_map(local_p, cy=cy, sy=sy, pitch=pitch, scale=scale, origin=origin, layer=layer):
                x, y, z = local_p
                # local y (0..1) is along the blade; sweep it outward (radial) and forward (+Y world)
                radial = Vector((cos(yaw), 0.0, sin(yaw)))
                tangent = Vector((-sin(yaw), 0.0, cos(yaw)))
                forward = Vector((0.0, 1.0, 0.0))
                along = (radial * cos(pitch) + forward * sin(pitch)) * (y * scale)
                across = tangent * (x * scale)
                lift = forward * 0.0 + Vector((0.0, 0.0, 0.0))
                # slight back-sweep of the tip for a whisk curl
                curl = -forward * (0.075 * y * y * scale / 0.265)
                return origin + along + across + curl + forward * (0.06 * (1.0 if layer == 0 else -0.2)) * (1.0 - y * 0.3)
            used = {}
            pts = []
            tri_out = []
            for vi in [v for ti in best for v in fern_t[ti]]:
                if vi not in used:
                    used[vi] = len(pts)
                    pts.append(tuple(blade_map(local_map[vi])))
            for ti in best:
                tri_out.append(tuple(used[v] for v in fern_t[ti]))
            vf = []
            for vi in used:
                vf.append(0.2 + 0.75 * max(0.0, min(1.0, local_map[vi].y)))
            fan.add(pts, tri_out, cell, vf)
    fan.ellipsoid(tuple(hub), (0.040, 0.034, 0.040), "gold_hi", segs=10, rings=6)
    fan.torus(tuple(hub), (0, 1, 0), 0.046, 0.009, "gold", segs=12, sides=5)

    print("WHISK654_STATS body_tris=%d fan_tris=%d body_verts=%d fan_verts=%d" % (
        count_tris(m), count_tris(fan), len(m.verts), len(fan.verts)))
    root = finish_object("Leafwhisk", m, mat)
    fan_obj = finish_object("IntakeFan", fan, mat, parent=root)
    export_glb(ROOT / "assets/models/leafwhisk.glb", [root, fan_obj])
    return atlas_png


if __name__ == "__main__":
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    build_blaster()
    build_leafwhisk()
    print("TOOLS_DONE")
