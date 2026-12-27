"""Build the Market look-pass models (piece 372).

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe --background --python \
      tools/blender/build_market_lantern.py

Two project-generated low-poly GLBs, one vertex-colour surface each, so the
runtime pays one draw call per model family:

  godot/assets/models/market-lantern-spire.glb
      A storybook market lantern spire for the south-west shoulder of the
      worked-earth aisle entry: an octagonal pale stone base (0.66 m tall, base
      radius 0.55 m, bottom 0.14 m below origin) with a slate band and teal/
      gold diamonds, a slim tapered pale stone shaft with slate rings, gold
      collars and teal/gold diamond medallions, a four-post teal lantern house
      on a slate frame holding one warm gold faceted lantern, a three-band
      teal/cream/teal square pyramidal awning roof (eave half-width 1.30 m)
      with gold corner beads and hanging cream drops, four teal banners with
      gold hems and cream dots under the eaves, and a gold, cream and teal
      eight-ray star medallion above the roof. Front and back carry the same
      star, banners and diamonds. The model extends 9.255 m above the origin
      (9.395 m overall including the 0.14 m below) and is about 2.69 m wide at
      the eave beads; no arch or opening is built. Origin at ground centre.
      Built from primitives only; no third-party mesh, texture, image or font.

  godot/assets/models/market-spice-jar.glb
      One market-only decoration family: a faceted teal spice jar with a cream
      belly band, slate neck, gold lid and knob, gold star medallions front
      and back, standing in a pale stone collar (radius 0.36 m, bottom 0.02 m
      below origin) beside two small gold coins and a slate pebble. About
      1.12 m tall at scale 1.0, footprint radius 0.394 m. Origin at ground
      centre. Colours are flat, in the Market's slate, teal, pale stone, cream
      and gold palette.
"""

import bpy
import math
import os
from mathutils import Matrix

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


