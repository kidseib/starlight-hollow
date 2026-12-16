"""Build the Meadow pond bridge, replacing the flat plank placeholder.

Run with:
  ./.toolchain/blender-4.5.3-windows-x64/blender.exe --background --python \
      tools/blender/build_pond_bridge.py

Original project work, authored here from primitives plus a real arch ring: a
humped deck, a stone voussoir arch under it, curved parapets with capstones,
corner plinths, a timber handrail on carved posts, two lantern posts and moss on
the haunches. One joined, multi-material mesh so the runtime pays seven surfaces
instead of one draw per stone.

Authoring convention is the same as build_w09_setpieces.py: (x, height, depth),
origin at the centre of the walking surface, +z across the bridge.
"""

import bpy
import math
import os


ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MODELS = os.path.join(ROOT, "godot", "assets", "models")

SPAN = 4.2          # half length
HALF_WIDTH = 1.70   # deck half width
RISE = 0.16         # deck crown above the flat collider
DECK = 0.24         # deck slab thickness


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


def glow_material(name, color, strength=1.4):
    mat = material(name, color, 0.4)
    node = mat.node_tree.nodes.get("Principled BSDF")
    node.inputs["Emission Color"].default_value = (*color, 1.0)
    node.inputs["Emission Strength"].default_value = strength
    return mat


def assign(obj, mat, smooth=False):
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    for poly in obj.data.polygons:
        poly.use_smooth = smooth
    return obj


def place(at):
    return (at[0], at[2], at[1])


def bevel(obj, width=0.035, segments=1):
    mod = obj.modifiers.new("bev", "BEVEL")
    mod.width = width
    mod.segments = segments
    mod.limit_method = "ANGLE"
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
    return obj


