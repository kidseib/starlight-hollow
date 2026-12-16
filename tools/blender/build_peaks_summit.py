"""Build the Pattern Peaks (Peaks) read-pass models.

Run with:
  /c/Users/error/freebuff/tools/blender/blender-4.5.3-windows-x64/blender.exe \
      --background --python tools/blender/build_peaks_summit.py

Two project-generated low-poly GLBs, one vertex-colour surface each, so the
runtime pays one draw call per model family:

  godot/assets/models/peaks-summit-crown.glb
      A twin mountain-pass crown that frames the existing pattern spire: two
      snow-capped slate peak groups (left and right), pink crystal veins and
      gold pattern diamonds on the front faces, an open corridor through the
      middle so the north way stays clear. Front faces +z (Godot), origin at
      ground centre. About 11.6 m tall and 21.5 m wide.

  godot/assets/models/peaks-star-crystal.glb
      One faceted crystal cluster for the Peaks-only family: a snow collar and
      five pink, lilac, ice-blue and cream crystals. Origin at ground centre,
      about 1.8 m tall and 1.4 m wide.

Everything is built from primitives here; no third-party mesh, texture, image
or font is used. Colours are flat, in the zone's own golden-hour palette.
"""

import bpy
import math
import os
import random
from mathutils import Euler, Vector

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


def cone(name, radius1, radius2, depth, at, color, mat, vertices=7, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius1, radius2=radius2, depth=depth,
                                    location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    return paint(obj, color, mat)


def cylinder(name, radius, depth, at, color, mat, vertices=6, rot=(0, 0, 0), top_radius=None):
    if top_radius is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth,
                                            location=place(at), rotation=rot)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=top_radius, depth=depth,
                                        location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    return paint(obj, color, mat)


