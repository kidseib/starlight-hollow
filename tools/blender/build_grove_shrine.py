"""Build the Letterleaf Grove landmark and its grove-only storycap family.

Run with:
  ./.toolchain/blender-4.5.3-windows-x64/blender.exe --background --python \
      tools/blender/build_grove_shrine.py

Two project-generated low-poly GLBs, one vertex-colour surface each so the
runtime pays one draw call for the landmark and one for the instanced family:

  godot/assets/models/grove-storybook-shrine.glb
      A giant open storybook on a mossy stone dais, with a tall quill in an
      inkpot. Front faces +z (Godot), origin at ground centre.
  godot/assets/models/grove-storycap.glb
      One giant storycap mushroom (violet cap, cream spots, warm gills, pale
      curved stem). Origin at ground centre, about 1.55 m tall at scale 1.

Everything is built from primitives here; no third-party mesh, texture,
image or font is used. Colours are flat, in the storybook pastel language.
"""

import bpy
import math
import os
from mathutils import Vector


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
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius1, radius2=radius2,
                                    depth=depth, location=place(at), rotation=rot)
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


def cylinder_between(name, p1, p2, radius, color, mat, vertices=10):
    a = Vector((p1[0], p1[2], p1[1]))
    b = Vector((p2[0], p2[2], p2[1]))
    d = b - a
    length = d.length
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=length,
                                        location=(a + b) * 0.5)
    obj = bpy.context.object
    obj.name = name
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = d.to_track_quat("Z", "Y")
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
    # Blender's -Y is the glTF +Z facing direction. Our authoring helper put
    # the front at +Y, so turn the joined mesh half a turn around the vertical
    # axis before export: the book's pages then face Godot +Z.
    bpy.ops.object.select_all(action="DESELECT")
    joined.select_set(True)
    bpy.context.view_layer.objects.active = joined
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


def book_box(name, sx, sh, sd, local_x, local_h, local_d, color, mat, theta, origin, bev=0.0):
    up = Vector((0.0, math.cos(theta), -math.sin(theta)))
    front = Vector((0.0, math.sin(theta), math.cos(theta)))
    pos = Vector((origin[0], origin[1], origin[2])) + Vector((local_x, 0.0, 0.0)) + up * local_h + front * local_d
    return box(name, (sx, sh, sd), (pos.x, pos.y, pos.z), color, mat, rot=(theta, 0.0, 0.0), bev=bev)


def book_disc(name, radius, local_x, local_h, local_d, color, mat, theta, origin, depth=0.055, vertices=12):
    up = Vector((0.0, math.cos(theta), -math.sin(theta)))
    front = Vector((0.0, math.sin(theta), math.cos(theta)))
    pos = Vector((origin[0], origin[1], origin[2])) + Vector((local_x, 0.0, 0.0)) + up * local_h + front * local_d
    return cylinder(name, radius, depth, (pos.x, pos.y, pos.z), color, mat, vertices=vertices,
                    rot=(theta - math.pi * 0.5, 0.0, 0.0))


