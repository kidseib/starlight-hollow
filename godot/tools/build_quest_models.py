"""Build the small, hand-authored quest props used by Alpha 7.

Run with:
  env -u LD_LIBRARY_PATH PYTHONPATH=/usr/lib/python3/dist-packages \
    blender -b --python-use-system-env --factory-startup \
    --python godot/tools/build_quest_models.py

Blender 4.3 bundles Python 3.13 without NumPy. `--python-use-system-env` plus
the system dist-packages path lets its glTF exporter find NumPy; without it the
exporter fails or segfaults.
"""
import bpy
import math
import os

OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "models", "quest"))
os.makedirs(OUT, exist_ok=True)


def reset():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for block in (bpy.data.meshes, bpy.data.materials, bpy.data.curves):
        for item in list(block):
            if item.users == 0:
                block.remove(item)


def material(name, color, roughness=0.62, metallic=0.0, emission=None, strength=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if emission:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = strength
    return mat


def finish(obj, mat, smooth=False):
    obj.data.materials.append(mat)
    if smooth:
        for poly in obj.data.polygons:
            poly.use_smooth = True


def cube(name, loc, scale, mat, bevel=0.04):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel > 0:
        mod = obj.modifiers.new("soft_edges", "BEVEL")
        mod.width = bevel
        mod.segments = 3
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=mod.name)
    finish(obj, mat)
    return obj


def sphere(name, loc, scale, mat, segments=32, rings=16):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(obj, mat, smooth=True)
    return obj


