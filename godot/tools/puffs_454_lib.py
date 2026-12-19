"""Shared builder core for the piece 454 zone Puffs (Grove and Cove families).

One Puff = one round body mesh (`Body`) under a `FriendN` root, one material,
one painted 128x128 atlas, 1,800-3,200 triangles, origin at the feet, front
-Z in Blender (glTF +Z).  The body, face, belly, cheeks, shoes and arms are
modelled fresh in the palette of the 448/450/453 family; each species gets one
pack-based feature from the approved CC0 packs (Quaternius Stylized Nature
MegaKit, KayKit Forest Nature Pack, KayKit Adventurers).  The runtime Puff
code (`island_runtime.gd`) keeps the blob shadow, the zap target, the keep-out
collider, the idle turn, the hop and the fact clip.

Blender 4.5.3, Z-up, front -Y.  Geometry is exported Y-up by the glTF exporter
(glTF height = Blender z, glTF front = Blender -Y).
"""
import math
from math import cos, sin, pi, tau
from pathlib import Path

import bpy
import numpy as np
from mathutils import Euler, Vector

CC0 = Path("C:/Users/error/freebuff/tools/cc0")
QUAT_NATURE = CC0 / "quaternius-stylized-nature-megakit/glTF"
KAYKIT_FOREST = CC0 / "kaykit-forest-nature-pack/KayKit_Forest_Nature_Pack_1.0_FREE/Assets"
KAYKIT_ADV = CC0 / "kaykit-character-pack-adventurers/KayKit_Adventurers_2.0_FREE/Assets/gltf"
ATLAS_SIZE = 128
CELLS_PER_ROW = 4
CELL = ATLAS_SIZE // CELLS_PER_ROW
MARGIN = 4

CELL_NAMES = ["body", "body_hi", "body_dk", "belly", "cream", "ink", "rose", "gold",
              "gold_hi", "teal", "starlight", "acc_a", "acc_b", "acc_c", "acc_d", "wood"]
DEFAULTS = {
    "belly": ("FFF3D6", "E2C99B"),
    "cream": ("FFFBE9", "E8D8B4"),
    "ink": ("25283D", "11131F"),
    "rose": ("FF9FB2", "E0607C"),
    "gold": ("FFE08A", "C2852B"),
    "gold_hi": ("FFF3C4", "F0B048"),
    "teal": ("5FD6C6", "2F8F8A"),
    "starlight": ("E8FFF9", "7DE6D8"),
    "wood": ("8A5A3A", "4E3022"),
}


def palette(**over):
    cells = []
    for name in CELL_NAMES:
        top, bot = over.get(name, DEFAULTS.get(name, ("FFFFFF", "CCCCCC")))
        cells.append((name, top, bot))
    return cells


def srgb_hex(hexcode):
    def channel(value):
        value /= 255.0
        return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4
    return [channel(int(hexcode[i:i + 2], 16)) for i in (0, 2, 4)]


def make_atlas(cells, image_name, out_png):
    atlas = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 4), dtype=np.float32)
    atlas[:, :, 3] = 1.0
    for index, (_name, top_hex, bot_hex) in enumerate(cells):
        col = index // CELLS_PER_ROW
        row = index % CELLS_PER_ROW
        x0, y0 = col * CELL, row * CELL
        top = np.array(srgb_hex(top_hex), dtype=np.float32)
        bot = np.array(srgb_hex(bot_hex), dtype=np.float32)
        t = np.linspace(0.0, 1.0, CELL, dtype=np.float32)[:, None, None]
        grad = bot[None, None, :] * (1.0 - t) + top[None, None, :] * t
        atlas[y0:y0 + CELL, x0:x0 + CELL, :3] = grad
        atlas[y0:y0 + CELL, x0:x0 + CELL, 3] = 1.0
    image = bpy.data.images.new(image_name, width=ATLAS_SIZE, height=ATLAS_SIZE, alpha=True)
    image.pixels = atlas.reshape(-1).tolist()
    image.pack()
    out_png.parent.mkdir(parents=True, exist_ok=True)
    image.filepath_raw = str(out_png)
    image.file_format = "PNG"
    image.save()
    image.name = image_name
    image.pack()
    return image