def storybook_shrine():
    mat = vertex_material("GroveShrineVertex")
    cover = srgb("#1f5d4d")
    cover_dark = srgb("#143f35")
    cover_light = srgb("#2d7a63")
    plinth = srgb("#2d5447")
    plinth_light = srgb("#3f6e5b")
    moss = srgb("#6b9c5f")
    moss_light = srgb("#8fc070")
    page = srgb("#f8e8bd")
    page_shade = srgb("#dfc78f")
    page_edge = srgb("#f2ddab")
    brass = srgb("#e8b75a")
    brass_dark = srgb("#b88638")
    teal_ink = srgb("#2f8f86")
    coral = srgb("#d9614e")
    gold = srgb("#ffd36e")
    lavender = srgb("#8c7cc8")
    inkpot = srgb("#242a4f")
    ink_surface = srgb("#3a426e")
    quill_shaft = srgb("#264a5a")
    quill_vane = srgb("#f8ecc9")
    quill_edge = srgb("#dcc58d")

    # 1. Mossy stone dais.
    cylinder("Plinth", 2.05, 0.34, (0.0, 0.17, 0.0), plinth, mat, vertices=12)
    cylinder("PlinthTop", 1.92, 0.16, (0.0, 0.42, 0.0), plinth_light, mat, vertices=12)
    cylinder("PlinthBand", 2.08, 0.07, (0.0, 0.34, 0.0), brass_dark, mat, vertices=12)
    # Moss cushions around the rim.
    for i, angle in enumerate((-2.75, -2.05, -1.15, -0.42, 0.32, 1.32, 2.22, 2.84)):
        r = 1.74
        x = math.cos(angle) * r
        z = math.sin(angle) * r
        color = moss if i % 2 == 0 else moss_light
        sphere("Moss%d" % i, 0.30, (x, 0.50, z), color, mat, segs=8, rings=4,
               scale=(1.35, 0.30, 0.95))
    # Small leaf tufts at the dais foot.
    for i, (x, z, yaw) in enumerate(((-1.55, 0.95, 0.4), (1.25, 1.42, -0.5), (-0.35, 1.72, 0.2), (1.72, -0.55, 1.1))):
        box("BaseLeaf%d" % i, (0.62, 0.08, 0.24), (x, 0.44, z), moss_light if i % 2 else moss, mat,
            rot=(0.0, 0.0, yaw), bev=0.02)

    # 2. The giant open book, leaning 12 degrees back from the reader.
    theta = math.radians(12.0)
    origin = (0.0, 0.53, 0.22)
    book_box("BookBack", 5.18, 3.36, 0.12, 0.0, 1.72, -0.20, cover_dark, mat, theta, origin, bev=0.04)
    book_box("CoverLeft", 2.64, 3.62, 0.14, -1.35, 1.80, -0.06, cover, mat, theta, origin, bev=0.06)
    book_box("CoverRight", 2.64, 3.62, 0.14, 1.35, 1.80, -0.06, cover, mat, theta, origin, bev=0.06)
    cylinder("Spine", 0.21, 3.64, (origin[0], origin[1], origin[2]), cover_dark, mat, vertices=12,
             rot=(theta, 0.0, 0.0))
    for i, h in enumerate((0.55, 1.80, 3.05)):
        up = Vector((0.0, math.cos(theta), -math.sin(theta)))
        front = Vector((0.0, math.sin(theta), math.cos(theta)))
        p = Vector(origin) + up * h + front * 0.02
        cylinder("SpineBand%d" % i, 0.235, 0.14, (p.x, p.y, p.z), brass, mat, vertices=12,
                 rot=(theta, 0.0, 0.0))
    # Page panels.
    book_box("PageLeft", 2.34, 3.16, 0.08, -1.33, 1.82, 0.035, page, mat, theta, origin)
    book_box("PageRight", 2.34, 3.16, 0.08, 1.33, 1.82, 0.035, page, mat, theta, origin)
    # Layered page stacks along the outer edges and foot.
    for side in (-1.0, 1.0):
        x0 = side * 2.54
        book_box("PageStackOuter%+d" % side, 0.12, 3.06, 0.18, x0, 1.82, 0.01, page_shade, mat, theta, origin)
        book_box("PageStackEdge%+d" % side, 0.08, 2.92, 0.14, x0 - side * 0.09, 1.82, 0.035, page_edge, mat, theta, origin)
    book_box("PageStackFoot", 4.86, 0.13, 0.15, 0.0, 0.20, 0.02, page_shade, mat, theta, origin)
    book_box("Gutter", 0.10, 3.16, 0.10, 0.0, 1.82, 0.067, page_shade, mat, theta, origin)
    # Brass corner protectors on the cover.
    for sx in (-1.0, 1.0):
        for sy in (0.26, 3.34):
            book_box("Corner%+d-%.2f" % (sx, sy), 0.34, 0.34, 0.11, sx * 2.30, sy, -0.015, brass, mat, theta, origin, bev=0.02)

    # 3. Page pictures: a sun on the left page, a moon on the right, story lines below.
    # Left page sun.
    book_disc("SunRim", 0.55, -1.33, 2.58, 0.105, brass_dark, mat, theta, origin, depth=0.055)
    book_disc("SunFace", 0.41, -1.33, 2.58, 0.135, gold, mat, theta, origin, depth=0.055)
    for i, (dx, dh, bw, bh) in enumerate(((0.70, 0.0, 0.10, 0.24), (-0.70, 0.0, 0.10, 0.24),
                                          (0.0, 0.70, 0.24, 0.10), (0.0, -0.70, 0.24, 0.10))):
        book_box("SunRay%d" % i, bw, bh, 0.05, -1.33 + dx, 2.58 + dh, 0.12, gold, mat, theta, origin)
    # Right page moon with a lavender halo.
    book_disc("MoonHalo", 0.60, 1.33, 2.58, 0.105, lavender, mat, theta, origin, depth=0.05, vertices=12)
    book_disc("MoonFace", 0.42, 1.33, 2.55, 0.135, page_edge, mat, theta, origin, depth=0.055)
    book_disc("MoonCore", 0.27, 1.33, 2.55, 0.16, gold, mat, theta, origin, depth=0.055)
    for i, (dx, dh) in enumerate(((0.58, 0.35), (-0.58, -0.35), (0.42, -0.52))):
        book_disc("Star%d" % i, 0.085, 1.33 + dx, 2.58 + dh, 0.12, gold, mat, theta, origin, depth=0.05, vertices=6)
    # Story lines and a little flower on both pages.
    for i, (width, h) in enumerate(((1.72, 1.72), (1.50, 1.46), (1.12, 1.20))):
        book_box("LineL%d" % i, width, 0.085, 0.045, -1.31 - (1.72 - width) * 0.5, h, 0.115, teal_ink, mat, theta, origin)
        book_box("LineR%d" % i, width * 0.94, 0.085, 0.045, 1.31 + (1.72 - width * 0.94) * 0.5, h, 0.115, teal_ink, mat, theta, origin)
    # Left page flower.
    for i, (dx, dh) in enumerate(((0.0, 0.18), (0.18, 0.0), (0.0, -0.18), (-0.18, 0.0))):
        book_disc("Petal%d" % i, 0.115, -2.08 + dx, 0.62 + dh, 0.12, coral, mat, theta, origin, depth=0.05, vertices=8)
    book_disc("FlowerHeart", 0.09, -2.08, 0.62, 0.15, gold, mat, theta, origin, depth=0.05, vertices=8)
    # Right page leaf motif.
    for i, (dx, dh) in enumerate(((-0.20, 0.10), (0.18, 0.18), (0.02, -0.16))):
        book_disc("LeafDot%d" % i, 0.13, 2.02 + dx, 0.66 + dh, 0.12, moss if i != 1 else lavender, mat, theta, origin, depth=0.05, vertices=8)
    # A warm ribbon bookmark down the right page.
    book_box("Bookmark", 0.17, 1.55, 0.045, 0.62, 1.04, 0.155, coral, mat, theta, origin)
    book_box("BookmarkTip", 0.17, 0.22, 0.05, 0.62, 0.32, 0.155, gold, mat, theta, origin)

    # 4. The giant quill in its inkpot, in front of the right page.
    pot_x, pot_z = 1.38, 0.98
    cone("Inkpot", 0.48, 0.36, 0.52, (pot_x, 0.76, pot_z), inkpot, mat, vertices=12)
    cylinder("InkpotRim", 0.40, 0.10, (pot_x, 1.05, pot_z), brass, mat, vertices=12)
    cylinder("InkSurface", 0.31, 0.04, (pot_x, 1.105, pot_z), ink_surface, mat, vertices=12)
    sphere("InkDrop", 0.09, (pot_x - 0.34, 1.18, pot_z + 0.04), teal_ink, mat, segs=8, rings=4)
    shaft_base = Vector((pot_x, 1.08, pot_z))
    shaft_top = Vector((2.16, 8.28, 0.70))
    cylinder_between("QuillShaft", shaft_base, shaft_top, 0.065, quill_shaft, mat, vertices=8)
    axis = (shaft_top - shaft_base).normalized()
    length = (shaft_top - shaft_base).length
    side = axis.cross(Vector((0.0, 0.0, 1.0)))
    if side.length < 0.01:
        side = Vector((1.0, 0.0, 0.0))
    side = side.normalized()
    normal = side.cross(axis).normalized()
    # A brass band where the shaft enters the inkpot.
    band_p = shaft_base + axis * 0.42
    cylinder_between("QuillBand", band_p - axis * 0.09, band_p + axis * 0.09, 0.105, brass, mat, vertices=10)
    # Leaf-shaped feather vane, built as a thin prism facing the reader.
    profile = ((0.0, 0.0), (0.26, 0.10), (0.56, 0.28), (0.76, 0.52), (0.72, 0.70),
               (0.48, 0.86), (0.22, 0.95), (0.0, 1.0))
    s0 = 3.18
    s1 = 7.36
    depth = 0.055
    outline = []
    for half_w, t in profile:
        outline.append(shaft_base + axis * (s0 + (s1 - s0) * t) + side * half_w)
    for half_w, t in reversed(profile[1:-1]):
        outline.append(shaft_base + axis * (s0 + (s1 - s0) * t) - side * half_w)
    n = len(outline)
    verts = [tuple(p + normal * depth) for p in outline]
    verts += [tuple(p - normal * depth) for p in outline]
    centre_a = tuple(shaft_base + axis * (s0 + (s1 - s0) * 0.5) + normal * (depth + 0.012))
    centre_b = tuple(shaft_base + axis * (s0 + (s1 - s0) * 0.5) - normal * (depth + 0.012))
    verts.append(centre_a)
    verts.append(centre_b)
    ca = len(verts) - 2
    cb = len(verts) - 1
    faces = []
    for i in range(n):
        j = (i + 1) % n
        faces.append((ca, i, j))
        faces.append((cb, n + j, n + i))
        faces.append((i, n + i, n + j, j))
    prism("QuillVane", verts, faces, quill_vane, mat)
    # A darker gold feather rib down the vane.
    rib_a = shaft_base + axis * (s0 + 0.05) + normal * 0.065
    rib_b = shaft_base + axis * (s1 - 0.12) + normal * 0.065
    cylinder_between("QuillRib", rib_a, rib_b, 0.038, quill_edge, mat, vertices=6)

    joined = join_all("GroveStorybookShrine")
    export("grove-storybook-shrine.glb", joined)