def sphere(name, radius, at, color, mat, segs=10, rings=5, scale=(1.0, 1.0, 1.0), rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings, radius=radius,
                                         location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = (scale[0], scale[2], scale[1])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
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
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([place(v) for v in verts], [], faces)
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


def mountain(tag, mat, rng, cx, cz, radius, height, palette, runes=False, veins=True):
    slate, slate_mid, slate_light, snow, snow_shade, pink, pink_light, ice, cream, gold, gold_dark = palette
    # Lower body and an offset upper tier for a craggy, not-a-cone silhouette.
    cone("Body" + tag, radius, radius * 0.50, height * 0.72, (cx, height * 0.36, cz),
         slate if rng.random() < 0.5 else slate_mid, mat, vertices=7, rot=(0, 0, rng.random() * math.tau))
    upper_h = height * 0.42
    ux = cx + rng.uniform(-0.18, 0.18) * radius
    uz = cz + rng.uniform(-0.15, 0.15) * radius
    cone("Upper" + tag, radius * 0.58, 0.22, upper_h, (ux, height * 0.72, uz),
         slate_mid, mat, vertices=7, rot=(0, 0, rng.random() * math.tau))
    # Snow cap, set just over the upper tier.
    snow_h = height * 0.36
    sx = ux + rng.uniform(-0.12, 0.12)
    sz = uz + rng.uniform(-0.10, 0.10)
    cone("Snow" + tag, radius * 0.46, 0.05, snow_h, (sx, height * 0.84, sz),
         snow, mat, vertices=7, rot=(0, 0, rng.random() * math.tau))
    # A small pale shade step down one side of the snow.
    cone("SnowHem" + tag, radius * 0.52, radius * 0.39, height * 0.12, (sx - radius * 0.04, height * 0.69, sz),
         snow_shade, mat, vertices=7, rot=(0, 0, rng.random() * math.tau))
    # A snow collar at the foot blends the peak into the ochre ground.
    cone("Foot" + tag, radius * 1.08, radius * 0.86, height * 0.07, (cx, height * 0.035, cz),
         snow_shade, mat, vertices=8, rot=(0, 0, rng.random() * math.tau))
    # Pink crystal veins on the front face.
    if veins:
        for i in range(3):
            ang = -0.55 + i * 0.55
            rad = radius * (0.56 - 0.06 * i)
            base_y = height * (0.28 + 0.09 * i)
            px = cx + math.sin(ang) * rad
            pz = cz + math.cos(ang) * rad
            ch = height * (0.15 + 0.03 * (i % 2))
            cr = radius * 0.12
            rot = (math.radians(16) * math.cos(ang), math.radians(16) * math.sin(ang), 0.0)
            cylinder("Vein%d%s" % (i, tag), cr, ch, (px, base_y, pz), pink if i % 2 == 0 else pink_light,
                     mat, vertices=5, rot=rot, top_radius=0.02)
            if i == 0:
                cylinder("VeinIce%s" % tag, cr * 0.8, ch * 0.72, (px + radius * 0.16, base_y - height * 0.02, pz + 0.04),
                         ice, mat, vertices=5, rot=rot, top_radius=0.02)
    # Gold pattern diamonds down the front face, the zone's own motif.
    if runes:
        for i in range(3):
            y = height * (0.47 + 0.085 * i)
            rad = radius * max(0.18, 0.78 - float(i) * 0.22)
            size = radius * (0.20 - 0.03 * i)
            color = gold if i % 2 == 0 else cream
            box("Rune%d%s" % (i, tag), (size, size, 0.10), (cx + (0.0 if i != 1 else 0.12), y, cz + rad),
                color, mat, rot=(0, math.pi * 0.25, 0))
        # A small gold star stud at the shoulder.
        sphere("Stud%s" % tag, radius * 0.075, (cx - radius * 0.30, height * 0.55, cz + radius * 0.60), gold_dark,
               mat, segs=8, rings=4)


def summit_crown():
    rng = random.Random(0x364)
    mat = vertex_material("PeaksSummitVertex")
    palette = (
        srgb("#4c5078"),  # deep slate
        srgb("#676b94"),  # slate mid
        srgb("#8584a8"),  # slate light
        srgb("#f6f4ff"),  # snow
        srgb("#d5e2ff"),  # snow shade / collar
        srgb("#ff8fd0"),  # crystal pink
        srgb("#ffd0f4"),  # crystal light pink
        srgb("#bfe9ff"),  # ice blue
        srgb("#fff0cf"),  # cream
        srgb("#ffd46e"),  # gold
        srgb("#d79a3e"),  # gold dark
    )
    # Left range: main peak, outer shoulder and a rear spur. The central
    # corridor between the two ranges stays open for the north walk.
    mountain("LMain", mat, rng, -6.05, -0.1, 2.65, 11.35, palette, runes=True)
    mountain("LOuter", mat, rng, -9.15, -1.3, 1.95, 7.85, palette, runes=False)
    mountain("LRear", mat, rng, -5.35, -3.6, 1.70, 7.15, palette, runes=False)
    # Right range.
    mountain("RMain", mat, rng, 6.20, -0.3, 2.70, 11.65, palette, runes=True)
    mountain("ROuter", mat, rng, 9.30, -1.4, 1.95, 8.05, palette, runes=False)
    mountain("RRear", mat, rng, 8.35, -3.7, 1.60, 6.75, palette, runes=False)
    # Low foreground snow wedges at the outer feet, so the bases read as snow
    # drifts rather than cones on bare ground.
    for i, (fx, fz, fr) in enumerate(((-8.2, 1.9, 1.35), (8.6, 1.8, 1.40), (-10.4, -2.0, 1.05), (10.6, -2.2, 1.05))):
        cone("Drift%d" % i, fr, fr * 0.45, 0.42, (fx, 0.14, fz), palette[3] if i % 2 == 0 else palette[4],
             mat, vertices=8, rot=(0, 0, rng.random() * math.tau))
    joined = join_all("PeaksSummitCrown")
    export("peaks-summit-crown.glb", joined)


def crystal_cluster():
    mat = vertex_material("PeaksStarCrystalVertex")
    snow = srgb("#f3f0ff")
    snow_shade = srgb("#cfdcff")
    stone = srgb("#8a82b0")
    pink = srgb("#ff8fd0")
    pink_light = srgb("#ffd0f4")
    lilac = srgb("#d7b6ff")
    ice = srgb("#bfe9ff")
    cream = srgb("#fff0cf")
    # Snow and stone collar.
    cone("Collar", 0.60, 0.44, 0.26, (0.0, 0.12, 0.0), snow, mat, vertices=9, rot=(0, 0, 0.3))
    cone("CollarShade", 0.68, 0.57, 0.14, (0.02, 0.05, -0.03), snow_shade, mat, vertices=9, rot=(0, 0, 0.7))
    box("FootStone", (0.34, 0.18, 0.28), (-0.44, 0.09, 0.30), stone, mat, rot=(0, 0.5, 0))
    # Crystals: (name, radius, body height, tip height, x, z, tilt x, tilt z, color, tip color)
    specs = (
        ("Main", 0.23, 1.10, 0.52, 0.00, 0.00, 0.10, 0.03, pink, pink_light),
        ("Left", 0.16, 0.76, 0.38, -0.34, 0.08, 0.10, 0.34, lilac, pink_light),
        ("Right", 0.17, 0.84, 0.40, 0.34, -0.06, -0.14, -0.30, ice, cream),
        ("Front", 0.12, 0.52, 0.28, 0.14, 0.34, -0.30, -0.10, pink_light, cream),
        ("Back", 0.11, 0.48, 0.25, -0.22, -0.30, 0.26, 0.10, cream, pink_light),
    )
    for name, rad, body_h, tip_h, x, z, tx, tz, color, tip_color in specs:
        # tx leans the shard front/back (Blender X), tz leans it sideways
        # (Blender Y = depth axis). Axis is derived from the same Euler so the
        # body and its pointed tip stay joined.
        rot = (tx, tz, 0.0)
        axis = Euler(rot, "XYZ").to_matrix() @ Vector((0.0, 0.0, 1.0))
        base = Vector((x, z, 0.16))
        def along(distance):
            p = base + axis * distance
            return (p.x, p.z, p.y)
        cylinder("Body" + name, rad, body_h, along(body_h * 0.5), color, mat, vertices=6,
                 rot=rot, top_radius=rad * 0.78)
        cone("Tip" + name, rad * 0.78, 0.015, tip_h, along(body_h + tip_h * 0.5), tip_color, mat,
             vertices=6, rot=rot)
        # One pale highlight sliver along the front edge.
        box("Glint" + name, (rad * 0.34, body_h * 0.72, rad * 0.16),
            along(body_h * 0.52), tip_color, mat, rot=rot, bev=0.0)
    joined = join_all("PeaksStarCrystal")
    export("peaks-star-crystal.glb", joined)


clear()
summit_crown()
clear()
crystal_cluster()
print("DONE")