def cylinder(name, loc, radius, depth, mat, vertices=24, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    finish(obj, mat, smooth=True)
    return obj


def torus(name, loc, major, minor, mat, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, major_segments=32, minor_segments=8, location=loc, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    finish(obj, mat, smooth=True)
    return obj


def export(name):
    bpy.ops.object.select_all(action="SELECT")
    path = os.path.join(OUT, name + ".glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_draco_mesh_compression_enable=False)
    print("EXPORTED", path)


def letterling():
    reset()
    cream = material("letterling_cream", (0.98, 0.83, 0.62), 0.72)
    blush = material("letterling_blush", (0.96, 0.55, 0.58), 0.75)
    dark = material("letterling_dark", (0.13, 0.10, 0.16), 0.45)
    white = material("letterling_white", (1.0, 0.98, 0.90), 0.5)
    leaf = material("letterling_leaf", (0.44, 0.74, 0.38), 0.65)
    gold = material("letterling_gold", (1.0, 0.72, 0.30), 0.35, 0.2, (1.0, 0.55, 0.12), 1.5)
    sphere("body", (0, 0.52, 0), (0.48, 0.54, 0.44), cream)
    sphere("belly", (0, 0.36, 0.26), (0.31, 0.32, 0.18), blush)
    for side in (-1, 1):
        sphere("eye_white_%d" % side, (0.17 * side, 0.66, 0.34), (0.12, 0.15, 0.075), white)
        sphere("pupil_%d" % side, (0.17 * side, 0.68, 0.405), (0.055, 0.075, 0.035), dark)
        sphere("cheek_%d" % side, (0.30 * side, 0.48, 0.29), (0.09, 0.055, 0.035), blush)
        sphere("foot_%d" % side, (0.18 * side, 0.07, 0.10), (0.14, 0.09, 0.12), cream)
        cylinder("antenna_%d" % side, (0.16 * side, 0.98, 0.10), 0.025, 0.32, leaf, 10, (0, math.radians(18 * side), 0))
        sphere("antenna_tip_%d" % side, (0.20 * side, 1.14, 0.10), (0.07, 0.07, 0.07), gold)
    cube("letter_tile", (0, 0.50, 0.44), (0.30, 0.30, 0.055), gold, 0.035)
    cube("tile_frame", (0, 0.50, 0.405), (0.35, 0.35, 0.045), dark, 0.04)
    cube("tile_frame_front", (0, 0.50, 0.44), (0.34, 0.34, 0.045), cream, 0.04)
    cube("tile_front", (0, 0.50, 0.47), (0.28, 0.28, 0.035), gold, 0.025)
    export("letterling")


def paddle():
    reset()
    wood = material("paddle_wood", (0.55, 0.31, 0.16), 0.78)
    dark = material("paddle_dark", (0.31, 0.17, 0.10), 0.7)
    brass = material("paddle_brass", (0.83, 0.61, 0.25), 0.32, 0.45)
    cube("blade", (0, 0.42, 0), (0.52, 0.82, 0.12), wood, 0.06)
    cube("blade_inset", (0, 0.42, 0.075), (0.34, 0.58, 0.035), dark, 0.03)
    cylinder("handle", (0, 1.10, 0), 0.09, 0.62, wood, 16)
    cylinder("band", (0, 0.78, 0), 0.12, 0.10, brass, 16)
    torus("grip_ring", (0, 1.36, 0), 0.10, 0.025, brass, (math.radians(90), 0, 0))
    export("wheel_paddle")


def rune_stone():
    reset()
    rock = material("rune_rock", (0.44, 0.43, 0.48), 0.92)
    moss = material("rune_moss", (0.34, 0.56, 0.30), 0.95)
    inset = material("rune_inset", (0.10, 0.12, 0.18), 0.55)
    glow = material("rune_glow", (0.35, 0.95, 0.95), 0.3, 0.0, (0.25, 0.95, 1.0), 3.0)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1.0, location=(0, 0.78, 0))
    obj = bpy.context.object
    obj.name = "stone"
    obj.scale = (0.66, 0.82, 0.46)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(obj, rock)
    cube("face", (0, 0.78, 0.40), (0.48, 0.62, 0.055), inset, 0.04)
    torus("rune_ring", (0, 0.80, 0.45), 0.22, 0.035, glow, (0, 0, 0))
    for i in range(3):
        angle = i * math.tau / 3.0
        sphere("rune_mote_%d" % i, (math.cos(angle) * 0.22, 0.80 + math.sin(angle) * 0.22, 0.47), (0.045, 0.045, 0.045), glow)
    sphere("moss_a", (-0.38, 0.18, 0.18), (0.22, 0.08, 0.18), moss)
    sphere("moss_b", (0.34, 0.24, -0.10), (0.18, 0.06, 0.14), moss)
    export("rune_stone")


def story_page():
    reset()
    paper = material("page_paper", (0.99, 0.92, 0.76), 0.85)
    cover = material("page_cover", (0.35, 0.22, 0.34), 0.72)
    gold = material("page_gold", (1.0, 0.74, 0.30), 0.35, 0.25, (1.0, 0.55, 0.12), 1.2)
    for side in (-1, 1):
        # 464: the two page halves shared top/bottom planes at 0.00 mm (19.17
        # cm2) and the two cover halves at 0.00 mm (298.83 cm2) where they meet
        # under the spine. The left half sits 2 mm lower; the overlap is hidden
        # by the spine box.
        dz = -0.002 if side < 0 else 0.0
        page = cube("page_%d" % side, (0.33 * side, 0.50, dz), (0.62, 0.78, 0.035), paper, 0.025)
        page.rotation_euler = (0, 0, math.radians(-8 * side))
        cover_obj = cube("cover_%d" % side, (0.33 * side, 0.48, -0.045 + dz), (0.68, 0.84, 0.035), cover, 0.035)
        cover_obj.rotation_euler = (0, 0, math.radians(-8 * side))
        for row in range(3):
            cube("line_%d_%d" % (side, row), (0.33 * side, 0.30 + row * 0.18, 0.03), (0.44, 0.018, 0.012), cover, 0.006)
    cube("spine", (0, 0.48, -0.02), (0.055, 0.86, 0.10), cover, 0.025)
    torus("gold_seal", (0.52, 0.78, 0.05), 0.10, 0.022, gold, (0, 0, 0))
    export("story_page")


def treasure_chest():
    reset()
    wood = material("chest_wood", (0.48, 0.26, 0.13), 0.75)
    dark = material("chest_dark", (0.28, 0.15, 0.09), 0.7)
    brass = material("chest_brass", (0.85, 0.62, 0.24), 0.30, 0.5)
    glow = material("chest_glow", (1.0, 0.78, 0.32), 0.3, 0.0, (1.0, 0.55, 0.12), 2.0)
    cube("body", (0, 0.42, 0), (0.92, 0.62, 0.60), wood, 0.055)
    cube("lid", (0, 0.78, 0), (0.98, 0.20, 0.66), dark, 0.08)
    cube("lid_top", (0, 0.90, 0), (0.82, 0.12, 0.52), wood, 0.05)
    for x in (-0.40, 0.40):
        cube("band_%s" % x, (x, 0.54, 0.31), (0.08, 0.72, 0.055), brass, 0.02)
    # 462: the lock back face sat on the body front face at 0.00 mm (196 cm2);
    # 6 mm proud of it keeps the brass plate off the wood plane.
    cube("lock", (0, 0.55, 0.346), (0.20, 0.20, 0.08), brass, 0.03)
    torus("lock_ring", (0, 0.55, 0.39), 0.075, 0.018, glow, (0, 0, 0))
    for x in (-0.34, 0.34):
        cube("foot_%s" % x, (x, 0.06, 0.0), (0.14, 0.12, 0.12), dark, 0.02)
    export("treasure_chest")


def cove_shell():
    reset()
    shell = material("shell_cream", (0.98, 0.83, 0.68), 0.48)
    rose = material("shell_rose", (0.92, 0.52, 0.55), 0.52)
    gold = material("shell_gold", (1.0, 0.74, 0.30), 0.30, 0.3, (1.0, 0.55, 0.12), 1.0)
    # A spiral shell built from stacked, offset rings so it reads from every side.
    for i in range(7):
        radius = 0.46 - i * 0.052
        ring = torus("shell_ring_%d" % i, (0.0, 0.20 + i * 0.075, -0.02 * i), radius, 0.055, shell if i % 2 == 0 else rose, (math.radians(78), 0, math.radians(i * 11)))
        ring.scale = (1.0, 1.0, 0.72)
    cylinder("shell_spine", (0, 0.22, -0.18), 0.10, 0.86, gold, 16, (math.radians(90), 0, 0))
    sphere("shell_pearl", (0, 0.20, 0.34), (0.12, 0.12, 0.12), gold)
    export("cove_shell")


letterling()
paddle()
rune_stone()
story_page()
treasure_chest()
cove_shell()
