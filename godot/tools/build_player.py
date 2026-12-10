"""Build the third-person explorer body: one skinned mesh, one palette material.

Style follows the Hollow: soft rounded masses, big simple shapes, flat colour.
The body is about 1.65 m tall with a large head, a short cape that carries the
gold star on its back, and chunky boots, so the back view reads at 4 m. The
soles sit on y = 0: the origin is the ground, so every clip starts grounded.

Colour lives in one 64x64 palette image sampled per face. That keeps the model
at one material and one draw call without vertex colours, which this Godot's
glTF importer leaves switched off on the material.

Run:
  blender -b -P tools/build_player.py -- --shots /tmp/player-149
Writes godot/assets/models/player.glb and the requested stills.
"""
import sys
from math import cos, sin, pi, tau, sqrt
from pathlib import Path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/models/player.glb"

# --- palette ---------------------------------------------------------------
# One 8x8 grid of flat colours. Index order is the contract; faces point at a
# cell and sample its centre.
# Lifted one step from the first pass: in the meadow's dusk the deep teal went
# near-black, so the child read as a silhouette rather than the brightest thing.
PALETTE = [
    "3A7C79",  # 0 sea cloth: cape and tunic
    "2C5F5D",  # 1 sea cloth shadow: cape lining
    "F7EBD0",  # 2 cream: scarf, hem, cuffs
    "F0AB45",  # 3 sun gold: star, belt, clasp
    "F6CDA6",  # 4 warm skin
    "75462F",  # 5 russet hair
    "8A5735",  # 6 warm leather: boots, mittens
    "6B422B",  # 7 leather shadow
    "2A2133",  # 8 ink: eyes, smile
    "2F6966",  # 9 sea cloth deep: trousers
    "C8872E",  # 10 gold shadow
    "443024",  # 11 boot sole
]
TEX = 64
CELL = TEX // 8

# The cape's profile, shared by the cloth and the badge that sits on it, so the
# star can never float off the surface again.
CAPE_ROWS = [
    (1.200, 0.165, 70.0),
    (1.100, 0.196, 104.0),
    (0.980, 0.222, 120.0),
    (0.860, 0.242, 126.0),
    (0.790, 0.250, 126.0),
    (0.735, 0.253, 126.0),
]


def cape_radius(z):
    if z >= CAPE_ROWS[0][0]:
        return CAPE_ROWS[0][1]
    if z <= CAPE_ROWS[-1][0]:
        return CAPE_ROWS[-1][1]
    for index in range(len(CAPE_ROWS) - 1):
        z0, r0, _ = CAPE_ROWS[index]
        z1, r1, _ = CAPE_ROWS[index + 1]
        if z1 <= z <= z0:
            return r0 + (r1 - r0) * (z0 - z) / (z0 - z1)
    return CAPE_ROWS[-1][1]


def srgb(hexcode):
    def channel(value):
        value /= 255.0
        return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4
    return tuple(channel(int(hexcode[i:i + 2], 16)) for i in (0, 2, 4))