def sphere(name, radius, at, color, mat, segs=8, rings=4, scale=(1.0, 1.0, 1.0), rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings, radius=radius,
                                         location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = (scale[0], scale[2], scale[1])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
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


def market_lantern_spire():
    mat = vertex_material("MarketLanternSpireVertex")
    palette = (
        srgb("#36565d"),  # deep slate teal
        srgb("#4c7276"),  # slate
        srgb("#2f8f9a"),  # teal
        srgb("#5dbdd0"),  # teal light
        srgb("#cfc4a8"),  # pale stone
        srgb("#e8dec4"),  # pale stone light
        srgb("#f6e9c9"),  # cream
        srgb("#efd27a"),  # gold
        srgb("#d9a441"),  # gold deep
        srgb("#ffd88c"),  # warm lantern
    )
    slate_deep, slate, teal, teal_light, pale, pale_light, cream, gold, gold_deep, warm = palette

    # Octagonal stone base, bottom sunk 0.14 m so it meets the sloping ground.
    cylinder("Base", 0.55, 0.66, (0.0, 0.19, 0.0), pale_light, mat, vertices=8, top_radius=0.50)
    cylinder("BaseBand", 0.47, 0.15, (0.0, 0.54, 0.0), slate, mat, vertices=8, top_radius=0.45)
    cylinder("Plinth", 0.42, 0.26, (0.0, 0.70, 0.0), pale, mat, vertices=8, top_radius=0.37)
    for side in (1.0, -1.0):
        box("BaseDiaF%d" % (0 if side > 0 else 1), (0.22, 0.22, 0.07),
            (0.0, 0.66, side * 0.395), teal, mat, rot=(0, math.pi * 0.25, 0))
        box("BaseDiaCoreF%d" % (0 if side > 0 else 1), (0.11, 0.11, 0.08),
            (0.0, 0.66, side * 0.415), gold, mat, rot=(0, math.pi * 0.25, 0))
        box("BaseDiaS%d" % (0 if side > 0 else 1), (0.07, 0.22, 0.22),
            (side * 0.395, 0.66, 0.0), teal, mat, rot=(math.pi * 0.25, 0, 0))
        box("BaseDiaCoreS%d" % (0 if side > 0 else 1), (0.08, 0.11, 0.11),
            (side * 0.415, 0.66, 0.0), gold, mat, rot=(math.pi * 0.25, 0, 0))

    # Pale stone shaft with slate rings, gold collars and diamond medallions.
    cylinder("Shaft", 0.25, 4.08, (0.0, 2.86, 0.0), pale, mat, vertices=8, top_radius=0.17)
    cylinder("RingLow", 0.275, 0.18, (0.0, 1.32, 0.0), slate, mat, vertices=8)
    cylinder("RingMid", 0.245, 0.16, (0.0, 2.68, 0.0), slate_deep, mat, vertices=8)
    cylinder("RingHigh", 0.21, 0.16, (0.0, 4.26, 0.0), slate, mat, vertices=8)
    cylinder("Collar", 0.205, 0.14, (0.0, 4.76, 0.0), gold, mat, vertices=8)
    for side in (1.0, -1.0):
        box("ShaftDiaA%d" % (0 if side > 0 else 1), (0.20, 0.20, 0.06),
            (0.0, 2.02, side * 0.245), teal, mat, rot=(0, math.pi * 0.25, 0))
        box("ShaftDiaCoreA%d" % (0 if side > 0 else 1), (0.10, 0.10, 0.07),
            (0.0, 2.02, side * 0.260), gold, mat, rot=(0, math.pi * 0.25, 0))
        box("ShaftDiaB%d" % (0 if side > 0 else 1), (0.17, 0.17, 0.055),
            (0.0, 3.55, side * 0.215), teal_light, mat, rot=(0, math.pi * 0.25, 0))
        box("ShaftDiaCoreB%d" % (0 if side > 0 else 1), (0.085, 0.085, 0.065),
            (0.0, 3.55, side * 0.228), cream, mat, rot=(0, math.pi * 0.25, 0))
        box("ShaftDiaX%d" % (0 if side > 0 else 1), (0.06, 0.19, 0.19),
            (side * 0.235, 2.98, 0.0), teal, mat, rot=(math.pi * 0.25, 0, 0))
        box("ShaftDiaCoreX%d" % (0 if side > 0 else 1), (0.07, 0.10, 0.10),
            (side * 0.250, 2.98, 0.0), gold, mat, rot=(math.pi * 0.25, 0, 0))

    # Four-post lantern house on a square slate frame at y 4.92..5.52.
    cylinder("DeckCap", 0.27, 0.14, (0.0, 4.92, 0.0), gold_deep, mat, vertices=8, top_radius=0.23)
    for side in (1.0, -1.0):
        box("FrameF%d" % (0 if side > 0 else 1), (1.30, 0.10, 0.10),
            (0.0, 4.95, side * 0.55), slate_deep, mat)
        box("FrameS%d" % (0 if side > 0 else 1), (0.10, 0.10, 1.30),
            (side * 0.55, 4.95, 0.0), slate_deep, mat)
    for sx in (1.0, -1.0):
        for sz in (1.0, -1.0):
            tag = "%s%s" % ("A" if sx > 0 else "B", "A" if sz > 0 else "B")
            cylinder("Post" + tag, 0.055, 0.60, (sx * 0.55, 5.24, sz * 0.55), teal, mat, vertices=6)
            sphere("PostBeadLo" + tag, 0.075, (sx * 0.55, 4.96, sz * 0.55), gold, mat, segs=6, rings=3)
            sphere("PostBeadHi" + tag, 0.075, (sx * 0.55, 5.52, sz * 0.55), gold, mat, segs=6, rings=3)
    # The big warm lantern inside the house.
    cylinder("LanternCord", 0.026, 0.34, (0.0, 5.44, 0.0), slate_deep, mat, vertices=5)
    sphere("LanternGlow", 0.255, (0.0, 5.13, 0.0), warm, mat, segs=8, rings=4, scale=(1.0, 1.14, 1.0))
    cylinder("LanternBand", 0.262, 0.08, (0.0, 5.13, 0.0), gold, mat, vertices=10)
    cylinder("LanternTop", 0.13, 0.09, (0.0, 5.43, 0.0), slate_deep, mat, vertices=7, top_radius=0.07)
    cylinder("LanternBottom", 0.13, 0.09, (0.0, 4.84, 0.0), gold_deep, mat, vertices=7, top_radius=0.07)

    # Three-band square pyramidal awning roof: teal, cream, teal, with gold
    # corner beads and four small hanging corner beads.
    # 625: the eave half-width drops from 1.30 to 1.02 m (the roof, corner
    # beads, drops and banners narrow together, the star shrinks with them),
    # so in the 170-06 boot camera the spire fits the 93 px gap between the
    # Cove and Grove name plate frames with ~6 px clear each side. No vertex
    # count, material or origin changes; the base, shaft, lantern house and
    # heights are untouched.
    s2 = math.sqrt(2.0)
    cone("RoofLow", 1.02 * s2, 0.74 * s2, 0.32, (0.0, 5.68, 0.0), teal, mat, vertices=4, rot=(0, 0, math.pi * 0.25))
    cone("RoofMid", 0.74 * s2, 0.42 * s2, 0.32, (0.0, 6.00, 0.0), cream, mat, vertices=4, rot=(0, 0, math.pi * 0.25))
    cone("RoofHigh", 0.42 * s2, 0.06 * s2, 0.38, (0.0, 6.35, 0.0), teal, mat, vertices=4, rot=(0, 0, math.pi * 0.25))
    cylinder("RoofRidge", 0.10, 0.12, (0.0, 6.56, 0.0), gold, mat, vertices=6, top_radius=0.05)
    for sx in (1.0, -1.0):
        for sz in (1.0, -1.0):
            tag = "%s%s" % ("A" if sx > 0 else "B", "A" if sz > 0 else "B")
            sphere("EaveBead" + tag, 0.095, (sx * 0.96, 5.52, sz * 0.96), gold, mat, segs=6, rings=3)
            cylinder("EaveCord" + tag, 0.020, 0.34, (sx * 0.90, 5.33, sz * 0.90), slate_deep, mat, vertices=5)
            sphere("EaveDrop" + tag, 0.085, (sx * 0.90, 5.12, sz * 0.90), cream, mat, segs=6, rings=3)

    # Four teal banners with gold hems and cream dots, hanging under the eaves
    # front and back on either side of the lantern house.
    for sx in (1.0, -1.0):
        for sz in (1.0, -1.0):
            tag = "%s%s" % ("A" if sx > 0 else "B", "A" if sz > 0 else "B")
            bz = sz * 0.69
            box("Banner" + tag, (0.34, 1.26, 0.06), (sx * 0.66, 4.82, bz), teal, mat)
            box("BannerTop" + tag, (0.40, 0.11, 0.085), (sx * 0.66, 5.43, bz), slate_deep, mat)
            box("BannerHem" + tag, (0.38, 0.14, 0.08), (sx * 0.66, 4.20, bz), gold, mat)
            box("BannerStripe" + tag, (0.065, 0.94, 0.065), (sx * 0.66, 4.82, bz + sz * 0.015), teal_light, mat)
            cylinder("BannerDot" + tag, 0.060, 0.075, (sx * 0.66, 4.95, bz + sz * 0.025),
                     cream, mat, vertices=8, rot=(math.pi * 0.5, 0, 0))

    # Gold and cream eight-ray star medallion above the roof, readable from
    # both +z and -z.
    cylinder("StarPost", 0.062, 0.46, (0.0, 6.78, 0.0), slate_deep, mat, vertices=6)
    cylinder("StarDisc", 0.58, 0.20, (0.0, 7.74, 0.0), gold, mat, vertices=16, rot=(math.pi * 0.5, 0, 0))
    cylinder("StarRing", 0.42, 0.25, (0.0, 7.74, 0.0), cream, mat, vertices=16, rot=(math.pi * 0.5, 0, 0))
    cylinder("StarBoss", 0.24, 0.29, (0.0, 7.74, 0.0), teal, mat, vertices=12, rot=(math.pi * 0.5, 0, 0))
    cylinder("StarCore", 0.11, 0.33, (0.0, 7.74, 0.0), gold_deep, mat, vertices=10, rot=(math.pi * 0.5, 0, 0))
    for i in range(8):
        phi = math.tau * float(i) / 8.0
        r = 0.74
        rx = math.sin(phi) * r
        ry = 7.74 + math.cos(phi) * r
        col = gold if i % 2 == 0 else cream
        box("StarRay%d" % i, (0.15, 0.44, 0.14), (rx, ry, 0.0), col, mat, rot=(0, phi, 0))
        tip = 0.95
        tx = math.sin(phi) * tip
        ty = 7.74 + math.cos(phi) * tip
        cone("StarTip%d" % i, 0.09, 0.02, 0.24, (tx, ty, 0.0), gold_deep if i % 2 == 0 else gold,
             mat, vertices=5, rot=(0, phi, 0))
    box("StarDia", (0.20, 0.20, 0.14), (0.0, 8.99, 0.0), teal, mat, rot=(0, math.pi * 0.25, 0))
    box("StarDiaCore", (0.09, 0.09, 0.12), (0.0, 8.99, 0.0), gold, mat, rot=(0, math.pi * 0.25, 0))
    sphere("StarFinal", 0.085, (0.0, 9.17, 0.0), gold, mat, segs=6, rings=3)

    joined = join_all("MarketLanternSpire")
    export("market-lantern-spire.glb", joined)


def market_spice_jar():
    mat = vertex_material("MarketSpiceJarVertex")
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

    # Pale stone collar, bottom 0.02 m below origin, with a slate pebble and
    # two little gold market coins.
    cylinder("Collar", 0.36, 0.14, (0.0, 0.05, 0.0), pale, mat, vertices=8, top_radius=0.30)
    sphere("Pebble", 0.085, (0.25, 0.055, 0.14), slate, mat, segs=6, rings=3, scale=(1.1, 0.7, 0.9))
    cylinder("CoinLow", 0.075, 0.035, (-0.22, 0.038, 0.18), gold, mat, vertices=10)
    cylinder("CoinHigh", 0.070, 0.035, (-0.24, 0.074, 0.17), gold_deep, mat, vertices=10)
    # Faceted teal jar with dark foot, cream belly band, slate neck and gold lid.
    cylinder("JarFoot", 0.21, 0.12, (0.0, 0.17, 0.0), teal_deep, mat, vertices=8, top_radius=0.24)
    cylinder("JarBody", 0.22, 0.34, (0.0, 0.35, 0.0), teal, mat, vertices=8, top_radius=0.31)
    cylinder("JarBand", 0.315, 0.12, (0.0, 0.54, 0.0), cream, mat, vertices=8)
    cylinder("JarShoulder", 0.31, 0.24, (0.0, 0.70, 0.0), teal, mat, vertices=8, top_radius=0.16)
    cylinder("JarNeck", 0.14, 0.10, (0.0, 0.86, 0.0), slate_deep, mat, vertices=8)
    cylinder("JarLid", 0.20, 0.10, (0.0, 0.94, 0.0), gold, mat, vertices=8, top_radius=0.12)
    cylinder("JarLidRim", 0.19, 0.04, (0.0, 0.985, 0.0), gold_deep, mat, vertices=8)
    sphere("JarKnob", 0.075, (0.0, 1.055, 0.0), gold, mat, segs=6, rings=3, scale=(1.0, 0.85, 1.0))
    # Gold eight-point star medallions on the jar's front and back.
    for side in (1.0, -1.0):
        tag = "F" if side > 0 else "B"
        cylinder("Medal" + tag, 0.105, 0.06, (0.0, 0.40, side * 0.285), gold, mat, vertices=8, rot=(math.pi * 0.5, 0, 0))
        cylinder("MedalCore" + tag, 0.060, 0.07, (0.0, 0.40, side * 0.293), teal, mat, vertices=8,
                 rot=(math.pi * 0.5, 0, math.pi * 0.125))
        cylinder("MedalDot" + tag, 0.026, 0.078, (0.0, 0.40, side * 0.298), cream, mat, vertices=6,
                 rot=(math.pi * 0.5, 0, 0))
    # A small cream tag tied at the neck, with a teal diamond.
    box("Tag", (0.16, 0.20, 0.045), (0.27, 0.73, 0.15), cream, mat, rot=(0.15, 0.0, 0.35))
    box("TagDia", (0.08, 0.08, 0.05), (0.28, 0.73, 0.17), teal, mat, rot=(0.15, math.pi * 0.25, 0.35))

    joined = join_all("MarketSpiceJar")
    export("market-spice-jar.glb", joined)


clear()
market_lantern_spire()
clear()
market_spice_jar()
print("DONE")
