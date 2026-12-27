"""Build the Star Tree (piece 639): Quaternius CC0 trunk base, reshaped into a
chunky, warm, rounded hub landmark for the Meadow.

Base: Quaternius Stylized Nature MegaKit (Standard FREE tier, CC0 1.0),
`glTF/CommonTree_1.gltf` bark, by Quaternius (https://quaternius.com/,
https://quaternius.itch.io/stylized-nature-megakit). Only the lower trunk of the
bark primitive is kept and reshaped (pack xy 0.55, pack z 0..2.80 -> model
0..2.25); the pack leaf cards are dropped. Everything else is modelled here:
five root buttresses, five branch forks, twenty rounded leaf clumps in four
sun-ready greens, surface leaf tufts and eight gold star pods.

Contract kept for godot/world/meadow_world.gd:
- the GLB root holds 2 MeshInstance3D nodes, `trunk` and `canopy`, both at the
  origin with geometry already in model space (Y-up after glTF export);
- `trunk` AABB: y 0..2.25, x/z half <= 0.33 (so _fit_tree_face puts the runtime
  face on the bark front and _shape_star_tree's tiers read the same height);
- overall bounds about x +-1.6, y 1.55..3.8, z +-1.6 model (x4.6 in game).

Run:
  blender -b --factory-startup -P tools/build_star_tree_639.py -- [--shots DIR]
"""
import sys
import math
from math import cos, sin, pi, tau, sqrt
from pathlib import Path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/models/star_tree_alpha8.glb"
BASE = Path(
    "C:/Users/error/freebuff/tools/cc0/quaternius-stylized-nature-megakit/"
    "glTF/CommonTree_1.gltf"
)
TRUNK_HEIGHT = 2.25
PACK_Z_CUT = 2.20
XY_SCALE = 0.55


def srgb(hexcode):
    def ch(v):
        v /= 255.0
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    return (ch(int(hexcode[0:2], 16)), ch(int(hexcode[2:4], 16)), ch(int(hexcode[4:6], 16)))