def storycap():
    mat = vertex_material("GroveStorycapVertex")
    stem = srgb("#d9e8c7")
    stem_shade = srgb("#bcd4ad")
    cap = srgb("#4f3d8f")
    cap_dark = srgb("#3d2f72")
    gill = srgb("#f3c66d")
    spot = srgb("#ffe6a0")
    spot_mint = srgb("#c5ecdc")
    skirt = srgb("#c9b8e8")
    leaf = srgb("#6fa66d")
    leaf_dark = srgb("#4f8c67")

    # Two stacked tapered segments make a gently curved stem.
    cone("StemLow", 0.20, 0.155, 0.50, (0.0, 0.25, 0.0), stem, mat, vertices=8)
    cone("StemHigh", 0.155, 0.115, 0.48, (0.04, 0.72, 0.02), stem_shade, mat, vertices=8)
    cone("Skirt", 0.31, 0.17, 0.16, (0.035, 0.88, 0.015), skirt, mat, vertices=10)
    cylinder("Gills", 0.56, 0.09, (0.03, 0.97, 0.0), gill, mat, vertices=12)
    # Flattened dome cap, sitting on the gills.
    cap_c = (0.03, 1.24, 0.0)
    sphere("Cap", 0.68, cap_c, cap, mat, segs=12, rings=6, scale=(1.0, 0.44, 1.0))
    # A darker lower rim gives the cap a clear lip from below and from the side.
    cylinder("CapRim", 0.635, 0.12, (0.03, 1.01, 0.0), cap_dark, mat, vertices=12)
    # Cream spots on the dome.
    spots = [
        (0.0, 0.0, 0.145, spot),
        (0.40, 0.18, 0.115, spot),
        (-0.38, 0.22, 0.12, spot_mint),
        (-0.14, 0.44, 0.115, spot),
        (0.34, -0.32, 0.105, spot),
        (-0.36, -0.30, 0.12, spot),
        (0.04, -0.48, 0.105, spot_mint),
        (0.10, 0.56, 0.095, spot),
    ]
    for i, (dx, dz, r, color) in enumerate(spots):
        flat = math.hypot(dx, dz)
        y_top = cap_c[1] + 0.30 * math.sqrt(max(0.0, 1.0 - (flat / 0.68) ** 2))
        sphere("Spot%d" % i, r, (cap_c[0] + dx, y_top + 0.005, cap_c[2] + dz), color, mat,
               segs=8, rings=4, scale=(1.0, 0.42, 1.0))
    # A few low leaves at the foot so the cap beds into the grass.
    for i, (dx, dz, yaw, color) in enumerate(((-0.28, 0.10, 0.55, leaf), (0.26, 0.18, -0.5, leaf_dark),
                                              (0.08, -0.28, 1.2, leaf), (-0.22, -0.18, -1.1, leaf_dark))):
        box("FootLeaf%d" % i, (0.42, 0.065, 0.18), (dx, 0.07, dz), color, mat, rot=(0.0, 0.0, yaw), bev=0.015)

    joined = join_all("GroveStorycap")
    export("grove-storycap.glb", joined)


clear()
storybook_shrine()
clear()
storycap()
print("DONE")
