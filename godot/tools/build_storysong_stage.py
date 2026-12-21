"""Build the Alpha 11.3 Storysong Glade stage as a hand-authored GLB.

The Words landmark was a procedural box with two flat curtains. This model
keeps the same footprint and ray target but makes it a small puppet theatre:
an oak deck and proscenium, deep velvet curtains and swags, a painted
sun/moon/leaf triptych, brass footlights, side steps and a wind pennant.
Static geometry merges by material; StagePennant stays separate so the
landmark art can animate it through the shared wind tick.

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe -b \
    --python godot/tools/build_storysong_stage.py
"""
import math
import os

import bpy

OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "models", "storysong-stage.glb"))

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


def box(name, size, at, surface, bevel=0.0, rotation=(0, 0, 0), bucket=None):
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
    finish(obj, surface)
    if bucket is not None:
        bucket.append(obj)
    return obj


def cylinder(name, at, radius, depth, surface, vertices=12, rotation=(0, 0, 0), bucket=None, smooth=True, radius_top=None):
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


stone = material("Stage stone", (0.47, 0.42, 0.34), 0.95)
oak = material("Stage oak", (0.47, 0.27, 0.13), 0.82)
oak_light = material("Stage oak light", (0.62, 0.39, 0.19), 0.80)
velvet = material("Story velvet", (0.43, 0.07, 0.09), 0.94)
velvet_dark = material("Story velvet shadow", (0.055, 0.065, 0.14), 0.96)
cream = material("Story cream", (0.88, 0.76, 0.55), 0.88)
gold = material("Story gold", (0.86, 0.61, 0.20), 0.36, 0.48, emission=(0.35, 0.19, 0.03), strength=0.12)
silver = material("Story silver", (0.65, 0.72, 0.78), 0.42, 0.35)
teal = material("Story leaf", (0.16, 0.44, 0.38), 0.62)
glow = material("Footlight", (0.98, 0.80, 0.42), 0.22, emission=(1.0, 0.58, 0.16), strength=1.6)
dark = material("Stage shadow", (0.045, 0.05, 0.06), 0.98)

static = []

# --- Plinth and deck ---------------------------------------------------------
cylinder("Plinth", (0, 0, 0.23), 1.62, 0.46, stone, 10, bucket=static)
box("StagePlinth", (4.8, 3.2, 0.46), (0, 0, 0.25), stone, 0.045, bucket=static)
box("StageDeck", (4.8, 3.0, 0.18), (0, 0, 0.58), oak, 0.035, bucket=static)
for i in range(5):
    box("DeckBoard%d" % i, (0.84, 2.9, 0.035), (-1.9 + i * 0.95, 0, 0.69), oak_light, 0.01, bucket=static)
for side in (-1, 1):
    box("Step%d" % int(side), (1.65, 0.52, 0.18), (side * 2.35, -1.72, 0.28), oak_light, 0.025,
        (0, 0, side * 0.10), bucket=static)

# --- Proscenium --------------------------------------------------------------
# Local +Z is the audience side (Blender -Y). The back wall and curtains sit
# behind the existing ray target at local z -0.68.
box("BackWall", (4.25, 0.24, 2.90), (0, 1.36, 2.02), velvet_dark, 0.025, bucket=static)
for side in (-1, 1):
    cylinder("Post%d" % int(side), (side * 2.15, 0.95, 2.10), 0.24, 3.72, oak, 10, bucket=static)
    box("PostFoot%d" % int(side), (0.62, 0.62, 0.28), (side * 2.15, 0.95, 0.34), stone, 0.035, bucket=static)
    # 464: the cap top and the TopBeam top shared z 4.11 at 0.00 mm (4,232 cm2
    # across the oak/gold pair). The cap now stands 6 mm proud of the beam top.
    # 501: the cap (z 3.896..4.116) sank 64 mm into the post top (z 3.96), so
    # its bottom face crossed the post cylinder side in a ring at each top
    # corner. The cap now sits on the post top: 150 mm tall, bottom 3.961
    # (1 mm above the post top 3.960), top 4.111 (1 mm above the beam top).
    box("PostCap%d" % int(side), (0.48, 0.48, 0.150), (side * 2.15, 0.95, 4.036), gold, 0.025, bucket=static)
# 501: the 4.86 m beam ran through both 0.48 m caps (cap inner face x 1.91),
# so the beam top plane at 4.110 crossed the cap sides and sat 8.04 mm from
# the cap tops. It now ends 30 mm short of the cap inner faces: x -1.88..1.88
# (the 491/458 guard fails on any coplanar overlap within 0.5 mm, facing or not).
box("TopBeam", (3.76, 0.34, 0.34), (0, 0.95, 3.94), oak, 0.035, bucket=static)
# 496: the gold roof trim sat at z 4.12 (4.07..4.17) with the oak top beam's top
# at 4.11, so the trim's lower 40 mm was buried in the beam and the two boxes
# crossed along a 3.86 m line on the beam's front face (and under both post
# caps): a shimmer line along the whole top of the stage. The trim now rests
# clear of the beam and of the two gold post caps (cap tops at 4.116): the
# trim now sits at bottom 4.120, top 4.220, a 10 mm shadow reveal above the
# beam and 4 mm above the caps. Touching or sinking either one by a millimetre
# would put the trim back through the oak.
box("TopTrim", (4.92, 0.20, 0.10), (0, 0.80, 4.170), gold, 0.012, bucket=static)

