"""Authors the storybook creature sculpts for Starlight Hollow.

Run with the portable Blender:

    .toolchain/blender-4.5.3-windows-x64/blender.exe -b --python tools/blender/creature_kit.py -- <outdir> <previewdir>

world/adventure/creature.gd animates named nodes: eyes, brows, mouth, arms,
feet, tuft and glow. This script supplies the silhouette those nodes sit on.

Two decisions matter for how these read in game:

* Body, neck, head, muzzle, cheeks and ears are boolean-unioned into ONE mesh.
  Overlapping spheres leave a hard crease where the surfaces cross, which is
  what made the old primitive creatures look like stacked balls. One continuous
  surface has a single smooth silhouette from every angle.
* Parts are authored in the rig's 1.06 m frame and the rig scales the whole
  thing per species, exactly as it scaled the primitives. Godot tints every
  part from the island palette, so these meshes ship flat white.

Authoring frame (Blender, Z up, front = -Y):
    Godot (x, y, z) -> Blender (x, -z, y)
"""

import math
import os
import sys

import bpy
from mathutils import Euler, Vector

SEGMENTS = 64
RINGS = 32


# ---------------------------------------------------------------- scene utils


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE_NEXT"
    scene.world = bpy.data.worlds.new("W")
    scene.world.use_nodes = True
    background = scene.world.node_tree.nodes["Background"]
    background.inputs["Color"].default_value = (0.70, 0.75, 0.80, 1.0)
    background.inputs["Strength"].default_value = 0.85


def clay(name="Clay", color=(0.84, 0.82, 0.78, 1.0)):
    material = bpy.data.materials.get(name)
    if material:
        return material
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    bsdf = material.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = color
    bsdf.inputs["Roughness"].default_value = 0.66
    bsdf.inputs["Metallic"].default_value = 0.0
    return material


def sphere(name, scale, radius=1.0, segments=SEGMENTS, rings=RINGS):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, radius=radius)
    obj = bpy.context.object
    obj.name = name
    obj.data.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return obj


def cylinder(name, radius, depth, vertices=32):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth)
    obj = bpy.context.object
    obj.name = name
    obj.data.name = name
    return obj


def place(obj, at):
    obj.location = Vector(at)
    return obj


def squash(obj, z_bottom=1.0, z_top=1.0):
    """Scales the lower/upper half of a mesh in place (local Z, centred origin)."""
    for vertex in obj.data.vertices:
        co = vertex.co
        factor = z_bottom if co.z < 0.0 else z_top
        co.x *= factor
        co.y *= factor
    return obj


def taper(obj, bottom=1.0, top=1.0, power=1.0):
    """Linear (or curved) width profile from bottom to top of a local-Z mesh."""
    lowest = min(vertex.co.z for vertex in obj.data.vertices)
    highest = max(vertex.co.z for vertex in obj.data.vertices)
    span = max(0.0001, highest - lowest)
    for vertex in obj.data.vertices:
        t = (vertex.co.z - lowest) / span
        factor = bottom + (top - bottom) * (t ** power)
        vertex.co.x *= factor
        vertex.co.y *= factor
    return obj


def bend_forward(obj, amount, focus=0.0):
    """Pushes the front (-Y) of a mesh outward, strongest at `focus` height."""
    for vertex in obj.data.vertices:
        if vertex.co.y >= 0.0:
            continue
        vertex.co.y -= amount * (1.0 - min(1.0, abs(vertex.co.z - focus)) ** 2)
    return obj


def shade(obj):
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.shade_smooth()
    for polygon in obj.data.polygons:
        polygon.use_smooth = True
    obj.data.update()
    return obj


def union(base, others, levels=0):
    for other in others:
        modifier = base.modifiers.new("union", "BOOLEAN")
        modifier.operation = "UNION"
        modifier.solver = "EXACT"
        modifier.object = other
        bpy.context.view_layer.objects.active = base
        bpy.ops.object.modifier_apply(modifier=modifier.name)
        bpy.data.objects.remove(other, do_unlink=True)
    if levels > 0:
        modifier = base.modifiers.new("subsurf", "SUBSURF")
        modifier.levels = levels
        modifier.render_levels = levels
        bpy.context.view_layer.objects.active = base
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    # Booleans leave stray coplanar faces and a hard normal seam where two
    # surfaces meet; recalculating outside and smoothing removes both.
    bpy.context.view_layer.objects.active = base
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=0.0004)
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    return shade(base)