def mat(name, hexcode, roughness=0.92, emission=None, strength=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF")
    c = srgb(hexcode)
    b.inputs["Base Color"].default_value = (*c, 1.0)
    b.inputs["Roughness"].default_value = roughness
    b.inputs["Metallic"].default_value = 0.0
    if emission:
        b.inputs["Emission Color"].default_value = (*srgb(emission), 1.0)
        b.inputs["Emission Strength"].default_value = strength
    return m


class Mesh:
    """One mesh node with one material slot per colour."""

    def __init__(self, name, materials):
        self.name = name
        self.materials = materials
        self.v = []
        self.f = []
        self.fm = []

    def add(self, verts, faces, mat_index):
        base = len(self.v)
        self.v.extend(verts)
        for face in faces:
            self.f.append(tuple(base + i for i in face))
            self.fm.append(mat_index)

    def build(self):
        me = bpy.data.meshes.new(self.name)
        me.from_pydata(self.v, [], self.f)
        me.update()
        for m in self.materials:
            me.materials.append(m)
        for poly, mi in zip(me.polygons, self.fm):
            poly.material_index = mi
            poly.use_smooth = True
        ob = bpy.data.objects.new(self.name, me)
        bpy.context.collection.objects.link(ob)
        return ob


def ellipsoid(centre, radii, seg=18, rings=10, rot_z=0.0):
    cx, cy, cz = centre
    rx, ry, rz = radii
    cr, sr = cos(rot_z), sin(rot_z)
    pts = []
    for ring in range(1, rings):
        theta = pi * ring / rings
        z = cos(theta)
        r = sin(theta)
        for i in range(seg):
            a = tau * i / seg
            x = rx * r * cos(a)
            y = ry * r * sin(a)
            pts.append((cx + x * cr - y * sr, cy + x * sr + y * cr, cz + rz * z))
    top = len(pts)
    pts.append((cx, cy, cz + rz))
    bottom = len(pts)
    pts.append((cx, cy, cz - rz))
    fs = []
    for ring in range(rings - 2):
        for i in range(seg):
            a = ring * seg + i
            b = ring * seg + (i + 1) % seg
            fs.append((a, b, b + seg, a + seg))
    for i in range(seg):
        a = i
        b = (i + 1) % seg
        fs.append((b, a, top))
        a = (rings - 2) * seg + i
        b = (rings - 2) * seg + (i + 1) % seg
        fs.append((a, b, bottom))
    return pts, fs


def tube(points, radii, sides=8, cap_start=True, cap_end=True):
    pts3 = [Vector(p) for p in points]
    rings = []
    for i, p in enumerate(pts3):
        ahead = pts3[min(i + 1, len(pts3) - 1)]
        behind = pts3[max(i - 1, 0)]
        d = ahead - behind
        if d.length < 1e-6:
            d = Vector((0, 0, 1))
        d.normalize()
        up = Vector((0, 0, 1)) if abs(d.z) < 0.95 else Vector((0, 1, 0))
        right = d.cross(up).normalized()
        up2 = right.cross(d).normalized()
        ring = []
        for k in range(sides):
            a = tau * k / sides
            ring.append(tuple(p + right * (radii[i] * cos(a)) + up2 * (radii[i] * sin(a))))
        rings.append(ring)
    pts = [v for ring in rings for v in ring]
    fs = []
    for i in range(len(rings) - 1):
        for k in range(sides):
            a = i * sides + k
            b = i * sides + (k + 1) % sides
            fs.append((a, b, b + sides, a + sides))
    if cap_start:
        c = len(pts)
        pts.append(tuple(pts3[0]))
        for k in range(sides):
            fs.append(((k + 1) % sides, k, c))
    if cap_end:
        c = len(pts)
        pts.append(tuple(pts3[-1]))
        o = (len(rings) - 1) * sides
        for k in range(sides):
            fs.append((o + k, o + (k + 1) % sides, c))
    return pts, fs


def star_prism(centre, radius, inner, thickness, normal_yaw, normal_pitch=0.0):
    """A chunky 5-point star facing along (yaw, pitch)."""
    c = Vector(centre)
    fwd = Vector((cos(normal_pitch) * cos(normal_yaw),
                  cos(normal_pitch) * sin(normal_yaw),
                  sin(normal_pitch))).normalized()
    up = Vector((0, 0, 1)) if abs(fwd.z) < 0.9 else Vector((1, 0, 0))
    right = fwd.cross(up).normalized()
    up = right.cross(fwd).normalized()
    ring = []
    for i in range(10):
        a = -pi / 2 + tau * i / 10
        r = radius if i % 2 == 0 else inner
        ring.append(right * (cos(a) * r) + up * (sin(a) * r))
    pts = []
    for side in (-0.5, 0.5):
        for p in ring:
            pts.append(tuple(c + p + fwd * (thickness * side)))
        pts.append(tuple(c + fwd * (thickness * side)))
    fs = []
    for i in range(10):
        j = (i + 1) % 10
        fs.append((i, j, 11 + j, 11 + i))
        fs.append((20, j, i))
        fs.append((10, 11 + i, 11 + j))
    return pts, fs


# --- base pack: lower trunk only ---------------------------------------------
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(BASE))
pack = [o for o in bpy.data.objects if o.type == "MESH"][0]
mw = pack.matrix_world
pverts = [mw @ v.co for v in pack.data.vertices]
bark_polys = [pl for pl in pack.data.polygons if pl.material_index == 0]
low_ids = set(vi for pl in bark_polys for vi in pl.vertices if pverts[vi].z < 0.4)
cx = sum(pverts[i].x for i in low_ids) / len(low_ids)
cy = sum(pverts[i].y for i in low_ids) / len(low_ids)
zmin = min(pverts[i].z for pl in bark_polys for i in pl.vertices)

# keep the pack object out of the export selection and out of studio shots
pack.hide_viewport = True
pack.hide_render = True


TRUNK_RADIUS = 0.315  # clamp: the runtime adds the flare skirt and roots


def trunk_xform(v):
    x = (v.x - cx) * XY_SCALE
    y = (v.y - cy) * XY_SCALE
    r = (x * x + y * y) ** 0.5
    if r > TRUNK_RADIUS:
        k = TRUNK_RADIUS / r
        x *= k
        y *= k
    return (x, y, (v.z - zmin) * TRUNK_HEIGHT / (PACK_Z_CUT - zmin))


bark = mat("star_bark", "7A4A2B", 0.92)
bark_light = mat("star_bark_light", "96602F", 0.88)
leaf_dark = mat("star_leaf_dark", "1B7046", 0.94)
leaf_mid = mat("star_leaf_mid", "279247", 0.92)
leaf_light = mat("star_leaf_light", "52B544", 0.90)
leaf_warm = mat("star_leaf_warm", "A2D244", 0.88)
gold = mat("star_lantern", "FFC24A", 0.45, "FF9A1F", 0.45)

trunk = Mesh("trunk", [bark])
canopy = Mesh("canopy", [bark, bark_light, leaf_dark, leaf_mid, leaf_light, leaf_warm, gold])

# pack faces whose every vertex stays below the cut
vmap = {}
for pl in bark_polys:
    ids = list(pl.vertices)
    if any(pverts[i].z > PACK_Z_CUT for i in ids):
        continue
    corners = []
    for i in ids:
        if i not in vmap:
            vmap[i] = len(trunk.v)
            trunk.v.append(trunk_xform(pverts[i]))
        corners.append(vmap[i])
    trunk.f.append(tuple(corners))
    trunk.fm.append(0)