class Mesh:
    """Accumulates vertices, triangles and per-corner UVs for one Puff."""

    def __init__(self, cells):
        self.cells = {name: (i // CELLS_PER_ROW, i % CELLS_PER_ROW) for i, (name, _t, _b) in enumerate(cells)}
        self.verts = []
        self.faces = []
        self.uvs = []

    def uv(self, cell, u_frac=0.5, v_frac=None):
        if v_frac is None:
            v_frac = u_frac
        col, row = self.cells[cell]
        inner = CELL - 2 * MARGIN
        u = (col * CELL + MARGIN + inner * max(0.0, min(1.0, u_frac))) / ATLAS_SIZE
        v = (row * CELL + MARGIN * 0.75 + inner * max(0.0, min(1.0, v_frac))) / ATLAS_SIZE
        return (u, v)

    def add(self, pts, tris, cell, v_fracs=None, face_cells=None):
        base = len(self.verts)
        self.verts.extend(tuple(p) for p in pts)
        for ti, tri in enumerate(tris):
            self.faces.append(tuple(base + i for i in tri))
            cname = cell if face_cells is None else face_cells[ti]
            for i in tri:
                self.uvs.append(self.uv(cname, 0.5, 0.5 if v_fracs is None else v_fracs[i]))

    def ellipsoid(self, centre, radii, cell, segs=12, rings=8, rot=None, v_span=(0.0, 1.0), keep=None):
        cx, cy, cz = centre
        rx, ry, rz = radii
        pts = []
        vf = []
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

    def tube(self, points, radii, cell, sides=8, cap0=True, cap1=True, v_span=(0.0, 1.0)):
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
            ring = [tuple(c + side * (r * cos(tau * i / sides)) + up * (r * sin(tau * i / sides))) for i in range(sides)]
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

    def ring_ellipse(self, centre, rx, ry, small_r, cell, segs=16, sides=6, tilt=0.0, axis="z"):
        """Elliptical torus. axis 'z': horizontal ring tilted about X; 'y': ring facing front."""
        cx, cy, cz = centre
        ct, st = cos(tilt), sin(tilt)
        pts = []
        vf = []
        for i in range(segs):
            a = tau * i / segs
            px, py = rx * cos(a), ry * sin(a)
            for j in range(sides):
                b = tau * j / sides
                rad = small_r * cos(b)
                rise = small_r * sin(b)
                if axis == "z":
                    ex, ey, ez = px + rad * cos(a), py + rad * sin(a), rise
                    yy = ey * ct - ez * st
                    zz = ey * st + ez * ct
                    pts.append((cx + ex, cy + yy, cz + zz))
                else:
                    # ring in the XZ plane facing -Y
                    ex, ez = px + rad * cos(a), py + rad * sin(a)
                    ey = rise * ct - ez * st
                    ez2 = rise * st + ez * ct
                    pts.append((cx + ex, cy + ey, cz + ez2))
                vf.append(0.5 + 0.5 * sin(b))
        tris = []
        for i in range(segs):
            for j in range(sides):
                a = i * sides + j
                b = i * sides + (j + 1) % sides
                c = ((i + 1) % segs) * sides + (j + 1) % sides
                d = ((i + 1) % segs) * sides + j
                tris.append((a, b, c))
                tris.append((a, c, d))
        self.add(pts, tris, cell, vf)

    def star(self, centre, axis, radius, inner, cell, thickness=0.008):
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

    def leaf(self, base, direction, length, width, thick, cell, bend=(0.0, 0.0, 0.0), steps=5, v_span=(0.25, 0.95)):
        b = Vector(base)
        d = Vector(direction).normalized()
        ref = Vector((0, 0, 1)) if abs(d.z) < 0.92 else Vector((0, 1, 0))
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
            vf.extend([v_span[0] + (v_span[1] - v_span[0]) * t] * 4)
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


# --- pack geometry -----------------------------------------------------------
def import_pack(path, material_name=None, decimate=None, fbx=False):
    before = set(bpy.data.objects)
    if fbx or str(path).lower().endswith(".fbx"):
        bpy.ops.import_scene.fbx(filepath=str(path))
    else:
        bpy.ops.import_scene.gltf(filepath=str(path))
    new = [o for o in bpy.data.objects if o not in before]
    obj = next(o for o in new if o.type == "MESH")
    if decimate is not None and decimate < 1.0:
        mod = obj.modifiers.new("dec", "DECIMATE")
        mod.ratio = decimate
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=mod.name)
    me = obj.data
    mw = obj.matrix_world.copy()
    verts = [mw @ v.co for v in me.vertices]
    tris = []
    for poly in me.polygons:
        if material_name is not None:
            mat = me.materials[poly.material_index] if poly.material_index < len(me.materials) else None
            if mat is None or mat.name != material_name:
                continue
        vs = list(poly.vertices)
        for i in range(1, len(vs) - 1):
            tris.append((vs[0], vs[i], vs[i + 1]))
    for o in new:
        bpy.data.objects.remove(o, do_unlink=True)
    return verts, tris


def bounds(verts):
    xs = [v[0] for v in verts]
    ys = [v[1] for v in verts]
    zs = [v[2] for v in verts]
    return (min(xs), min(ys), min(zs)), (max(xs), max(ys), max(zs))


def place_piece(m, path, cell, scale=(1.0, 1.0, 1.0), rot=(0.0, 0.0, 0.0), at=(0.0, 0.0, 0.0),
                material_name=None, decimate=None, v_span=(0.08, 0.95), anchor="centre",
                cell_fn=None, fbx=False, src_verts=None, src_tris=None):
    """Import a pack piece (or take given verts/tris), scale, rotate and place it."""
    if src_verts is None:
        verts, tris = import_pack(path, material_name, decimate, fbx)
    else:
        verts, tris = src_verts, src_tris
    mn, mx = bounds(verts)
    if anchor == "centre":
        pivot = Vector(((mn[0] + mx[0]) * 0.5, (mn[1] + mx[1]) * 0.5, (mn[2] + mx[2]) * 0.5))
    elif anchor == "bottom":
        pivot = Vector(((mn[0] + mx[0]) * 0.5, (mn[1] + mx[1]) * 0.5, mn[2]))
    else:
        pivot = Vector((0.0, 0.0, 0.0))
    rmat = Euler(rot, "XYZ").to_matrix()
    sc = Vector(scale)
    origin = Vector(at)
    used = {}
    pts = []
    tri_out = []
    for tri in tris:
        ids = []
        for vi in tri:
            if vi not in used:
                used[vi] = len(pts)
                p = (verts[vi] - pivot)
                p = Vector((p.x * sc.x, p.y * sc.y, p.z * sc.z))
                pts.append(tuple(origin + rmat @ p))
            ids.append(used[vi])
        tri_out.append(tuple(ids))
    zs = [p[2] for p in pts]
    lo, hi = min(zs), max(zs)
    span = max(1e-6, hi - lo)
    vf = [v_span[0] + (v_span[1] - v_span[0]) * max(0.0, min(1.0, (p[2] - lo) / span)) for p in pts]
    faces = None
    if cell_fn is not None:
        faces = []
        for tri in tri_out:
            cen = [sum(pts[i][k] for i in tri) / 3.0 for k in range(3)]
            faces.append(cell_fn(cen))
    m.add(pts, tri_out, cell, vf, face_cells=faces)
    return lo, hi


def finish_object(name, mesh_acc, material):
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
    mat.use_backface_culling = False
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
    _rename_mesh_nodes(path)
    print("PUFF454_EXPORT", path)


def _rename_mesh_nodes(path):
    """Every Friend mesh child is named exactly Body (Blender suffixes Body.001...)."""
    import json
    import struct
    raw = open(path, "rb").read()
    jlen = struct.unpack("<I", raw[12:16])[0]
    doc = json.loads(raw[20:20 + jlen].decode("utf-8"))
    for node in doc.get("nodes", []):
        if "mesh" in node:
            node["name"] = "Body"
    tail = raw[20 + jlen:]
    jb = json.dumps(doc, separators=(",", ":")).encode("utf-8")
    jb += b" " * ((4 - len(jb) % 4) % 4)
    out = struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(jb) + len(tail)) + struct.pack("<II", len(jb), 0x4E4F534A) + jb + tail
    open(path, "wb").write(out)


