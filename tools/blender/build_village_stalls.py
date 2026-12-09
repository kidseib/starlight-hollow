"""Build the Meadow village stalls: three market stalls, one special, and props.

Run with:
  /c/Users/error/tools/blender/blender-4.5.3-windows-x64/blender.exe --background \
      --python tools/blender/build_village_stalls.py

Writes `meadow-village-stall.glb` (the ordinary stall), `meadow-village-stall-
special.glb` (the one a child notices: hex roof, taller, gold ridge, hanging
lamp) and `meadow-village-props.glb` (crate, basket, sack, clay pot). Original
project work built from primitives, same hand as the lantern and the bridge:
matte materials, 8-sided timber, no gloss.

Authoring convention: origin on the ground under the stall's centre, +z is the
counter side the child walks past. The cloth surface is named "Cloth" so the
owner file can set its colour at runtime; Blender authors it cream.
"""

import bpy
import math
import os


ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MODELS = os.path.join(ROOT, "godot", "assets", "models")

TAU = math.pi * 2.0


def clear():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for mesh in list(bpy.data.meshes):
        if mesh.users == 0:
            bpy.data.meshes.remove(mesh)
    for mat in list(bpy.data.materials):
        if mat.users == 0:
            bpy.data.materials.remove(mat)


def material(name, color, rough=0.9, metal=0.0, emit=None, strength=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    node = mat.node_tree.nodes.get("Principled BSDF")
    node.inputs["Base Color"].default_value = (*color, 1.0)
    node.inputs["Roughness"].default_value = rough
    node.inputs["Metallic"].default_value = metal
    node.inputs["Specular IOR Level"].default_value = 0.15
    if emit is not None:
        node.inputs["Emission Color"].default_value = (*emit, 1.0)
        node.inputs["Emission Strength"].default_value = strength
    return mat


def assign(obj, mat):
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    return obj


def place(at):
    return (at[0], at[2], at[1])


def cylinder(name, radius, depth, at, mat, vertices=8, rot=(0, 0, 0), scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth,
                                        location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return assign(obj, mat)


def cone(name, r1, r2, depth, at, mat, vertices=8, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=r1, radius2=r2,
                                    depth=depth, location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    return assign(obj, mat)


def box(name, size, at, mat, rot=(0, 0, 0), bev=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = (size[0], size[1], size[2])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bev > 0.0:
        bevel(obj, bev)
    return assign(obj, mat)


def bevel(obj, width=0.015, segments=1):
    mod = obj.modifiers.new("bev", "BEVEL")
    mod.width = width
    mod.segments = segments
    mod.limit_method = "ANGLE"
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
    return obj


def sphere(name, radius, at, mat, segs=6, rings=4, scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings, radius=radius,
                                         location=place(at))
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return assign(obj, mat)


def quad(name, corners, mat):
    """One flat quad from four (x, y, z) corners, wound outward."""
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([place(c) for c in corners], [], [(0, 1, 2, 3)])
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return assign(obj, mat)


def tri(name, corners, mat):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([place(c) for c in corners], [], [(0, 1, 2)])
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return assign(obj, mat)


def palette():
    mats = {
        "wood": material("StallWood", (0.20, 0.12, 0.07), 0.93),
        "worn": material("StallWoodWorn", (0.34, 0.22, 0.13), 0.84),
        "dark": material("StallWoodDark", (0.13, 0.08, 0.05), 0.94),
        "cloth": material("StallCloth", (0.93, 0.84, 0.66), 0.97),
        "cloth_under": material("StallClothUnder", (0.55, 0.47, 0.36), 0.99),
        "cloth_alt": material("StallClothAlt", (0.96, 0.90, 0.76), 0.97),
        "wicker": material("StallWicker", (0.62, 0.45, 0.24), 0.95),
        "clay": material("StallClay", (0.62, 0.35, 0.25), 0.92),
        "fruit_a": material("StallFruitA", (0.78, 0.24, 0.16), 0.85),
        "fruit_b": material("StallFruitB", (0.85, 0.62, 0.18), 0.86),
        "leaf": material("StallLeaf", (0.33, 0.48, 0.24), 0.95),
        "iron": material("StallIron", (0.10, 0.10, 0.11), 0.62, 0.55),
        "gold": material("StallGold", (0.83, 0.63, 0.28), 0.55, 0.35),
        "moss": material("StallMoss", (0.33, 0.45, 0.24), 0.96),
    }
    # Iron and moss reuse the dark timber and the leaf green: one surface less
    # each, which is one draw call less per stall.
    mats["iron"] = mats["dark"]
    mats["moss"] = mats["leaf"]
    return mats




def join(name):
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active = [o for o in bpy.context.selected_objects if o.type == "MESH"][0]
    bpy.ops.object.join()
    obj = bpy.context.object
    obj.name = name
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return obj


def export(name):
    obj = join(name)
    path = os.path.join(MODELS, name + ".glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=True)
    tris = sum(max(1, len(p.vertices) - 2) for p in obj.data.polygons)
    print("WROTE", path, os.path.getsize(path), "TRIANGLES", tris, "SURFACES", len(obj.data.materials))
    return obj


# ---------------------------------------------------------------- stall: 4 m2

def build_stall():
    clear()
    p = palette()
    wood, worn, dark, cloth = p["wood"], p["worn"], p["dark"], p["cloth"]

    # Corner posts: back pair taller, front pair cut to the awning's front edge.
    # A stall is read by its roofline: ridge 2.62 m, front edge 1.98 m. The old
    # 3.40 m near-flat sheet read as a timber frame from 8 m, not a stall.
    for sx in (-1, 1):
        for sz, h in ((-0.98, 2.70), (0.98, 1.94)):
            post = cone("Post%d%d" % (sx, int(sz * 10)), 0.075, 0.062, h,
                        (sx * 1.06, h * 0.5, sz), wood, 8)
            post.rotation_euler[1] = math.radians(sx * sz * 1.1)
            cylinder("Foot%d%d" % (sx, int(sz * 10)), 0.10, 0.09, (sx * 1.06, 0.03, sz), dark, 8)
            cylinder("Band%d%d" % (sx, int(sz * 10)), 0.083, 0.05, (sx * 1.06, 0.62, sz), worn, 8)

    # Counter: plank top, a planked front panel and two braced legs.
    box("CounterTop", (2.36, 0.075, 0.78), (0, 0.94, 0.60), worn)
    for i in range(4):
        box("CounterPlank%d" % i, (0.60, 0.46, 0.045), (-0.86 + i * 0.575, 0.70, 0.90), p["clay"])
    box("CounterRail", (2.30, 0.06, 0.06), (0, 0.26, 0.92), dark)
    for sx in (-1, 1):
        box("CounterLeg%d" % sx, (0.07, 0.92, 0.07), (sx * 1.00, 0.45, 0.90), dark)
    # The counter face a child stands at: vertical plank seams over a darker
    # skirt, two cross-braces and wear along the front edge. Cheap, same timber.
    box("CounterSkirt", (2.36, 0.16, 0.06), (0.0, 0.10, 1.03), dark)
    for i in range(5):
        box("CounterSeam%d" % i, (0.06, 0.52, 0.05), (-1.04 + i * 0.52, 0.70, 1.045), dark)
    for pair in ((1.0, 0.32), (-1.0, -0.32)):
        brace = box("CounterBrace%d" % pair[0], (2.02, 0.07, 0.03), (0.0, 0.70, 1.04), worn)
        brace.rotation_euler[2] = math.radians(pair[1] * 34.0)
    for i in range(3):
        box("CounterWear%d" % i, (0.30, 0.03, 0.06), (-0.78 + i * 0.72, 0.985, 1.005), dark)
    # Goods that break the top line: a clay bowl, a folded cloth, a leaning crate.
    cone("CounterBowl", 0.20, 0.16, 0.11, (0.96, 1.02, 0.54), p["clay"], 8)
    cylinder("CounterBowlIn", 0.17, 0.02, (0.96, 1.06, 0.54), p["fruit_a"], 8)
    box("CounterCloth", (0.44, 0.06, 0.34), (-0.22, 1.01, 0.60), cloth, rot=(0, math.radians(7), 0))
    box("CounterClothFold", (0.30, 0.05, 0.22), (-0.24, 1.06, 0.62), p["cloth_alt"], rot=(0, math.radians(-5), 0))
    lean = box("CounterCrate", (0.34, 0.34, 0.30), (1.14, 0.30, 0.72), worn, bev=0.01)
    lean.rotation_euler[0] = math.radians(16.0)

    # Back shelves and a little hung sign.
    for y in (1.32, 1.78):
        box("Shelf%d" % int(y * 10), (2.10, 0.05, 0.46), (0, y, -0.78), worn)
    for sx in (-1, 1):
        box("ShelfArm%d" % sx, (0.05, 0.05, 0.44), (sx * 1.02, 1.74, -0.56), dark)
    # A sign on an arm above the counter line: one thing in silhouette that is
    # not a post, readable at 8 m.
    box("SignArm", (0.06, 0.06, 0.52), (0.55, 2.22, 1.02), dark)
    box("Sign", (0.62, 0.30, 0.035), (0.55, 1.92, 1.26), worn, rot=(math.radians(5), 0, math.radians(-4)))
    cylinder("SignHook", 0.012, 0.28, (0.55, 2.20, 1.26), p["iron"], 6)
    # Stacked crate: a second box on the counter, so the counter line is broken
    # by goods, not a flat row of boards.
    box("CrateTop", (0.40, 0.30, 0.38), (0.72, 1.48, 0.50), p["wicker"], bev=0.01)
    for i in range(2):
        box("TopSlat%d" % i, (0.38, 0.03, 0.05), (0.72, 1.38 + i * 0.18, 0.69), worn)

    # Awning: a steep cloth roof from the tall back edge to the low front, with
    # a sag between rafters, a scalloped valance and side curtains. The tilt is
    # the shape a child names at 8 m, so the sheet drops 0.72 m over 2.28 m.
    back_y, front_y = 2.72, 2.00
    cols = [-1.40, -0.47, 0.47, 1.40]
    rows = [(-0.96, back_y), (0.0, (back_y + front_y) * 0.5 - 0.10), (1.32, front_y)]
    for r in range(2):
        for c in range(3):
            z0, y0 = rows[r]
            z1, y1 = rows[r + 1]
            # Alternating panels: the awning reads as striped market canvas, not
            # one flat board, from 12 m down to 4 m.
            panel = cloth if c % 2 == 0 else p["cloth_alt"]
            quad("Awning%d%d" % (r, c),
                 [(cols[c], y0, z0), (cols[c + 1], y0, z0),
                  (cols[c + 1], y1, z1), (cols[c], y1, z1)], panel)
            # A lining 4 cm under the cloth gives the sheet a fabric thickness and
            # a dark underside, so it does not read as a flat board from below.
            quad("AwningUnder%d%d" % (r, c),
                 [(cols[c], y0 - 0.04, z0), (cols[c + 1], y0 - 0.04, z0),
                  (cols[c + 1], y1 - 0.04, z1), (cols[c], y1 - 0.04, z1)], p["cloth_under"])
    # Fascia board under the front edge, then six hanging cloth tabs: the board
    # gives the stall a hard silhouette a child can read at 12 m.
    box("Fascia", (2.86, 0.12, 0.06), (0.0, front_y - 0.08, 1.26), worn, bev=0.01)
    # Three rafters under the cloth: the underside reads as a built roof, not a
    # flat board, when a child stands under the front edge.
    for i in range(3):
        var_x = -0.98 + i * 0.98
        rafter = box("Rafter%d" % i, (0.05, 0.05, 2.32), (var_x, (back_y + front_y) * 0.5 - 0.12, 0.16), dark)
        rafter.rotation_euler[0] = math.radians(17.5)
    # Valance: seven hanging tabs in alternating cloth, cut to points, so the
    # front edge is a scalloped colour band above the counter, not a rectangle.
    for i in range(7):
        x0 = -1.40 + i * (2.80 / 7.0)
        x1 = x0 + (2.80 / 7.0)
        top = front_y - 0.04
        bottom = front_y - 0.34
        panel = cloth if i % 2 == 0 else p["cloth_alt"]
        quad("Tab%d" % i, [(x0, top, 1.27), (x1, top, 1.27),
                           (x1, bottom + 0.04, 1.27), (x0, bottom + 0.04, 1.27)], panel)
        tri("TabPoint%d" % i, [(x0, bottom + 0.05, 1.27), (x1, bottom + 0.05, 1.27),
                               ((x0 + x1) * 0.5, bottom - 0.10, 1.27)], panel)
    # Side curtains: a hanging cloth panel on each end closes the stall's shape
    # from the side, so it is not a fence of posts when seen along the row.
    for sx in (-1, 1):
        x = sx * 1.40
        # Only a short wrap at the front corner: a full side wall would read as
        # a shed and would hide the counter from the path.
        quad("SideCurtain%d" % sx, [(x, front_y - 0.02, 0.30), (x, front_y - 0.02, 1.30),
                                    (x, 1.60, 1.30), (x, 1.66, 0.30)], cloth)

    # Two wicker baskets of produce on the counter, one tipped toward the child.
    for bx, bz, tilt in ((-0.62, 0.55, 0.0), (0.34, 0.62, 0.0)):
        cylinder("Basket%d" % int(bx * 10), 0.24, 0.19, (bx, 1.07, bz), p["wicker"], 8)
        cone("BasketLip%d" % int(bx * 10), 0.26, 0.24, 0.05, (bx, 1.17, bz), p["wicker"], 8)
        for k in range(4):
            angle = TAU * k / 4.0 + bx
            sphere("Fruit%d%d" % (int(bx * 10), k), 0.064,
                   (bx + math.cos(angle) * 0.13, 1.17, bz + math.sin(angle) * 0.12),
                   p["fruit_a"] if k % 2 == 0 else p["fruit_b"], 5, 3)
    box("Crate", (0.52, 0.34, 0.42), (0.72, 1.10, 0.50), worn, bev=0.01)
    for i in range(2):
        box("CrateSlat%d" % i, (0.50, 0.03, 0.05), (0.72, 1.14 + i * 0.13, 0.72), p["worn"])
    for k in range(4):
        sphere("Leaf%d" % k, 0.09, (0.66 + k * 0.04, 1.30, 0.50 + (k % 2) * 0.06), p["leaf"], 5, 3)

    # Moss at the feet and a lost scarf over the front rail.
    for sx in (-1, 1):
        sphere("Moss%d" % sx, 0.14, (sx * 1.02, 0.03, 0.84), p["moss"], 6, 4, (1.2, 0.4, 1.0))
    box("Scarf", (0.42, 0.05, 0.24), (-0.90, 0.99, 0.86), p["clay"], rot=(0, math.radians(6), 0))
    export("meadow-village-stall")


# --------------------------------------------------------------- the special

def build_special():
    clear()
    p = palette()
    wood, worn, dark, cloth = p["wood"], p["worn"], p["dark"], p["cloth"]
    gold, iron = p["gold"], p["iron"]

    # Six posts on a hexagon, all tall: this one is a proper pavilion.
    for i in range(6):
        angle = TAU * i / 6.0 + math.pi / 6.0
        x, z = math.cos(angle) * 1.42, math.sin(angle) * 1.42
        cone("Post%d" % i, 0.075, 0.06, 2.72, (x, 1.34, z), wood, 8)
        cylinder("Shoe%d" % i, 0.095, 0.08, (x, 0.02, z), iron, 8)
    # Ring beam and a gold band, so the shape reads even at 12 m.
    for i in range(6):
        a0 = TAU * i / 6.0 + math.pi / 6.0
        a1 = TAU * (i + 1) / 6.0 + math.pi / 6.0
        x0, z0 = math.cos(a0) * 1.42, math.sin(a0) * 1.42
        x1, z1 = math.cos(a1) * 1.42, math.sin(a1) * 1.42
        mid = ((x0 + x1) * 0.5, 2.66, (z0 + z1) * 0.5)
        beam = box("Beam%d" % i, (math.hypot(x1 - x0, z1 - z0) + 0.05, 0.12, 0.10), mid, worn)
        beam.rotation_euler[1] = -math.atan2(z1 - z0, x1 - x0)
        ring = box("Gold%d" % i, (math.hypot(x1 - x0, z1 - z0), 0.05, 0.05),
                   (mid[0], 2.76, mid[2]), gold)
        ring.rotation_euler[1] = -math.atan2(z1 - z0, x1 - x0)

    # Peaked hex roof: six cloth triangles to an apex, gold ridge caps.
    apex = (0.0, 3.75, 0.0)
    for i in range(6):
        a0 = TAU * i / 6.0 + math.pi / 6.0
        a1 = TAU * (i + 1) / 6.0 + math.pi / 6.0
        x0, z0 = math.cos(a0) * 1.90, math.sin(a0) * 1.90
        x1, z1 = math.cos(a1) * 1.90, math.sin(a1) * 1.90
        tri("Roof%d" % i, [(x0, 2.80, z0), (x1, 2.80, z1), apex], cloth)
        mid = ((x0 + x1) * 0.5, 3.10, (z0 + z1) * 0.5)
        rib = cone("Rib%d" % i, 0.035, 0.025, 0.86, mid, gold, 4)
        rib.rotation_euler[1] = -math.atan2(z1 - z0, x1 - x0)
        rib.rotation_euler[0] = math.radians(52)
    cone("Finial", 0.10, 0.02, 0.26, (0, 3.88, 0), gold, 6)
    cylinder("FinialRing", 0.13, 0.04, (0, 3.73, 0), iron, 8)

    # Hex counter, planked, with a gold edge.
    for i in range(6):
        a0 = TAU * i / 6.0 + math.pi / 6.0
        a1 = TAU * (i + 1) / 6.0 + math.pi / 6.0
        x0, z0 = math.cos(a0) * 1.10, math.sin(a0) * 1.10
        x1, z1 = math.cos(a1) * 1.10, math.sin(a1) * 1.10
        mid = ((x0 + x1) * 0.5, 0.92, (z0 + z1) * 0.5)
        panel = box("Counter%d" % i, (math.hypot(x1 - x0, z1 - z0) + 0.02, 0.09, 0.68), mid, worn, bev=0.01)
        panel.rotation_euler[1] = -math.atan2(z1 - z0, x1 - x0)
    cylinder("CounterCore", 0.90, 0.85, (0, 0.46, 0), dark, 6)

    # Hanging lamp under the apex: warm glass, iron cage, the one light.
    cylinder("LampCord", 0.014, 0.55, (0, 3.02, 0), iron, 5)
    box("LampGlass", (0.24, 0.28, 0.24), (0, 2.70, 0),
        material("StallLampGlass", (1.0, 0.86, 0.58), 0.3, 0.0, (1.0, 0.72, 0.36), 3.0))
    for sx in (-1, 1):
        for sz in (-1, 1):
            box("Cage%d%d" % (sx, sz), (0.02, 0.32, 0.02), (sx * 0.12, 2.70, sz * 0.12), iron)
    box("LampCap", (0.30, 0.04, 0.30), (0, 2.86, 0), iron)
    cone("LampHat", 0.20, 0.02, 0.12, (0, 2.93, 0), iron, 6)

    # Shelves of jars behind, a tall banner on the front-left post.
    for i in range(3):
        a = math.pi / 2.0 + (i - 1) * 0.55
        cylinder("Jar%d" % i, 0.10, 0.24, (math.cos(a) * 0.72, 1.16, -abs(math.sin(a)) * 0.72), p["clay"], 6)
        cone("JarLid%d" % i, 0.11, 0.06, 0.06, (math.cos(a) * 0.72, 1.31, -abs(math.sin(a)) * 0.72), gold, 6)
    banner = box("Banner", (0.34, 1.10, 0.03), (1.16, 2.05, 0.86), cloth, rot=(0, 0, math.radians(4)))
    banner.rotation_euler[0] = math.radians(2)
    box("BannerRod", (0.40, 0.04, 0.04), (1.16, 2.62, 0.86), gold)
    export("meadow-village-stall-special")


# ------------------------------------------------------------------- props

def prop_crate():
    clear()
    p = palette()
    worn, dark = p["worn"], p["dark"]
    box("CrateCore", (0.56, 0.46, 0.56), (0, 0.23, 0), worn, bev=0.012)
    for side in (-1, 1):
        for i in range(3):
            box("SlatX%d%d" % (side, i), (0.03, 0.06, 0.54),
                (side * 0.285, 0.08 + i * 0.15, 0), dark)
    for side in (-1, 1):
        box("SlatZ%d" % side, (0.58, 0.05, 0.03), (0, 0.44, side * 0.285), dark)
    export("meadow-village-crate")


def prop_basket():
    clear()
    p = palette()
    cylinder("Basket", 0.26, 0.30, (0, 0.15, 0), p["wicker"], 8)
    cone("BasketLip", 0.28, 0.26, 0.05, (0, 0.31, 0), p["wicker"], 8)
    sphere("Handle", 0.20, (0, 0.36, 0), p["wicker"], 6, 4, (1.0, 0.35, 0.25))
    for i in range(3):
        a = TAU * i / 3.0
        sphere("Fruit%d" % i, 0.075, (math.cos(a) * 0.10, 0.33, math.sin(a) * 0.10),
               p["fruit_a"] if i % 2 else p["fruit_b"], 6, 4)
    export("meadow-village-basket")


def prop_pot():
    clear()
    p = palette()
    cone("Pot", 0.22, 0.14, 0.34, (0, 0.17, 0), p["clay"], 8)
    cylinder("PotLip", 0.24, 0.05, (0, 0.36, 0), p["clay"], 8)
    cylinder("PotBand", 0.205, 0.03, (0, 0.24, 0), p["worn"], 8)
    export("meadow-village-pot")


def prop_sack():
    clear()
    p = palette()
    sphere("Sack", 0.30, (0, 0.30, 0), p["worn"], 8, 5, (0.9, 1.0, 0.8))
    box("SackTie", (0.10, 0.06, 0.10), (0, 0.58, 0), p["dark"])
    export("meadow-village-sack")


def prop_bucket():
    clear()
    p = palette()
    cone("Bucket", 0.20, 0.15, 0.32, (0, 0.16, 0), p["wood"], 8)
    for y in (0.06, 0.26):
        cylinder("BucketBand%d" % int(y * 100), 0.198, 0.025, (0, y, 0), p["dark"], 8)
    sphere("BucketHandle", 0.19, (0, 0.33, 0), p["dark"], 6, 4, (1.0, 0.45, 0.2))
    export("meadow-village-bucket")


def prop_cloth():
    clear()
    p = palette()
    box("Cloth", (0.50, 0.04, 0.36), (0, 0.02, 0), p["cloth"], rot=(0, math.radians(8), 0))
    box("ClothFold", (0.34, 0.05, 0.22), (0.02, 0.05, 0.02), p["cloth"], rot=(0, math.radians(-6), 0))
    export("meadow-village-cloth")


build_stall()
build_special()
prop_crate()
prop_basket()
prop_pot()
prop_sack()
prop_bucket()
prop_cloth()
