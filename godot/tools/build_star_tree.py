"""Build the Alpha 8 Star Tree as a rounded, hand-authored GLB.

Run with:
  env -u LD_LIBRARY_PATH PYTHONPATH=/usr/lib/python3/dist-packages \
    blender -b --factory-startup --python-use-system-env \
    --python godot/tools/build_star_tree.py

The tree is deliberately authored at roughly 15 m tall so the existing
MeadowWorld scale, collision, canopy lights and socket ring continue to work.
"""
import bpy
import math
import os
import random

OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "models", "star_tree_alpha8.glb"))
random.seed(8)


def reset():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for block in (bpy.data.meshes, bpy.data.materials):
        for item in list(block):
            if item.users == 0:
                block.remove(item)


def mat(name, color, roughness=0.9, emission=None, strength=0.0):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    bsdf = material.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = 0.0
    if emission:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = strength
    return material


def finish(obj, material, smooth=True):
    obj.data.materials.append(material)
    if smooth:
        for polygon in obj.data.polygons:
            polygon.use_smooth = True


def cylinder(name, loc, radius, depth, material, vertices=12, rotation=(0, 0, 0), radius_top=None):
    if radius_top is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc, rotation=rotation)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=radius_top, depth=depth, location=loc, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    finish(obj, material)
    return obj


def sphere(name, loc, scale, material, segments=16, rings=10):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(obj, material)
    return obj


def between(name, start, end, radius, material, vertices=8):
    from mathutils import Vector
    a, b = Vector(start), Vector(end)
    delta = b - a
    length = delta.length
    obj = cylinder(name, (a + b) * 0.5, radius, length, material, vertices)
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = delta.to_track_quat("Z", "Y")
    return obj


def build():
    reset()
    bark = mat("star_bark", (0.30, 0.18, 0.12), 0.96)
    bark_light = mat("star_bark_light", (0.46, 0.29, 0.18), 0.92)
    cut = mat("star_cut", (0.20, 0.13, 0.10), 0.9)
    leaf_dark = mat("star_leaf_dark", (0.18, 0.42, 0.27), 0.92)
    leaf_mid = mat("star_leaf_mid", (0.28, 0.57, 0.34), 0.92)
    leaf_light = mat("star_leaf_light", (0.47, 0.72, 0.43), 0.9)
    leaf_warm = mat("star_leaf_warm", (0.53, 0.70, 0.38), 0.9)
    gold = mat("star_lantern", (1.0, 0.58, 0.16), 0.45, (1.0, 0.38, 0.04), 0.18)
    eye = mat("star_eye", (0.10, 0.07, 0.08), 0.7)
    face = mat("star_face", (0.72, 0.84, 0.56), 0.9)

    # Root flare and trunk
    for i in range(7):
        angle = i * math.tau / 7.0
        between("root_%d" % i, (0, 0.10, 0), (math.cos(angle) * 2.3, 0.32, math.sin(angle) * 2.3), 0.30, bark, 8)
    cylinder("trunk", (0, 3.7, 0), 1.05, 7.4, bark, 14, radius_top=0.60)
    cylinder("trunk_band", (0, 1.1, 0), 1.18, 0.22, bark_light, 14)
    cylinder("trunk_band_2", (0, 2.0, 0), 1.08, 0.16, bark_light, 14)

    # Gentle carved face, readable from the meadow path.
    sphere("left_eye", (-0.30, 4.35, 0.92), (0.16, 0.24, 0.06), face, 12, 8)
    sphere("right_eye", (0.30, 4.35, 0.92), (0.16, 0.24, 0.06), face, 12, 8)
    sphere("left_pupil", (-0.30, 4.35, 0.985), (0.075, 0.12, 0.03), eye, 10, 6)
    sphere("right_pupil", (0.30, 4.35, 0.985), (0.075, 0.12, 0.03), eye, 10, 6)
    between("smile_left", (-0.30, 3.98, 1.0), (-0.08, 3.88, 1.04), 0.045, cut, 6)
    between("smile_right", (0.08, 3.88, 1.04), (0.30, 3.98, 1.0), 0.045, cut, 6)

    # Main limbs
    canopy_centers = [
        (0.0, 8.7, 0.0, 3.3), (-2.9, 8.2, 0.4, 2.4), (2.8, 8.3, -0.2, 2.5),
        (-1.8, 9.8, -1.5, 2.1), (1.9, 9.7, 1.4, 2.05), (0.2, 10.3, 1.5, 2.0),
        (-3.2, 7.0, -1.3, 1.8), (3.1, 7.3, 1.5, 1.75), (0.0, 7.2, -2.6, 2.0),
        (-1.4, 11.1, 0.2, 1.65), (1.6, 11.0, -0.4, 1.55), (3.8, 9.0, -1.2, 1.35),
        (-3.8, 9.1, 1.1, 1.32), (0.0, 6.2, 2.0, 2.0), (-2.2, 6.4, 2.2, 1.8),
        (2.3, 6.5, 2.1, 1.75), (-1.7, 6.0, 0.8, 1.65), (1.9, 6.1, 0.6, 1.6),
    ]
    for i, (x, y, z, _r) in enumerate(canopy_centers[1:]):
        between("limb_%d" % i, (0.0, 5.4, 0.0), (x * 0.68, y - 0.8, z * 0.68), 0.16, bark_light, 7)

    # Layered rounded canopy. Overlap hides every hard silhouette edge.
    materials = [leaf_dark, leaf_mid, leaf_light, leaf_warm]
    for i, (x, y, z, radius) in enumerate(canopy_centers):
        sphere("canopy_%d" % i, (x, y, z), (radius, radius * 0.78, radius), materials[i % len(materials)], 18, 10)
        for lobe in range(5):
            angle = random.random() * math.tau
            offset = radius * random.uniform(0.42, 0.72)
            sphere(
                "lobe_%d_%d" % (i, lobe),
                (x + math.cos(angle) * offset, y + random.uniform(-0.35, 0.55), z + math.sin(angle) * offset),
                (radius * random.uniform(0.42, 0.66), radius * random.uniform(0.32, 0.50), radius * random.uniform(0.42, 0.66)),
                materials[(i + lobe + 1) % len(materials)], 14, 8,
            )

    # Warm hanging lights give the tree a landmark read from across the meadow.
    for i in range(9):
        angle = math.tau * i / 9.0
        radius = random.uniform(2.1, 3.7)
        x, z = math.cos(angle) * radius, math.sin(angle) * radius
        top = random.uniform(7.0, 9.3)
        between("thread_%d" % i, (x, top, 4.0 + z), (x, top - 1.2, 4.0 + z), 0.018, cut, 5)
        sphere("light_%d" % i, (x, top - 1.3, 4.0 + z), (0.10, 0.13, 0.10), gold, 10, 6)

    # Normalize to the old Willow's ~3.3 m model height so MeadowWorld's
    # existing 4.6 scale, collision, sockets and hanging lights stay valid.
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.transform.resize(value=(0.3, 0.3, 0.3))
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bpy.ops.export_scene.gltf(
        filepath=OUT, export_format="GLB", use_selection=True,
        export_apply=True, export_draco_mesh_compression_enable=False,
    )
    print("EXPORTED", OUT)


build()
