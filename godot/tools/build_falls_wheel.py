"""Build the Alpha 11.3 Falls mill wheel as a hand-authored GLB.

The Falls landmark was an open timber frame with a dry flume and no wheel. This
model gives it a real overshot mill wheel behind the counting-wheel repair
stand: a stone plinth, braced oak frame, iron-banded twin rims, twelve paddles,
a brass hub and a small mill lantern. Static parts merge by material. The
turning parts live under one WheelRotor empty, so the runtime rotates a single
node once the counting wheel is repaired and holds it under reduced motion.

The local footprint matches the old frame (about 4.7 x 1.5 m, 3.3 m tall before
the landmark's 1.35 scale).

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe -b \\
    --python godot/tools/build_falls_wheel.py
"""
import math
import os

import bpy

OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "models", "falls-wheel.glb"))

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
for block in (bpy.data.meshes, bpy.data.materials):
    for item in list(block):
        if item.users == 0:
            block.remove(item)


def material(name, color, roughness=0.82, metallic=0.0, emission=None, strength=0.0):
    surface = bpy.data.materials.new(name)
    surface.use_nodes = True
    shader = surface.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1.0)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metallic
    if emission:
        shader.inputs["Emission Color"].default_value = (*emission, 1.0)
        shader.inputs["Emission Strength"].default_value = strength
    return surface


def finish(obj, surface, smooth=False):
    obj.data.materials.append(surface)
    if smooth:
        for polygon in obj.data.polygons:
            polygon.use_smooth = True


def box(name, size, at, surface, bevel=0.0, rotation=(0, 0, 0), bucket=None, smooth=False):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    obj.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel > 0:
        modifier = obj.modifiers.new("Bevel", "BEVEL")
        modifier.width = bevel
        modifier.segments = 3
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    finish(obj, surface, smooth)
    if bucket is not None:
        bucket.append(obj)
    return obj


def cylinder(name, at, radius, depth, surface, vertices=20, rotation=(0, 0, 0), bucket=None, smooth=True):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=at, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    finish(obj, surface, smooth)
    if bucket is not None:
        bucket.append(obj)
    return obj


def torus(name, at, major, minor, surface, rotation=(math.pi * 0.5, 0, 0), bucket=None):
    bpy.ops.mesh.primitive_torus_add(
        major_radius=major,
        minor_radius=minor,
        major_segments=48,
        minor_segments=8,
        location=at,
        rotation=rotation,
    )
    obj = bpy.context.object
    obj.name = name
    finish(obj, surface, True)
    if bucket is not None:
        bucket.append(obj)
    return obj


def sphere(name, at, scale, surface, bucket=None, segments=16, rings=10):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, location=at)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(obj, surface, True)
    if bucket is not None:
        bucket.append(obj)
    return obj


oak = material("Mill oak", (0.22, 0.105, 0.055), 0.78)
oak_light = material("Sawn paddle", (0.34, 0.20, 0.105), 0.86)
stone = material("Mill stone", (0.34, 0.31, 0.27), 0.94)
iron = material("Wet iron", (0.11, 0.13, 0.14), 0.48, 0.72)
brass = material("Brass fittings", (0.62, 0.38, 0.10), 0.34, 0.68)
moss = material("River moss", (0.16, 0.27, 0.13), 0.96)
lantern = material("Lamp glass", (0.95, 0.62, 0.22), 0.32, emission=(1.0, 0.53, 0.16), strength=2.2)
# 466: the tally dial on the near wheel face. Cream ring with one bold dark
# mark per bucket, read against a fixed dark notch on the head beam.
cream = material("Tally cream", (0.93, 0.85, 0.64), 0.58)
ink = material("Tally ink", (0.035, 0.045, 0.085), 0.86)

static = []
rotor_parts = []

# --- Stone plinth and footings -------------------------------------------------
box("Plinth", (4.70, 1.50, 0.20), (0, 0.16, 0.10), stone, 0.035, bucket=static)
box("PlinthLip", (4.30, 1.24, 0.10), (0, 0.16, 0.24), stone, 0.025, bucket=static)
for side in (-1, 1):
    # 502: foot bottom 0.04 clears the post bottom 0.02 by 27 mm (13.55 mm
    # oak/stone coplanar row).
    box("Foot%d" % side, (0.70, 0.82, 0.34), (1.70 * side, 0.02, 0.21), stone, 0.04, bucket=static)
    # A low back pad keeps the A-frame from reading as floating on the soil.
    box("BackPad%d" % side, (0.50, 0.42, 0.22), (1.70 * side, -0.46, 0.18), stone, 0.03, bucket=static)

