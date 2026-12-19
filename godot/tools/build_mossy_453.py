"""Build the Mossy Puff hero friend for piece 453 (assets/models/mossy_alpha10.glb).

Mossy Puff is the Meadow's first friend and the visible body shared with the
FunPass BonkBuddy. The old 42,232-triangle, 8-mesh, untextured 1-material sculpt
is rebuilt to the Starlight Hollow style the way the child (448) and the hero
props (450) were: reshaped from approved CC0 pack pieces in Blender 4.5.3, with
one painted 256x256 atlas and one body mesh.

Base geometry (Quaternius Stylized Nature MegaKit, Standard FREE tier, CC0 1.0):
  - `Mushroom_Common.gltf`: one cap reshaped into the leaf hat on the head.
  - `Plant_7.gltf`: two leaf blades reshaped into the unequal two-leaf sprout.
  - `Bush_Common_Flowers.gltf`: the back-half leaf cards reshaped into the
    mossy back mantle.
Modelled fresh: round pear body, cream belly panel with the gold sun-seed star,
cream face mask, fur ruff, tiny rounded arms, stubby feet with gold toes, gold
hat rim, small gold hat star and the gold forehead details.

The runtime face rig (`world/adventure/creature.gd`) stays: its eyes, pupils,
brows, cheeks and five-segment mouth are separate primitives and are NOT baked
here. The sculpt is one mesh node named `Body` with one surface and one
material (`MossyPuff atlas`, 256x256 atlas); `creature.gd` keeps that baked
material for textured sculpts instead of overriding it with a flat colour.

Geometry is authored in Blender Z-up (front is -Y, up is +Z) and exported Y-up
with the standard glTF exporter, so glTF height is Blender z and glTF front is
Blender -Y. Soles sit at z = 0; the total height is about 1.13 m.

Run:
  blender -b -P godot/tools/build_mossy_453.py -- [--out-dir DIR]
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
QUAT_NATURE = CC0 / "quaternius-stylized-nature-megakit/glTF"
ATLAS_SIZE = 256
CELLS_PER_ROW = 4
CELL = ATLAS_SIZE // CELLS_PER_ROW
WORK = ROOT / "build/qa/453-work"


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


# --- 16 atlas cells (top light, bottom dark), 4 x 4 grid of 64 px ------------
MOSS_CELLS = [
    ("moss", "63CCAA", "2B8074"),       # teal-green body
    ("moss_hi", "86DFBB", "3D9B86"),    # lit body / crown
    ("moss_dk", "3C9885", "1C5855"),    # deep teal-green / mantle shadow
    ("leaf", "B4EEAA", "58AE80"),       # sprout leaf light
    ("leaf_teal", "7BDCC0", "2F8F8A"),  # teal leaf / hat
    ("leaf_dark", "469A72", "1F5444"),  # dark leaf underside / cap
    ("cap_teal", "7AD9C4", "2F8479"),   # leaf hat cap
    ("gold", "FFE08A", "C2852B"),       # gold trim
    ("gold_hi", "FFF3C4", "F0B048"),    # gold highlight / stars
    ("cream", "FFF6E0", "D8C59E"),      # face mask
    ("cream_hi", "FFFDF4", "EFE0C0"),   # ruff light
    ("belly", "FFE9C4", "E0C28E"),      # belly panel
    ("aqua_glow", "E8FFF9", "7DE6D8"),  # starlight bead
    ("rose", "E79AA2", "B25E6C"),       # cheeks / inner
    ("wood", "A9754A", "5E3A24"),       # unused reserve
    ("auburn", "C06A3E", "7C3A20"),     # unused reserve
]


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
    image.name = "atlas"
    out_png.parent.mkdir(parents=True, exist_ok=True)
    image.filepath_raw = str(out_png)
    image.file_format = "PNG"
    image.save()
    image.name = "atlas"
    return image


class Mesh:
    """Accumulates vertices, triangles and per-corner UVs for one object."""

    def __init__(self, cells):
        self.cells = {name: (i // CELLS_PER_ROW, i % CELLS_PER_ROW) for i, (name, _t, _b) in enumerate(cells)}
        self.verts = []
        self.faces = []
        self.uvs = []

    def uv(self, cell, u_frac=0.5, v_frac=None):
        if v_frac is None:
            v_frac = u_frac
        col, row = self.cells[cell]
        u = (col * CELL + 8 + (CELL - 16) * max(0.0, min(1.0, u_frac))) / ATLAS_SIZE
        v = (row * CELL + 6 + (CELL - 12) * max(0.0, min(1.0, v_frac))) / ATLAS_SIZE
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

    def tube(self, points, radii, cell, sides=10, cap0=True, cap1=True, v_span=(0.0, 1.0)):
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
                ring.append(tuple(c + side * (r * cos(a)) + up * (r * sin(a))))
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

    def ring_ellipse(self, centre, rx, ry, small_r, cell, segs=20, sides=6, tilt=0.0):
        """Elliptical torus in the XY plane (Blender), tilted forward by tilt."""
        cx, cy, cz = centre
        ct, st = cos(tilt), sin(tilt)
        pts = []
        vf = []
        for i in range(segs):
            a = tau * i / segs
            px, py = rx * cos(a), ry * sin(a)
            radial = Vector((cos(a) / max(rx, 1e-5), sin(a) / max(ry, 1e-5), 0))
            radial.normalize()
            for j in range(sides):
                b = tau * j / sides
                # local ring: radial in XY, vertical tilted toward front (-Y)
                ex = radial.x * (small_r * cos(b))
                ey = radial.y * (small_r * cos(b))
                ez = small_r * sin(b)
                # tilt the ellipse plane about X: front (-Y) goes up
                y2 = py
                z2 = ez
                yy = y2 * ct - z2 * st
                zz = y2 * st + z2 * ct
                pts.append((cx + px + ex, cy + yy + ey * ct, cz + zz + ey * st))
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
        """Two-sided five-point star disc facing axis (Blender coords)."""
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

    def leaf(self, base, direction, length, width, thick, cell, bend=(0.0, 0.0, 0.0),
             steps=5, v_span=(0.25, 0.95)):
        """Double-sided tapered leaf blade (Blender coords)."""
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


# --- pack geometry helpers ---------------------------------------------------
def import_pack_mesh(path, material_name=None):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(path))
    new = [o for o in bpy.data.objects if o not in before]
    obj = next(o for o in new if o.type == "MESH")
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
    used = {}
    pts = []
    tri_out = []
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
            cname = face_cell_fn(cen)
            mesh.faces.append(tuple(base + i for i in tri))
            for i in tri:
                mesh.uvs.append(mesh.uv(cname, 0.5, vf[i]))


def leaf_local(verts, tris, tri_ids, root):
    """Leaf blade in local space: base at origin, axis along +X, width +Y, thick +Z."""
    pts = [verts[i] for ti in tri_ids for i in tris[ti]]
    base = min(pts, key=lambda p: (p - root).length_squared)
    tip = max(pts, key=lambda p: (p - base).length_squared)
    axis = (tip - base).normalized()
    ref = Vector((0, 0, 1)) if abs(axis.z) < 0.92 else Vector((0, 1, 0))
    side = axis.cross(ref).normalized()
    up = side.cross(axis).normalized()
    length = max(1e-5, (tip - base).length)
    out = {}
    for ti in tri_ids:
        for vi in tris[ti]:
            if vi not in out:
                d = verts[vi] - base
                out[vi] = Vector((d.dot(axis) / length, d.dot(side) / length, d.dot(up) / length))
    return out, length


def leaf_xform(local, origin, yaw, lift, scale_len, scale_wid, scale_thick=1.0, curl=0.0):
    """Place local leaf (axis +X, width +Y, up +Z) into Blender space."""
    o = Vector(origin)
    cy, sy = cos(yaw), sin(yaw)
    cl, sl = cos(lift), sin(lift)

    def f(p):
        x, y, z = p
        # curl the blade tip upward about the width axis
        z = z + curl * (x * x) * scale_len
        across = y * scale_wid
        along = x * scale_len
        up = z * scale_thick
        # lift about Y (raise the tip), then yaw about Z
        y1 = across
        z1 = up * cl + along * sl
        x1 = along * cl - up * sl
        return o + Vector((x1 * cy - y1 * sy, x1 * sy + y1 * cy, z1))
    return f


def append_leaf(mesh, local_map, tris, tri_ids, origin, yaw, lift, scale_len, scale_wid, cell,
                v_span=(0.25, 0.95), scale_thick=1.0, curl=0.0, v_span_dark=None):
    xf = leaf_xform(local_map, origin, yaw, lift, scale_len, scale_wid, scale_thick, curl)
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
    vf = []
    for vi in used:
        t = max(0.0, min(1.0, local_map[vi].x))
        vf.append(v_span[0] + (v_span[1] - v_span[0]) * t)
    base = len(mesh.verts)
    mesh.verts.extend(pts)
    for tri in tri_out:
        # lighter top face, darker underside via winding normal
        a, b, c = (Vector(pts[i]) for i in tri)
        n = (b - a).cross(c - a)
        cname = cell if n.z >= 0.0 else (v_span_dark or "leaf_dark")
        mesh.faces.append(tuple(base + i for i in tri))
        for i in tri:
            mesh.uvs.append(mesh.uv(cname, 0.5, vf[i]))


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


def export_glb(path, obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        use_selection=True,
        export_animations=False,
        export_yup=True,
        export_materials="EXPORT",
        export_apply=False,
    )
    print("MOSSY453_EXPORT", path)


def build_mossy():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    cells = MOSS_CELLS
    atlas_png = OUT_DIR / "atlas_src" / "mossy" / "atlas.png"
    image = make_atlas(cells, "atlas", atlas_png)
    mat = make_material("MossyPuff atlas", image)
    m = Mesh(cells)

    # ---- pack base: mushroom cap -> leaf hat on the crown -------------------
    mush_v, mush_t = import_pack_mesh(QUAT_NATURE / "Mushroom_Common.gltf")
    mush_comps = components(mush_v, mush_t)
    cap_ids = None
    cap_score = -1.0
    for ids in mush_comps:
        pts, mn, mx = comp_bounds(mush_v, mush_t, ids)
        if (mn[2] + mx[2]) * 0.5 < 0.2:
            continue
        score = (mx[0] - mn[0]) + (mx[1] - mn[1])
        if score > cap_score:
            cap_score = score
            cap_ids = ids
    _cp, cap_mn, cap_mx = comp_bounds(mush_v, mush_t, cap_ids)
    cap_cx = (cap_mn[0] + cap_mx[0]) * 0.5
    cap_cy = (cap_mn[1] + cap_mx[1]) * 0.5
    cap_span = max(cap_mx[0] - cap_mn[0], cap_mx[1] - cap_mn[1])
    cap_z0 = cap_mn[2]
    HAT_C = Vector((0.0, 0.105, 1.030))
    HAT_RX, HAT_RY, HAT_H = 0.300, 0.255, 0.160
    HAT_TILT = math.radians(-14.0)

    def cap_xform(v):
        x = (v.x - cap_cx) / cap_span * HAT_RX
        y = (v.y - cap_cy) / cap_span * HAT_RY
        z = (v.z - cap_z0) / cap_span * HAT_H + HAT_C.z - HAT_H * 0.55
        # tilt the cap so the front rim lifts and clears the brow line
        dy = y * cos(HAT_TILT) - (z - HAT_C.z) * sin(HAT_TILT)
        dz = y * sin(HAT_TILT) + (z - HAT_C.z) * cos(HAT_TILT)
        return Vector((HAT_C.x + x, HAT_C.y + dy, HAT_C.z + dz))

    def cap_cell(cen):
        return "cap_teal" if cen[2] > HAT_C.z else "leaf_teal"

    append_pack(m, mush_v, mush_t, cap_ids, cap_xform, "cap_teal", v_axis=2,
                v_span=(0.2, 0.95), face_cell_fn=cap_cell)

    # ---- pack base: Plant_7 leaf blades -> unequal two-leaf sprout ----------
    plant_v, plant_t = import_pack_mesh(QUAT_NATURE / "Plant_7.gltf")
    plant_comps = components(plant_v, plant_t)
    root = Vector((0.0, 0.0, 0.2))
    leaf_comps = []
    for ids in plant_comps:
        local_map, length = leaf_local(plant_v, plant_t, ids, root)
        leaf_comps.append((length, ids, local_map))
    leaf_comps.sort(key=lambda item: item[0], reverse=True)
    if len(leaf_comps) >= 2:
        big_len, big_ids, big_local = leaf_comps[0]
        small_len, small_ids, small_local = leaf_comps[2] if len(leaf_comps) > 2 else leaf_comps[1]
        # big leaf sweeps up-left from the hat crown, small leaf mirrors it right
        append_leaf(m, big_local, plant_t, big_ids, (0.040, 0.070, 1.060), math.radians(203.0),
                    math.radians(3.0), 0.225, 0.155, "leaf", scale_thick=0.20, curl=0.06,
                    v_span=(0.25, 0.95), v_span_dark="leaf_teal")
        append_leaf(m, small_local, plant_t, small_ids, (-0.035, 0.065, 1.062), math.radians(-28.0),
                    math.radians(5.0), 0.155, 0.105, "leaf_teal", scale_thick=0.26, curl=0.08,
                    v_span=(0.25, 0.95), v_span_dark="leaf_dark")

    # ---- pack base: Bush_Common_Flowers leaf cards -> mossy back mantle -----
    # The bush's biggest leaf cards are laid as overlapping moss scales on the
    # back of the torso and head, like a soft mossy cape.
    bush_v, bush_t = import_pack_mesh(QUAT_NATURE / "Bush_Common_Flowers.gltf", "Leaves_NormalTree")
    bush_comps = components(bush_v, bush_t)
    cards = []
    for ids in bush_comps:
        if len(ids) != 2:
            continue
        pts, mn, mx = comp_bounds(bush_v, bush_t, ids)
        ext = [mx[t] - mn[t] for t in range(3)]
        area = sorted(ext)[1] * sorted(ext)[2]
        cards.append((area, ids, mn, mx, ext))
    cards.sort(key=lambda q: q[0], reverse=True)
    cards = cards[:16]
    scale_rows = [(0.405, 6, 0.105), (0.590, 7, 0.090), (0.775, 6, 0.072), (0.930, 5, 0.058)]
    card_i = 0
    for zc, count, leng in scale_rows:
        for k in range(count):
            _area, ids, mn, mx, ext = cards[card_i % len(cards)]
            card_i += 1
            long_axis = 0 if ext[0] >= ext[1] else 1
            short_axis = 1 - long_axis
            cen = Vector(((mn[0] + mx[0]) * 0.5, (mn[1] + mx[1]) * 0.5, (mn[2] + mx[2]) * 0.5))
            ang = math.radians(90.0 + (k - (count - 1) * 0.5) * (150.0 / count))
            nx, ny = cos(ang), sin(ang)
            # the torso narrows at the top rows; follow its profile
            prof = 1.0 if zc < 0.66 else (0.86 if zc < 0.86 else 0.72)
            pos = Vector((0.430 * prof * nx, 0.385 * prof * ny, zc))
            down = Vector((nx * 0.45, ny * 0.45, -1.0)).normalized()
            across = Vector((-ny, nx, 0.0))
            thick = across.cross(down).normalized()
            if thick.dot(Vector((nx, ny, 0.0))) < 0.0:
                thick = -thick
            used = {}
            card_pts = []
            card_tris = []
            for ti in ids:
                tri_ids = []
                for vi in bush_t[ti]:
                    if vi not in used:
                        used[vi] = len(card_pts)
                        p = bush_v[vi] - cen
                        u = p[long_axis] / max(ext[long_axis], 1e-4)
                        v = p[short_axis] / max(ext[short_axis], 1e-4)
                        w = p[2] / max(ext[2], 1e-4)
                        q = pos + down * (u * leng * 2.2) + across * (v * leng * 1.5) + thick * (0.015 + w * 0.015)
                        card_pts.append(tuple(q))
                    tri_ids.append(used[vi])
                card_tris.append(tuple(tri_ids))
            cell = ("moss_hi" if card_i % 2 else "leaf_teal") if zc < 0.70 else ("leaf" if card_i % 2 else "leaf_teal")
            m.add(card_pts, card_tris, cell, [0.35 + 0.5 * ((p[2] - zc) / -0.2 + 0.5) for p in [Vector((0, 0, 0))] * len(card_pts)])

    # ---- modelled body ------------------------------------------------------
    # Torso and head: one soft pear, narrower at the top.
    m.ellipsoid((0.0, 0.0, 0.415), (0.440, 0.395, 0.365), "moss", segs=22, rings=14,
                v_span=(0.05, 0.95))
    m.ellipsoid((0.0, 0.100, 0.415), (0.415, 0.300, 0.330), "moss_dk", segs=18, rings=10,
                keep=lambda c: c[1] > 0.02, v_span=(0.15, 0.9))
    m.ellipsoid((0.0, 0.0, 0.880), (0.300, 0.250, 0.260), "moss_hi", segs=22, rings=14,
                v_span=(0.1, 1.0))

    # Cream belly panel with the gold sun-seed star.
    m.ellipsoid((0.0, -0.292, 0.420), (0.250, 0.140, 0.275), "belly", segs=18, rings=11,
                keep=lambda c: c[1] < -0.255, v_span=(0.1, 0.95))
    m.star((0.0, -0.432, 0.475), (0.0, -1.0, 0.10), 0.052, 0.023, "gold_hi", thickness=0.010)
    for k in range(8):
        a = tau * k / 8.0
        m.ellipsoid((0.078 * cos(a), -0.431 - 0.004 * (k % 2), 0.475 + 0.078 * sin(a)),
                    (0.011, 0.008, 0.011), "gold", segs=6, rings=4)

    # Cream face mask: a smooth plate on the head front behind the runtime eyes,
    # brows, cheeks and mouth (the face rig itself is not baked here).
    m.ellipsoid((0.0, -0.175, 0.895), (0.190, 0.095, 0.150), "cream_hi", segs=18, rings=10,
                v_span=(0.2, 0.95))

    # Rosy cheeks: soft rose blush pads that the rig's cheek orbs sit on.
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * 0.170, -0.196, 0.842), (0.052, 0.030, 0.034), "rose", segs=10, rings=6,
                    v_span=(0.25, 0.95))

    # Fur ruff around the neck, alternating cream and teal puffs.
    for k in range(10):
        a = tau * (k + 0.5) / 10.0
        px = 0.335 * cos(a)
        py = 0.300 * sin(a)
        pz = 0.675 + 0.028 * (k % 2)
        cell = "cream_hi" if k % 2 == 0 else "moss_hi"
        m.ellipsoid((px, py, pz), (0.070, 0.066, 0.062), cell, segs=8, rings=5,
                    v_span=(0.15, 0.95))

    # Tiny rounded arms.
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * 0.380, 0.015, 0.455), (0.108, 0.115, 0.160), "moss", segs=12, rings=8,
                    v_span=(0.1, 0.95))

    # Stubby feet with gold toe beads (soles at z = 0).
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * 0.190, -0.095, 0.076), (0.155, 0.180, 0.076), "moss_dk", segs=12,
                    rings=8, v_span=(0.05, 0.9))
        for dx in (-0.062, 0.0, 0.062):
            m.ellipsoid((sx * 0.190 + dx, -0.258, 0.062), (0.026, 0.024, 0.024), "gold_hi",
                        segs=7, rings=4, v_span=(0.3, 0.95))

    # Gold hat rim (elliptical band) and the small gold hat star on the crown.
    m.ring_ellipse((HAT_C.x, HAT_C.y, HAT_C.z - HAT_H * 0.44), HAT_RX * 0.99, HAT_RY * 0.99,
                   0.0125, "gold", segs=18, sides=6, tilt=HAT_TILT)
    m.ring_ellipse((HAT_C.x, HAT_C.y, HAT_C.z + HAT_H * 0.10), HAT_RX * 0.74, HAT_RY * 0.74,
                   0.0075, "gold_hi", segs=14, sides=5, tilt=HAT_TILT)
    m.star((0.0, HAT_C.y - HAT_RY * 0.62, HAT_C.z + 0.052), (0.0, -0.80, 0.60), 0.036, 0.016,
           "gold_hi", thickness=0.008)
    # Gold cap spots on the hat sides.
    for sx, sy, sz in ((-0.200, 0.050, 1.075), (0.205, 0.090, 1.075), (-0.115, 0.270, 1.050),
                       (0.125, 0.275, 1.050)):
        m.ellipsoid((sx, sy, sz), (0.026, 0.026, 0.013), "gold_hi", segs=7, rings=4,
                    v_span=(0.4, 0.95))

    # Small starlight bead on the ruff front (gold setting + aqua bead).
    m.ring_ellipse((0.0, -0.372, 0.665), 0.036, 0.036, 0.008, "gold", segs=12, sides=5,
                   tilt=math.radians(78.0))
    m.ellipsoid((0.0, -0.380, 0.665), (0.028, 0.018, 0.028), "aqua_glow", segs=10, rings=6,
                v_span=(0.2, 0.95))

    # Ground the soles at z = 0 exactly and print the stats.
    min_z = min(v[2] for v in m.verts)
    if abs(min_z) > 1e-5:
        m.verts = [(v[0], v[1], v[2] - min_z) for v in m.verts]
    xs = [v[0] for v in m.verts]
    ys = [v[1] for v in m.verts]
    zs = [v[2] for v in m.verts]
    print("MOSSY453_STATS tris=%d verts=%d bounds=[%.3f..%.3f, %.3f..%.3f, %.3f..%.3f]" % (
        len(m.faces), len(m.verts), min(xs), max(xs), min(ys), max(ys), min(zs), max(zs)))
    body = finish_object("Body", m, mat)
    export_glb(ROOT / "assets/models/mossy_alpha10.glb", body)
    return atlas_png


if __name__ == "__main__":
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    build_mossy()
    print("MOSSY453_DONE")
