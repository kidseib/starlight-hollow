"""Build the Tallybrook Falls (Falls) read-pass models.

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe --background --python \
      tools/blender/build_falls_cascade.py

Two project-generated low-poly GLBs, one vertex-colour surface each, so the
runtime pays one draw call per model family:

  godot/assets/models/falls-twin-cascade.glb
      A tall twin waterfall gateway that frames the existing counting wheel
      on the Falls walking line: two faceted slate cliffs joined by a high
      stone bridge with a brass trough, two white-teal water ribbons falling
      into foam pools, moss ledges and gold tally diamonds on the front faces.
      Front faces +z (Godot), origin at ground centre. Measured bounds at
      scale 1.0: x -11.347..11.297, y -0.350..11.625, z -3.647..3.047
      (22.644 m wide x 11.975 m tall x 6.693 m deep; 20.83 x 11.02 x 6.16 m
      at the runtime scale 0.92). Real clearances measured on the exported
      mesh at scale 0.92 in Godot:
        - Centre corridor: 0 vertices inside |x| < 2.6 m below 7.0 m above
          the origin; 0 inside |x| < 3.0 m between 0.3 and 7.0 m; the open
          width below 7.0 m is |x| >= 3.176 m; the bridge underside over the
          centre starts 8.979 m above the origin.
        - East (world +x) side: the cliff depth is compressed and pulled
          north (fit=(0.55, -1.2275)) and its pool, foam and spray sit at the
          pulled-in cliff foot. Every water/foam/spray vertex is at least
          1.455 m from the bowed east trail centreline (pool front z 12.023,
          world z; the high crest reaches z 12.343) and every cascade vertex
          below 5 m is at least 1.455 m from it. Only the high bridge, caps
          and moss (7.6-9.4 m up) overhang that lane horizontally.
        - West (world -x) side: pool and foam are narrowed and pulled north;
          every water/foam/spray vertex is at least 1.510 m from the bowed
          west trail centreline. 0 cascade vertices lie inside the wheel
          plinth collision box.

  godot/assets/models/falls-spray-plume.glb
      One Falls-only splash family: a faceted white and cyan spray plume
      rising from a wet slate ring and teal puddle. Origin at ground centre.
      Measured bounds x -0.867..0.827, y -0.020..1.545, z -0.829..0.840
      (1.694 m wide x 1.565 m tall x 1.669 m deep).

Everything is built from primitives here; no third-party mesh, texture, image
or font is used. Colours are flat, in the Falls' own misty teal, mill stone,
moss and cream-gold palette.
"""

import bpy
import math
import os
import random
from mathutils import Euler, Matrix, Vector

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