def palette_image():
    image = bpy.data.images.new("Explorer palette", width=TEX, height=TEX, alpha=True)
    pixels = [0.0] * (TEX * TEX * 4)
    for index, hexcode in enumerate(PALETTE):
        colour = srgb(hexcode)
        column = (index % 8) * CELL
        row = (index // 8) * CELL
        for y in range(row, row + CELL):
            for x in range(column, column + CELL):
                at = (y * TEX + x) * 4
                pixels[at:at + 3] = list(colour)
                pixels[at + 3] = 1.0
    image.pixels = pixels
    image.pack()
    return image


def uv(index):
    column = index % 8
    row = index // 8
    return ((column * CELL + CELL / 2) / TEX, (row * CELL + CELL / 2) / TEX)


# --- geometry --------------------------------------------------------------
verts = []
faces = []
face_colour = []
vertex_weights = []


def add(part_verts, part_faces, colour, weight):
    base = len(verts)
    verts.extend(tuple(v) for v in part_verts)
    for face in part_faces:
        faces.append(tuple(base + i for i in face))
        face_colour.append(colour)
    for v in part_verts:
        vertex_weights.append(weight(v))


def clamp01(value):
    return max(0.0, min(1.0, value))


def ellipsoid(centre, radii, colour, weight, segments=18, rings=12, keep=None):
    cx, cy, cz = centre
    rx, ry, rz = radii
    points = []
    for ring in range(1, rings):
        theta = pi * ring / rings
        z = cos(theta)
        r = sin(theta)
        for i in range(segments):
            angle = tau * i / segments
            points.append((cx + rx * r * cos(angle), cy + ry * r * sin(angle), cz + rz * z))
    top = len(points)
    points.append((cx, cy, cz + rz))
    bottom = len(points)
    points.append((cx, cy, cz - rz))
    part_faces = []
    for ring in range(rings - 2):
        for i in range(segments):
            a = ring * segments + i
            b = ring * segments + (i + 1) % segments
            part_faces.append((a, b, b + segments, a + segments))
    for i in range(segments):
        a = i
        b = (i + 1) % segments
        part_faces.append((b, a, top))
        a = (rings - 2) * segments + i
        b = (rings - 2) * segments + (i + 1) % segments
        part_faces.append((a, b, bottom))
    if keep is not None:
        kept = []
        for face in part_faces:
            centre_point = [sum(points[i][axis] for i in face) / len(face) for axis in range(3)]
            if keep(centre_point):
                kept.append(face)
        part_faces = kept
    add(points, part_faces, colour, weight)


def tube(levels, sides, colour, weight):
    """levels: (z, cx, cy, rx, ry) with elliptical rings stacked on z."""
    points = []
    for z, cx, cy, rx, ry in levels:
        for i in range(sides):
            angle = tau * i / sides
            points.append((cx + rx * cos(angle), cy + ry * sin(angle), z))
    part_faces = []
    for ring in range(len(levels) - 1):
        for i in range(sides):
            a = ring * sides + i
            b = ring * sides + (i + 1) % sides
            part_faces.append((a, b, b + sides, a + sides))
    bottom = len(points)
    points.append((levels[0][1], levels[0][2], levels[0][0]))
    top = len(points)
    points.append((levels[-1][1], levels[-1][2], levels[-1][0]))
    for i in range(sides):
        a = i
        b = (i + 1) % sides
        part_faces.append((a, b, bottom))
        a = (len(levels) - 1) * sides + i
        b = (len(levels) - 1) * sides + (i + 1) % sides
        part_faces.append((b, a, top))
    add(points, part_faces, colour, weight)


def torus(cz, radius, thickness, colour, weight, segments=20, sides=6):
    points = []
    for i in range(segments):
        angle = tau * i / segments
        for j in range(sides):
            cross = tau * j / sides
            points.append((
                (radius + thickness * cos(cross)) * cos(angle),
                (radius + thickness * cos(cross)) * sin(angle),
                cz + thickness * sin(cross),
            ))
    part_faces = []
    for i in range(segments):
        for j in range(sides):
            a = i * sides + j
            b = i * sides + (j + 1) % sides
            c = ((i + 1) % segments) * sides + (j + 1) % sides
            d = ((i + 1) % segments) * sides + j
            part_faces.append((a, b, c, d))
    add(points, part_faces, colour, weight)


def stroke(points, radius, colour, weight, sides=6):
    """A tube through a short 3D polyline, used for the smile and the strap."""
    rings = []
    for index, point in enumerate(points):
        ahead = points[min(index + 1, len(points) - 1)]
        behind = points[max(index - 1, 0)]
        direction = Vector(ahead) - Vector(behind)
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
            ring.append(tuple(Vector(point) + offset))
        rings.append(ring)
    part_verts = [v for ring in rings for v in ring]
    part_faces = []
    for index in range(len(rings) - 1):
        for i in range(sides):
            a = index * sides + i
            b = index * sides + (i + 1) % sides
            part_faces.append((a, b, b + sides, a + sides))
    add(part_verts, part_faces, colour, weight)


def cape(weight):
    # A cloth cape, not a sandwich board: the wrap widens as it falls, the top
    # edge sits under the scarf, the hem is cream and carries the gold star.
    columns = 16
    rows = CAPE_ROWS
    outer = []
    inner = []
    for z, radius, span in rows:
        for i in range(columns + 1):
            theta = (-span + 2 * span * i / columns) * pi / 180.0
            x = sin(theta) * radius
            y = -cos(theta) * radius
            outer.append((x, y, z))
            inner.append((x * 0.94, y * 0.94, z + 0.003))
    stride = columns + 1
    count = len(outer)
    points = outer + inner
    part_faces = []
    face_colours = []
    for row in range(len(rows) - 1):
        hem = row == len(rows) - 2
        for i in range(columns):
            a = row * stride + i
            b = row * stride + i + 1
            part_faces.append((a, b, b + stride, a + stride))
            face_colours.append(2 if hem else 0)
            part_faces.append((count + a + stride, count + b + stride, count + b, count + a))
            face_colours.append(1)
    for i in range(columns):
        top = i
        part_faces.append((top, top + 1, count + top + 1, count + top))
        face_colours.append(1)
        bottom = (len(rows) - 1) * stride + i
        part_faces.append((count + bottom, count + bottom + 1, bottom + 1, bottom))
        face_colours.append(2)
    for row in range(len(rows) - 1):
        for i in (0, columns):
            a = row * stride + i
            b = (row + 1) * stride + i
            part_faces.append((a, b, count + b, count + a))
            face_colours.append(1)
    base = len(verts)
    verts.extend(points)
    for face, colour in zip(part_faces, face_colours):
        faces.append(tuple(base + i for i in face))
        face_colour.append(colour)
    for point in points:
        vertex_weights.append(weight(point))


def star(weight):
    # The badge follows the cape's curve at every point: a flat plate showed as
    # an orange blade in profile.
    centre_z = 1.02
    radius = 0.095
    inner = 0.040
    points = []
    for i in range(10):
        angle = -pi / 2 + tau * i / 10
        r = radius if i % 2 == 0 else inner
        x = cos(angle) * r
        z = centre_z + sin(angle) * r
        shell = cape_radius(z)
        y = -sqrt(max(shell * shell - x * x, 0.0001))
        points.append((x, y - 0.004, z))
    points.append((0.0, -cape_radius(centre_z) - 0.004, centre_z))
    centre = 10
    part_faces = []
    for i in range(10):
        part_faces.append((centre, (i + 1) % 10, i))
    add(points, part_faces, 3, weight)


# --- weights ---------------------------------------------------------------
def w_head(_v):
    return {"head": 1.0}


def w_neck(v):
    t = clamp01((v[2] - 1.23) / 0.11)
    return {"neck": 1.0 - 0.55 * t, "head": 0.55 * t}


def w_body(v):
    z = v[2]
    if z <= 0.90:
        return {"hips": 1.0}
    if z < 0.99:
        t = clamp01((z - 0.90) / 0.09)
        return {"hips": 1.0 - t, "spine": t}
    if z <= 1.07:
        return {"spine": 1.0}
    if z < 1.16:
        t = clamp01((z - 1.07) / 0.09)
        return {"spine": 1.0 - t, "chest": t}
    return {"chest": 1.0}


def w_cape(v):
    z = v[2]
    if z >= 1.10:
        return {"chest": 1.0}
    if z <= 0.88:
        return {"spine": 1.0}
    t = clamp01((z - 0.88) / 0.22)
    return {"spine": 1.0 - 0.7 * t, "chest": 0.7 * t}


def w_arm(side):
    def weights(v):
        z = v[2]
        suffix = ".L" if side < 0 else ".R"
        if z > 1.17:
            t = clamp01((z - 1.17) / 0.06)
            return {"upper_arm" + suffix: 1.0 - 0.35 * t, "shoulder" + suffix: 0.35 * t}
        if z > 1.02:
            return {"upper_arm" + suffix: 1.0}
        if z > 0.92:
            t = clamp01((1.02 - z) / 0.10)
            return {"upper_arm" + suffix: 1.0 - t, "forearm" + suffix: t}
        if z > 0.79:
            return {"forearm" + suffix: 1.0}
        return {"hand" + suffix: 1.0}
    return weights


def w_hand(side):
    suffix = ".L" if side < 0 else ".R"
    return lambda _v: {"hand" + suffix: 1.0}


def w_leg(side):
    def weights(v):
        z = v[2]
        suffix = ".L" if side < 0 else ".R"
        if z > 0.51:
            return {"thigh" + suffix: 1.0}
        if z > 0.41:
            t = clamp01((0.51 - z) / 0.10)
            return {"thigh" + suffix: 1.0 - t, "shin" + suffix: t}
        if z > 0.19:
            return {"shin" + suffix: 1.0}
        if z > 0.14:
            t = clamp01((0.19 - z) / 0.05)
            return {"shin" + suffix: 1.0 - t, "foot" + suffix: t}
        return {"foot" + suffix: 1.0}
    return weights


def w_hips(_v):
    return {"hips": 1.0}


def w_scarf(_v):
    return {"neck": 0.6, "chest": 0.4}


# --- the body --------------------------------------------------------------
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
for datablocks in (bpy.data.meshes, bpy.data.materials, bpy.data.armatures, bpy.data.cameras, bpy.data.lights):
    for block in list(datablocks):
        datablocks.remove(block)

# head and face
# The head sits high enough that the cream scarf shows under the chin; before
# this it swallowed the scarf and the child read as a bust on a stand.
ellipsoid((0, 0, 1.430), (0.205, 0.198, 0.195), 4, w_head, segments=22, rings=14)
ellipsoid((0, 0, 1.430), (0.221, 0.213, 0.215), 5, w_head, segments=22, rings=14,
          keep=lambda p: p[2] > 1.490 or (p[1] < -0.02 and p[2] > 1.340))
ellipsoid((0.062, 0.170, 1.542), (0.060, 0.042, 0.028), 5, w_head, segments=12, rings=8)
ellipsoid((-0.052, -0.070, 1.625), (0.044, 0.044, 0.028), 5, w_head, segments=12, rings=8)
ellipsoid((0.0, -0.160, 1.568), (0.034, 0.030, 0.042), 5, w_head, segments=10, rings=6)
for side in (-1, 1):
    ellipsoid((side * 0.198, 0.0, 1.425), (0.024, 0.020, 0.034), 4, w_head, segments=10, rings=6)
    ellipsoid((side * 0.076, 0.174, 1.449), (0.028, 0.016, 0.037), 8, w_head, segments=12, rings=8)
    ellipsoid((side * 0.064, 0.186, 1.459), (0.010, 0.008, 0.012), 2, w_head, segments=8, rings=5)
ellipsoid((0, 0.198, 1.407), (0.021, 0.019, 0.017), 4, w_head, segments=10, rings=6)
stroke([(-0.050, 0.181, 1.382), (0.0, 0.196, 1.371), (0.050, 0.181, 1.382)], 0.0055, 8, w_head)

# neck and scarf
tube([(1.20, 0, 0, 0.060, 0.060), (1.40, 0, 0, 0.056, 0.056)], 10, 4, w_neck)
torus(1.245, 0.098, 0.030, 2, w_scarf, segments=22, sides=6)
ellipsoid((0.012, 0.112, 1.243), (0.023, 0.016, 0.022), 3, w_scarf, segments=10, rings=6)

# torso, rounded yoke under the cape, belt
tube([
    (0.80, 0, 0, 0.150, 0.118),
    (0.88, 0, 0, 0.163, 0.130),
    (0.98, 0, 0, 0.174, 0.138),
    (1.08, 0, 0, 0.184, 0.143),
    (1.16, 0, 0, 0.190, 0.147),
    (1.215, 0, 0, 0.168, 0.130),
], 14, 0, w_body)
ellipsoid((0, 0, 1.198), (0.176, 0.136, 0.042), 0, w_body, segments=16, rings=8)
torus(0.868, 0.166, 0.018, 3, w_hips, segments=18, sides=5)
torus(0.845, 0.168, 0.013, 10, w_hips, segments=18, sides=5)

# cape with its gold star
cape(w_cape)
star(w_cape)

# arms and mittens: outside the cape, so a swing reads against the sky
for side in (-1, 1):
    ellipsoid((side * 0.170, 0.0, 1.190), (0.080, 0.076, 0.080), 0, w_arm(side), segments=12, rings=8)
    tube([
        (1.240, side * 0.150, 0.0, 0.050, 0.050),
        (1.205, side * 0.178, 0.0, 0.062, 0.062),
        (1.10, side * 0.202, 0.004, 0.057, 0.057),
        (0.98, side * 0.226, 0.008, 0.052, 0.052),
        (0.965, side * 0.231, 0.009, 0.050, 0.050),
        (0.87, side * 0.250, 0.013, 0.046, 0.046),
        (0.775, side * 0.264, 0.018, 0.041, 0.041),
    ], 9, 0, w_arm(side))
    ellipsoid((side * 0.271, 0.020, 0.712), (0.057, 0.062, 0.067), 6, w_hand(side), segments=12, rings=8)
    torus(0.798, 0.044, 0.009, 2, w_arm(side), segments=12, sides=5)

# legs, boots, socks and soles
for side in (-1, 1):
    tube([
        (0.855, side * 0.086, 0.0, 0.078, 0.078),
        (0.70, side * 0.089, 0.0, 0.074, 0.074),
        (0.56, side * 0.092, 0.002, 0.069, 0.069),
        (0.47, side * 0.094, 0.003, 0.064, 0.064),
        (0.34, side * 0.097, 0.006, 0.058, 0.058),
        (0.195, side * 0.100, 0.010, 0.051, 0.051),
    ], 9, 9, w_leg(side))
    tube([(0.150, side * 0.100, 0.012, 0.062, 0.060), (0.200, side * 0.100, 0.010, 0.058, 0.056)], 10, 2, w_leg(side))
    # A flat-soled boot: the old sphere plus a dark disc read as a plate.
    tube([
        (0.000, side * 0.103, 0.040, 0.076, 0.105),
        (0.060, side * 0.103, 0.048, 0.084, 0.126),
        (0.115, side * 0.103, 0.042, 0.078, 0.112),
        (0.170, side * 0.103, 0.028, 0.068, 0.092),
    ], 12, 6, w_leg(side))

# --- mesh ------------------------------------------------------------------
geometry = bpy.data.meshes.new("PlayerBody")
geometry.from_pydata(verts, [], faces)
geometry.update()
body = bpy.data.objects.new("PlayerBody", geometry)
bpy.context.collection.objects.link(body)

image = palette_image()
material = bpy.data.materials.new("Explorer palette")
material.use_nodes = True
# Keep the export double-sided. The hair cap and cape edges are open shells built
# without a normal recalculation; culling them made the hair disappear and let
# the star show through the cape. At 5k triangles the saved fill is not worth
# face surgery on a body the animation turn will change again.
material.use_backface_culling = False
nodes = material.node_tree.nodes
shader = nodes["Principled BSDF"]
shader.inputs["Roughness"].default_value = 0.86
shader.inputs["Specular IOR Level"].default_value = 0.25
texture = nodes.new("ShaderNodeTexImage")
texture.image = image
texture.interpolation = "Closest"
material.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
geometry.materials.append(material)

uv_layer = geometry.uv_layers.new(name="Palette")
for polygon, colour in zip(geometry.polygons, face_colour):
    point = uv(colour)
    for loop in polygon.loop_indices:
        uv_layer.data[loop].uv = point
    polygon.use_smooth = True

# --- rig -------------------------------------------------------------------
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

# --- export ----------------------------------------------------------------
bpy.ops.object.select_all(action="DESELECT")
rig.select_set(True)
body.select_set(True)
bpy.context.view_layer.objects.active = rig
bpy.ops.export_scene.gltf(
    filepath=str(OUT),
    export_format="GLB",
    use_selection=True,
    export_animations=False,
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
