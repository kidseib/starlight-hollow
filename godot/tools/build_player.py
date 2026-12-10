"""Build the third-person explorer body: one skinned mesh, one palette material.

Style follows the Hollow: soft rounded masses, big simple shapes, flat colour.
The body is about 1.65 m tall with a large head, a short cape that carries the
gold star on its back, and chunky boots, so the back view reads at 4 m. The
soles sit on y = 0: the origin is the ground, so every clip starts grounded.

Colour lives in one 64x64 palette image sampled per face. That keeps the model
at one material and one draw call without vertex colours, which this Godot's
glTF importer leaves switched off on the material.

The nine clips are authored in place at the game's own numbers: 6.8 m/s run, a
0.50 s rise to the jump apex, a 0.42 s ledge pull and a 1.32 m hang under the
lip. Legs are solved with two-bone IK, so a planted foot travels exactly
6.8 m/s backwards under the body and does not skate.

Run:
  blender -b -P tools/build_player.py -- --shots /tmp/player-149
Writes godot/assets/models/player.glb and the requested stills.
"""
import sys
import math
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
    if z >= 1.12:
        return {"chest": 1.0}
    if z >= 1.04:
        t = clamp01((1.12 - z) / 0.08)
        return {"chest": 1.0 - t, "cape_a": t}
    if z >= 0.94:
        t = clamp01((1.04 - z) / 0.10)
        return {"cape_a": 1.0 - t, "cape_b": t}
    return {"cape_b": 1.0}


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