# --- Curtains and valance ----------------------------------------------------
for side, name in ((-1, "CurtainL"), (1, "CurtainR")):
    box(name, (1.18, 0.20, 2.78), (side * 1.70, 0.82, 2.18), velvet, 0.055,
        (0, 0.10 * side, 0), bucket=static)
    for fold in (-1, 0, 1):
        box("%sFold%d" % (name, fold + 1), (0.22, 0.08, 2.68),
            (side * 1.70 + fold * 0.34, 0.71, 2.18), velvet_dark, 0.02, bucket=static)
# 501: the valance (z 3.33..3.87) overlapped the beam (bottom z 3.77) by
# 100 mm, so the beam's bottom plane cut the valance face. Its top now meets
# the beam underside: z 3.33..3.77 (center 3.55, height 0.44). The bottom
# edge stays at 3.33, 50 mm clear of the gold ArchTop (top 3.28).
box("Valance", (4.10, 0.18, 0.44), (0, 0.82, 3.55), velvet, 0.045, bucket=static)
# The valance is deliberately clean: earlier hanging swags filled the
# opening and read as balloons in front of the painted triptych.
# A shallow inner arch frames the stage opening without hiding the ray target.
for side in (-1, 1):
    box("Arch%d" % int(side), (0.16, 0.22, 2.52), (side * 1.03, 0.67, 1.98), gold, 0.02,
        (0, 0, side * 0.03), bucket=static)
box("ArchTop", (2.22, 0.22, 0.16), (0, 0.67, 3.20), gold, 0.02, bucket=static)

# --- Painted sun / moon / leaf triptych --------------------------------------
sphere("Sun", (-0.76, 1.02, 2.55), (0.36, 0.10, 0.36), gold, bucket=static)
sphere("Moon", (0.0, 1.02, 2.55), (0.38, 0.10, 0.38), silver, bucket=static)
sphere("Leaf", (0.76, 1.02, 2.55), (0.30, 0.10, 0.42), teal, bucket=static)
for i in range(8):
    angle = math.tau * i / 8.0
    box("SunRay%d" % i, (0.055, 0.06, 0.26), (-0.76 + math.sin(angle) * 0.45, 1.00, 2.55 + math.cos(angle) * 0.45),
        gold, 0.008, (0, 0, -angle), bucket=static)
for i in range(3):
    box("LeafVein%d" % i, (0.040, 0.06, 0.32), (0.76 + (i - 1) * 0.11, 0.98, 2.55), cream, 0.006,
        (0, 0, (i - 1) * 0.35), bucket=static)

# --- Footlights and stage furniture -----------------------------------------
for i in range(5):
    x = -1.72 + i * 0.86
    cylinder("FootPost%d" % i, (x, -1.32, 0.80), 0.055, 0.20, gold, 8, bucket=static)
    sphere("FootGlow%d" % i, (x, -1.32, 0.94), (0.15, 0.15, 0.15), glow, bucket=static)
    sphere("FootHalo%d" % i, (x, -1.34, 0.94), (0.22, 0.06, 0.22), glow, bucket=static)
# A low narrator's stool and a script on it, visible from the path.
cylinder("Stool", (1.35, -0.55, 1.02), 0.34, 0.12, oak_light, 10, bucket=static)
box("StoolLeg", (0.14, 0.14, 0.52), (1.35, -0.55, 0.80), oak, 0.015, bucket=static)
box("Script", (0.46, 0.33, 0.06), (1.30, -0.56, 1.10), cream, 0.012,
    (0, 0, 0.20), bucket=static)

# --- Wind pennant ------------------------------------------------------------
bpy.ops.object.empty_add(location=(2.15, 0.95, 4.22))
pennant = bpy.context.object
pennant.name = "StagePennant"
box("PennantPole", (0.055, 0.055, 0.92), (2.15, 0.95, 4.68), gold, 0.006, bucket=static)
flag = box("PennantFlag", (0.72, 0.06, 0.44), (2.62, 0.95, 4.78), velvet, 0.012, bucket=None)
# Move the flag's object origin to the pole so the runtime wind tick swings it.
flag.parent = pennant
bpy.context.view_layer.objects.active = flag
flag.select_set(True)
bpy.ops.object.transform_apply(location=True, rotation=False, scale=False)
flag.location = (0.47, 0.0, 0.56)
# The flag must be exported, but not merged into the static buckets.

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


merged = merge_groups(static, "Stage_")
for obj in merged:
    obj.data.calc_loop_triangles()
triangles = sum(len(obj.data.loop_triangles) for obj in merged)
vertices = sum(len(obj.data.vertices) for obj in merged)
print("TRIANGLES", triangles)
print("VERTICES", vertices)
print("MESH_INSTANCES", len(merged) + 1)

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
print("BYTES", os.path.getsize(OUT))