def apply_transform(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    obj.select_set(False)


def set_material(obj, material):
    obj.data.materials.clear()
    obj.data.materials.append(material)
    return obj


def join(objects, name):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.object.join()
    joined = bpy.context.object
    joined.name = name
    joined.data.name = name
    return joined


def petal(name, length, width, thickness):
    """A rounded leaf blade: an ellipsoid with a soft point, never a spike."""
    blade = sphere(name, (width, thickness, length), segments=40, rings=20)
    for vertex in blade.data.vertices:
        co = vertex.co
        t = co.z / max(0.0001, length)
        if t > 0.0:
            squeeze = 1.0 - 0.30 * (t ** 2.4)
            co.x *= squeeze
            co.y *= squeeze
    return blade


def leaf(name, length, width, thickness, curl=0.0):
    """A rounded, slightly cupped leaf blade rather than a spike."""
    blade = sphere(name, (width, thickness, length), segments=32, rings=16)
    for vertex in blade.data.vertices:
        co = vertex.co
        t = co.z / max(0.0001, length)
        # Rounded tip and a narrow base: a leaf, not a cone.
        taper = max(0.14, max(0.0, math.cos(t * math.pi * 0.5)) ** 0.75)
        co.x *= taper
        co.y *= taper * 0.9
        co.y -= curl * (1.0 - t * t) * 0.5
    return blade


# ---------------------------------------------------------------- creatures


def build_mossy(material):
    parts = {}

    torso = sphere("Body", (0.355, 0.330, 0.320))
    taper(torso, bottom=1.02, top=0.86, power=0.7)
    bend_forward(torso, 0.035, focus=0.55)
    place(torso, (0.0, 0.0, 0.40))

    neck = cylinder("NeckTMP", 0.155, 0.20, vertices=40)
    place(neck, (0.0, 0.0, 0.66))

    head = sphere("HeadTMP", (0.270, 0.252, 0.246))
    taper(head, bottom=0.90, top=1.0, power=1.4)
    place(head, (0.0, -0.02, 0.905))

    # Small soft cheeks only. A full muzzle union read as a moustache and
    # swallowed the whole lower face; the mouth parts carry that area instead.
    cheeks = []
    for side in (-1.0, 1.0):
        cheek = sphere("CheekTMP", (0.092, 0.078, 0.072), segments=32, rings=16)
        place(cheek, (0.132 * side, -0.105, 0.828))
        cheeks.append(cheek)

    ears = []
    for side in (-1.0, 1.0):
        ear = sphere("EarTMP", (0.086, 0.050, 0.112), segments=32, rings=16)
        place(ear, (0.212 * side, 0.0, 1.020))
        ear.rotation_euler = Euler((0.0, math.radians(22.0 * side), 0.0))
        ears.append(ear)

    for part in [neck, head] + cheeks + ears:
        apply_transform(part)
    body = union(torso, [neck, head] + cheeks + ears, levels=1)
    body.name = "Body"
    body.data.name = "Body"
    set_material(body, material)
    parts["Body"] = body

    # Sits proud of the body surface by ~15 mm: coplanar patches z-fight and
    # vanish, which is why the first pass had no belly at all.
    # The patch is a lens, not a disc: its centre must sit clearly proud of the
    # torso or the body surface pokes through the middle and reads as a navel.
    belly = sphere("Belly", (0.196, 0.100, 0.216), segments=40, rings=20)
    place(belly, (0.0, -0.292, 0.410))
    shade(belly)
    set_material(belly, material)
    parts["Belly"] = belly

    # Arms have to clear the torso surface or the wave animation moves something
    # the player cannot see: the body is 0.355 wide at the waist, so these sit
    # at 0.352 and hang forward enough to read from the front.
    for side, key in ((-1.0, "ArmL"), (1.0, "ArmR")):
        arm = sphere(key, (0.092, 0.086, 0.172), segments=32, rings=16)
        place(arm, (0.352 * side, -0.075, 0.400))
        arm.rotation_euler = Euler((0.0, math.radians(16.0 * side), 0.0))
        bpy.context.view_layer.objects.active = arm
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
        shade(arm)
        set_material(arm, material)
        parts[key] = arm

    for side, key in ((-1.0, "FootL"), (1.0, "FootR")):
        foot = sphere(key, (0.112, 0.150, 0.066), segments=32, rings=16)
        place(foot, (0.148 * side, -0.105, 0.066))
        shade(foot)
        set_material(foot, material)
        parts[key] = foot

    # Two blades swept BACK off the crown keep the head silhouette round. A
    # cental upright blade read as a flame once the creature's own glow light
    # caught it.
    blades = []
    for index, (lean, yaw, length, width) in enumerate((
        (-52.0, 18.0, 0.115, 0.062),
        (-48.0, -20.0, 0.105, 0.058),
    )):
        blade = petal("TuftTMP%d" % index, length, width, 0.030)
        blade.location = Vector((0.0, 0.012, 0.0))
        blade.rotation_euler = Euler((math.radians(lean), math.radians(yaw), 0.0))
        apply_transform(blade)
        blades.append(blade)
    tuft = join(blades, "Tuft")
    tuft.location = Vector((0.0, 0.015, 1.105))
    shade(tuft)
    set_material(tuft, material)
    parts["Tuft"] = tuft

    tail = sphere("Tail", (0.082, 0.092, 0.082), segments=32, rings=16)
    place(tail, (0.0, 0.300, 0.295))
    shade(tail)
    set_material(tail, material)
    parts["Tail"] = tail

    # Shoulder moss clumps were dropped: half-sunk spheres on a body surface read
    # as holes, not as weathering.
    return parts


def build_guardian(material):
    parts = {}

    torso = sphere("Body", (0.300, 0.268, 0.350))
    # A robe: narrow shoulders flowing into a wide hem, with a soft forward lean.
    taper(torso, bottom=1.16, top=0.84, power=1.8)
    bend_forward(torso, 0.030, focus=0.55)
    place(torso, (0.0, 0.0, 0.40))

    neck = cylinder("NeckTMP", 0.130, 0.16, vertices=40)
    place(neck, (0.0, 0.0, 0.68))

    # The face rig (eyes, brows, mouth) uses fixed offsets shared by every
    # species, so the head has to stay in the same size class as the mossy's or
    # the brows end up floating above the skull.
    head = sphere("HeadTMP", (0.248, 0.232, 0.228))
    taper(head, bottom=0.92, top=1.0, power=1.2)
    place(head, (0.0, -0.015, 0.905))

    # The hood sits behind the skull as a raised rim, so the silhouette reads
    # as someone wearing something rather than a bare round head.
    hood = sphere("HoodTMP", (0.258, 0.238, 0.216), segments=48, rings=24)
    place(hood, (0.0, 0.070, 0.935))

    for part in (neck, head, hood):
        apply_transform(part)
    body = union(torso, [neck, head, hood], levels=1)
    body.name = "Body"
    body.data.name = "Body"
    set_material(body, material)
    parts["Body"] = body



    # Leaves drape DOWN over the shoulders. Rotated flat they read as propeller
    # blades, which is what the first pass looked like.
    collar = []
    for index in range(9):
        angle = -math.pi * 0.92 + index * (math.pi * 1.84 / 8.0)
        blade = petal("CollarTMP%d" % index, 0.165, 0.060, 0.020)
        blade.location = Vector((0.0, 0.0, 0.0))
        blade.rotation_euler = Euler((math.radians(104.0), 0.0, angle))
        apply_transform(blade)
        blade.location = Vector((math.sin(angle) * 0.175, math.cos(angle) * 0.140 - 0.01, 0.680))
        collar.append(blade)
    # A small moss crown behind the ears, not horns on the skull.
    crown = []
    for index, (x, tilt, lean) in enumerate(((-0.062, -30.0, -40.0), (0.0, 0.0, -34.0), (0.062, 30.0, -38.0))):
        blade = petal("CrownTMP%d" % index, 0.105, 0.048, 0.020)
        blade.location = Vector((0.0, 0.0, 0.0))
        blade.rotation_euler = Euler((math.radians(lean), math.radians(tilt), 0.0))
        apply_transform(blade)
        blade.location = Vector((x, 0.085, 1.040))
        crown.append(blade)
    tuft = join(collar + crown, "Tuft")
    shade(tuft)
    set_material(tuft, material)
    parts["Tuft"] = tuft

    pads = []
    for side in (-1.0, 1.0):
        pad = sphere("PadTMP", (0.170, 0.158, 0.098), segments=32, rings=16)
        place(pad, (0.246 * side, 0.0, 0.628))
        pad.rotation_euler = Euler((0.0, math.radians(16.0 * side), 0.0))
        apply_transform(pad)
        pads.append(pad)
    bark = join(pads, "Bark")
    shade(bark)
    set_material(bark, material)
    parts["Bark"] = bark

    for side, key in ((-1.0, "ArmL"), (1.0, "ArmR")):
        arm = sphere(key, (0.080, 0.076, 0.188), segments=32, rings=16)
        place(arm, (0.322 * side, -0.060, 0.430))
        arm.rotation_euler = Euler((0.0, math.radians(12.0 * side), 0.0))
        bpy.context.view_layer.objects.active = arm
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
        shade(arm)
        set_material(arm, material)
        parts[key] = arm

    for side, key in ((-1.0, "FootL"), (1.0, "FootR")):
        foot = sphere(key, (0.098, 0.135, 0.058), segments=32, rings=16)
        place(foot, (0.118 * side, -0.080, 0.058))
        shade(foot)
        set_material(foot, material)
        parts[key] = foot

    # A wide, high chest patch. The first version was a low narrow almond that
    # read as a hole rather than a belly.
    belly = sphere("Belly", (0.150, 0.080, 0.150), segments=32, rings=16)
    place(belly, (0.0, -0.286, 0.470))
    shade(belly)
    set_material(belly, material)
    parts["Belly"] = belly

    # The staff is not part of the sculpt: grove_story.gd already builds a
    # twisted staff with a lit lantern, and two staffs read as an error.
    return parts


# ------------------------------------------------------------------- export


def export(parts, path):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in parts.values():
        obj.select_set(True)
    bpy.context.view_layer.objects.active = list(parts.values())[0]
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_materials="EXPORT",
        export_yup=True,
        export_cameras=False,
        export_lights=False,
    )
    print("WROTE %s" % path)