def sphere(name, radius, at, color, mat, segs=10, rings=5, scale=(1.0, 1.0, 1.0), rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings, radius=radius,
                                         location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = (scale[0], scale[2], scale[1])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(obj, color, mat)


def depth_fit(objects, scale, shift, pivot=0.0):
    # Compress or move a group along the authoring depth axis (Blender Y,
    # which becomes Godot +z after export). X and height are not touched, so
    # the front silhouette keeps its shape while the footprint moves clear.
    matrix = Matrix.Translation((0.0, pivot + shift, 0.0)) @ Matrix.Diagonal((1.0, scale, 1.0, 1.0)) @ Matrix.Translation((0.0, -pivot, 0.0))
    for obj in objects:
        # Bake the depth transform straight into the mesh data so rotated
        # cones and boxes keep the exact world-space result when joined.
        local = obj.matrix_world.inverted() @ matrix @ obj.matrix_world
        obj.data.transform(local)


def new_objects(before):
    return [obj for obj in bpy.data.objects if obj not in before]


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


def cliff(tag, mat, rng, cx, cz, palette, flip, studs, fit=None):
    before = set(bpy.data.objects)
    deep, mid, light, stone, stone_pale, moss, moss_light, gold, cream = palette
    # Broad foot, craggy middle, narrow top; every cone is rotated a little so
    # the silhouette is a rock stack and not a sharp cone.
    cone("Foot" + tag, 3.35, 2.45, 3.3, (cx, 1.30, cz - 0.30), deep if rng.random() < 0.6 else mid,
         mat, vertices=8, rot=(0, 0, rng.random() * math.tau))
    cone("Mid" + tag, 2.75, 1.55, 4.4, (cx - 0.15 * flip, 4.55, cz - 0.15), mid,
         mat, vertices=7, rot=(0, 0, rng.random() * math.tau))
    cone("Top" + tag, 1.85, 0.50, 4.7, (cx + 0.15 * flip, 8.55, cz - 0.20), light if flip > 0 else mid,
         mat, vertices=7, rot=(0, 0, rng.random() * math.tau))
    cone("Shoulder" + tag, 2.05, 0.85, 5.6, (cx + 2.30 * flip, 2.55, cz - 0.75), deep,
         mat, vertices=7, rot=(0, 0, rng.random() * math.tau))
    cone("Buttress" + tag, 1.75, 0.95, 3.5, (cx + 0.55 * flip, 1.55, cz + 1.15), mid,
         mat, vertices=7, rot=(0, 0, rng.random() * math.tau))
    cone("Inner" + tag, 1.55, 0.85, 5.6, (cx - 1.75 * flip, 2.55, cz + 0.55), deep,
         mat, vertices=7, rot=(0, 0, rng.random() * math.tau))
    # Pale mill-stone ledges with moss caps on the front face.
    ledges = (
        (cx - 0.35 * flip, 2.65, cz + 1.95, 2.15, 0.0),
        (cx + 0.25 * flip, 5.35, cz + 1.50, 1.85, -0.10 * flip),
        (cx - 0.55 * flip, 7.65, cz + 1.20, 1.50, 0.12 * flip),
        (cx + 2.45 * flip, 4.15, cz + 1.05, 1.35, 0.0),
    )
    for i, (lx, ly, lz, lw, yaw) in enumerate(ledges):
        box("Ledge%d%s" % (i, tag), (lw, 0.32, 1.05), (lx, ly, lz),
            stone_pale if i % 2 == 0 else stone, mat, rot=(0, 0, yaw))
        cone("Moss%d%s" % (i, tag), lw * 0.42, lw * 0.32, 0.18, (lx, ly + 0.22, lz),
             moss if i % 2 == 0 else moss_light, mat, vertices=7, rot=(0, 0, rng.random() * math.tau))
    # Gold and cream tally diamonds down the front face.
    for i, (sx, sy, sz, is_gold) in enumerate(studs):
        box("Stud%d%s" % (i, tag), (0.44, 0.44, 0.14), (cx + sx * flip, sy, cz + sz),
            gold if is_gold else cream, mat, rot=(0, math.pi * 0.25, 0))
    # Foot stones and low moss at the base.
    for i, (fx, fz, fr, fh) in enumerate(((2.9, 1.6, 0.95, 0.58), (-2.4, 2.0, 0.80, 0.48), (3.3, -0.4, 0.85, 0.62))):
        cone("FootStone%d%s" % (i, tag), fr, fr * 0.42, fh, (cx + fx * flip, fh * 0.38, cz + fz),
             stone if i % 2 == 0 else moss, mat, vertices=7, rot=(0, 0, rng.random() * math.tau))
    if fit is not None:
        depth_fit(new_objects(before), fit[0], fit[1])


def waterfall(tag, mat, palette, wx, wz, pool_x_scale=2.05, pool_z_off=0.55, pool_z_scale=1.35,
              heart_x_scale=1.40, heart_z_off=0.60, heart_z_scale=0.92,
              foam_z_off=0.50, foam_z_scale=1.05, spray_z_factor=1.0, drop_z_factor=1.0):
    deep, mid, light, stone, stone_pale, moss, moss_light, gold, cream, teal, cyan, cyan_pale, foam, foam_shade = palette
    # Lip, three falling faceted ribbons and a striped foam edge.
    box("Lip" + tag, (1.55, 0.42, 0.95), (wx, 9.72, wz + 0.10), foam, mat, rot=(0, 0, 0))
    box("LipShade" + tag, (1.20, 0.22, 0.75), (wx, 9.45, wz + 0.12), foam_shade, mat)
    bands = (
        (9.10, 1.70, 0.64, cyan_pale),
        (7.55, 1.80, 0.58, cyan),
        (5.85, 1.90, 0.62, cyan),
        (4.10, 2.00, 0.72, teal if tag == "L" else cyan),
        (2.35, 1.90, 0.80, cyan_pale),
    )
    for i, (wy, wh, wr, wc) in enumerate(bands):
        cylinder("Fall%d%s" % (i, tag), wr, wh, (wx + (0.06 if i % 2 == 0 else -0.06), wy, wz + 0.28),
                 wc, mat, vertices=5, top_radius=wr * 0.92)
        # Pale streak down the face of each band.
        if i >= 2:
            box("Streak%d%s" % (i, tag), (0.16, wh * 0.86, 0.12), (wx - 0.30 + 0.06 * i, wy, wz + 0.82),
                foam, mat, rot=(0, 0, 0))
    # Plunge foam and spray chunks at the foot.
    sphere("Foam" + tag, 0.85, (wx, 0.32, wz + foam_z_off), foam, mat, segs=9, rings=4, scale=(1.55, 0.52, foam_z_scale))
    for i, (fx, fy, fz, fr, fh) in enumerate((
        (-0.62, 0.34, 0.88, 0.42, 0.86), (0.58, 0.30, 0.92, 0.38, 0.72),
        (0.05, 0.40, 1.10, 0.48, 1.02), (-0.25, 0.28, 0.66, 0.30, 0.60),
    )):
        cone("Spray%d%s" % (i, tag), fr, 0.04, fh, (wx + fx, fy + fh * 0.34, wz + fz * spray_z_factor),
             foam if i % 2 == 0 else foam_shade, mat, vertices=6,
             rot=(0.12 * (i - 1), 0.10 * (1 if fx > 0 else -1), 0.0))
    # Three small droplets above the plume.
    for i, (dx, dy, dz) in enumerate(((0.20, 1.55, 0.34), (-0.26, 1.36, 0.42), (0.05, 1.76, 0.36))):
        sphere("Drop%d%s" % (i, tag), 0.11, (wx + dx, dy, wz + dz * drop_z_factor), foam, mat, segs=6, rings=3)
    # Pool at the foot: deep teal outer, pale cyan heart, set out under its own
    # fall so neither pool reaches into the open centre corridor. The two
    # sides get their own depth and width so the pool stays off the bowed
    # east/west trails and outside the wheel plinth while still reading as a
    # pool at the cliff foot (see docstring for the measured clearances).
    side = 1.0 if wx > 0.0 else -1.0
    sphere("PoolOuter" + tag, 1.0, (wx + side * 0.45, 0.04, wz + pool_z_off), teal, mat, segs=10, rings=4, scale=(pool_x_scale, 0.10, pool_z_scale))
    sphere("PoolHeart" + tag, 1.0, (wx + side * 0.35, 0.08, wz + heart_z_off), cyan, mat, segs=10, rings=4, scale=(heart_x_scale, 0.08, heart_z_scale))


def twin_cascade():
    rng = random.Random(0x366)
    mat = vertex_material("FallsTwinCascadeVertex")
    palette = (
        srgb("#36565d"),  # deep slate teal
        srgb("#4c7276"),  # slate mid
        srgb("#7a9c98"),  # slate light
        srgb("#8a8272"),  # mill stone (trunk-warm grey)
        srgb("#e4d5b8"),  # Falls edge cream
        srgb("#4f7d52"),  # moss
        srgb("#7fa868"),  # moss light
        srgb("#efd27a"),  # gold tally
        srgb("#fff0cf"),  # cream stud
        srgb("#2f8f9a"),  # deep teal water
        srgb("#5dbdd0"),  # Falls flume cyan
        srgb("#a9e6ee"),  # pale cyan water
        srgb("#eefcff"),  # foam white
        srgb("#c6eef5"),  # foam shade
    )
    cliff_palette = palette[:9]
    # Export mirrors authoring x into Godot x (tag "L" at author -8 lands on
    # the world +x side with the bowed east trail); its cliff depth is
    # compressed and pulled north so no rock or water crosses that trail's
    # 1.25 m lane. Tag "R" is the world -x side (west trail).
    cliff("L", mat, rng, -8.0, 0.0, cliff_palette, 1.0,
          ((0.50, 4.10, 2.28, True), (-0.25, 4.85, 2.05, False), (0.35, 5.60, 1.84, True)),
          fit=(0.55, -1.2275))
    cliff("R", mat, rng, 8.0, 0.0, cliff_palette, -1.0,
          ((-0.45, 4.25, 2.25, True), (0.25, 4.95, 2.02, False), (-0.35, 5.70, 1.82, True)))
    # High stone bridge linking the two cliffs; the trail and the counting
    # wheel stay in the open corridor below it.
    box("BridgeL", (3.4, 1.55, 2.0), (-3.45, 8.85, -0.10), palette[1], mat, rot=(0, 0.06, 0.0))
    box("BridgeM", (3.6, 1.75, 2.1), (0.0, 8.95, 0.0), palette[1], mat)
    box("BridgeR", (3.4, 1.55, 2.0), (3.45, 8.85, -0.10), palette[2], mat, rot=(0, -0.06, 0.0))
    box("BridgeCapL", (1.9, 0.30, 1.55), (-3.35, 9.80, 0.05), palette[4], mat, rot=(0, 0, 0.08))
    box("BridgeCapM", (2.1, 0.32, 1.65), (0.0, 9.92, 0.12), palette[4], mat)
    box("BridgeCapR", (1.9, 0.30, 1.55), (3.35, 9.80, 0.05), palette[3], mat, rot=(0, 0, -0.08))
    cone("BridgeMossL", 0.85, 0.60, 0.20, (-2.65, 10.02, 0.30), palette[5], mat, vertices=7, rot=(0, 0, 0.4))
    cone("BridgeMossR", 0.75, 0.52, 0.18, (2.55, 10.00, 0.28), palette[6], mat, vertices=7, rot=(0, 0, 1.1))
    # Brass trough on the bridge top, with water in it; the source of both falls.
    box("Trough", (4.6, 0.42, 1.15), (0.0, 10.28, 0.20), palette[7], mat)
    box("TroughWater", (4.25, 0.20, 0.80), (0.0, 10.44, 0.22), palette[10], mat)
    box("TroughBandL", (0.28, 0.52, 1.28), (-1.85, 10.28, 0.20), palette[3], mat)
    box("TroughBandR", (0.28, 0.52, 1.28), (1.85, 10.28, 0.20), palette[3], mat)
    # World +x (east trail side, tag "L"): waterfall, foam, spray and pool sit
    # at the pulled-in cliff foot, north of the east lane and outside the wheel
    # plinth.
    waterfall("L", mat, palette, -4.90, -0.62, pool_x_scale=1.85, pool_z_off=0.30, pool_z_scale=0.78,
              heart_x_scale=1.25, heart_z_off=0.32, heart_z_scale=0.55,
              foam_z_off=0.35, foam_z_scale=0.80, spray_z_factor=0.40, drop_z_factor=0.50)
    # World -x (west trail side, tag "R"): same waterfall, pool and foam pulled
    # slightly north and narrowed so the west trail feather stays clear.
    waterfall("R", mat, palette, 4.75, 1.25, pool_x_scale=1.50, pool_z_off=-0.35, pool_z_scale=0.98,
              heart_x_scale=1.15, heart_z_off=-0.32, heart_z_scale=0.65,
              foam_z_off=0.28, foam_z_scale=0.90, spray_z_factor=0.75)
    # A small crest of pale water and moss on the bridge crown, the tallest point.
    cone("Crest", 0.95, 0.10, 1.15, (0.0, 11.05, -0.10), palette[11], mat, vertices=7, rot=(0, 0, 0.3))
    cone("CrestMoss", 1.05, 0.78, 0.26, (0.05, 10.62, -0.15), palette[5], mat, vertices=8, rot=(0, 0, 0.6))
    joined = join_all("FallsTwinCascade")
    export("falls-twin-cascade.glb", joined)


def spray_plume():
    mat = vertex_material("FallsSprayPlumeVertex")
    slate = srgb("#3d5f66")
    slate_light = srgb("#5d8084")
    teal = srgb("#2f8f9a")
    cyan = srgb("#5dbdd0")
    pale = srgb("#a9e6ee")
    foam = srgb("#eefcff")
    shade = srgb("#c6eef5")
    # Wet slate ring and teal puddle at the foot.
    cone("Ring", 0.78, 0.70, 0.18, (0.0, 0.08, 0.0), slate, mat, vertices=9, rot=(0, 0, 0.2))
    cone("RingLip", 0.86, 0.78, 0.10, (0.02, 0.03, -0.02), slate_light, mat, vertices=9, rot=(0, 0, 0.7))
    sphere("Puddle", 0.55, (0.0, 0.10, 0.0), teal, mat, segs=10, rings=4, scale=(1.0, 0.16, 0.86))
    sphere("PuddleHeart", 0.40, (0.0, 0.14, 0.0), cyan, mat, segs=9, rings=3, scale=(1.0, 0.12, 0.82))
    # Central faceted plume and four lower side plumes fanning out.
    cone("PlumeMain", 0.27, 0.03, 1.20, (0.0, 0.72, 0.0), foam, mat, vertices=6, rot=(0.04, 0.03, 0.0))
    cone("PlumeMid", 0.20, 0.05, 0.72, (0.0, 0.52, 0.0), shade, mat, vertices=6, rot=(0.02, 0.0, 0.0))
    cone("PlumeL", 0.17, 0.02, 0.86, (-0.30, 0.48, 0.10), foam, mat, vertices=6, rot=(-0.12, -0.38, 0.0))
    cone("PlumeR", 0.18, 0.02, 0.92, (0.31, 0.50, -0.04), shade, mat, vertices=6, rot=(0.16, 0.36, 0.0))
    cone("PlumeFront", 0.15, 0.02, 0.70, (0.06, 0.42, 0.30), pale, mat, vertices=6, rot=(-0.36, -0.06, 0.0))
    cone("PlumeBack", 0.14, 0.02, 0.64, (-0.08, 0.40, -0.30), foam, mat, vertices=6, rot=(0.34, 0.10, 0.0))
    # Foam lumps and two small droplets just off the tip.
    sphere("LumpL", 0.17, (-0.34, 0.20, 0.20), shade, mat, segs=7, rings=4, scale=(1.25, 0.75, 1.0))
    sphere("LumpR", 0.16, (0.36, 0.19, -0.16), foam, mat, segs=7, rings=4, scale=(1.2, 0.7, 1.05))
    sphere("LumpF", 0.13, (0.10, 0.17, 0.38), foam, mat, segs=7, rings=4, scale=(1.1, 0.7, 0.95))
    sphere("DropA", 0.085, (0.03, 1.46, 0.02), foam, mat, segs=6, rings=3)
    sphere("DropB", 0.065, (-0.14, 1.33, 0.10), pale, mat, segs=6, rings=3)
    joined = join_all("FallsSprayPlume")
    export("falls-spray-plume.glb", joined)


clear()
twin_cascade()
clear()
spray_plume()
print("DONE")
