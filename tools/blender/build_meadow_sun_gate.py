"""Build the Sunbeam Meadow hub (Meadow) read-pass models.

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe --background --python \
      tools/blender/build_meadow_sun_gate.py

Two project-generated low-poly GLBs, one vertex-colour surface each, so the
runtime pays one draw call per model family:

  godot/assets/models/meadow-sun-gate.glb
      A storybook sun gate that frames the existing Star Tree on the Meadow
      hub's main walking line: two pale stone pillars with slate bands, teal
      and gold medallions, a straight pale stone beam with gold and teal
      diamonds, two teal hanging banners, and a gold sun crest with twelve
      alternating gold and cream rays over a teal boss. Front faces +z (Godot),
      origin at ground centre. The centre stays open for the bowed main walk.
      Slim pillars (r 0.27->0.21 shaft, r 0.33 base) stand at Godot local x
      -2.54 and +3.0, so the low gate stays at least 1.25 m from the real PATHS
      centrelines, clear of PopPad2's 0.66 m disc, and every pickup sightline
      from the arrival stays open.

  godot/assets/models/meadow-sun-daisy.glb
      One Meadow-hub-only decoration family: a faceted golden sun daisy with
      a cream centre on a teal stem and leaves, standing in a pale stone
      collar with a slate pebble. Origin at ground centre.

Everything is built from primitives here; no third-party mesh, texture, image
or font is used. Colours are flat, in the Meadow hub's slate, teal, pale stone,
cream, gold and moss palette.
"""

import bpy
import math
import os
import random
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


def pillar(tag, x, mat, palette, rng):
    slate_deep, slate, teal, teal_light, pale, pale_light, cream, gold, gold_deep, moss, moss_light = palette
    # Slim pale octagonal pillar: a base sunk 0.10 m into the terrain so its
    # foot meets the slope (r 0.33, clear of PopPad2's 0.66 m disc), a slate
    # band, a r 0.27->0.21 shaft, two slate rings, a gold collar, a pale
    # capital and teal/gold medallions. Slim shafts keep every pickup sightline
    # from the arrival clear (pickup rays cross the gate plane at -2.904,
    # -2.171, -2.084 left and 3.079 right; pillar faces sit at -2.81..-2.21
    # and 3.22..3.88 world).
    cylinder("Base" + tag, 0.33, 0.52, (x, 0.16, 0.0), pale_light, mat, vertices=8)
    cylinder("BaseBand" + tag, 0.30, 0.16, (x, 0.48, 0.0), slate, mat, vertices=8)
    cylinder("Plinth" + tag, 0.28, 0.16, (x, 0.62, 0.0), pale, mat, vertices=8)
    cylinder("Shaft" + tag, 0.27, 4.80, (x, 3.12, 0.0), pale, mat, vertices=8, top_radius=0.21)
    cylinder("RingA" + tag, 0.325, 0.20, (x, 1.55, 0.0), slate, mat, vertices=8)
    cylinder("RingB" + tag, 0.30, 0.18, (x, 4.45, 0.0), slate_deep, mat, vertices=8)
    cylinder("Collar" + tag, 0.32, 0.16, (x, 5.58, 0.0), gold, mat, vertices=8)
    box("Capital" + tag, (0.70, 0.26, 0.78), (x, 5.86, 0.0), pale_light, mat)
    box("Medal" + tag, (0.34, 0.34, 0.10), (x, 3.05, 0.28), teal, mat, rot=(0, math.pi * 0.25, 0))
    box("MedalCore" + tag, (0.16, 0.16, 0.10), (x, 3.05, 0.33), gold, mat, rot=(0, math.pi * 0.25, 0))
    box("StudHi" + tag, (0.15, 0.15, 0.08), (x, 3.80, 0.275), cream, mat, rot=(0, math.pi * 0.25, 0))
    # One low inner moss tuft per pillar only: outer stones were removed so
    # the bases stay clear of PopPad2, PathLantern0 and FunPickup9's box.
    out = 1.0 if x > 0 else -1.0
    cone("MossLo" + tag, 0.19, 0.12, 0.14, (x - out * 0.26, 0.10, 0.38), moss_light, mat, vertices=7, rot=(0, 0, rng.random() * math.tau))


