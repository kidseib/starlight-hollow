"""Build the Meadow path lantern: a leaning wooden post with an iron lantern.

Run with:
  /c/Users/error/tools/blender/blender-4.5.3-windows-x64/blender.exe --background \
      --python tools/blender/build_path_lantern.py

Writes two GLBs, one with warm lit glass and one with cold unlit glass, so the
runtime can vary which posts are lit by choosing a scene. Original project work
built from primitives. Authoring convention: origin at the post's foot, +z the
face the lantern arm points to.
"""

import bpy
import math
import os


ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MODELS = os.path.join(ROOT, "godot", "assets", "models")

HEIGHT = 2.45
ARM = 0.36


def clear():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for mesh in list(bpy.data.meshes):
        if mesh.users == 0:
            bpy.data.meshes.remove(mesh)
    for mat in list(bpy.data.materials):
        if mat.users == 0:
            bpy.data.materials.remove(mat)


def material(name, color, rough=0.8, metal=0.0, emit=None, strength=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    node = mat.node_tree.nodes.get("Principled BSDF")
    node.inputs["Base Color"].default_value = (*color, 1.0)
    node.inputs["Roughness"].default_value = rough
    node.inputs["Metallic"].default_value = metal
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


def box(name, size, at, mat, rot=(0, 0, 0), bev=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = (size[0], size[1], size[2])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bev > 0.0:
        bevel(obj, bev)
    return assign(obj, mat)


def bevel(obj, width=0.02, segments=2):
    mod = obj.modifiers.new("bev", "BEVEL")
    mod.width = width
    mod.segments = segments
    mod.limit_method = "ANGLE"
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
    return obj


def cone(name, r1, r2, depth, at, mat, vertices=8, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=r1, radius2=r2,
                                    depth=depth, location=place(at), rotation=rot)
    obj = bpy.context.object
    obj.name = name
    return assign(obj, mat)


def sphere(name, radius, at, mat, segs=12, rings=8, scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings, radius=radius,
                                         location=place(at))
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return assign(obj, mat)


def join_all(name):
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.object.join()
    obj = bpy.context.object
    obj.name = name
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return obj


def build(lit, suffix):
    clear()
    wood = material("LanternWood", (0.32, 0.21, 0.13), 0.92)
    wood_worn = material("LanternWoodWorn", (0.45, 0.32, 0.21), 0.78)
    iron = material("LanternIron", (0.08, 0.08, 0.09), 0.52, 0.75)
    moss = material("LanternMoss", (0.33, 0.45, 0.24), 0.95)
    if lit:
        glass = material("LanternGlass", (1.0, 0.86, 0.58), 0.25, 0.0,
                         (1.0, 0.72, 0.36), 3.2)
    else:
        glass = material("LanternGlass", (0.55, 0.62, 0.60), 0.35, 0.0,
                         (0.55, 0.62, 0.60), 0.15)

    # 1. The post: a tapered octagon with a slight lean, foot buried 0.06 m.
    post = cone("Post", 0.075, 0.058, HEIGHT, (0.0, HEIGHT * 0.5 - 0.06, 0.0), wood, 8)
    post.rotation_euler[1] = math.radians(2.5)

    # 2. Wear where a hand would touch it: a polished band at 1.05 m and a
    # second at 1.55 m, both paler and smoother than the rest of the post.
    for i, y in enumerate((1.02, 1.52)):
        cylinder("Wear%d" % i, 0.072, 0.12, (0.012, y, 0.0), wood_worn, 8)

    # 3. Iron straps: two bands and a base shoe.
    for i, y in enumerate((0.24, 1.86)):
        cylinder("Strap%d" % i, 0.082, 0.05, (0.0, y, 0.0), iron, 8)
    cylinder("Shoe", 0.098, 0.16, (0.0, 0.02, 0.0), iron, 8)

    # 4. The arm: an iron bracket cantilevered toward +z, with a scroll brace.
    box("Arm", (0.05, 0.05, ARM), (0.0, HEIGHT - 0.06, ARM * 0.5), iron, bev=0.008)
    box("Brace", (0.04, 0.42, 0.04), (0.0, HEIGHT - 0.28, 0.14), iron,
        rot=(math.radians(-38.0), 0, 0), bev=0.006)
    box("Head", (0.08, 0.10, 0.10), (0.0, HEIGHT - 0.06, 0.0), iron, bev=0.01)

    # 5. The lantern: a hanging four-pane lamp in an iron cage.
    lx, ly, lz = 0.0, HEIGHT - 0.50, ARM
    box("LampBody", (0.18, 0.20, 0.18), (lx, ly, lz), glass)
    for sx in (-1, 1):
        box("LampCorner%d" % sx, (0.022, 0.23, 0.022), (lx + sx * 0.09, ly, lz), iron)
        box("LampCornerZ%+d" % sx if sx > 0 else "LampCornerZ%d" % sx, (0.022, 0.23, 0.022),
            (lx, ly, lz + sx * 0.09), iron)
    box("LampRoof", (0.24, 0.05, 0.24), (lx, ly + 0.12, lz), iron)
    cone("LampCap", 0.15, 0.02, 0.10, (lx, ly + 0.19, lz), iron, 4)
    box("LampFloor", (0.22, 0.04, 0.22), (lx, ly - 0.11, lz), iron)
    cylinder("LampHook", 0.012, 0.16, (0.0, HEIGHT - 0.14, ARM), iron, 6)

    # 6. Moss at the foot and up the shaded face, and a nail a child can see.
    sphere("MossFoot", 0.16, (0.05, 0.02, 0.02), moss, scale=(1.2, 0.35, 1.1))
    sphere("MossSide", 0.09, (-0.06, 0.30, -0.02), moss, scale=(0.8, 0.5, 0.7))
    cylinder("Nail", 0.02, 0.05, (0.0, 1.34, 0.06), iron, 6, rot=(math.radians(90), 0, 0))

    obj = join_all("MeadowPathLantern" + suffix)
    path = os.path.join(MODELS, "meadow-path-lantern%s.glb" % suffix)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=True)
    print("WROTE", path, os.path.getsize(path),
          "TRIANGLES", sum(len(p.vertices) - 2 for p in obj.data.polygons))


build(True, "")
build(False, "-unlit")
