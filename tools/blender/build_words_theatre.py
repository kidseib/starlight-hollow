"""Build the Storysong Glade (Words) landmark arch.

Run with:
  /c/Users/error/freebuff/tools/blender/blender-4.5.3-windows-x64/blender.exe \
      --background --python tools/blender/build_words_theatre.py

One project-generated low-poly GLB, one vertex-colour surface, so the runtime
pays one draw call:

  godot/assets/models/words-storysong-arch.glb
      A grand storybook theatre front that frames the existing puppet stage:
      twin coral-and-cream towers with stepped teal roofs and gold finials, a
      coral beam with a cream-and-coral scalloped valance, two teal hanging
      banners, and a gold sun with twelve rays and a cream crescent moon on
      the crest. Front faces +z (Godot), origin at ground centre. It is about
      10.8 m tall and 10.3 m wide, and the stage sits inside its opening.

Everything is built from primitives here; no third-party mesh, texture, image
or font is used. Colours are flat, in the zone's own dusky palette.
"""

import bpy
import math
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MODELS = os.path.join(ROOT, "godot", "assets", "models")


def srgb(hex_text):
    text = hex_text.lstrip("#")
    out = []
    for i in (0, 2, 4):
        value = int(text[i:i + 2], 16) / 255.0
        out.append(value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4)
    return tuple(out)


def clear():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for mesh in list(bpy.data.meshes):
        if mesh.users == 0:
            bpy.data.meshes.remove(mesh)
    for mat in list(bpy.data.materials):
        if mat.users == 0:
            bpy.data.materials.remove(mat)


def vertex_material(name):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    node = mat.node_tree.nodes.get("Principled BSDF")
    node.inputs["Base Color"].default_value = (1.0, 1.0, 1.0, 1.0)
    node.inputs["Roughness"].default_value = 0.88
    mat.diffuse_color = (1.0, 1.0, 1.0, 1.0)
    return mat


def paint(obj, color, mat):
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    mesh = obj.data
    if not mesh.color_attributes:
        mesh.color_attributes.new(name="Col", type="FLOAT_COLOR", domain="CORNER")
    attr = mesh.color_attributes.get("Col")
    if attr is None:
        attr = mesh.color_attributes[0]
        attr.name = "Col"
    rgba = (color[0], color[1], color[2], 1.0)
    for item in attr.data:
        item.color = rgba
    for poly in mesh.polygons:
        poly.use_smooth = False
    return obj


def place(at):
    # Authoring convention is (x, height, depth); Blender is (x, depth, height).
    return (at[0], at[2], at[1])