def sun_gate():
    rng = random.Random(0x370)
    mat = vertex_material("MeadowSunGateVertex")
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
        srgb("#6f8f52"),  # moss
        srgb("#8fae62"),  # moss light
    )
    slate_deep, slate, teal, teal_light, pale, pale_light, cream, gold, gold_deep, moss, moss_light = palette
    # Two slim pillars on the walk's shoulders. Authoring x -3.0 lands world
    # right (x 3.55) and +3.09 lands world left (x -2.54): both sit in the gaps
    # between pickup sightlines from the arrival (see pillar()).
    pillar("L", -3.0, mat, palette, rng)
    pillar("R", 3.09, mat, palette, rng)
    # Pale beam linking the capitals, centred at authoring x 0.045, with a
    # slate cap and cream ends.
    box("Beam", (6.79, 0.56, 0.72), (0.045, 6.28, 0.0), pale, mat)
    box("BeamCap", (6.92, 0.16, 0.84), (0.045, 6.64, 0.0), slate_deep, mat)
    box("BeamLip", (6.20, 0.14, 0.66), (0.045, 5.97, 0.0), slate, mat)
    for i, bx in enumerate((-2.15, 0.045, 2.25)):
        box("BeamDia%d" % i, (0.32, 0.32, 0.12), (bx, 6.28, 0.37), teal if i != 1 else gold, mat, rot=(0, math.pi * 0.25, 0))
        box("BeamDiaCore%d" % i, (0.15, 0.15, 0.10), (bx, 6.28, 0.43), cream if i == 1 else gold, mat, rot=(0, math.pi * 0.25, 0))
    for i, ex in enumerate((-3.23, 3.33)):
        box("BeamEnd%d" % i, (0.30, 0.70, 0.80), (ex, 6.30, 0.0), pale_light if i == 0 else cream, mat)
        box("BeamEndBand%d" % i, (0.34, 0.18, 0.84), (ex, 6.05, 0.0), gold_deep, mat)
    # Two teal banners hanging from the beam near the pillars, with gold hem
    # and a cream sun dot.
    for i, bx in enumerate((-2.05, 2.05)):
        box("Banner%d" % i, (0.62, 1.48, 0.10), (bx, 5.14, 0.44), teal, mat)
        box("BannerTop%d" % i, (0.72, 0.12, 0.14), (bx, 5.84, 0.44), slate_deep, mat)
        box("BannerHem%d" % i, (0.66, 0.14, 0.12), (bx, 4.44, 0.44), gold, mat)
        box("BannerStripe%d" % i, (0.10, 1.10, 0.08), (bx, 5.14, 0.51), teal_light, mat)
        cylinder("BannerDot%d" % i, 0.13, 0.10, (bx, 5.22, 0.55), cream, mat, vertices=8, rot=(math.pi * 0.5, 0, 0))
    # Moss on the beam shoulders.
    box("MossBeamL", (0.52, 0.14, 0.46), (-2.95, 6.66, 0.12), moss, mat, rot=(0, 0, 0.10))
    box("MossBeamR", (0.46, 0.12, 0.42), (2.90, 6.66, 0.10), moss_light, mat, rot=(0, 0, -0.08))
    # Gold sun crest over the beam centre, twelve alternating gold and cream
    # rays around a gold ring and teal boss.
    box("CrestSeat", (0.72, 0.34, 0.56), (0.0, 6.86, 0.05), pale_light, mat)
    cylinder("SunDisc", 0.92, 0.22, (0.0, 7.62, 0.16), gold, mat, vertices=16, rot=(math.pi * 0.5, 0, 0))
    cylinder("SunRing", 0.70, 0.16, (0.0, 7.62, 0.28), cream, mat, vertices=16, rot=(math.pi * 0.5, 0, 0))
    cylinder("SunBoss", 0.36, 0.14, (0.0, 7.62, 0.36), teal, mat, vertices=12, rot=(math.pi * 0.5, 0, 0))
    cylinder("SunCore", 0.17, 0.12, (0.0, 7.62, 0.43), gold_deep, mat, vertices=10, rot=(math.pi * 0.5, 0, 0))
    for i in range(12):
        phi = math.tau * float(i) / 12.0
        r = 1.13
        rx = math.sin(phi) * r
        ry = 7.62 + math.cos(phi) * r
        col = gold if i % 2 == 0 else cream
        box("Ray%d" % i, (0.18, 0.50, 0.16), (rx, ry, 0.18), col, mat, rot=(0, phi, 0))
        tip = 1.40
        tx = math.sin(phi) * tip
        ty = 7.62 + math.cos(phi) * tip
        cone("RayTip%d" % i, 0.11, 0.02, 0.30, (tx, ty, 0.18), gold_deep if i % 2 == 0 else gold, mat, vertices=5, rot=(0, phi, 0))
    # A small teal diamond finial on the crest top.
    box("CrestDia", (0.26, 0.26, 0.16), (0.0, 8.62, 0.16), teal, mat, rot=(0, math.pi * 0.25, 0))
    box("CrestDiaCore", (0.12, 0.12, 0.12), (0.0, 8.62, 0.22), gold, mat, rot=(0, math.pi * 0.25, 0))
    joined = join_all("MeadowSunGate")
    export("meadow-sun-gate.glb", joined)


