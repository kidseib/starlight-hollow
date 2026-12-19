"""Build the W-09 moon observatory and island arch.

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe --background --python \
      tools/blender/build_w09_setpieces.py

Both are project-generated, flat-colour low-poly set pieces. Each is joined to
one multi-material mesh so the runtime pays a handful of draw calls, not one per
post and block. The moon face is authored here; its seven orbiters, light and
the portal swirl remain code-owned so the existing wonder and travel seams keep
working.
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


def material(name, color, roughness=0.82, metallic=0.0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    node = mat.node_tree.nodes.get("Principled BSDF")
    node.inputs["Base Color"].default_value = (*color, 1.0)
    node.inputs["Roughness"].default_value = roughness
    node.inputs["Metallic"].default_value = metallic
    return mat


def glow_material(name, color, strength=1.1):
    mat = material(name, color, 0.35)
    node = mat.node_tree.nodes.get("Principled BSDF")
    node.inputs["Emission Color"].default_value = (*color, 1.0)
    node.inputs["Emission Strength"].default_value = strength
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


def torus(name, major, minor, at, mat, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(
        major_segments=24,
        minor_segments=6,
        major_radius=major,
        minor_radius=minor,
        location=place(at),
        rotation=rot,
    )
    obj = bpy.context.object
    obj.name = name
    return assign(obj, mat)


def join_all(name):
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.object.join()
    joined = bpy.context.object
    joined.name = name
    return joined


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


def moon():
    stone = material("MoonStone", (0.63, 0.68, 0.67))
    stone_dark = material("MoonStoneDark", (0.32, 0.39, 0.43))
    cream = material("MoonCream", (0.91, 0.88, 0.77))
    copper = material("MoonCopper", (0.67, 0.44, 0.24), 0.5, 0.4)
    night = material("MoonNight", (0.16, 0.23, 0.35))
    lantern = glow_material("MoonLantern", (1.0, 0.76, 0.38), 1.2)
    moon_face = glow_material("MoonFace", (1.0, 0.67, 0.32), 0.35)

    # A stepped plinth and a low seat ring; the child can read the scale from
    # the trail without a floating disc.
    cylinder("MoonStep0", 1.9, 0.24, (0, 0.12, 0), stone_dark, 20)
    cylinder("MoonStep1", 1.65, 0.20, (0, 0.32, 0), stone, 20)
    cylinder("MoonStep2", 1.38, 0.18, (0, 0.49, 0), cream, 20)
    for i in range(8):
        angle = math.tau * i / 8.0
        box("MoonPlinthMark%d" % i, (0.22, 0.08, 0.12),
            (math.cos(angle) * 1.55, 0.38, math.sin(angle) * 1.55), copper,
            rot=(0, 0, angle))

    # A full stone ring is the observatory frame. The face is authored here too;
    # the seven wanderers and warm light stay code-owned so wonder and hour
    # behaviour keep working.
    for i in range(18):
        angle = math.tau * i / 18.0
        block = box("MoonRing%d" % i, (0.62, 0.34, 0.46),
                    (math.cos(angle) * 2.18, 2.30 + math.sin(angle) * 2.18, 0),
                    stone)
        block.rotation_euler[1] = -angle
    for i in range(9):
        angle = math.tau * i / 9.0
        box("MoonInlay%d" % i, (0.20, 0.06, 0.10),
            (math.cos(angle) * 2.18, 2.30 + math.sin(angle) * 2.18, -0.27),
            copper, rot=(0, 0, angle))
    for side in (-1, 1):
        # 462: the buttress back face lay on the MoonRing front face at 0.00 mm
        # (3,041 cm2); 4 mm further back keeps the two dark planes apart.
        box("MoonButtress%+d" % side, (0.30, 0.42, 1.25),
            (side * 1.55, 1.03, 0.384), stone_dark, rot=(0, side * math.radians(8), 0))
        cylinder("MoonFinial%+d" % side, 0.08, 0.62, (side * 2.72, 3.34, 0), copper, 8)
        sphere("MoonFinialOrb%+d" % side, 0.13, (side * 2.72, 3.68, 0), cream)
        # Two hanging lamps make the frame legible at dusk and night.
        cylinder("MoonLampChain%+d" % side, 0.025, 0.78, (side * 2.48, 3.06, 0.12), copper, 6)
        cone("MoonLamp%+d" % side, 0.18, 0.12, 0.30, (side * 2.48, 2.55, 0.12), lantern, 8)
        sphere("MoonLampGlow%+d" % side, 0.10, (side * 2.48, 2.43, 0.12), lantern)

    # The face itself is a real authored sphere, not the old code-owned disc.
    sphere("MoonFace", 1.24, (0, 2.30, 0), moon_face)
    # Shallow craters make the face read as a moon rather than a flat orange
    # placeholder at the distance the child first sees it.
    for i, (cx, cy, cr) in enumerate([
        (-0.52, 0.46, 0.22), (0.40, 0.58, 0.14), (0.58, -0.22, 0.19),
        (-0.34, -0.52, 0.13), (-0.08, 0.04, 0.09), (0.16, -0.60, 0.08),
    ]):
        sphere("MoonCrater%d" % i, cr, (cx, 2.30 + cy, 1.245), stone_dark,
               scale=(1, 1, 0.06))

    # Armillary rings give the set piece a second silhouette from the side.
    torus("MoonArmillaryA", 1.82, 0.055, (0, 2.30, -0.10), copper, rot=(math.radians(64), 0, 0))
    torus("MoonArmillaryB", 1.70, 0.045, (0, 2.30, 0.02), copper, rot=(math.radians(28), math.radians(22), 0))

    # Small star studs on the outer frame.
    for i in range(7):
        angle = -1.15 + i * 0.38
        sphere("MoonStar%d" % i, 0.075,
               (math.cos(angle) * 2.56, 2.30 + math.sin(angle) * 2.56, 0.20), night)
    # A short approach step and two seated stones.
    box("MoonApproach", (1.55, 0.16, 0.42), (0, 0.08, 2.05), stone_dark)
    for side in (-1, 1):
        cylinder("MoonSeat%+d" % side, 0.28, 0.34, (side * 2.25, 0.17, 1.55), stone, 8)

    join_all("MoonObservatory")
    export("lantern-moon-observatory.glb")


def arch():
    wood = material("ArchWood", (0.43, 0.27, 0.18))
    wood_light = material("ArchWoodLight", (0.58, 0.39, 0.24))
    stone = material("ArchStone", (0.66, 0.66, 0.60))
    copper = material("ArchCopper", (0.67, 0.48, 0.25), 0.52, 0.38)
    moss = material("ArchMoss", (0.31, 0.46, 0.30))
    lantern = glow_material("ArchLantern", (1.0, 0.78, 0.40), 0.9)

    # Two substantial posts with stone feet and copper collars.
    for side in (-1, 1):
        cylinder("ArchFoot%+d" % side, 0.62, 0.24, (side * 2.05, 0.12, 0), stone, 10)
        cylinder("ArchPost%+d" % side, 0.40, 2.55, (side * 2.05, 1.40, 0), wood, 10)
        cylinder("ArchCollar%+d" % side, 0.48, 0.16, (side * 2.05, 0.36, 0), copper, 10)
        cylinder("ArchCapital%+d" % side, 0.52, 0.22, (side * 2.05, 2.63, 0), stone, 10)
        cylinder("ArchBolt%+d" % side, 0.065, 0.06, (side * 2.05, 1.02, 0.41), copper, 8, rot=(math.pi / 2, 0, 0))
        # Hanging lanterns sit outside the walking line.
        # 462: chain foot met the lamp cone's flat top at the same height (25 cm2).
        cylinder("ArchLampChain%+d" % side, 0.022, 0.56, (side * 2.48, 3.184, 0.10), copper, 6)
        cone("ArchLamp%+d" % side, 0.19, 0.13, 0.32, (side * 2.48, 2.74, 0.10), lantern, 8)
        sphere("ArchLampGlow%+d" % side, 0.10, (side * 2.48, 2.61, 0.10), lantern)

    # Eleven stone voussoirs make a readable round arch. The center is open for
    # the existing swirl and veil, so travel and occlusion are unchanged.
    for i in range(13):
        angle = math.pi * i / 12.0
        # 462: adjacent voussoirs overlap at the corners with both front faces
        # on one plane (5,782 cm2 at 0.00 mm). Alternating 4 mm fore/aft relief
        # separates every neighbour pair; at this scale it is not visible.
        block = box("ArchStone%d" % i, (0.55, 0.45, 0.58),
                    (math.cos(angle) * 2.05, 2.70 + math.sin(angle) * 2.05,
                     0.004 if i % 2 else -0.004), stone)
        block.rotation_euler[1] = -angle
    # Timber ribs and copper studs on the camera face.
    for i in range(7):
        angle = math.pi * i / 6.0
        box("ArchRib%d" % i, (0.16, 0.34, 0.18),
            (math.cos(angle) * 2.05, 2.70 + math.sin(angle) * 2.05, 0.33), wood_light,
            rot=(0, 0, angle))
        sphere("ArchStud%d" % i, 0.055,
               (math.cos(angle) * 2.05, 2.70 + math.sin(angle) * 2.05, 0.43), copper)
    # 462: its underside lay on the crown rib underside at 4.66 m (272 cm2).
    box("ArchKeystone", (0.42, 0.66, 0.52), (0, 4.926, 0), copper, rot=(0, 0, 0))
    sphere("ArchKeystoneOrb", 0.12, (0, 5.22, 0.30), lantern)
    # Small moss shelves and a trailing vine make the arch feel grown-in.
    for side in (-1, 1):
        for i in range(4):
            # 462: the top shelf's top face lay on the capital's top face at
            # 2.74 m (736 cm2); 4 mm lift keeps the moss off that plane.
            box("ArchMoss%+d-%d" % (side, i), (0.46, 0.08, 0.20),
                (side * (1.82 + 0.08 * i), 1.204 + i * 0.48, 0.34), moss,
                rot=(0, 0, side * 0.08 * i))
    # A shallow threshold stone, not a collider.
    box("ArchThreshold", (3.5, 0.10, 0.75), (0, 0.05, 0.42), stone)

    join_all("IslandArch")
    export("island-arch.glb")


clear()
moon()
clear()
arch()
print("DONE")