def render_preview(path):
    scene = bpy.context.scene
    camera_data = bpy.data.cameras.new("Cam")
    camera = bpy.data.objects.new("Cam", camera_data)
    scene.collection.objects.link(camera)
    camera.location = Vector((1.35, -2.45, 1.10))
    target = Vector((0.0, 0.0, 0.60))
    camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera_data.lens = 66.0
    scene.camera = camera

    key = bpy.data.lights.new("Key", "SUN")
    key.energy = 3.2
    key.angle = math.radians(20.0)
    key_object = bpy.data.objects.new("Key", key)
    key_object.rotation_euler = Euler((math.radians(54.0), 0.0, math.radians(34.0)))
    scene.collection.objects.link(key_object)

    fill = bpy.data.lights.new("Fill", "AREA")
    fill.energy = 110.0
    fill.size = 3.2
    fill_object = bpy.data.objects.new("Fill", fill)
    fill_object.location = Vector((-2.0, -1.8, 1.5))
    fill_object.rotation_euler = Euler((math.radians(68.0), 0.0, math.radians(-48.0)))
    scene.collection.objects.link(fill_object)

    rim = bpy.data.lights.new("Rim", "AREA")
    rim.energy = 80.0
    rim.size = 2.4
    rim_object = bpy.data.objects.new("Rim", rim)
    rim_object.location = Vector((0.4, 2.4, 1.7))
    rim_object.rotation_euler = Euler((math.radians(-62.0), 0.0, math.radians(8.0)))
    scene.collection.objects.link(rim_object)

    scene.render.resolution_x = 720
    scene.render.resolution_y = 720
    scene.render.filepath = path
    scene.render.image_settings.file_format = "PNG"
    bpy.ops.render.render(write_still=True)
    print("WROTE %s" % path)


def main():
    argv = sys.argv
    outdir = argv[argv.index("--") + 1] if "--" in argv else os.getcwd()
    previewdir = argv[argv.index("--") + 2] if "--" in argv else outdir
    os.makedirs(outdir, exist_ok=True)
    os.makedirs(previewdir, exist_ok=True)

    for name, builder in (("mossy_alpha10", build_mossy), ("guardian_alpha10", build_guardian)):
        clear_scene()
        parts = builder(clay())
        export(parts, os.path.join(outdir, name + ".glb"))
        render_preview(os.path.join(previewdir, name + "-front.png"))


main()