def sun_daisy():
    mat = vertex_material("MeadowSunDaisyVertex")
    gold = srgb("#ffd86b")
    gold_deep = srgb("#e0a53a")
    cream = srgb("#fff4cf")
    teal = srgb("#2f8f9a")
    teal_light = srgb("#5dbdd0")
    slate = srgb("#4c7276")
    pale = srgb("#d9cfb6")
    moss = srgb("#6f8f52")
    # Pale stone collar with a slate pebble and a moss tuft.
    cylinder("Collar", 0.36, 0.14, (0.0, 0.07, 0.0), pale, mat, vertices=8, top_radius=0.30)
    sphere("Pebble", 0.13, (0.30, 0.08, 0.16), slate, mat, segs=6, rings=3, scale=(1.1, 0.7, 0.9))
    cone("Moss", 0.20, 0.10, 0.14, (-0.24, 0.10, -0.12), moss, mat, vertices=6)
    # Teal stem with two leaves.
    cylinder("Stem", 0.045, 0.64, (0.0, 0.46, 0.0), teal, mat, vertices=5, top_radius=0.036)
    box("LeafA", (0.30, 0.055, 0.14), (0.18, 0.36, 0.04), teal_light, mat, rot=(0, 0.55, 0.10))
    box("LeafB", (0.26, 0.050, 0.13), (-0.16, 0.44, -0.02), teal, mat, rot=(0, -0.50, -0.08))
    # Sun daisy head: eight faceted gold petals around a cream centre, facing
    # the walk with a slight tilt.
    for i in range(8):
        phi = math.tau * float(i) / 8.0
        r = 0.24
        px = math.sin(phi) * r
        py = 0.86 + math.cos(phi) * r
        box("Petal%d" % i, (0.15, 0.30, 0.09), (px, py, 0.02 + 0.018 * (i % 2)), gold if i % 2 == 0 else gold_deep, mat, rot=(0.16, phi, 0))
    cylinder("Heart", 0.16, 0.12, (0.0, 0.86, 0.07), cream, mat, vertices=10, rot=(math.pi * 0.5, 0, 0))
    cylinder("HeartDot", 0.08, 0.10, (0.0, 0.86, 0.14), gold_deep, mat, vertices=8, rot=(math.pi * 0.5, 0, 0))
    # A second smaller back ring of petals so the flower has depth from the side.
    for i in range(6):
        phi = math.tau * float(i) / 6.0 + 0.3
        r = 0.20
        px = math.sin(phi) * r
        py = 0.86 + math.cos(phi) * r
        box("BackPetal%d" % i, (0.12, 0.22, 0.08), (px, py, -0.09), gold_deep, mat, rot=(-0.20, phi, 0))
    joined = join_all("MeadowSunDaisy")
    export("meadow-sun-daisy.glb", joined)


clear()
sun_gate()
clear()
sun_daisy()
print("DONE")
