"""Build the Pond bridge look-pass model (piece 374).

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe --background --python \
      tools/blender/build_pond_lily.py

One project-generated low-poly GLB with one vertex-colour surface, so the
Pond-only decoration family costs one MultiMesh draw call:

  godot/assets/models/pond-moon-lily.glb
      A floating storybook water-lily for the pond water beside the bridge:
      a flat twelve-sided deep-teal lily pad (radius 0.48 m, 0.05 m thick)
      with a lighter teal centre disc and eight small gold rim beads; eight
      broad cream and pale-gold outer petals tilted outward at about 32
      degrees; eight smaller gold and deep-gold inner petals tilted at about
      57 degrees; and a gold/topaz/teal centre boss. The blossom rises about
      0.40 m above the pad's flat underside. Origin at the centre of the pad's
      underside (the water surface); no stone base, stem, root or arch is
      built. Built from primitives only; no third-party mesh, texture, image
      or font. Colours are flat, in the look-pass slate, teal, pale stone,
      cream and gold family.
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


def petal(name, phi, tilt, length, base_radius, base_r, base_y, color, mat, tip_radius=0.015):
    """A four-sided tapered petal from (base_r, base_y) outward and up."""
    # Authoring is (x, height, depth): the third component is depth, not up.
    out = Vector((math.cos(phi) * math.cos(tilt), math.sin(tilt), math.sin(phi) * math.cos(tilt)))
    base = Vector((math.cos(phi) * base_r, base_y, math.sin(phi) * base_r))
    mid = base + out * (length * 0.5)
    # Authoring (x, height, depth) -> Blender (x, depth, height).
    b_dir = Vector((out.x, out.z, out.y)).normalized()
    b_mid = Vector((mid.x, mid.z, mid.y))
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=base_radius, radius2=tip_radius,
                                    depth=length, location=b_mid)
    obj = bpy.context.object
    obj.name = name
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = Vector((0.0, 0.0, 1.0)).rotation_difference(b_dir)
    tip = base + out * length
    return paint(obj, color, mat), tip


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


def pond_moon_lily():
    mat = vertex_material("PondMoonLilyVertex")
    teal_deep = srgb("#236a73")
    teal = srgb("#2f8f9a")
    teal_light = srgb("#5dbdd0")
    slate_deep = srgb("#36565d")
    pale = srgb("#cfc4a8")
    pale_light = srgb("#e8dec4")
    cream = srgb("#f6e9c9")
    gold = srgb("#efd27a")
    gold_deep = srgb("#d9a441")
    warm = srgb("#ffd88c")

    # Flat teal lily pad, underside at y = 0.0 (water surface), 0.05 m thick.
    cylinder("Pad", 0.48, 0.05, (0.0, 0.025, 0.0), teal_deep, mat, vertices=12)
    cylinder("PadTop", 0.34, 0.016, (0.0, 0.057, 0.0), teal, mat, vertices=12)
    cylinder("PadCentre", 0.20, 0.012, (0.0, 0.070, 0.0), teal_light, mat, vertices=10)
    for i in range(8):
        phi = math.tau * float(i) / 8.0 + math.pi * 0.125
        rx = math.cos(phi) * 0.415
        rz = math.sin(phi) * 0.415
        sphere("RimBead%d" % i, 0.032, (rx, 0.056, rz), gold_deep if i % 2 else gold,
               mat, segs=5, rings=2, scale=(1.0, 0.7, 1.0))
    # Two small pad lobes peeking out at the cardinal sides, in pale teal.
    for i in range(4):
        phi = math.tau * float(i) / 4.0 + math.pi * 0.25
        cylinder("PadLobe%d" % i, 0.095, 0.030, (math.cos(phi) * 0.44, 0.018, math.sin(phi) * 0.44),
                 teal, mat, vertices=6)

    # Eight broad cream / pale-gold outer petals, tilted outward ~32 degrees.
    for i in range(8):
        phi = math.tau * float(i) / 8.0
        col = cream if i % 2 == 0 else gold
        _, tip = petal("OuterPetal%d" % i, phi, 0.56, 0.43, 0.150, 0.10, 0.130, col, mat)
        sphere("OuterTip%d" % i, 0.042, (tip.x, tip.y, tip.z), gold if i % 2 == 0 else cream,
               mat, segs=5, rings=2)
    # Eight smaller gold / deep-gold inner petals between the outer ones.
    for i in range(8):
        phi = math.tau * float(i) / 8.0 + math.pi * 0.125
        col = gold if i % 2 == 0 else gold_deep
        petal("InnerPetal%d" % i, phi, 0.98, 0.28, 0.105, 0.06, 0.13, col, mat)
    # Centre boss: teal collar, gold disc, warm dome, slate top bead.
    cylinder("CentreCollar", 0.155, 0.055, (0.0, 0.155, 0.0), teal_deep, mat, vertices=10)
    cylinder("CentreDisc", 0.135, 0.050, (0.0, 0.205, 0.0), gold_deep, mat, vertices=10)
    sphere("CentreDome", 0.105, (0.0, 0.260, 0.0), warm, mat, segs=8, rings=4, scale=(1.0, 0.78, 1.0))
    sphere("CentreBead", 0.052, (0.0, 0.330, 0.0), cream, mat, segs=6, rings=3)
    # A ring of six tiny pins around the boss, a quiet gold star crown.
    for i in range(6):
        phi = math.tau * float(i) / 6.0
        sphere("CrownPin%d" % i, 0.030, (math.cos(phi) * 0.125, 0.235, math.sin(phi) * 0.125),
               cream if i % 2 == 0 else gold, mat, segs=5, rings=2)

    joined = join_all("PondMoonLily")
    export("pond-moon-lily.glb", joined)


clear()
pond_moon_lily()
print("DONE")