def front_y(bx, by, bz, cz, x, z):
    k = 1.0 - (x / bx) ** 2 - ((z - cz) / bz) ** 2
    return -by * math.sqrt(max(0.0, k))


def add_body(m, spec):
    """Round Puff body with its baked face, belly, cheeks, shoes and arms."""
    bx, by, bz = spec["body"]
    cz = spec.get("cz", 0.56)
    arms = spec.get("arms", True)
    if arms:
        for sx in (-1.0, 1.0):
            m.ellipsoid((sx * (bx - 0.04), -0.03, cz - 0.03), (0.085, 0.10, 0.11), "body",
                        segs=10, rings=6, v_span=(0.15, 0.9))
    shoe = spec.get("shoes", {})
    sx_ = shoe.get("x", 0.185)
    sr = shoe.get("r", (0.15, 0.175, 0.065))
    sz = shoe.get("z", sr[2])
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * sx_, shoe.get("y", -0.10), sz), sr, shoe.get("cell", "teal"),
                    segs=12, rings=7, v_span=(0.1, 0.9))
    m.ellipsoid((0.0, 0.0, cz), (bx, by, bz), "body", segs=20, rings=12, v_span=(0.08, 0.92))
    # cream belly panel
    by0 = -(by - 0.125)
    m.ellipsoid((0.0, by0, cz - 0.08), (0.275, 0.160, 0.265), "belly", segs=16, rings=10,
                keep=lambda c: c[1] < by0 + 0.035, v_span=(0.1, 0.92))
    # eyes
    eyes = spec.get("eyes", "open")
    ex = 0.175 * (bx / 0.47)
    ez = cz + 0.36 * bz
    ey = front_y(bx, by, bz, cz, ex, ez)
    for sx in (-1.0, 1.0):
        cx_ = sx * ex
        if eyes == "closed":
            m.ellipsoid((cx_, ey + 0.002, ez + 0.02), (0.098, 0.040, 0.072), "body_hi", segs=8, rings=6, v_span=(0.2, 0.9))
            m.ellipsoid((cx_, ey - 0.028, ez - 0.014), (0.072, 0.026, 0.020), "ink", segs=8, rings=5, v_span=(0.2, 0.9))
        else:
            m.ellipsoid((cx_, ey + 0.004, ez), (0.100, 0.042, 0.118), "cream", segs=8, rings=6, v_span=(0.25, 0.95))
            m.ellipsoid((sx * ex * 0.97, ey - 0.026, ez - 0.012), (0.058, 0.030, 0.070), "ink", segs=7, rings=5, v_span=(0.2, 0.9))
            m.ellipsoid((sx * ex - 0.014, ey - 0.052, ez + 0.030), (0.024, 0.014, 0.024), "cream", segs=6, rings=4, v_span=(0.5, 1.0))
            m.ellipsoid((sx * ex + 0.028, ey - 0.050, ez - 0.016), (0.011, 0.010, 0.011), "cream", segs=5, rings=3, v_span=(0.5, 1.0))
            if eyes == "half":
                m.ellipsoid((cx_, ey - 0.002, ez + 0.074), (0.104, 0.046, 0.058), "body_hi", segs=8, rings=6, v_span=(0.2, 0.9))
    # cheeks
    chx = 0.64 * bx
    chz = cz + 0.02
    chy = front_y(bx, by, bz, cz, chx, chz)
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * chx, chy + 0.012, chz), (0.058, 0.032, 0.040), "rose", segs=8, rings=5, v_span=(0.3, 0.95))
    # mouth
    mouth = spec.get("mouth", "smile")
    mz = cz + 0.03
    my = front_y(bx, by, bz, cz, 0.0, mz)
    if mouth == "open":
        m.ellipsoid((0.0, my + 0.010, mz), (0.072, 0.028, 0.060), "ink", segs=10, rings=5, v_span=(0.2, 0.8))
        m.ellipsoid((0.0, my - 0.006, mz - 0.024), (0.042, 0.016, 0.028), "rose", segs=8, rings=4, v_span=(0.3, 0.9))
    elif mouth == "yawn":
        m.ellipsoid((0.0, my + 0.010, mz - 0.008), (0.042, 0.028, 0.050), "ink", segs=8, rings=5, v_span=(0.2, 0.8))
    elif mouth == "small":
        m.ellipsoid((0.0, my + 0.010, mz), (0.060, 0.024, 0.018), "ink", segs=8, rings=4, v_span=(0.2, 0.8))
    else:
        m.ellipsoid((0.0, my + 0.010, mz), (0.082, 0.026, 0.022), "ink", segs=10, rings=5, v_span=(0.2, 0.8))
    if spec.get("brows", False):
        bz_ = ez + 0.145
        bx_ = 0.36 * bx
        by_ = front_y(bx, by, bz, cz, bx_, bz_)
        for sx in (-1.0, 1.0):
            from mathutils import Matrix
            rot = Matrix.Rotation(sx * 0.38, 3, "Y")
            m.ellipsoid((sx * bx_, by_ + 0.008, bz_), (0.085, 0.028, 0.024), "ink", segs=8, rings=5, rot=rot, v_span=(0.2, 0.9))
    if spec.get("nose", False):
        nz = cz + 0.11
        m.ellipsoid((0.0, front_y(bx, by, bz, cz, 0.0, nz) + 0.006, nz), (0.034, 0.032, 0.028), "rose", segs=8, rings=5, v_span=(0.3, 0.95))
    if spec.get("freckles", False):
        fz = cz + 0.085
        fx = 0.50 * bx
        fy_ = front_y(bx, by, bz, cz, fx, fz)
        for sx in (-1.0, 1.0):
            for k, (dx, dz) in enumerate(((0.0, 0.0), (0.048, 0.022), (0.020, -0.032))):
                m.ellipsoid((sx * (fx + dx), fy_ + 0.006, fz + dz), (0.011, 0.008, 0.011), "body_dk", segs=5, rings=3, v_span=(0.2, 0.7))


