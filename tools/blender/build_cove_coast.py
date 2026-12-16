"""Build the Pebblecount Cove coast and harbour models (piece 356).

Run with:
  ./.toolchain/blender-4.5.3-windows-x64/blender.exe --background --python \
      tools/blender/build_cove_coast.py

Project-generated low-poly GLBs, one vertex-colour surface each, flat-shaded
storybook cut-paper look. No third-party mesh, texture, image or font is used.

  godot/assets/models/cove-sea.glb
      A wide flat sea ring with radial colour bands: pale foam at the shore,
      bright shallow turquoise, then teal and deep blue to the horizon.
      Origin at sea level, radius 44..250 m.
  godot/assets/models/cove-rock-shelf.glb
      A low layered rock shelf with a tide pool and moss. Origin at base.
  godot/assets/models/cove-sea-rock.glb
      A rounded sea stack with a wet foot and weed. Origin at base.
  godot/assets/models/cove-driftwood.glb
      A weathered log with a branch stub and weed. Origin at ground centre.
  godot/assets/models/cove-weed.glb
      A clump of kelp blades with air bladders. Origin at ground centre.
  godot/assets/models/cove-shell.glb
      A scallop shell and a small spiral shell. Origin at ground centre.
  godot/assets/models/cove-jetty.glb
      A low timber jetty: deck, posts, braces, mooring posts, ladder, crate
      and a small lamp. Long axis along x, deck top at y = 0.
  godot/assets/models/cove-rowboat.glb
      A small rowboat pulled up: cream hull, coral stripe, teal bottom, two
      thwarts and oars. Long axis along x, keel at y = 0.
  godot/assets/models/cove-net-pole.glb
      A timber net pole with a crossbar, hanging net, floats, rope and basket.
      Origin at ground centre, about 2.4 m tall.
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
    # axis before export.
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


def sea_ring(name, r0, r1, color, mat, segments=48):
    verts = []
    faces = []
    for i in range(segments):
        a = math.tau * i / segments
        verts.append((math.cos(a) * r0, 0.0, math.sin(a) * r0))
        verts.append((math.cos(a) * r1, 0.0, math.sin(a) * r1))
    for i in range(segments):
        j = (i + 1) % segments
        a0 = i * 2
        b0 = i * 2 + 1
        a1 = j * 2
        b1 = j * 2 + 1
        faces.append((a0, a1, b1, b0))
    return prism(name, verts, faces, color, mat)


def cove_sea():
    mat = vertex_material("CoveSeaVertex")
    bands = (
        (44.0, 55.0, "#b8f2e6"),
        (55.0, 64.0, "#6fdcd4"),
        (64.0, 78.0, "#3fc0c8"),
        (78.0, 100.0, "#2fa3bd"),
        (100.0, 145.0, "#2a83ad"),
        (145.0, 200.0, "#256f9c"),
        (200.0, 250.0, "#22618e"),
    )
    for i, (r0, r1, hex_color) in enumerate(bands):
        sea_ring("SeaBand%d" % i, r0, r1, srgb(hex_color), mat)
    joined = join_all("CoveSea")
    export("cove-sea.glb", joined)


def rock_shelf():
    mat = vertex_material("CoveRockShelfVertex")
    wet = srgb("#4a5a63")
    mid = srgb("#6f7f86")
    top = srgb("#9aa8a6")
    moss = srgb("#6f9a7a")
    moss_light = srgb("#8ab58a")
    pool = srgb("#4fc7c9")
    pool_rim = srgb("#c8e8e0")
    barnacle = srgb("#e8e2c8")

    box("ShelfBase", (3.6, 0.34, 2.4), (0.0, 0.17, 0.0), wet, mat, rot=(0, 0, 0.06), bev=0.08)
    box("ShelfMid", (3.1, 0.30, 2.0), (0.10, 0.45, -0.05), mid, mat, rot=(0, 0, -0.10), bev=0.08)
    box("ShelfTop", (2.5, 0.24, 1.55), (-0.15, 0.70, 0.08), top, mat, rot=(0, 0, 0.14), bev=0.08)
    # Moss cushions on the top slab.
    for i, (x, z, sx, sz, color) in enumerate(((-0.75, 0.25, 1.1, 0.75, moss),
                                               (0.55, -0.30, 0.95, 0.65, moss_light),
                                               (-0.20, -0.45, 0.75, 0.55, moss))):
        sphere("ShelfMoss%d" % i, 0.24, (x, 0.82, z), color, mat, segs=8, rings=4,
               scale=(sx, 0.22, sz))
    # A shallow tide pool in the top slab.
    cylinder("PoolRim", 0.46, 0.05, (0.42, 0.825, 0.10), pool_rim, mat, vertices=12)
    cylinder("Pool", 0.38, 0.06, (0.42, 0.835, 0.10), pool, mat, vertices=12)
    # Barnacles on the wet foot.
    for i, (x, z) in enumerate(((-1.45, 0.95), (-1.20, 1.05), (1.35, -0.85), (1.10, -1.00))):
        sphere("Barnacle%d" % i, 0.07, (x, 0.20, z), barnacle, mat, segs=6, rings=3)
    # A small loose stone at the foot.
    sphere("FootStone", 0.22, (1.55, 0.16, 0.85), mid, mat, segs=7, rings=4, scale=(1.1, 0.7, 0.9))
    joined = join_all("CoveRockShelf")
    export("cove-rock-shelf.glb", joined)


def sea_rock():
    mat = vertex_material("CoveSeaRockVertex")
    wet = srgb("#3f4f58")
    mid = srgb("#5f7078")
    top = srgb("#93a3a2")
    weed = srgb("#4f7a5a")
    barnacle = srgb("#e8e2c8")

    sphere("RockFoot", 0.85, (0.0, 0.35, 0.0), wet, mat, segs=9, rings=5, scale=(1.0, 0.55, 0.9))
    sphere("RockMid", 0.70, (0.05, 0.85, 0.02), mid, mat, segs=9, rings=5, scale=(0.95, 0.85, 0.9))
    sphere("RockTop", 0.48, (-0.04, 1.28, 0.0), top, mat, segs=8, rings=4, scale=(1.0, 0.72, 0.95))
    for i, (x, z, yaw) in enumerate(((-0.55, 0.35, 0.4), (0.50, 0.45, -0.5), (0.15, -0.55, 1.1))):
        box("RockWeed%d" % i, (0.42, 0.07, 0.16), (x, 0.12, z), weed, mat, rot=(0, 0, yaw), bev=0.02)
    for i, (x, y, z) in enumerate(((0.55, 0.55, 0.35), (-0.45, 0.70, 0.42), (0.20, 0.95, 0.45))):
        sphere("RockBarnacle%d" % i, 0.065, (x, y, z), barnacle, mat, segs=6, rings=3)
    joined = join_all("CoveSeaRock")
    export("cove-sea-rock.glb", joined)


def driftwood():
    mat = vertex_material("CoveDriftwoodVertex")
    pale = srgb("#d8cdb4")
    shade = srgb("#b8a888")
    end = srgb("#a89a7c")
    crack = srgb("#8f8268")
    weed = srgb("#4f7a5a")

    cylinder("Log", 0.15, 2.4, (0.0, 0.16, 0.0), pale, mat, vertices=9, rot=(0, math.pi * 0.5, 0))
    cylinder("LogEndA", 0.13, 0.07, (1.22, 0.16, 0.0), end, mat, vertices=9, rot=(0, math.pi * 0.5, 0))
    cylinder("LogEndB", 0.13, 0.07, (-1.22, 0.16, 0.0), end, mat, vertices=9, rot=(0, math.pi * 0.5, 0))
    cylinder_between("Branch", (0.45, 0.24, 0.04), (0.85, 0.56, 0.26), 0.06, shade, mat, vertices=7)
    box("Crack", (1.15, 0.025, 0.05), (0.10, 0.305, 0.02), crack, mat, rot=(0, 0, 0.05))
    box("WeedStrand", (0.95, 0.035, 0.13), (-0.35, 0.325, 0.10), weed, mat, rot=(0, 0, 0.38), bev=0.01)
    sphere("Knot", 0.10, (-0.55, 0.28, 0.0), shade, mat, segs=7, rings=4, scale=(1.0, 0.8, 1.0))
    joined = join_all("CoveDriftwood")
    export("cove-driftwood.glb", joined)


def weed():
    mat = vertex_material("CoveWeedVertex")
    dark = srgb("#3f6b4a")
    mid = srgb("#5a8a5c")
    light = srgb("#6f9a62")
    bladder = srgb("#c8d98a")

    sphere("WeedBase", 0.28, (0.0, 0.10, 0.0), dark, mat, segs=8, rings=4, scale=(1.2, 0.4, 1.0))
    blades = (
        (-0.22, 0.0, 0.0, 0.62, 0.22, dark),
        (-0.08, 0.12, 0.35, 0.72, -0.18, mid),
        (0.06, -0.10, -0.30, 0.68, 0.16, light),
        (0.20, 0.06, 0.55, 0.58, -0.24, dark),
        (-0.02, 0.22, -0.45, 0.52, 0.20, mid),
        (0.14, -0.20, 0.15, 0.50, -0.12, light),
        (-0.18, -0.16, -0.15, 0.46, 0.26, dark),
    )
    for i, (x, z, yaw, height, tilt, color) in enumerate(blades):
        box("Blade%d" % i, (0.11, height, 0.035), (x, 0.10 + height * 0.5, z), color, mat,
            rot=(tilt, 0, yaw), bev=0.015)
    for i, (x, y, z) in enumerate(((-0.10, 0.62, 0.16), (0.10, 0.56, -0.12), (0.24, 0.48, 0.10))):
        sphere("Bladder%d" % i, 0.065, (x, y, z), bladder, mat, segs=6, rings=3)
    joined = join_all("CoveWeed")
    export("cove-weed.glb", joined)


def shell():
    mat = vertex_material("CoveShellVertex")
    cream = srgb("#f4e6cc")
    rib = srgb("#e8a89a")
    shade = srgb("#d9c4a4")
    spiral = srgb("#e8c9a0")
    spiral_dark = srgb("#d9a878")

    cylinder("ScallopBody", 0.22, 0.06, (0.0, 0.04, 0.0), cream, mat, vertices=10)
    for i, yaw in enumerate((-0.62, -0.31, 0.0, 0.31, 0.62)):
        color = rib if i % 2 == 0 else cream
        box("ScallopRib%d" % i, (0.065, 0.05, 0.36), (math.sin(yaw) * 0.17, 0.065, -0.16 + math.cos(yaw) * 0.17),
            color, mat, rot=(0, 0, yaw), bev=0.01)
    cylinder("ScallopHinge", 0.10, 0.07, (0.0, 0.045, -0.20), shade, mat, vertices=8)
    # A small spiral shell beside the scallop.
    sphere("SpiralA", 0.10, (0.34, 0.07, 0.12), spiral, mat, segs=8, rings=4, scale=(1.0, 0.7, 1.0))
    sphere("SpiralB", 0.07, (0.40, 0.10, 0.17), spiral_dark, mat, segs=7, rings=3, scale=(1.0, 0.7, 1.0))
    sphere("SpiralC", 0.045, (0.44, 0.13, 0.20), spiral, mat, segs=6, rings=3)
    joined = join_all("CoveShell")
    export("cove-shell.glb", joined)


def jetty():
    mat = vertex_material("CoveJettyVertex")
    plank_a = srgb("#b08a5e")
    plank_b = srgb("#a07a52")
    plank_c = srgb("#b8926a")
    beam = srgb("#5f4733")
    post = srgb("#6b4f38")
    post_light = srgb("#7a5a3e")
    wet = srgb("#3f4f45")
    rope = srgb("#d8c08a")
    lamp = srgb("#ffe6a0")
    crate = srgb("#a07a52")
    crate_lid = srgb("#c09a6a")

    # Deck planks: 12 planks along x, each 0.92 m wide with a small gap.
    for i in range(12):
        x = -5.5 + i * 1.0
        color = (plank_a, plank_b, plank_c)[i % 3]
        box("Plank%d" % i, (0.92, 0.14, 2.4), (x, -0.07, 0.0), color, mat, bev=0.02)
    # Stringers under the deck.
    for side in (-1.0, 1.0):
        box("Stringer%+d" % side, (12.0, 0.16, 0.18), (0.0, -0.22, side * 0.85), beam, mat, bev=0.02)
    # Post pairs with cross-beams and wet feet.
    for i, x in enumerate((-5.4, -3.2, -1.0, 1.2, 3.4, 5.6)):
        for side in (-1.0, 1.0):
            cylinder("Post%d%+d" % (i, side), 0.13, 2.9, (x, -1.45, side * 1.05), post, mat, vertices=8)
            cylinder("PostFoot%d%+d" % (i, side), 0.155, 0.5, (x, -2.65, side * 1.05), wet, mat, vertices=8)
        box("CrossBeam%d" % i, (0.16, 0.14, 2.3), (x, -0.45, 0.0), beam, mat, bev=0.02)
    # Mooring posts at the far end with rope coils.
    for side in (-1.0, 1.0):
        cylinder("Mooring%+d" % side, 0.16, 1.3, (5.6, 0.55, side * 1.05), post_light, mat, vertices=8)
        cylinder("RopeCoil%+d" % side, 0.23, 0.09, (5.6, 0.86, side * 1.05), rope, mat, vertices=10)
        cylinder("RopeCoilTop%+d" % side, 0.20, 0.08, (5.6, 0.97, side * 1.05), rope, mat, vertices=10)
    # Ladder on the near side.
    for i, x in enumerate((3.15, 3.65)):
        box("LadderRail%d" % i, (0.08, 1.6, 0.08), (x, -0.70, -1.38), post_light, mat, bev=0.015)
    for i, y in enumerate((-0.25, -0.75, -1.25)):
        box("LadderRung%d" % i, (0.50, 0.06, 0.06), (3.40, y, -1.38), post_light, mat, bev=0.01)
    # A small crate on the deck.
    box("Crate", (0.62, 0.50, 0.62), (-3.5, 0.25, 0.35), crate, mat, rot=(0, 0, 0.12), bev=0.04)
    box("CrateLid", (0.66, 0.07, 0.66), (-3.5, 0.52, 0.35), crate_lid, mat, rot=(0, 0, 0.12), bev=0.02)
    # A short lamp post at the far end.
    cylinder("LampPost", 0.055, 1.15, (5.15, 0.575, 0.85), post_light, mat, vertices=7)
    sphere("LampOrb", 0.15, (5.15, 1.22, 0.85), lamp, mat, segs=8, rings=4)
    cylinder("LampCap", 0.12, 0.06, (5.15, 1.38, 0.85), beam, mat, vertices=8)
    joined = join_all("CoveJetty")
    export("cove-jetty.glb", joined)


def rowboat():
    mat = vertex_material("CoveRowboatVertex")
    cream = srgb("#f0e6d2")
    cream_shade = srgb("#e8dcc4")
    coral = srgb("#d9614e")
    teal = srgb("#3f8f96")
    wood = srgb("#b08a5e")
    oar = srgb("#c8a878")
    blade = srgb("#d8b888")
    rope = srgb("#d8c08a")

    # Teal bottom.
    box("BoatBottom", (2.2, 0.10, 0.72), (0.0, 0.08, 0.0), teal, mat, bev=0.04)
    # Flared side planks.
    for side in (-1.0, 1.0):
        box("BoatSide%+d" % side, (2.3, 0.42, 0.10), (0.0, 0.34, side * 0.50), cream, mat,
            rot=(side * 0.22, 0, 0), bev=0.03)
        box("BoatGunwale%+d" % side, (2.45, 0.08, 0.13), (0.0, 0.58, side * 0.56), coral, mat,
            rot=(side * 0.12, 0, 0), bev=0.02)
    # Stern transom.
    box("BoatStern", (0.10, 0.42, 0.95), (-1.15, 0.34, 0.0), cream_shade, mat, bev=0.03)
    # Bow wedge.
    bow_verts = [
        (1.0, 0.05, -0.42), (1.0, 0.05, 0.42), (1.55, 0.30, 0.0),
        (1.0, 0.56, -0.48), (1.0, 0.56, 0.48), (1.55, 0.42, 0.0),
    ]
    bow_faces = [
        (0, 2, 1), (3, 4, 5),
        (0, 1, 4, 3), (1, 2, 5, 4), (2, 0, 3, 5),
    ]
    prism("BoatBow", bow_verts, bow_faces, cream, mat)
    # Coral bow stripe.
    box("BowStripe", (0.52, 0.08, 0.12), (1.28, 0.50, 0.0), coral, mat, rot=(0, 0, 0.0), bev=0.02)
    # Thwarts.
    for i, x in enumerate((-0.45, 0.35)):
        box("Thwart%d" % i, (0.28, 0.07, 0.95), (x, 0.46, 0.0), wood, mat, bev=0.02)
    # Oars lying across the thwarts.
    for i, (z, yaw) in enumerate(((-0.18, 0.12), (0.20, -0.10))):
        cylinder("OarShaft%d" % i, 0.035, 2.0, (0.0, 0.54, z), oar, mat, vertices=7,
                 rot=(0, math.pi * 0.5, yaw))
        box("OarBlade%d" % i, (0.46, 0.04, 0.17), (0.95, 0.54, z + yaw * 0.9), blade, mat,
            rot=(0, 0, yaw), bev=0.015)
    # Rope coil at the bow.
    cylinder("BowRope", 0.16, 0.06, (1.12, 0.60, 0.0), rope, mat, vertices=10)
    cylinder("BowRopeTop", 0.11, 0.06, (1.12, 0.66, 0.0), rope, mat, vertices=10)
    joined = join_all("CoveRowboat")
    export("cove-rowboat.glb", joined)


def net_pole():
    mat = vertex_material("CoveNetPoleVertex")
    post = srgb("#7a5a3e")
    post_light = srgb("#8a6a4a")
    stone = srgb("#6f7f86")
    net = srgb("#cfe3d6")
    net_dark = srgb("#a8c8b8")
    float_coral = srgb("#e8784f")
    rope = srgb("#d8c08a")
    basket = srgb("#b08a5e")
    basket_dark = srgb("#8a6a4a")

    cylinder("Pole", 0.075, 2.4, (0.0, 1.2, 0.0), post, mat, vertices=8)
    for i, x in enumerate((-0.13, 0.13)):
        sphere("FootStone%d" % i, 0.14, (x, 0.08, 0.05), stone, mat, segs=7, rings=4, scale=(1.0, 0.7, 0.9))
    box("Crossbar", (1.3, 0.09, 0.09), (0.0, 2.15, 0.0), post_light, mat, bev=0.02)
    # Hanging net panel with a diamond lattice.
    box("NetPanel", (1.05, 1.25, 0.03), (0.0, 1.50, 0.06), net, mat, bev=0.01)
    for i, yaw in enumerate((-0.62, 0.62)):
        box("NetLattice%d" % i, (0.035, 1.42, 0.045), (0.0, 1.50, 0.085), net_dark, mat,
            rot=(0, yaw, 0))
    # Floats along the top of the net.
    for i, x in enumerate((-0.36, 0.0, 0.36)):
        sphere("Float%d" % i, 0.09, (x, 1.98, 0.10), float_coral, mat, segs=7, rings=4)
    # Rope from the crossbar to the ground.
    cylinder_between("Rope", (0.58, 2.15, 0.05), (0.78, 0.08, 0.28), 0.025, rope, mat, vertices=6)
    # A small basket at the foot.
    cylinder("Basket", 0.20, 0.28, (-0.38, 0.14, 0.16), basket, mat, vertices=10)
    cylinder("BasketRim", 0.22, 0.06, (-0.38, 0.29, 0.16), basket_dark, mat, vertices=10)
    joined = join_all("CoveNetPole")
    export("cove-net-pole.glb", joined)


clear()
cove_sea()
clear()
rock_shelf()
clear()
sea_rock()
clear()
driftwood()
clear()
weed()
clear()
shell()
clear()
jetty()
clear()
rowboat()
clear()
net_pole()
print("DONE")
