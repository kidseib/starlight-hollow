"""Build the 11.15 Falls test-flight and Cove review-stand keepsakes.

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe --background --python \
      tools/blender/build_zone_keepsakes.py

The two GLBs are project-generated low-poly props. They share the existing
palette language: flat pastel colour, no textures, hand-readable silhouettes.
"""

import bpy
import math
import os


ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MODELS = os.path.join(ROOT, "godot", "assets", "models")


def clear():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for mesh in list(bpy.data.meshes):
        if mesh.users == 0:
            bpy.data.meshes.remove(mesh)
    for mat in list(bpy.data.materials):
        if mat.users == 0:
            bpy.data.materials.remove(mat)


def material(name, color, roughness=0.85, metallic=0.0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    node = mat.node_tree.nodes.get("Principled BSDF")
    node.inputs["Base Color"].default_value = (*color, 1.0)
    node.inputs["Roughness"].default_value = roughness
    node.inputs["Metallic"].default_value = metallic
    return mat


def assign(obj, mat):
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    for poly in obj.data.polygons:
        poly.use_smooth = False
    return obj


def place(at):
    # Authoring convention is (x, height, depth); Blender is (x, depth, height).
    return (at[0], at[2], at[1])


def box(name, size, at, mat, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = (size[0], size[1], size[2])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return assign(obj, mat)


def cylinder(name, radius, depth, at, mat, vertices=12, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    return assign(obj, mat)


def cone(name, radius1, radius2, depth, at, mat, vertices=10, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius1, radius2=radius2, depth=depth, location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    return assign(obj, mat)


def sphere(name, radius, at, mat, scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=radius, location=place(at))
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return assign(obj, mat)


def export(name):
    path = os.path.join(MODELS, name)
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_cameras=False,
        export_lights=False,
        export_materials="EXPORT",
    )
    print("WROTE", path, os.path.getsize(path))


def falls():
    wood = material("FlightWood", (0.45, 0.27, 0.17))
    dark = material("FlightDark", (0.25, 0.16, 0.13))
    brass = material("FlightBrass", (0.72, 0.53, 0.24), 0.55, 0.35)
    cream = material("FlightCream", (0.94, 0.86, 0.68))
    teal = material("FlightTeal", (0.29, 0.62, 0.64))
    rust = material("FlightRust", (0.64, 0.28, 0.20))
    glow = material("FlightGlow", (1.0, 0.74, 0.31), 0.4, 0.0)
    glow.node_tree.nodes["Principled BSDF"].inputs["Emission Color"].default_value = (1.0, 0.62, 0.18, 1)
    glow.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 0.8

    box("FlightDeck", (3.0, 1.7, 0.22), (0, 0.11, 0), dark)
    box("FlightDeckTop", (2.8, 1.5, 0.08), (0, 0.26, 0), wood)
    for side in (-1, 1):
        box("FlightPost%+d" % side, (0.18, 0.18, 2.75), (side * 1.12, 1.63, -0.56), wood)
        box("FlightBrace%+d" % side, (0.10, 0.10, 1.05), (side * 0.92, 1.58, -0.25), dark, rot=(math.radians(38), 0, 0))
        cylinder("FlightBolt%+d" % side, 0.055, 0.08, (side * 1.12, 2.82, -0.56), brass, 8, rot=(math.pi / 2, 0, 0))
    box("FlightBeam", (2.85, 0.20, 0.22), (0, 2.86, -0.56), wood)
    box("FlightSignBack", (1.62, 0.10, 0.48), (0, 2.42, -0.02), cream, rot=(math.radians(-6), 0, 0))
    for side in (-1, 1):
        cylinder("FlightRail%+d" % side, 0.035, 2.65, (side * 0.54, 1.20, 0.20), brass, 8, rot=(math.radians(90), 0, 0))
        cylinder("FlightRailLeg%+d" % side, 0.032, 0.38, (side * 0.54, 0.72, -0.35), brass, 8)
    # A low cradle under the rocket, not a wall in front of it.
    box("FlightCradle", (0.92, 0.46, 0.14), (0, 1.30, -0.38), brass)

    # The rocket is one joined mesh with its origin at the body, so the runtime
    # can lift one node without reparenting or exploding its parts. It hangs on
    # the camera side of the gantry so its porthole and fins stay readable.
    body = cylinder("RocketBody", 0.17, 0.78, (0, 1.78, -0.38), cream, 12)
    parts = [
        cone("RocketNose", 0.17, 0.015, 0.38, (0, 2.36, -0.38), rust, 12),
        cylinder("RocketBand", 0.185, 0.08, (0, 1.91, -0.38), brass, 12),
        cylinder("RocketPorthole", 0.055, 0.025, (0, 1.87, -0.56), teal, 10),
    ]
    for i in range(3):
        angle = i * math.tau / 3.0
        fin = box("RocketFin%d" % i, (0.04, 0.32, 0.30),
                  (math.sin(angle) * 0.17, 1.51, -0.38 + math.cos(angle) * 0.17), rust)
        fin.rotation_euler[1] = angle
        parts.append(fin)
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    bpy.context.view_layer.objects.active = body
    for obj in parts:
        obj.select_set(True)
    bpy.ops.object.join()
    body.name = "FlightRocket"
    body.rotation_euler[0] = math.radians(-8)

    # A windsock gives the prop a readable silhouette from the path.
    cylinder("WindsockPole", 0.035, 2.40, (1.34, 1.30, -0.18), dark, 7)
    sock = cone("Windsock", 0.18, 0.06, 0.62, (1.34, 2.36, 0.12), rust, 10, rot=(math.radians(90), 0, 0))
    sock.name = "FlightWindsock"
    box("WindsockRing", (0.04, 0.30, 0.30), (1.34, 2.36, -0.18), brass)

    # Loose working clutter sells the inventor's yard without adding collision.
    for i in range(3):
        cylinder("FlightCrate%d" % i, 0.22, 0.24, (-1.35 + i * 0.36, 0.15, 0.67), wood, 8,
                 rot=(0, 0, math.radians(8 * i)))
    cylinder("FlightBucket", 0.18, 0.32, (1.28, 0.18, 0.54), teal, 10)
    sphere("FlightSpark", 0.06, (0.85, 2.15, 0.38), glow)

    export("falls-test-flight.glb")


def cove():
    wood = material("ReviewWood", (0.37, 0.24, 0.17))
    wood_light = material("ReviewWoodLight", (0.55, 0.37, 0.24))
    cream = material("ReviewCream", (0.95, 0.88, 0.72))
    coral = material("ReviewCoral", (0.79, 0.36, 0.31))
    navy = material("ReviewNavy", (0.16, 0.24, 0.36))
    brass = material("ReviewBrass", (0.78, 0.59, 0.27), 0.45, 0.45)
    teal = material("ReviewTeal", (0.29, 0.57, 0.56))
    glow = material("ReviewGlow", (1.0, 0.79, 0.39), 0.4)
    glow.node_tree.nodes["Principled BSDF"].inputs["Emission Color"].default_value = (1.0, 0.64, 0.22, 1)
    glow.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 0.7

    cylinder("ReviewBase", 1.70, 0.26, (0, 0.13, 0), navy, 16)
    cylinder("ReviewDais", 1.45, 0.18, (0, 0.35, 0), wood_light, 16)
    box("ReviewDesk", (2.1, 0.85, 1.05), (0, 0.92, 0.36), wood)
    box("ReviewDeskTop", (2.28, 1.10, 0.10), (0, 1.49, 0.38), cream, rot=(math.radians(-8), 0, 0))
    for side in (-1, 1):
        box("ReviewPost%+d" % side, (0.16, 0.16, 2.55), (side * 1.20, 1.62, -0.48), wood)
        cylinder("ReviewBolt%+d" % side, 0.055, 0.08, (side * 1.20, 2.93, -0.48), brass, 8, rot=(math.pi / 2, 0, 0))
        cylinder("ReviewStanchion%+d" % side, 0.035, 0.92, (side * 1.48, 0.47, 0.92), brass, 8)
        sphere("ReviewFinial%+d" % side, 0.075, (side * 1.48, 0.95, 0.92), brass)
    box("ReviewBeam", (3.0, 0.20, 0.22), (0, 2.95, -0.48), wood)
    # Striped awning, alternating panels so it reads as a harbour booth.
    for i in range(5):
        x = -1.20 + i * 0.60
        box("ReviewAwning%d" % i, (0.58, 1.20, 0.09), (x, 2.76, 0.04), coral if i % 2 == 0 else cream,
            rot=(math.radians(-13), 0, 0))
    # The preserved shell is the reason the stand exists.
    sphere("ReviewShell", 0.46, (-0.54, 1.80, 0.25), coral, scale=(1.25, 0.65, 0.95))
    for i in range(5):
        angle = -1.1 + i * 0.55
        box("ReviewShellRidge%d" % i, (0.045, 0.44, 0.36), (-0.54 + math.sin(angle) * 0.30, 1.90, 0.25 + math.cos(angle) * 0.22),
            cream, rot=(0, angle, 0))
    cylinder("ReviewShellBase", 0.42, 0.11, (-0.54, 1.54, 0.25), brass, 12)

    # The verdict bell is one joined mesh. Its origin is the cord's top, so the
    # runtime swings the whole bell around the beam instead of around a corner.
    bell_top = cylinder("ReviewBellCord", 0.012, 0.30, (0.72, 2.78, 0.12), brass, 6)
    bell_parts = [
        cone("ReviewBell", 0.27, 0.10, 0.40, (0.72, 2.46, 0.12), brass, 14),
        sphere("ReviewBellClapper", 0.07, (0.72, 2.23, 0.12), navy),
    ]
    bpy.ops.object.select_all(action="DESELECT")
    bell_top.select_set(True)
    bpy.context.view_layer.objects.active = bell_top
    for obj in bell_parts:
        obj.select_set(True)
    bpy.ops.object.join()
    bell_top.name = "ReviewBellPivot"

    cylinder("ReviewFlagPole", 0.028, 2.65, (1.52, 1.35, -0.30), brass, 7)
    box("ReviewFlag", (0.04, 0.58, 0.36), (1.52, 2.35, 0.03), coral)
    box("ReviewFlagStripe", (0.045, 0.58, 0.09), (1.52, 2.35, 0.03), cream)
    box("ReviewSignBack", (1.28, 0.09, 0.44), (1.44, 1.75, 0.12), cream)
    for side in (-1, 1):
        box("ReviewRope%+d" % side, (0.035, 0.035, 0.86), (side * 1.48, 0.74, 0.92), navy,
            rot=(math.radians(8), 0, 0))
    sphere("ReviewLight", 0.065, (0.72, 2.33, 0.35), glow)
    cylinder("ReviewBucket", 0.20, 0.28, (-1.35, 0.18, 0.85), teal, 10)
    sphere("ReviewPearl", 0.09, (-1.35, 0.37, 0.85), cream)

    export("cove-review-stand.glb")


clear()
falls()
clear()
cove()
print("DONE")