def build_family(puffs, out_glb, atlas_dir, family):
    """Build every Puff in a family and export one <family>-friends.glb."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    roots = []
    stats = []
    for index, spec in enumerate(puffs):
        name = spec["name"]
        cells = spec["cells"]
        image = make_atlas(cells, "puff_" + name, atlas_dir / (name + ".png"))
        material = make_material(name + " atlas", image)
        m = Mesh(cells)
        add_body(m, spec)
        if "extra" in spec:
            spec["extra"](m, spec)
        min_z = min(v[2] for v in m.verts)
        if abs(min_z) > 1e-5:
            m.verts = [(v[0], v[1], v[2] - min_z) for v in m.verts]
        mn, mx = bounds(m.verts)
        body = finish_object("Body", m, material)
        root = bpy.data.objects.new("Friend%d" % index, None)
        bpy.context.collection.objects.link(root)
        body.parent = root
        roots.append(root)
        stats.append((spec["id"], name, len(m.faces), len(m.verts), mn, mx))
        print("PUFF454 %s %-9s Friend%d tris=%d verts=%d bounds=[%.3f..%.3f, %.3f..%.3f, %.3f..%.3f]" % (
            family, name, index, len(m.faces), len(m.verts), mn[0], mx[0], mn[1], mx[1], mn[2], mx[2]))
    export_glb(out_glb, roots + [o for o in bpy.data.objects if o.type == "MESH"])
    return stats
