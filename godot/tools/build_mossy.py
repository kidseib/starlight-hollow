"""Build the Alpha 8 Mossy Puff character GLB.

Run with:
  env -u LD_LIBRARY_PATH PYTHONPATH=/usr/lib/python3/dist-packages \
    blender -b --factory-startup --python-use-system-env \
    --python godot/tools/build_mossy.py
"""
import bpy
import math
import os
import random

OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "models", "mossy_alpha8.glb"))
random.seed(81)


def reset():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for block in (bpy.data.meshes, bpy.data.materials):
        for item in list(block):
            if item.users == 0:
                block.remove(item)


def mat(name, color, roughness=0.9):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    bsdf = material.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = 0.0
    return material


def finish(obj, material, smooth=True):
    obj.data.materials.append(material)
    if smooth:
        for poly in obj.data.polygons:
            poly.use_smooth = True


def sphere(name, loc, scale, material, segments=20, rings=12):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(obj, material)
    return obj


def cone(name, loc, radius, depth, material, rotation=(0, 0, 0), vertices=10):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=0.0, depth=depth, location=loc, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    finish(obj, material)
    return obj


def build():
    reset()
    cream = mat("mossy_cream", (0.93, 0.86, 0.68), 0.94)
    warm = mat("mossy_warm", (0.99, 0.90, 0.70), 0.92)
    moss = mat("mossy_moss", (0.33, 0.56, 0.28), 0.96)
    moss_light = mat("mossy_moss_light", (0.48, 0.67, 0.32), 0.94)
    dark = mat("mossy_dark", (0.12, 0.09, 0.09), 0.55)
    white = mat("mossy_white", (1.0, 0.98, 0.89), 0.5)
    blush = mat("mossy_blush", (0.95, 0.57, 0.55), 0.85)

    # Soft pear body and lighter belly.
    sphere("body", (0, 0.57, 0), (0.52, 0.57, 0.47), cream)
    sphere("belly", (0, 0.45, 0.30), (0.32, 0.35, 0.18), warm)
    # Rounded fur tufts, deliberately overlapping so the silhouette reads soft.
    for i in range(14):
        angle = math.tau * i / 14.0
        radius = 0.47
        y = 0.35 + (i % 4) * 0.12
        sphere(
            "tuft_%d" % i,
            (math.cos(angle) * radius, y, math.sin(angle) * radius * 0.8),
            (0.16, 0.13, 0.15), cream if i % 3 else warm, 12, 8,
        )
    # Moss cap and sprout.
    sphere("moss_cap", (0, 0.96, -0.01), (0.34, 0.15, 0.30), moss, 18, 8)
    for i in range(4):
        angle = math.tau * i / 4.0 + 0.2
        cone("moss_leaf_%d" % i, (math.cos(angle) * 0.20, 1.06 + (i % 2) * 0.05, math.sin(angle) * 0.18), 0.09, 0.28, moss_light, (0.35, angle, 0.0), 7)
    # Face.
    sphere("eye_left", (-0.17, 0.67, 0.41), (0.15, 0.18, 0.07), white, 16, 10)
    sphere("eye_right", (0.17, 0.67, 0.41), (0.15, 0.18, 0.07), white, 16, 10)
    sphere("pupil_left", (-0.17, 0.67, 0.47), (0.075, 0.105, 0.035), dark, 12, 8)
    sphere("pupil_right", (0.17, 0.67, 0.47), (0.075, 0.105, 0.035), dark, 12, 8)
    sphere("glint_left", (-0.145, 0.705, 0.50), (0.025, 0.030, 0.012), white, 8, 6)
    sphere("glint_right", (0.195, 0.705, 0.50), (0.025, 0.030, 0.012), white, 8, 6)
    sphere("cheek_left", (-0.31, 0.52, 0.35), (0.09, 0.05, 0.04), blush, 12, 8)
    sphere("cheek_right", (0.31, 0.52, 0.35), (0.09, 0.05, 0.04), blush, 12, 8)
    sphere("nose", (0, 0.57, 0.47), (0.045, 0.035, 0.025), dark, 10, 8)
    # Small feet and a curling tail.
    sphere("foot_left", (-0.20, 0.09, 0.11), (0.19, 0.10, 0.16), warm, 14, 8)
    sphere("foot_right", (0.20, 0.09, 0.11), (0.19, 0.10, 0.16), warm, 14, 8)
    sphere("tail", (0.45, 0.43, -0.12), (0.20, 0.16, 0.16), cream, 14, 8)
    sphere("tail_tip", (0.58, 0.55, -0.18), (0.12, 0.11, 0.11), warm, 12, 8)

    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=OUT, export_format="GLB", use_selection=True,
        export_apply=True, export_draco_mesh_compression_enable=False,
    )
    print("EXPORTED", OUT)


build()
