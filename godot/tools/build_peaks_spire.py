"""Build the Alpha 11.3 Pattern Peaks spire as a hand-authored GLB.

The Peaks landmark was a light gazebo of columns, a cone roof and three hanging
chimes. This model keeps the same role and path footprint but makes it a real
wind-carved pattern tower: a slate plinth, a tapered stone shaft, copper memory
bands, three inset wind windows, the Sun/Star/Leaf medallions, two cloth banners
and a glass beacon under a copper cap. Static parts merge by material.

The spire has no rotor: its weather vane is part of the static silhouette. The
Fall wheel remains the only authored rotor in the landmark registry.

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe -b \
    --python godot/tools/build_peaks_spire.py
"""
import math
import os

import bpy

OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "models", "peaks-spire.glb"))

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


def cylinder(name, at, radius, depth, surface, vertices=8, rotation=(0, 0, 0), bucket=None, smooth=True, radius_top=None):
    if radius_top is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=at, rotation=rotation)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=radius_top, depth=depth, location=at, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    finish(obj, surface, smooth)
    if bucket is not None:
        bucket.append(obj)
    return obj


def torus(name, at, major, minor, surface, rotation=(0, 0, 0), bucket=None):
    bpy.ops.mesh.primitive_torus_add(
        major_radius=major,
        minor_radius=minor,
        major_segments=40,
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


stone = material("Peaks stone", (0.30, 0.29, 0.31), 0.94)
stone_warm = stone
slate = material("Spire slate", (0.20, 0.22, 0.28), 0.84)
slate_light = slate
dark = material("Window shadow", (0.045, 0.05, 0.065), 0.98)
copper = material("Aged copper", (0.24, 0.43, 0.37), 0.62, 0.42)
brass = material("Pattern brass", (0.72, 0.49, 0.15), 0.34, 0.72)
gold = material("Sun gold", (0.96, 0.65, 0.18), 0.38, 0.55, emission=(0.55, 0.30, 0.04), strength=0.18)
silver = material("Star silver", (0.68, 0.76, 0.88), 0.42, 0.50)
leaf_blue = material("Leaf blue", (0.24, 0.52, 0.66), 0.48, 0.25)
banner = material("Wind banner", (0.55, 0.19, 0.15), 0.90)
banner_alt = banner
lamp = material("Beacon glass", (0.95, 0.78, 0.36), 0.24, emission=(1.0, 0.58, 0.18), strength=1.4)
moss = material("Mountain moss", (0.20, 0.30, 0.16), 0.97)

static = []
vane_parts = []

# --- Plinth and footings -------------------------------------------------------
cylinder("Plinth", (0, 0, 0.23), 1.52, 0.46, stone, 8, bucket=static)
cylinder("PlinthStep", (0, 0, 0.49), 1.24, 0.14, stone_warm, 8, bucket=static)
cylinder("PlinthLip", (0, 0, 0.57), 1.31, 0.08, copper, 8, bucket=static)
for i in range(8):
    angle = math.tau * i / 8.0
    x = math.sin(angle) * 1.28
    y = math.cos(angle) * 1.28
    box("Foot%d" % i, (0.34, 0.46, 0.30), (x, y, 0.15), stone_warm, 0.035,
        (0, 0, -angle), bucket=static)

# --- Tapered shaft -------------------------------------------------------------
cylinder("ShaftLower", (0, 0, 1.78), 1.12, 2.40, slate, 8, bucket=static, radius_top=0.78)
cylinder("ShaftCollar", (0, 0, 2.98), 0.88, 0.18, brass, 8, bucket=static)
cylinder("ShaftUpper", (0, 0, 3.82), 0.76, 1.66, slate_light, 8, bucket=static, radius_top=0.46)
# Four shallow vertical ribs give the shaft an octagonal, carved read.
# 501: the four ribs sat on the +-x/+-y axes, so the -Y rib ran right behind
# the wind windows and medallions (its front and back planes matched the
# WindowSill front at 0.02 mm and the Star medallion at 4.77 mm). They now
# sit on the four diagonals, leaving the window face clear.
for i in range(4):
    angle = math.tau * (i + 0.5) / 4.0
    x = math.sin(angle) * 0.94
    y = math.cos(angle) * 0.94
    box("Rib%d" % i, (0.16, 0.20, 2.30), (x, y, 1.78), stone_warm, 0.025,
        (0, 0, -angle), bucket=static)
# Thin copper memory bands. Three is enough to read as a measure without making
# the tower look like a wedding cake.
for z, radius in ((0.94, 1.08), (1.54, 1.01), (2.44, 0.89)):
    torus("MemoryBand%d" % int(z * 100), (0, 0, z), radius, 0.030, copper, bucket=static)

# --- Wind windows and pattern medallions --------------------------------------
# Local +Z (Godot) is Blender -Y, so the windows face the arrival path.
for i, z in enumerate((1.72, 2.36, 3.12)):
    width = 0.31 + i * 0.025
    box("WindowRecess%d" % i, (width, 0.12, 0.56), (0, -0.92 + i * 0.05, z), dark, 0.018,
        bucket=static)
    box("WindowFrameL%d" % i, (0.055, 0.14, 0.68), (-width * 0.62, -0.96 + i * 0.05, z), brass, 0.008,
        bucket=static)
    box("WindowFrameR%d" % i, (0.055, 0.14, 0.68), (width * 0.62, -0.96 + i * 0.05, z), brass, 0.008,
        bucket=static)
    # 501: the sill front sat on the rib front plane at 0.02 mm; 3 cm forward.
    box("WindowSill%d" % i, (width + 0.18, 0.18, 0.07), (0, -0.98 + i * 0.05, z - 0.33), brass, 0.008,
        bucket=static)

# The three motifs the Peaks lessons use: Sun, Star, Leaf. Each is a shallow
# brass ring with a distinct solid core, readable from the path.
# 501: the Star and Leaf medallions sat almost flush with the dark window
# recess front (4.77 mm / 12.16 mm). They now stand 23 mm proud of it.
medallions = [
    ("Sun", 2.28, -0.995, gold, "disc"),
    ("Star", 2.75, -0.98, silver, "diamond"),
    ("Leaf", 3.22, -0.93, leaf_blue, "leaf"),
]
for name, z, y, surface, shape in medallions:
    ring = torus("Medallion%sRing" % name, (0, y, z), 0.235, 0.027, brass,
                 rotation=(math.pi * 0.5, 0, 0), bucket=static)
    if shape == "disc":
        cylinder("Medallion%sCore" % name, (0, y - 0.010, z), 0.145, 0.045, surface, 16,
                 (math.pi * 0.5, 0, 0), bucket=static)
        for spoke in range(8):
            angle = math.tau * spoke / 8.0
            # 501: the rays lay 0.5 mm behind the brass ring front; 20 mm forward.
            box("SunRay%d" % spoke, (0.035, 0.035, 0.14), (math.sin(angle) * 0.20, y - 0.03,
                z + math.cos(angle) * 0.20), surface, 0.006,
                (0, angle, 0), bucket=static)
    elif shape == "diamond":
        box("Medallion%sCore" % name, (0.20, 0.045, 0.20), (0, y - 0.010, z), surface, 0.018,
            (0, 0, math.pi * 0.25), bucket=static)
    else:
        box("Medallion%sCore" % name, (0.16, 0.045, 0.30), (0, y - 0.010, z), surface, 0.020,
            (0, 0, 0.22), bucket=static)
        box("Medallion%sTip" % name, (0.11, 0.045, 0.16), (0.105, y - 0.010, z + 0.14), surface, 0.014,
            (0, 0, -0.66), bucket=static)

# --- Banner arms and cloth -----------------------------------------------------
for side in (-1, 1):
    cylinder("BannerArm%d" % side, (side * 0.69, 0, 4.62), 0.045, 1.20, brass, 8,
             (0, math.pi * 0.5, 0), bucket=static)
    sphere("BannerFinial%d" % side, (side * 1.30, 0, 4.62), (0.07, 0.07, 0.07), brass, bucket=static)
    cloth = banner if side < 0 else banner_alt
    box("Banner%d" % side, (0.56, 0.045, 1.05), (side * 1.06, 0.0, 4.02), cloth, 0.012,
        (0, side * 0.12, 0), bucket=static)
    # A bright hem and a simple chevron keep the cloth from reading as a flag
    # texture stretched over a board.
    # 501: hem and mark were 4.74 mm from the cloth faces; 0.075 thick keeps
    # them 20 mm proud of the 0.045 cloth on both sides.
    box("BannerHem%d" % side, (0.58, 0.075, 0.08), (side * 1.06, 0.0, 3.49), gold, 0.008,
        bucket=static)
    box("BannerMark%d" % side, (0.25, 0.075, 0.07), (side * 1.06, 0.0, 3.96), gold, 0.008,
        (0, 0, side * 0.55), bucket=static)

# --- Lantern head -------------------------------------------------------------
cylinder("Deck", (0, 0, 4.78), 0.83, 0.20, stone_warm, 8, bucket=static)
cylinder("DeckLip", (0, 0, 4.89), 0.73, 0.07, copper, 8, bucket=static)
for i in range(8):
    angle = math.tau * i / 8.0
    x = math.sin(angle) * 0.61
    y = math.cos(angle) * 0.61
    box("LampPost%d" % i, (0.07, 0.07, 1.00), (x, y, 5.43), brass, 0.008,
        (0, 0, -angle), bucket=static)
    sphere("LampPostKnob%d" % i, (x, y, 5.94), (0.075, 0.075, 0.075), copper, bucket=static)
cylinder("LampGlass", (0, 0, 5.42), 0.50, 0.86, lamp, 8, bucket=static)

# Glass ribs: they catch the moonlight and stop the emissive core reading as a
# floating ball.
for i in range(4):
    angle = math.tau * i / 4.0
    box("LampRib%d" % i, (0.045, 0.045, 0.90), (math.sin(angle) * 0.51, math.cos(angle) * 0.51, 5.42),
        brass, 0.006, (0, 0, -angle), bucket=static)
cylinder("LampCap", (0, 0, 5.99), 0.70, 0.24, copper, 8, bucket=static, radius_top=0.30)
# A steep copper needle, not a lighthouse dome. The open glass belfry below the
# needle keeps the warm beacon; the long tapering roof gives the Peaks their
# own pointed silhouette against the sky.
cylinder("SpireNeedle", (0, 0, 7.00), 0.76, 1.86, copper, 8, bucket=static, radius_top=0.018)
torus("NeedleBand", (0, 0, 6.20), 0.64, 0.035, brass, bucket=static)
sphere("NeedleTip", (0, 0, 7.94), (0.055, 0.055, 0.055), gold, bucket=static)

# --- Weather vane -------------------------------------------------------------
# A fixed vane is the right read for a stone tower: it is part of the silhouette,
# not a spinning machine. The arrow points toward the arrival path.
cylinder("VaneRod", (0, 0, 8.08), 0.035, 0.58, brass, 8, bucket=vane_parts)
box("VaneArrow", (0.06, 0.72, 0.08), (0, -0.20, 8.36), brass, 0.012, bucket=vane_parts)
box("VaneArrowHead", (0.22, 0.18, 0.08), (0, -0.56, 8.36), brass, 0.012, bucket=vane_parts)
box("VaneArrowTail", (0.20, 0.12, 0.08), (0, 0.12, 8.36), brass, 0.012, bucket=vane_parts)
for side in (-1, 1):
    box("VaneCross%d" % side, (0.34, 0.045, 0.045), (side * 0.19, 0, 8.28), copper, 0.006,
        bucket=vane_parts)
box("VaneNorth", (0.13, 0.13, 0.045), (0, -0.36, 8.20), gold, 0.008, bucket=vane_parts)

# --- Weathering and small details ---------------------------------------------
for i in range(10):
    angle = i * 1.73
    radius = 0.55 + (i % 4) * 0.20
    x = math.sin(angle) * radius
    y = math.cos(angle) * radius
    z = 0.62 + (i % 5) * 0.34
    sphere("Moss%d" % i, (x, y, z), (0.13, 0.10, 0.10), moss, bucket=static, segments=8, rings=6)

# Hanging wind chimes under the deck, tied to the old landmark's voice.
for i, x in enumerate((-0.42, 0.0, 0.42)):
    cylinder("ChimeThread%d" % i, (x, -0.66, 4.60), 0.018, 0.42, dark, 5, bucket=static)
    cylinder("ChimeBell%d" % i, (x, -0.66, 4.34), 0.10 + i * 0.012, 0.26 + i * 0.03,
             gold if i != 1 else silver, 9, bucket=static)
    sphere("ChimeClapper%d" % i, (x, -0.66, 4.16), (0.045, 0.045, 0.045), copper, bucket=static,
           segments=8, rings=6)

# --- Merge static geometry by material ---------------------------------------
def merge_groups(objects, prefix):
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


merged = merge_groups(static, "Spire_")
# The vane is one multi-material mesh under one pivot, so it stays a single
# moving node while its brass, copper and gold surfaces keep their materials.
bpy.ops.object.select_all(action="DESELECT")
for part in vane_parts:
    part.select_set(True)
bpy.context.view_layer.objects.active = vane_parts[0]
if len(vane_parts) > 1:
    bpy.ops.object.join()
vane_mesh = vane_parts[0]
vane_mesh.name = "Vane_Spire"
vane = bpy.data.objects.new("SpireVane", None)
bpy.context.scene.collection.objects.link(vane)
vane_mesh.parent = vane
vane_mesh.matrix_parent_inverse = vane.matrix_world.inverted()
merged.append(vane_mesh)

for obj in merged:
    obj.data.calc_loop_triangles()
triangles = sum(len(obj.data.loop_triangles) for obj in merged)
vertices = sum(len(obj.data.vertices) for obj in merged)
print("TRIANGLES", triangles)
print("VERTICES", vertices)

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
print("MESH_INSTANCES", len(merged))
print("MESHES", len(merged))
print("BYTES", os.path.getsize(OUT))