# --- Braced oak frame ----------------------------------------------------------
for side in (-1, 1):
    x = 1.70 * side
    # Square oak posts keep the wheel's silhouette open; the first round posts
    # read as cart shafts from the landing path.
    # 501: the post bottom lay on the plinth bottom at 0.00 mm (same-facing
    # coplanar, 13.48 mm row was oak/stone) and the cap sank 40 mm into the
    # post top. Post 0.02..2.92, cap 2.94..3.06, knob 3.07.
    box("Post%d" % side, (0.30, 0.30, 2.90), (x, 0.0, 1.47), oak, 0.025, bucket=static)
    # Knee brace: a real diagonal from the plinth to the post, not a floating
    # stick. The rotation is about Blender Y, which becomes the visible X-Y
    # diagonal in Godot.
    box("Brace%d" % side, (0.15, 0.20, 1.26), (x - side * 0.32, -0.06, 2.05), oak, 0.02,
        (0, -side * 0.54, 0), bucket=static)
    box("PostCap%d" % side, (0.38, 0.38, 0.12), (x, 0.0, 3.00), brass, 0.02, bucket=static)
    sphere("PostKnob%d" % side, (x, 0.0, 3.07), (0.15, 0.15, 0.15), brass, bucket=static)

# 502: beam raised 40 mm (2.58..2.74) so the top paddle (2.56) and far iron
# tire (2.566) clear its underside (Frame oak|Rotor paddle 1.95 m, Frame
# oak|Rotor iron 0.17 m). Upper/lower caps stay at 2.655..2.765.
box("HeadBeam", (4.22, 0.66, 0.16), (0, 0.05, 2.66), oak, 0.02, bucket=static)
box("HeadBeamUpper", (4.28, 0.22, 0.11), (0, -0.24, 2.71), oak, 0.015, bucket=static)
box("HeadBeamLower", (4.28, 0.22, 0.11), (0, 0.34, 2.71), oak, 0.015, bucket=static)
# 466: fixed dark notch on the head beam pointing down at the tally dial.
# 501: mount y -0.43..-0.29, clear of the head beam back face (-0.28).
box("TallyPointerMount", (0.24, 0.14, 0.10), (0, -0.36, 2.56), brass, 0.012, bucket=static)
# 466: the pointer sits 5 mm proud of its mount's front face (a shared front
# face at 0.00 mm, 114 cm2, was caught by the geometry scan).
# 502: pointer top 2.50 stops 10 mm below the mount bottom 2.51 (brass|ink
# 0.32 m roof row).
box("TallyPointer", (0.16, 0.10, 0.35), (0, -0.365, 2.325), ink, 0.012, bucket=static)
# Flume floor and lips. The water plane sits just above this floor.
# 501: the oak floor sat inside the oak head beam and its upper/lower caps
# (Frame oak vs Frame Sawn paddle 26.85 m roof, 13.51 mm coplanar). Floor now
# lies on top of the beam caps: z 2.77..2.84, 48 mm wide between the lips
# (y -0.19..0.29), lips z 2.77..2.99.
# 502: floor ends x +-1.53, 20 mm short of the post inner faces at 1.55
# (Frame oak|Sawn paddle 3.37 m roof row).
box("FlumeFloor", (3.06, 0.48, 0.07), (0, 0.05, 2.805), oak_light, 0.012, bucket=static)
for side in (-1, 1):
    box("FlumeLip%d" % side, (4.10, 0.10, 0.22), (0, 0.05 + side * 0.30, 2.88), oak, 0.015, bucket=static)
# A short side chute carries the water past the near cheek.
# 502: chute moved 160 mm back (y 0.35..1.31) to clear the top paddle's far
# face at y 0.34 (Frame oak|Rotor paddle 0.33 m roof row).
box("Chute", (0.34, 0.96, 0.36), (0.0, 0.83, 2.43), oak, 0.02, bucket=static)

# --- Back gantry and roof ------------------------------------------------------
for side in (-1, 1):
    cylinder("BackPost%d" % side, (1.34 * side, -0.64, 1.30), 0.13, 2.58, oak, 8, bucket=static)
    box("BackBrace%d" % side, (0.12, 0.15, 1.10), (1.34 * side, -0.48, 2.17), oak, 0.015,
        (0, side * 0.40, 0), bucket=static)