# --- root buttresses (canopy node, bark_light) --------------------------------
for i in range(5):
    ang = tau * i / 5.0 + 0.55
    dx, dy = cos(ang), sin(ang)
    pts = [(dx * 0.08, dy * 0.08, 0.54), (dx * 0.21, dy * 0.21, 0.34),
           (dx * 0.34, dy * 0.34, 0.17), (dx * 0.45, dy * 0.45, 0.035)]
    p, f = tube(pts, [0.10, 0.12, 0.105, 0.066], sides=8)
    canopy.add(p, f, 1)

# --- branch forks into the canopy (canopy node, bark) -------------------------
for i in range(5):
    ang = tau * i / 5.0 + 0.15
    dx, dy = cos(ang), sin(ang)
    pts = [(dx * 0.06, dy * 0.06, 1.62), (dx * 0.36, dy * 0.36, 1.92),
           (dx * 0.70, dy * 0.70, 2.20), (dx * 0.86, dy * 0.86, 2.46)]
    p, f = tube(pts, [0.125, 0.10, 0.075, 0.045], sides=8)
    canopy.add(p, f, 0)

# --- canopy: overlapping rounded leaf clumps --------------------------------
CLUMPS = [
    # (x, y, z, rx, ry, rz, mat_slot, seg, rings)
    (0.00, 0.00, 2.74, 0.88, 0.86, 0.74, 3, 22, 12),
    (0.00, 0.04, 2.32, 0.70, 0.68, 0.50, 2, 18, 10),
    (0.06, -0.06, 3.30, 0.54, 0.54, 0.44, 5, 18, 10),
    # lower ring (dark underside)
    (0.74, 0.10, 2.06, 0.56, 0.54, 0.44, 2, 16, 9),
    (-0.70, 0.22, 2.08, 0.56, 0.54, 0.42, 2, 16, 9),
    (0.30, 0.72, 2.05, 0.54, 0.52, 0.42, 2, 16, 9),
    (0.22, -0.72, 2.06, 0.55, 0.52, 0.44, 2, 16, 9),
    (-0.52, -0.58, 2.08, 0.54, 0.52, 0.42, 2, 16, 9),
    # mid ring
    (0.84, -0.30, 2.56, 0.62, 0.60, 0.54, 3, 18, 10),
    (-0.86, -0.10, 2.52, 0.62, 0.60, 0.54, 3, 18, 10),
    (0.42, 0.82, 2.52, 0.60, 0.58, 0.52, 3, 18, 10),
    (-0.20, 0.86, 2.58, 0.60, 0.58, 0.52, 3, 18, 10),
    (-0.58, -0.70, 2.50, 0.58, 0.56, 0.50, 3, 18, 10),
    (0.52, -0.74, 2.52, 0.58, 0.56, 0.50, 3, 18, 10),
    # upper ring (light / lime)
    (0.52, 0.26, 3.10, 0.60, 0.58, 0.48, 4, 18, 10),
    (-0.50, 0.30, 3.06, 0.60, 0.58, 0.48, 4, 18, 10),
    (0.16, -0.58, 3.06, 0.58, 0.56, 0.48, 4, 18, 10),
    (-0.30, -0.46, 3.14, 0.50, 0.50, 0.42, 5, 16, 9),
    (0.24, 0.56, 3.16, 0.50, 0.48, 0.42, 5, 16, 9),
    (-0.14, 0.02, 3.40, 0.46, 0.46, 0.36, 5, 16, 9),
]
for (x, y, z, rx, ry, rz, slot, seg, rings) in CLUMPS:
    p, f = ellipsoid((x, y, z), (rx, ry, rz), seg, rings, rot_z=(x * 1.7 + y))
    canopy.add(p, f, slot)

# surface leaf tufts: small overlapping leaf balls that break every round edge
TUFTS = [
    (1.10, 0.42, 2.86, 0.34, 4), (0.92, -0.72, 2.96, 0.32, 5), (-1.08, -0.56, 2.84, 0.34, 4),
    (-0.86, 0.74, 2.92, 0.32, 5), (0.18, 1.10, 2.88, 0.34, 4), (0.56, -1.02, 2.68, 0.32, 5),
    (-0.44, -1.02, 2.76, 0.33, 4), (0.96, 0.02, 2.28, 0.30, 3), (-0.94, -0.24, 2.26, 0.30, 3),
    (0.12, 0.96, 2.22, 0.30, 3), (0.10, -0.96, 2.24, 0.30, 3), (-0.42, 0.72, 3.30, 0.30, 5),
    (0.52, 0.62, 3.34, 0.29, 5), (0.48, -0.52, 3.34, 0.29, 4), (-0.62, -0.20, 3.28, 0.30, 5),
]
for (x, y, z, r, slot) in TUFTS:
    p, f = ellipsoid((x, y, z), (r, r, r * 0.9), 12, 7)
    canopy.add(p, f, slot)