def box(name, size, at, color, mat, rot=(0, 0, 0), bev=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = (size[0], size[2], size[1])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bev > 0.0:
        mod = obj.modifiers.new("bev", "BEVEL")
        mod.width = bev
        mod.segments = 1
        mod.limit_method = "ANGLE"
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return paint(obj, color, mat)


def cylinder(name, radius, depth, at, color, mat, vertices=12, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth,
                                        location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    return paint(obj, color, mat)


def cone(name, radius1, radius2, depth, at, color, mat, vertices=12, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius1, radius2=radius2, depth=depth,
                                    location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    return paint(obj, color, mat)


def sphere(name, radius, at, color, mat, segs=12, rings=6, scale=(1.0, 1.0, 1.0), rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings, radius=radius,
                                         location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = (scale[0], scale[2], scale[1])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(obj, color, mat)


def prism(name, verts_godot, faces, color, mat):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([place(v) for v in verts_godot], [], faces)
    mesh.validate()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.select_all(action="DESELECT")
    return paint(obj, color, mat)


def flat_shape(name, points, z, thick, color, mat):
    """An extruded polygon facing +z, authored in the x/height plane."""
    n = len(points)
    front = [(p[0], p[1], z + thick) for p in points]
    back = [(p[0], p[1], z - thick) for p in points]
    verts = list(front) + list(back)
    faces = []
    for i in range(1, n - 1):
        faces.append((0, i, i + 1))
        faces.append((n, n + i + 1, n + i))
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, n + i, n + j, j))
    return prism(name, verts, faces, color, mat)


def scallop(name, x0, x1, y_top, y_tip, z, thick, color, mat):
    return flat_shape(name, [(x0, y_top), (x1, y_top), ((x0 + x1) * 0.5, y_tip)], z, thick, color, mat)


def join_all(name):
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.object.join()
    joined = bpy.context.object
    joined.name = name
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return joined


def export(name, joined):
    path = os.path.join(MODELS, name)
    bpy.ops.object.select_all(action="DESELECT")
    joined.select_set(True)
    bpy.context.view_layer.objects.active = joined
    # Blender's -Y is the glTF +Z facing direction; our authoring helper put
    # the front at +Y, so turn the mesh half a turn around the vertical axis.
    joined.rotation_euler[2] += math.pi
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_cameras=False,
        export_lights=False,
        export_materials="EXPORT",
        export_vertex_color="ACTIVE",
        export_active_vertex_color_when_no_material=True,
    )
    tris = sum(len(p.vertices) - 2 for p in joined.data.polygons)
    print("FILE", name)
    print("TRIANGLES", tris)
    print("SURFACES", len(joined.data.materials))
    print("COLORS", len(joined.data.color_attributes))
    print("WROTE", path, os.path.getsize(path))


def tower(mat, side, colors):
    coral, coral_light, coral_dark, cream, cream_shade, gold, gold_dark, teal, teal_dark = colors
    sx = side * 4.05
    cz = -0.15
    # Low wing foot and a front step.
    box("WingFoot", (2.05, 0.50, 2.55), (sx, 0.25, 0.0), cream, mat, bev=0.05)
    box("WingFootBand", (2.11, 0.12, 2.61), (sx, 0.54, 0.0), gold_dark, mat)
    box("WingStep", (1.50, 0.18, 0.50), (sx, 0.09, 1.50), cream_shade, mat, bev=0.03)
    # Shaft in the zone's coral with cream corner pilasters.
    box("TowerShaft", (1.45, 7.05, 1.45), (sx, 3.95, cz), coral, mat, bev=0.06)
    for dx in (-0.64, 0.64):
        for dz in (-0.67, 0.37):
            box("Pilaster", (0.28, 7.05, 0.28), (sx + dx, 3.95, cz + dz + 0.30), cream, mat, bev=0.03)
    # Inset cream panel with alternating coral and gold diamonds.
    box("TowerPanel", (0.86, 4.45, 0.10), (sx, 4.05, 0.60), cream_shade, mat)
    for i, (y, diamond, rot) in enumerate(((5.70, coral, 0.0), (4.15, gold, 0.0), (2.55, coral_light, 0.0))):
        box("Diamond%d" % i, (0.44, 0.44, 0.08), (sx, y, 0.67), diamond, mat, rot=(0, math.pi * 0.25, 0))
    # Gold bands at the foot and head of the shaft.
    box("BandLow", (1.60, 0.20, 1.60), (sx, 0.95, cz), gold, mat)
    box("BandHigh", (1.60, 0.18, 1.60), (sx, 7.38, cz), gold, mat)
    # Stepped teal-and-coral roof and a gold finial.
    box("RoofGold", (1.95, 0.20, 1.95), (sx, 7.66, cz), gold_dark, mat, bev=0.03)
    box("RoofLow", (1.66, 0.28, 1.66), (sx, 7.90, cz), teal, mat, bev=0.04)
    box("RoofMid", (1.24, 0.28, 1.24), (sx, 8.18, cz), coral_dark, mat, bev=0.04)
    box("RoofHigh", (0.80, 0.26, 0.80), (sx, 8.45, cz), teal_dark, mat, bev=0.04)
    cylinder("FinialPole", 0.065, 1.15, (sx, 9.02, cz), gold, mat, vertices=8)
    sphere("Finial", 0.25, (sx, 9.70, cz), gold, mat, segs=10, rings=5)
    sphere("FinialTip", 0.12, (sx, 10.02, cz), cream, mat, segs=8, rings=4)


def words_theatre():
    mat = vertex_material("WordsStoryArchVertex")
    coral = srgb("#d9564e")
    coral_light = srgb("#ef7a66")
    coral_dark = srgb("#b13e3d")
    cream = srgb("#fff0cf")
    cream_shade = srgb("#e6c99b")
    gold = srgb("#ffd46e")
    gold_dark = srgb("#d79a3e")
    teal = srgb("#3fb8aa")
    teal_dark = srgb("#2a8d86")
    moon = srgb("#fff7dc")

    colors = (coral, coral_light, coral_dark, cream, cream_shade, gold, gold_dark, teal, teal_dark)
    tower(mat, -1.0, colors)
    tower(mat, 1.0, colors)
    for side in (-1.0, 1.0):
        sx = side * 4.05
        flat_shape("PolePennant", [(sx + 0.05 * side, 9.34), (sx + 0.78 * side, 9.16), (sx + 0.05 * side, 8.98)], -0.19, 0.035, coral_light, mat)

    # The beam across the top and its two gold trims.
    box("Beam", (10.35, 0.92, 1.35), (0.0, 7.10, -0.15), coral, mat, bev=0.08)
    box("BeamGold", (10.45, 0.16, 1.41), (0.0, 7.66, -0.15), gold, mat)
    box("BeamCream", (8.60, 0.13, 1.38), (0.0, 6.60, -0.15), cream, mat)

    # Scalloped valance hanging under the beam, facing the way in.
    count = 9
    x0 = -3.60
    step = 7.20 / float(count)
    for i in range(count):
        left = x0 + i * step + 0.03
        right = x0 + (i + 1) * step - 0.03
        color = cream if i % 2 == 0 else coral_light
        scallop("Scallop%d" % i, left, right, 6.56, 5.78, 0.58, 0.055, color, mat)
        cylinder("ScallopDot%d" % i, 0.11, 0.06, ((left + right) * 0.5, 6.06, 0.58), gold, mat, vertices=8, rot=(math.pi * 0.5, 0, 0))

    # Two teal hanging banners inside the opening.
    for side in (-1.0, 1.0):
        bx = side * 2.75
        box("Banner", (0.92, 2.85, 0.08), (bx, 5.02, 0.74), teal, mat)
        box("BannerTop", (0.98, 0.14, 0.11), (bx, 6.48, 0.74), gold, mat)
        box("BannerFoot", (0.98, 0.16, 0.11), (bx, 3.62, 0.74), gold, mat)
        box("BannerDiamond0", (0.40, 0.40, 0.07), (bx, 5.52, 0.80), cream, mat, rot=(0, math.pi * 0.25, 0))
        box("BannerDiamond1", (0.34, 0.34, 0.07), (bx, 4.62, 0.80), coral_light, mat, rot=(0, math.pi * 0.25, 0))
        sphere("BannerTassel", 0.13, (bx, 3.40, 0.74), gold, mat, segs=8, rings=4)

    # The sun-and-moon crest, front and back, so the landmark reads from the
    # south trail as well as from the arrival: rays, a gold sun and a cream
    # crescent in front of it.
    for back in (False, True):
        cy = 8.60
        cz = -0.92 if back else 0.10
        zsign = -1.0 if back else 1.0
        xsign = -1.0 if back else 1.0
        tag = "B" if back else "F"

        def crest_pts(pts):
            out = [(x * xsign, y) for (x, y) in pts]
            return list(reversed(out)) if back else out

        for i in range(12):
            ang = math.radians(float(i) * 30.0 + 15.0)
            r0, r1, hw = 1.50, 2.22 if i % 2 == 0 else 2.02, 0.26 if i % 2 == 0 else 0.20
            ux, uy = math.cos(ang), math.sin(ang)
            px, py = -uy, ux
            pts = [
                (ux * r0 + px * hw, cy + uy * r0 + py * hw),
                (ux * r1, cy + uy * r1),
                (ux * r0 - px * hw, cy + uy * r0 - py * hw),
            ]
            flat_shape("Ray%s%d" % (tag, i), crest_pts(pts), cz, 0.055, gold if i % 2 == 0 else coral_light, mat)
        cylinder("SunBack" + tag, 1.62, 0.16, (0.0, cy, cz - 0.10 * zsign), gold_dark, mat, vertices=20, rot=(math.pi * 0.5, 0, 0))
        cylinder("Sun" + tag, 1.42, 0.22, (0.0, cy, cz + 0.04 * zsign), gold, mat, vertices=20, rot=(math.pi * 0.5, 0, 0))
        cylinder("MoonDisc" + tag, 0.82, 0.14, (-0.22 * xsign, cy + 0.04, cz + 0.26 * zsign), moon, mat, vertices=18, rot=(math.pi * 0.5, 0, 0))
        cylinder("MoonCut" + tag, 0.70, 0.10, (0.16 * xsign, cy + 0.22, cz + 0.32 * zsign), gold, mat, vertices=18, rot=(math.pi * 0.5, 0, 0))
        sphere("MoonStar" + tag, 0.13, (-0.42 * xsign, cy + 0.16, cz + 0.40 * zsign), gold, mat, segs=8, rings=4)
    # Two small stars on the beam on each side of the crest.
    for side in (-1.0, 1.0):
        for dx, dy, r in ((2.05, 0.0, 0.30), (2.72, -0.05, 0.22), (3.38, 0.04, 0.26)):
            cylinder("Star%d" % int(dx * 100), r, 0.10, (side * dx, 7.72 + dy, 0.45), gold, mat, vertices=10, rot=(math.pi * 0.5, 0, 0))

    joined = join_all("WordsStoryArch")
    export("words-storysong-arch.glb", joined)


clear()
words_theatre()
print("DONE")