box("BackBeam", (3.10, 0.18, 0.16), (0, -0.64, 2.58), oak, 0.015, bucket=static)
# No hood: the open trough and the top of the wheel are the read. A short
# feeder chute comes in from the bank behind the mill.
# 501: the 1.90 m feeder floor reached into the head beam (oak vs paddle)
# and its sides crossed the lips. Shortened, raised and narrowed: 1.60 m at
# y -1.22, z 2.70 floor / 2.78 lips, floor 0.40 wide with 1 cm lip gaps.
# 502: raised 100 mm (lips 2.88, floor 2.80) so the tilted near end clears
# the back beam (top 2.66) and the tally mount (Frame brass|paddle 0.24 m).
for side in (-1, 1):
    box("FeederLip%d" % side, (0.10, 1.60, 0.24), (side * 0.26, -1.22, 2.88), oak, 0.015,
        (-0.10, 0, 0), bucket=static)
box("FeederFloor", (0.40, 1.60, 0.08), (0, -1.22, 2.80), oak_light, 0.012,
    (-0.10, 0, 0), bucket=static)

# --- Lantern -------------------------------------------------------------------
# The lamp sits proud of the near post. Burying it inside the timber made the
# night render a white sliver instead of a mill lantern.
box("LanternBracket", (0.46, 0.10, 0.10), (1.93, 0.30, 2.08), iron, 0.012, bucket=static)
for side in (-1, 1):
    box("LanternCage%d" % side, (0.05, 0.05, 0.42), (2.12, 0.30 + side * 0.15, 1.92), brass, 0.006,
        bucket=static)
box("LanternGlass", (0.25, 0.25, 0.34), (2.12, 0.30, 1.92), lantern, 0.02, bucket=static)
cylinder("LanternCap", (2.12, 0.30, 2.14), 0.18, 0.08, iron, 8, bucket=static)
box("LanternBase", (0.22, 0.22, 0.06), (2.12, 0.30, 1.73), brass, 0.01, bucket=static)

# --- Moss and river wear -------------------------------------------------------
for patch in range(8):
    angle = patch * 2.1
    x = math.cos(angle) * (1.1 + (patch % 3) * 0.52)
    z = 0.10 + (patch % 2) * 0.10
    sphere("Moss%d" % patch, (x, 0.44 + math.sin(angle) * 0.35, z), (0.26, 0.18, 0.06), moss,
           bucket=static, segments=10, rings=6)
for side in (-1, 1):
    sphere("PostMoss%d" % side, (1.70 * side + 0.12, 0.06, 0.62), (0.13, 0.10, 0.24), moss,
           bucket=static, segments=10, rings=6)

# --- Rotor ---------------------------------------------------------------------
# Blender +Y becomes Godot -Z, so the axle runs along Godot Z and the child
# approaches the wheel face-on. +Z is up.
wheel_z = 1.38
wheel_y = 0.05
for side in (-1, 1):
    y = wheel_y + side * 0.21
    # The near shroud is deliberately smaller than the far one: the bucket
    # ends then show around it from the landing path instead of the wheel
    # reading as a spoked ship's wheel.
    # 501: the iron tire overlapped the oak rim radially (9.26 m roof row,
    # 13.53 mm coplanar). Tire inner radius now clears the rim outer by 4 mm.
    shroud = 0.86 if side < 0 else 1.04
    tire = 0.97 if side < 0 else 1.15
    torus("Rim%d" % side, (0, y, wheel_z), shroud, 0.072, oak, bucket=rotor_parts)
    torus("Tire%d" % side, (0, y, wheel_z), tire, 0.036, iron, bucket=rotor_parts)
    torus("InnerBand%d" % side, (0, y + side * 0.015, wheel_z), 0.64, 0.030, brass, bucket=rotor_parts)

# 466: tally dial ring proud of the near face, between the brass inner band
# and the oak near rim, with twelve bold ink marks (one per bucket) so the
# count reads from the landing path.
# 501: dial y -0.40 (was -0.34) clears the near rim face at -0.232.
dial_y = wheel_y - 0.40
torus("TallyDial", (0, dial_y, wheel_z), 0.735, 0.062, cream, bucket=rotor_parts)
for i in range(12):
    angle = math.tau * i / 12.0
    box("TallyMark%d" % i, (0.055, 0.048, 0.115),
        (math.sin(angle) * 0.735, dial_y - 0.045, wheel_z + math.cos(angle) * 0.735),
        ink, 0.008, (0, angle, 0), bucket=rotor_parts)