# eight gold star pods on the outer canopy (emissive; readable far off)
STARS = [
    (1.30, -0.35, 2.70, 0.20, -0.26, -0.12), (-1.30, -0.30, 2.68, 0.20, -2.91, -0.12),
    (0.35, -1.28, 2.62, 0.19, -1.30, -0.12), (-0.42, -1.24, 2.36, 0.18, -1.90, 0.02),
    (0.32, 1.26, 2.64, 0.19, 1.32, -0.12), (-0.42, 1.22, 2.36, 0.18, 1.90, 0.02),
    (0.98, 0.86, 2.82, 0.18, 0.72, -0.05), (-0.94, 0.90, 2.80, 0.18, 2.38, -0.05),
]
for (x, y, z, r, yaw, pitch) in STARS:
    p, f = star_prism((x, y, z), r, r * 0.44, 0.09, yaw, pitch)
    canopy.add(p, f, 6)

trunk_ob = trunk.build()
canopy_ob = canopy.build()

tris = sum(len(p.vertices) - 2 for ob in (trunk_ob, canopy_ob) for p in ob.data.polygons)
for ob in (trunk_ob, canopy_ob):
    bb = [ob.matrix_world @ v.co for v in ob.data.vertices]
    print("TREE_PART %s verts=%d polys=%d bounds x %.3f..%.3f y %.3f..%.3f z %.3f..%.3f" % (
        ob.name, len(ob.data.vertices), len(ob.data.polygons),
        min(v.x for v in bb), max(v.x for v in bb), min(v.y for v in bb), max(v.y for v in bb),
        min(v.z for v in bb), max(v.z for v in bb)))
print("TREE_STATS tris=%d nodes=2 materials=%d" % (tris, 7))

bpy.ops.object.select_all(action="DESELECT")
trunk_ob.select_set(True)
canopy_ob.select_set(True)
bpy.context.view_layer.objects.active = trunk_ob
bpy.ops.export_scene.gltf(
    filepath=str(OUT), export_format="GLB", use_selection=True,
    export_apply=True, export_yup=True, export_draco_mesh_compression_enable=False,
)
print("TREE_EXPORT", OUT)

if "--shots" in sys.argv:
    shots = Path(sys.argv[sys.argv.index("--shots") + 1])
    shots.mkdir(parents=True, exist_ok=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 16
    scene.cycles.use_denoising = True
    scene.render.resolution_x = 900
    scene.render.resolution_y = 900
    scene.render.image_settings.file_format = "PNG"
    world = bpy.data.worlds.new("Studio")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.72, 0.88, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.8
    scene.world = world
    bpy.ops.mesh.primitive_plane_add(size=30, location=(0, 0, 0))
    floor = bpy.context.object
    fm = bpy.data.materials.new("floor")
    fm.use_nodes = True
    fm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*srgb("5FAE4E"), 1)
    floor.data.materials.append(fm)

    def area(name, loc, energy, size):
        l = bpy.data.lights.new(name, "AREA")
        l.energy = energy
        l.size = size
        o = bpy.data.objects.new(name, l)
        bpy.context.collection.objects.link(o)
        o.location = loc
        o.rotation_euler = (Vector((0, 0, 2.2)) - o.location).to_track_quat("-Z", "Y").to_euler()
    area("Key", (4.0, -5.0, 7.5), 1400, 4.0)
    area("Fill", (-5.0, -3.0, 4.0), 500, 5.0)
    area("Rim", (0.0, 5.0, 6.0), 700, 4.0)
    cam_data = bpy.data.cameras.new("Cam")
    cam = bpy.data.objects.new("Cam", cam_data)
    bpy.context.collection.objects.link(cam)
    scene.camera = cam
    target = Vector((0, 0, 2.15))
    views = [
        ("front", Vector((0.0, -9.5, 2.3))),
        ("three-quarter", Vector((5.6, -7.4, 3.0))),
        ("close", Vector((2.2, -4.6, 2.0))),
        ("back", Vector((-2.5, 8.5, 3.2))),
    ]
    for name, loc in views:
        cam.location = loc
        cam.rotation_euler = (target - loc).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = str(shots / (name + ".png"))
        bpy.ops.render.render(write_still=True)
        print("TREE_SHOT", scene.render.filepath)
