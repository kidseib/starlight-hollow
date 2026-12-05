"""Build the Alpha 11.3 Grove Storybook landmark as a hand-authored GLB.

The Grove's open book was a stack of flat boxes. This model keeps the same
local footprint (about 4.4 x 2.8 x 1.9 m before the landmark's 1.35 scale) but
gives it a real book: beveled leather boards, a rounded spine with raised gold
bands, a fanned page block, page-edge grooves, printed lines, gold corner caps
and a ribbon. Two loose leaves are named PageLeft/PageRight so the runtime can
flutter them without an imported animation.

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe -b \
    --python godot/tools/build_grove_storybook.py
"""
import os

import bpy

OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "models", "grove-storybook.glb"))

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


def box(name, size, at, surface, bevel=0.0, rotation=(0, 0, 0), smooth=False):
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
    return obj


def cylinder(name, at, radius, depth, surface, vertices=16, rotation=(0, 0, 0), radius_top=None, smooth=True):
    if radius_top is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=at, rotation=rotation)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=radius_top, depth=depth, location=at, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    finish(obj, surface, smooth)
    return obj


def sphere(name, at, scale, surface, segments=20, rings=12):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, location=at)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(obj, surface, True)
    return obj


leather = material("Grove leather", (0.055, 0.16, 0.11), 0.74)
leather_edge = material("Worn leather edge", (0.10, 0.24, 0.16), 0.66)
gold = material("Storybook gold", (0.78, 0.49, 0.12), 0.38, 0.55)
paper = material("Warm page", (0.82, 0.70, 0.49), 0.92, emission=(0.42, 0.31, 0.18), strength=0.10)
page_edge = material("Page edge", (0.66, 0.53, 0.34), 0.95)
ink = material("Faded ink", (0.30, 0.22, 0.16), 0.98)
ribbon = material("Ribbon red", (0.55, 0.13, 0.14), 0.80)
shell = material("Shell inlay", (0.88, 0.80, 0.62), 0.55)

# Book sits on the existing stone platform at local y=0.5.
for side in (-1, 1):
    angle = 0.075 * side
    box("Cover%d" % side, (2.44, 0.18, 2.90), (1.12 * side, 0.12, 1.86), leather, 0.06, (0, 0, angle))
    box("CoverInset%d" % side, (2.16, 0.09, 2.60), (1.12 * side, 0.21, 1.86), leather_edge, 0.03, (0, 0, angle))
    box("Pages%d" % side, (2.06, 0.20, 2.62), (1.08 * side, -0.02, 1.88), paper, 0.018, (0, 0, angle))
    # Page-edge grooves give the block its stacked-paper read from the side.
    for row in range(9):
        z = 0.72 + row * 0.265
        box("Edge%d_%d" % (side, row), (2.02, 0.018, 0.022), (1.08 * side, -0.125, z), page_edge, 0.004, (0, 0, angle))
    # Printed lines face the child; they stop short of the fore-edge.
    for row in range(4):
        z = 1.20 + row * 0.40
        box("Ink%d_%d" % (side, row), (1.46, 0.014, 0.030), (1.08 * side, -0.133, z), ink, 0.004, (0, 0, angle))
    # Gold caps sit on the board corners, not on the page face: small, flat
    # and mostly edge-on so they read as protection rather than baubles.
    for z in (0.49, 3.23):
        sphere("Cap%d_%d" % (side, int(z * 10)), (2.26 * side, 0.05, z), (0.10, 0.045, 0.10), gold, 14, 8)

# Rounded spine with raised bands and a gold title plaque.
cylinder("Spine", (0, 0.285, 1.86), 0.185, 2.66, leather, 18)
for z in (0.66, 1.25, 1.86, 2.47, 3.05):
    cylinder("Band%d" % int(z * 100), (0, 0.285, z), 0.198, 0.050, gold, 18)
# The spine plaque lived behind the page block and never showed from the
# front; the raised bands are the part that reads.

# Ribbon bookmark falls from between the pages and ends in a small bead.
# Sit the ribbon well proud of the loose leaf; the first pass had both at
# y=-0.15 and the strip shattered into red slivers in the render.
box("Ribbon", (0.20, 0.022, 1.30), (0.40, -0.215, 1.50), ribbon, 0.006, (0, 0.08, 0))
box("RibbonTail", (0.20, 0.022, 0.42), (0.43, -0.225, 0.72), ribbon, 0.006, (0, -0.15, 0))
sphere("RibbonBead", (0.46, -0.23, 0.47), (0.065, 0.045, 0.065), gold, 14, 8)

# Two loose leaves, named for the runtime flutter. They sit just proud of the
# page block so a small rotation reads as a page turning.
box("PageLeft", (1.92, 0.014, 2.36), (-1.04, -0.150, 1.98), paper, 0.004, (0, 0, 0.09))
box("PageRight", (1.92, 0.014, 2.36), (1.04, -0.150, 1.98), paper, 0.004, (0, 0, -0.09))

# Merge the static pieces by material. The book was 53 objects and therefore
# up to 53 candidate draw calls; the two loose leaves stay separate so the
# runtime flutter still has nodes to move. This is one mesh per material.
def join_static():
    keep = {"PageLeft", "PageRight"}
    groups = {}
    for obj in list(bpy.context.scene.objects):
        if obj.type != "MESH" or obj.name in keep:
            continue
        key = obj.data.materials[0].name if obj.data.materials else "unmaterialed"
        groups.setdefault(key, []).append(obj)
    for key, objs in groups.items():
        bpy.ops.object.select_all(action="DESELECT")
        for obj in objs:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            bpy.ops.object.join()
        objs[0].name = "Storybook_" + key.replace(" ", "_")


join_static()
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
print("OBJECTS", len(bpy.context.selected_objects))