for i in range(12):
    angle = math.tau * i / 12.0
    box("Spoke%d" % i, (0.13, 0.14, 1.96), (0, wheel_y, wheel_z), oak, 0.015,
        (0, angle, 0), bucket=rotor_parts)
    # 502: pin was at radius 1.02, across the spoke end and the paddle inner
    # face (Rotor oak|iron and Rotor paddle|iron rows). Now a stud on the
    # paddle outer face: radius 1.185..1.225, 6.75 mm clear of the paddle.
    box("SpokePin%d" % i, (0.10, 0.16, 0.04), (math.sin(angle) * 1.205, wheel_y, wheel_z + math.cos(angle) * 1.205),
        iron, 0.006, (0, angle, 0), bucket=rotor_parts)

for i in range(12):
    angle = math.tau * i / 12.0
    x = math.sin(angle) * 1.12
    z = wheel_z + math.cos(angle) * 1.12
    # Tangential bucket board plus a radial divider: the pair gives the wheel
    # its mill-bucket read from the front, where one angle alone is edge-on.
    box("Paddle%d" % i, (0.50, 0.58, 0.12), (x, wheel_y, z), oak_light, 0.014,
        (0, angle, 0), bucket=rotor_parts)
    # 464: the divider's two faces sat on the paddle's faces at 0.01 mm
    # (3,219.79 cm2 across the 12 paddles). The divider is 4 mm thinner on each
    # face, hidden inside the paddle at the join.
    # 502: divider was 0.54 thick (y -0.22..0.32) and crossed the near iron
    # tire (y -0.196..-0.124, radial 0.934..1.006) and, before, the paddle
    # brackets. Now 0.32 thick (y -0.11..0.21), clear of both tires, radius
    # 0.75..1.05 through the rims (same oak node) and 1 cm short of the
    # paddle inner face 1.06. The iron brackets were removed: any bar from
    # rim to paddle crossed the near tire or the divider.
    box("PaddleDivider%d" % i, (0.10, 0.32, 0.30),
        (math.sin(angle) * 0.90, wheel_y, wheel_z + math.cos(angle) * 0.90), oak, 0.010,
        (0, angle, 0), bucket=rotor_parts)
    for side in (-1, 1):
        sphere("PaddleBolt%d_%d" % (i, side), (x + math.sin(angle + 1.2) * 0.18,
               wheel_y + side * 0.30, z + math.cos(angle + 1.2) * 0.18), (0.035, 0.035, 0.035), brass,
               bucket=rotor_parts, segments=8, rings=6)

cylinder("Hub", (0, wheel_y, wheel_z), 0.27, 0.74, iron, 20, (math.pi * 0.5, 0, 0), bucket=rotor_parts)
for side in (-1, 1):
    cylinder("HubCap%d" % side, (0, wheel_y + side * 0.39, wheel_z), 0.33, 0.08, brass, 20,
             (math.pi * 0.5, 0, 0), bucket=rotor_parts)
    sphere("HubBolt%d" % side, (0, wheel_y + side * 0.44, wheel_z), (0.11, 0.055, 0.11), brass,
           bucket=rotor_parts)

# --- Merge by material ---------------------------------------------------------
def join_groups(objects, prefix):
    groups = {}
    for obj in list(objects):
        key = obj.data.materials[0].name if obj.data.materials else "unmaterialed"
        groups.setdefault(key, []).append(obj)
    merged = []
    for key, objs in groups.items():
        bpy.ops.object.select_all(action="DESELECT")
        for obj in objs:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            bpy.ops.object.join()
        joined = objs[0]
        joined.name = prefix + key.replace(" ", "_")
        merged.append(joined)
    return merged


static_meshes = join_groups(static, "Frame_")
rotor_meshes = join_groups(rotor_parts, "Rotor_")

rotor = bpy.data.objects.new("WheelRotor", None)
bpy.context.scene.collection.objects.link(rotor)
rotor.location = (0, wheel_y, wheel_z)
bpy.context.view_layer.update()
for mesh in rotor_meshes:
    mesh.parent = rotor
    mesh.matrix_parent_inverse = rotor.matrix_world.inverted()

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    use_selection=True,
    export_apply=True,
    export_draco_mesh_compression_enable=False,
)
print("EXPORTED", OUT)
print("STATIC_MESHES", len(static_meshes))
print("ROTOR_MESHES", len(rotor_meshes))
print("MESHES", len(static_meshes) + len(rotor_meshes))
print("BYTES", os.path.getsize(OUT))