def box(name, size, at, mat, rot=(0, 0, 0), bev=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    # 337: size follows the authored (x, height, depth) convention, like place().
    # Blender local axes are (x, depth, height), so swap height and depth here.
    obj.scale = (size[0], size[2], size[1])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bev > 0.0:
        bevel(obj, bev)
    return assign(obj, mat)


def cylinder(name, radius, depth, at, mat, vertices=14, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth,
                                        location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    return assign(obj, mat)


def sphere(name, radius, at, mat, segs=14, rings=8):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings, radius=radius,
                                         location=place(at))
    obj = bpy.context.object
    obj.name = name
    return assign(obj, mat, True)


def cone(name, radius1, radius2, depth, at, mat, vertices=10, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius1, radius2=radius2,
                                    depth=depth, location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    return assign(obj, mat)


def wedge(name, x_in, x_out, y_out, half_w, thick, mat, rise=0.0):
    """A sloped slab from (x_in, 0) to (x_out, y_out), thick below the top."""
    verts = [
        (x_in, rise, -half_w), (x_out, y_out, -half_w), (x_out, y_out, half_w), (x_in, rise, half_w),
        (x_in, rise - thick, -half_w), (x_out, y_out - thick, -half_w),
        (x_out, y_out - thick, half_w), (x_in, rise - thick, half_w),
    ]
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([place(v) for v in verts], [], [
        (0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1),
        (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)])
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
    return assign(obj, mat)


def deck_height(x):
    return RISE * math.cos(max(-1.0, min(1.0, x / SPAN)) * math.pi * 0.5)


def join_all(name):
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.object.join()
    joined = bpy.context.object
    joined.name = name
    # Keep the exported node at identity: the builder's authored origin is the
    # bridge centre on the deck, not whichever piece happened to be active.
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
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


def bridge():
    stone = material("BridgeStone", (0.60, 0.55, 0.47))
    stone_light = material("BridgeStoneLight", (0.70, 0.64, 0.53))
    stone_dark = material("BridgeStoneDark", (0.38, 0.36, 0.32))
    timber = material("BridgeTimber", (0.45, 0.29, 0.18))
    copper = material("BridgeCopper", (0.62, 0.40, 0.20), 0.55, 0.35)
    moss = material("BridgeMoss", (0.34, 0.47, 0.24))
    glow = glow_material("BridgeGlow", (1.0, 0.78, 0.42), 1.6)

    # 1. The humped walking deck: fifteen wedge blocks following the arc, each
    # rolled to the local slope, so the deck is a curve and not a step.
    segments = 15
    for i in range(segments):
        x = -SPAN + (i + 0.5) * (2.0 * SPAN / segments)
        x0 = -SPAN + i * (2.0 * SPAN / segments)
        x1 = x0 + (2.0 * SPAN / segments)
        slope = math.atan2(deck_height(x1) - deck_height(x0), x1 - x0)
        length = math.hypot(x1 - x0, deck_height(x1) - deck_height(x0)) + 0.03
        box("Deck%d" % i, (length, DECK, 2.0 * HALF_WIDTH),
            (x, deck_height(x) - DECK * 0.5 + 0.005, 0), stone_light,
            rot=(0, -slope, 0))

    # 2. Kerb stones framing the deck edge, one per segment, a hand's width.
    for side in (-1, 1):
        for i in range(segments):
            x = -SPAN + (i + 0.5) * (2.0 * SPAN / segments)
            x0 = -SPAN + i * (2.0 * SPAN / segments)
            x1 = x0 + (2.0 * SPAN / segments)
            slope = math.atan2(deck_height(x1) - deck_height(x0), x1 - x0)
            box("Kerb%+d-%d" % (side, i), (2.0 * SPAN / segments + 0.05, 0.16, 0.20),
                (x, deck_height(x) + 0.02, side * (HALF_WIDTH - 0.06)), stone_dark,
                rot=(0, -slope, 0))

    # 3. A real voussoir arch under the deck: thirteen tapered stones on a
    # circle, the crown stone proud of the ring and carved with a star.
    ring_radius = 2.55
    count = 13
    for i in range(count):
        angle = math.pi + (i + 0.5) * math.pi / count
        x = math.cos(angle) * ring_radius
        y = math.sin(angle) * ring_radius - 0.02
        box("Voussoir%d" % i, (0.46, 0.52, 2.0 * HALF_WIDTH + 0.22),
            (x, y, 0), stone, rot=(0, math.pi * 0.5 - angle, 0), bev=0.03)
    box("Keystone", (0.52, 0.66, 2.0 * HALF_WIDTH + 0.30), (0, -0.10, 0), stone_light, bev=0.04)
    # 347: the keystone is light stone over the existing medium-stone arch
    # ring, so the curve reads against the pale deck and the water instead of
    # one flat stone slab.
    for side in (-1, 1):
        box("KeystoneMedallion%+d" % side, (0.30, 0.30, 0.06),
            (0, -0.10, side * (HALF_WIDTH + 0.16)), copper)
        for i in range(5):
            a = math.pi * (0.5 + i / 4.0)
            sphere("MedallionStar%+d-%d" % (side, i), 0.035,
                   (math.cos(a) * 0.10, -0.10 + math.sin(a) * 0.10,
                    side * (HALF_WIDTH + 0.20)), glow, segs=8, rings=6)

    # 4. Springing plinths at the four corners: the bridge sits on stone, not
    # on the water.
    for sx in (-1, 1):
        for sz in (-1, 1):
            px = sx * (SPAN - 0.45)
            pz = sz * (HALF_WIDTH - 0.05)
            box("Plinth%+d%+d" % (sx, sz), (0.95, 0.9, 0.62), (px, -0.62, pz), stone_dark,
                bev=0.05)
            box("PlinthCap%+d%+d" % (sx, sz), (1.08, 0.14, 0.72), (px, -0.16, pz), stone_light,
                bev=0.03)

    # 5. An open stone balustrade: a low curb, turned balusters and a top rail.
    # 347 replaced the solid parapet wall, which hid the water and made the
    # crossing read as a flat walkway. The gaps let the drop show through, while
    # the timber handrail inside still gives a small hand something to hold.
    for side in (-1, 1):
        for i in range(6):
            x = -SPAN * 0.86 + (i + 0.5) * (2.0 * SPAN * 0.86 / 6.0)
            x0 = -SPAN * 0.86 + i * (2.0 * SPAN * 0.86 / 6.0)
            x1 = x0 + (2.0 * SPAN * 0.86 / 6.0)
            slope = math.atan2(deck_height(x1) - deck_height(x0), x1 - x0)
            box("Curb%+d-%d" % (side, i), (2.0 * SPAN * 0.86 / 6.0 + 0.04, 0.18, 0.26),
                (x, deck_height(x) + 0.09, side * (HALF_WIDTH - 0.02)), stone_dark,
                rot=(0, -slope, 0), bev=0.02)
            box("RailCap%+d-%d" % (side, i), (2.0 * SPAN * 0.86 / 6.0 + 0.08, 0.12, 0.30),
                (x, deck_height(x) + 0.78, side * (HALF_WIDTH - 0.02)), stone_light,
                rot=(0, -slope, 0), bev=0.02)
        for i in range(7):
            x = -3.6 + i * 1.2
            cylinder("Baluster%+d-%d" % (side, i), 0.085, 0.58,
                     (x, deck_height(x) + 0.47, side * (HALF_WIDTH - 0.02)), stone,
                     vertices=8)
        # Tall end posts frame the mouth at both ends of the crossing.
        for sx in (-1, 1):
            x = sx * (SPAN - 0.30)
            box("EndPost%+d%+d" % (sx, side), (0.34, 1.10, 0.34),
                (x, deck_height(x) + 0.55, side * (HALF_WIDTH - 0.02)), stone_dark,
                bev=0.03)
            box("EndPostCap%+d%+d" % (sx, side), (0.42, 0.10, 0.42),
                (x, deck_height(x) + 1.15, side * (HALF_WIDTH - 0.02)), stone_light,
                bev=0.02)
            sphere("EndPostOrb%+d%+d" % (sx, side), 0.10,
                   (x, deck_height(x) + 1.28, side * (HALF_WIDTH - 0.02)), copper,
                   segs=10, rings=6)

    # 5b. A stone threshold at each deck end, so the mouth has a readable lip.
    for sx in (-1, 1):
        box("Threshold%+d" % sx, (0.36, 0.08, 3.30),
            (sx * 4.12, 0.04, 0), stone_light, bev=0.015)

    # 5c. A dark soffit under the deck, so the arch and the water below read as
    # depth instead of one pale slab.
    for i in range(segments):
        x = -SPAN + (i + 0.5) * (2.0 * SPAN / segments)
        x0 = -SPAN + i * (2.0 * SPAN / segments)
        x1 = x0 + (2.0 * SPAN / segments)
        slope = math.atan2(deck_height(x1) - deck_height(x0), x1 - x0)
        length = math.hypot(x1 - x0, deck_height(x1) - deck_height(x0)) + 0.03
        box("Soffit%d" % i, (length, 0.04, 2.60),
            (x, deck_height(x) - DECK - 0.02, 0), stone_dark,
            rot=(0, -slope, 0))

    # 6. A timber handrail on three carved posts a side, inside the parapet, so
    # a small hand has something to hold.
    for side in (-1, 1):
        for i in range(3):
            x = -3.0 + i * 3.0
            box("RailPost%+d-%d" % (side, i), (0.14, 0.78, 0.14),
                (x, deck_height(x) + 0.85, side * (HALF_WIDTH - 0.40)), timber, bev=0.02)
            sphere("RailCap%+d-%d" % (side, i), 0.10,
                   (x, deck_height(x) + 1.26, side * (HALF_WIDTH - 0.40)), copper,
                   segs=10, rings=6)
        for i in range(2):
            x = -1.5 + i * 3.0
            slope = math.atan2(deck_height(x + 1.5) - deck_height(x - 1.5), 3.0)
            box("Rail%+d-%d" % (side, i), (3.05, 0.10, 0.12),
                (x, deck_height(x) + 1.16, side * (HALF_WIDTH - 0.40)), timber,
                rot=(0, -slope, 0), bev=0.02)

    # 7. A lantern post at each corner: a carved stone shaft, a copper collar and
    # a warm pane, so the bridge is a place, not a crossing. 347 added the far
    # side pair and a stone bracket under each, so both mouths are framed and no
    # lantern floats beside the deck.
    for sx in (-1, 1):
        for sz in (-1, 1):
            x = sx * (SPAN - 0.30)
            z = sz * (HALF_WIDTH + 0.42)
            base_y = deck_height(x)
            box("LanternBracket%+d%+d" % (sx, sz), (0.50, 0.18, 0.55),
                (x, base_y + 0.05, sz * (HALF_WIDTH + 0.18)), stone_dark, bev=0.02)
            box("LanternBase%+d%+d" % (sx, sz), (0.44, 0.34, 0.44),
                (x, base_y + 0.17, z), stone_dark, bev=0.04)
            cylinder("LanternShaft%+d%+d" % (sx, sz), 0.085, 2.35,
                     (x, base_y + 1.45, z), stone, vertices=10)
            cylinder("LanternCollar%+d%+d" % (sx, sz), 0.13, 0.09,
                     (x, base_y + 2.60, z), copper, vertices=10)
            box("LanternPane%+d%+d" % (sx, sz), (0.26, 0.30, 0.26),
                (x, base_y + 2.82, z), glow)
            cone("LanternHat%+d%+d" % (sx, sz), 0.26, 0.05, 0.16,
                 (x, base_y + 3.04, z), copper, vertices=8)
            sphere("LanternOrb%+d%+d" % (sx, sz), 0.06,
                   (x, base_y + 3.18, z), glow)

    # 8. Moss on the haunches and the waterline: the bridge has been here a
    # while.
    for side in (-1, 1):
        for i in range(4):
            a = math.pi * (1.06 + i * 0.09)
            x = math.cos(a) * (ring_radius + 0.30)
            y = math.sin(a) * (ring_radius + 0.30) - 0.02
            box("Moss%+d-%d" % (side, i), (0.40, 0.07, 0.52 + i * 0.06),
                (x, y, side * (HALF_WIDTH - 0.10)), moss,
                rot=(0, math.pi * 0.5 - a, 0))
    for sx in (-1, 1):
        for sz in (-1, 1):
            box("MossCap%+d%+d" % (sx, sz), (0.66, 0.04, 0.30),
                (sx * (SPAN - 0.45), -0.10, sz * (HALF_WIDTH - 0.12)), moss)

    # 9. Approach: a ramped abutment at both ends. The child cannot climb
    # vertical treads, so the bank rises to the deck on a shallow stone slab.
    for sx in (-1, 1):
        # A true wedge: the top face runs from the deck edge down to the bank,
        # so the visible slope and the collider slope are the same plane.
        wedge("Ramp%+d" % sx, sx * 4.05, sx * 6.45, -0.395, HALF_WIDTH - 0.05,
              0.30, stone, rise=0.075)
        box("RampLip%+d" % sx, (0.16, 0.14, 3.20),
            (sx * 6.48, -0.47, 0), stone_dark, bev=0.015)
        box("RampCurb%+d" % sx, (2.45, 0.16, 0.22),
            (sx * 5.28, -0.11, HALF_WIDTH - 0.12), stone_dark,
            rot=(0, sx * math.atan2(0.47, 2.40), 0))

    joined = join_all("MeadowPondBridge")
    print("TRIANGLES", sum(len(p.vertices) - 2 for p in joined.data.polygons))
    print("SURFACES", len(joined.data.materials))
    export("meadow-pond-bridge.glb")


clear()
bridge()
print("DONE")
