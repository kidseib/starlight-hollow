"""Build the Far gate look-pass model (piece 376).

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe --background --python \
      tools/blender/build_far_gate_waystar.py

One project-generated low-poly GLB with one vertex-colour surface, so the
Far-gate-only decoration family costs one MultiMesh draw call:

  godot/assets/models/far-gate-waystar.glb
      A small storybook waystar marker for the far-bank path beyond the gate:
      an octagonal pale stone foot (base radius 0.27 m, bottom 0.06 m below
      the origin), a slate band, an upper pale step, a slim pale stone shaft
      with teal and gold collars, and a gold eight-point star head (outer
      radius 0.25 m, 0.075 m thick) with a cream inner disc, a teal boss and a
      gold centre bead. The star's points read on both faces. Two short cloth
      ribbon tails (one teal, one ochre like the gate banner) hang below the
      star on the front with gold tips, and a small gold orb tops the star.
      The model is 520 triangles, 1.647 m tall above the origin (1.707 m full
      extent with the 0.06 m sunk foot) and 0.27 m maximum horizontal radius; no light,
      lantern, collider or arch is built. Built from primitives and one simple
      extruded star prism; no third-party mesh, texture, image or font. Colours
      are flat, in the look-pass slate, teal, pale stone, cream, ochre and gold
      family.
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


def box(name, size, at, color, mat, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = (size[0], size[2], size[1])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(obj, color, mat)


def cylinder(name, radius, depth, at, color, mat, vertices=8, top_radius=None):
    if top_radius is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth,
                                            location=place(at))
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=top_radius,
                                        depth=depth, location=place(at))
    obj = bpy.context.object
    obj.name = name
    return paint(obj, color, mat)


def sphere(name, radius, at, color, mat, segs=6, rings=3, scale=(1.0, 1.0, 1.0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings, radius=radius,
                                         location=place(at))
    obj = bpy.context.object
    obj.name = name
    obj.scale = (scale[0], scale[2], scale[1])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(obj, color, mat)


def star_prism(name, points, outer, inner, thickness, at, color, mat):
    """An extruded star facing front/back (axis along authoring depth z)."""
    n = points * 2
    verts = []
    for side in (-1.0, 1.0):
        y = at[2] + side * thickness * 0.5
        for i in range(n):
            ang = math.pi * 0.5 + math.tau * float(i) / float(n)
            r = outer if i % 2 == 0 else inner
            verts.append((at[0] + math.cos(ang) * r, y, at[1] + math.sin(ang) * r))
    faces = []
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, j, n + j, n + i))
    faces.append(tuple(range(n)))
    faces.append(tuple(range(2 * n - 1, n - 1, -1)))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return paint(obj, color, mat)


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
    xs = [v.co.x for v in joined.data.vertices]
    ys = [v.co.y for v in joined.data.vertices]
    zs = [v.co.z for v in joined.data.vertices]
    print("FILE", name)
    print("TRIANGLES", tris)
    print("SURFACES", len(joined.data.materials))
    print("COLORS", len(joined.data.color_attributes))
    # Blender bounds -> authoring: height is Blender z, depth is Blender y.
    print("BOUNDS_X %.3f %.3f" % (min(xs), max(xs)))
    print("BOUNDS_Y %.3f %.3f" % (min(zs), max(zs)))
    print("BOUNDS_Z %.3f %.3f" % (min(ys), max(ys)))
    print("WROTE", path, os.path.getsize(path))


def far_gate_waystar():
    mat = vertex_material("FarGateWaystarVertex")
    teal = srgb("#2f8f9a")
    teal_deep = srgb("#236a73")
    teal_light = srgb("#5dbdd0")
    slate = srgb("#4c7276")
    slate_deep = srgb("#36565d")
    pale = srgb("#cfc4a8")
    pale_light = srgb("#e8dec4")
    cream = srgb("#f6e9c9")
    gold = srgb("#efd27a")
    gold_deep = srgb("#d9a441")
    ochre = srgb("#d99a4e")
    warm = srgb("#ffd88c")

    # Octagonal pale stone foot, bottom 0.06 m below the origin so it beds into
    # the sloping far bank, with a slate band and an upper pale step.
    cylinder("Foot", 0.27, 0.16, (0.0, 0.02, 0.0), pale_light, mat, vertices=8, top_radius=0.23)
    cylinder("FootBand", 0.245, 0.07, (0.0, 0.135, 0.0), slate_deep, mat, vertices=8)
    cylinder("Step", 0.21, 0.09, (0.0, 0.215, 0.0), pale, mat, vertices=8, top_radius=0.17)

    # Slim pale stone shaft with teal and gold collars.
    cylinder("Shaft", 0.085, 0.86, (0.0, 0.68, 0.0), pale_light, mat, vertices=8, top_radius=0.060)
    cylinder("Band", 0.092, 0.07, (0.0, 0.42, 0.0), teal, mat, vertices=8)
    cylinder("Collar", 0.088, 0.06, (0.0, 1.06, 0.0), gold_deep, mat, vertices=8)
    cylinder("Neck", 0.070, 0.10, (0.0, 1.14, 0.0), slate, mat, vertices=6)

    # Gold eight-point star head, readable on both faces, with cream disc, teal
    # boss and a small warm centre bead.
    star_prism("Star", 8, 0.25, 0.13, 0.075, (0.0, 1.32, 0.0), gold, mat)
    cylinder("StarDisc", 0.155, 0.085, (0.0, 1.32, 0.0), cream, mat, vertices=12)
    cylinder("StarBoss", 0.085, 0.10, (0.0, 1.32, 0.0), teal, mat, vertices=10)
    sphere("StarCore", 0.052, (0.0, 1.32, 0.0), warm, mat, segs=6, rings=3)
    for i in range(4):
        ang = math.tau * float(i) / 4.0 + math.pi * 0.25
        sphere("StarPointBead%d" % i, 0.033,
               (math.cos(ang) * 0.185, 1.32 + math.sin(ang) * 0.185, 0.0),
               gold_deep if i % 2 == 0 else teal_light, mat, segs=5, rings=2)

    # Two short cloth ribbon tails under the star on the front, one teal and
    # one ochre like the gate banner, with gold tips.
    box("RibbonTeal", (0.07, 0.28, 0.03), (-0.075, 0.86, 0.032), teal, mat)
    box("RibbonOchre", (0.07, 0.28, 0.03), (0.075, 0.86, 0.032), ochre, mat)
    sphere("RibbonTipL", 0.034, (-0.075, 0.705, 0.032), gold, mat, segs=5, rings=2)
    sphere("RibbonTipR", 0.034, (0.075, 0.705, 0.032), gold_deep, mat, segs=5, rings=2)

    # Small gold orb finial above the star's top point.
    sphere("Finial", 0.042, (0.0, 1.605, 0.0), gold, mat, segs=6, rings=3)

    joined = join_all("FarGateWaystar")
    export("far-gate-waystar.glb", joined)


clear()
far_gate_waystar()
print("DONE")
