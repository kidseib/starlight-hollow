"""Build the Alpha 11.3 Pebblecount Cove lighthouse as a hand-authored GLB.

The Cove landmark was a light procedural tower with two lit windows. This
model keeps the same footprint, height and beacon position but makes it a
whitewashed stone lighthouse: an octagonal plinth, a battered tower with a
coral tide-band, a blue door, two lit windows, a railed gallery and a copper
vent. The runtime still owns the glass lens, lamp, beam and warm/cold switch
through LandmarkArtBuilder._beacon().

Run with:
  .toolchain/blender-4.5.3-windows-x64/blender.exe -b \
    --python godot/tools/build_cove_lighthouse.py
"""
import math
import os

import bpy

OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "models", "cove-lighthouse.glb"))

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
for block in (bpy.data.meshes, bpy.data.materials):
    for item in list(block):
        if item.users == 0:
            block.remove(item)


def material(name, color, roughness=0.82, metallic=0.0, emission=None, strength=0.0):
    surface = bpy.data.materials.new(name)
    surface.use_nodes = True
    shader = surface.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1.0)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metallic
    if emission:
        shader.inputs["Emission Color"].default_value = (*emission, 1.0)
        shader.inputs["Emission Strength"].default_value = strength
    return surface


def finish(obj, surface, smooth=False):
    obj.data.materials.append(surface)
    if smooth:
        for polygon in obj.data.polygons:
            polygon.use_smooth = True


def box(name, size, at, surface, bevel=0.0, rotation=(0, 0, 0), bucket=None):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    obj.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel > 0:
        modifier = obj.modifiers.new("Bevel", "BEVEL")
        modifier.width = bevel
        modifier.segments = 3
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    finish(obj, surface)
    if bucket is not None:
        bucket.append(obj)
    return obj


def cylinder(name, at, radius, depth, surface, vertices=12, rotation=(0, 0, 0), bucket=None, smooth=True, radius_top=None):
    if radius_top is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=at, rotation=rotation)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=radius_top, depth=depth, location=at, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    finish(obj, surface, smooth)
    if bucket is not None:
        bucket.append(obj)
    return obj


def torus(name, at, major, minor, surface, rotation=(0, 0, 0), bucket=None):
    bpy.ops.mesh.primitive_torus_add(
        major_radius=major,
        minor_radius=minor,
        major_segments=32,
        minor_segments=8,
        location=at,
        rotation=rotation,
    )
    obj = bpy.context.object
    obj.name = name
    finish(obj, surface, True)
    if bucket is not None:
        bucket.append(obj)
    return obj


stone = material("Cove stone", (0.55, 0.54, 0.50), 0.95)
white = material("Whitewash", (0.82, 0.84, 0.78), 0.88)
coral = material("Coral stripe", (0.66, 0.22, 0.18), 0.78)
slate = material("Wet slate", (0.12, 0.16, 0.19), 0.72, 0.08)
brass = material("Salt brass", (0.56, 0.43, 0.20), 0.46, 0.55)
glass = material("Warm window", (0.94, 0.72, 0.32), 0.22, emission=(1.0, 0.55, 0.16), strength=1.15)
blue = material("Tide door", (0.13, 0.27, 0.30), 0.70)

static = []

# --- Plinth and footing -------------------------------------------------------
cylinder("Plinth", (0, 0, 0.23), 1.62, 0.46, stone, 12, bucket=static)
cylinder("PlinthStep", (0, 0, 0.49), 1.42, 0.12, stone, 12, bucket=static)
cylinder("PlinthBand", (0, 0, 0.58), 1.45, 0.07, slate, 12, bucket=static)
for i in range(8):
    angle = math.tau * i / 8.0
    box("Foot%d" % i, (0.34, 0.48, 0.20), (math.sin(angle) * 1.44, math.cos(angle) * 1.44, 0.18),
        stone, 0.025, (0, 0, -angle), bucket=static)

# --- Battered tower -----------------------------------------------------------
# 501: the tower was one frustum per half plus constant-radius bands wrapped
# around it, so every band cap cut the tower cone (slate/whitewash 7.65 m,
# coral/whitewash 8.76 m) and the cornice crossed the whitewash by 13.50 m.
# The tower is now one stacked profile: each white slice ends where a band
# starts, and each band is a frustum with the same taper, 40-50 mm proud, so
# no cap cuts a side. Same heights, radii and 12 sides as before.
def tower_r(z):
    if z <= 2.86:
        return 1.34 + (1.02 - 1.34) * (z - 0.58) / 2.28
    return 1.02 + (0.80 - 1.02) * (z - 2.86) / 1.72


def tower_slice(name, z0, z1, surface, bottom_in=0.0, top_out=0.0):
    # A band starts 5 mm inside the white slice below (so its bottom cap does
    # not reach the white side edge) and flares proud toward its top.
    r0 = tower_r(z0) - bottom_in
    r1 = tower_r(z1) + top_out
    cylinder(name, (0, 0, (z0 + z1) * 0.5), r0, z1 - z0, surface, 12, bucket=static, radius_top=r1)


tower_slice("TowerLower", 0.58, 2.21, white)
# Two coral tide-bands: the lower one is higher than a child's shoulder so it
# reads from the path, the upper one gives the white tower a clear middle.
tower_slice("CoralBand", 2.21, 2.39, coral, 0.005, 0.050)
tower_slice("TowerLowerMid", 2.39, 2.70, white)
tower_slice("TowerCollar", 2.70, 2.82, slate, 0.005, 0.050)
tower_slice("TowerLowerTop", 2.82, 3.13, white)
tower_slice("CoralBandHigh", 3.13, 3.27, coral, 0.005, 0.040)
tower_slice("TowerUpper", 3.27, 4.41, white)
tower_slice("TowerCornice", 4.41, 4.55, stone, 0.005, 0.085)

# --- Door and windows face local +Z (Blender -Y) ------------------------------
# Recessed dark frame behind the blue door gives it depth at the base.
# 501: the door stack was buried in the tower cone (max radius 1.34 over its
# height); moved 0.18 forward so its back clears the cone at every height.
box("DoorRecess", (0.70, 0.14, 1.30), (0, -1.42, 0.98), slate, 0.025, bucket=static)
box("Door", (0.56, 0.20, 1.08), (0, -1.47, 0.91), blue, 0.045, bucket=static)
# 462: 0.70 wide put the lintel sides on the DoorRecess sides at 0.00 mm
# (206 cm2); 4 cm wider keeps the stone proud of the slate recess.
# 501: the lintel back (-1.36) lay inside the slate recess (-1.49..-1.35)
# and 13.5 mm from its back face; moved out in front of the recess.
box("DoorLintel", (0.74, 0.22, 0.11), (0, -1.61, 1.51), stone, 0.012, bucket=static)
bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, location=(0, -1.565, 0.91))
knob = bpy.context.object
knob.name = "DoorKnob"
knob.scale = (0.055, 0.045, 0.055)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
finish(knob, brass, True)
static.append(knob)
for index, z in enumerate((2.02, 3.10)):
    # 462: the glass bottom face lay on the sill top face at 0.00 mm (296 cm2).
    # The window sits 4 mm into the sill instead of flush on it.
    # 501: the window stack was buried in the tower cone and the coral band
    # (warm window vs slate 0.51 m, vs tower 0.19 m, vs coral 0.50 m). Shifted
    # forward so its back clears the cone and band envelope at every height.
    wz = z + 0.004
    # Outward is -y; each layer starts in front of the one behind it.
    rear_y, glass_y, frame_y, sill_y = (-1.24, -1.36, -1.39, -1.40) if index == 0 else (-1.15, -1.27, -1.30, -1.31)
    box("WindowRear%d" % index, (0.42, 0.10, 0.58), (0, rear_y, wz), slate, 0.018, bucket=static)
    box("WindowGlass%d" % index, (0.31, 0.09, 0.45), (0, glass_y, wz), glass, 0.018, bucket=static)
    for side in (-1, 1):
        box("WindowFrame%d%s" % (index, side), (0.055, 0.13, 0.56), (side * 0.19, frame_y, wz),
            stone, 0.008, bucket=static)
    box("WindowSill%d" % index, (0.52, 0.17, 0.07), (0, sill_y, z - 0.26), stone, 0.008, bucket=static)

# Small coral diamonds between the windows break up the whitewash silhouette.
# 501: each tide mark sits 20 mm proud of the tower/band envelope instead of
# being buried in the cone.
for i, z in enumerate((1.50, 2.55, 3.58)):
    box("TideMark%d" % i, (0.16, 0.05, 0.16), (0.0, -(tower_r(z) + 0.045 + 0.02), z), coral, 0.012,
        (0, 0, math.pi * 0.25), bucket=static)

# --- Gallery ------------------------------------------------------------------
# 501: the gallery deck, lip and neck overlapped each other and the cornice
# (stone/slate 9.78 m, cornice/whitewash 13.50 m). They now stack with 5 mm
# gaps and a flared lip: cornice top 4.55, deck 4.56..4.69, lip 4.695..4.765
# (bottom 1.095, flaring to 1.18), neck 4.77..4.85. The 5 mm gaps keep the
# 458 stone/slate guard (0.5 mm) clear.
cylinder("GalleryDeck", (0, 0, 4.625), 1.10, 0.13, stone, 12, bucket=static)
cylinder("GalleryLip", (0, 0, 4.730), 1.095, 0.07, slate, 12, bucket=static, radius_top=1.18)
for i in range(10):
    angle = math.tau * i / 10.0
    x = math.sin(angle) * 1.03
    y = math.cos(angle) * 1.03
    box("RailingPost%d" % i, (0.065, 0.065, 0.62), (x, y, 5.08), brass, 0.006,
        (0, 0, -angle), bucket=static)
torus("RailingTop", (0, 0, 5.38), 1.03, 0.035, brass, bucket=static)
torus("RailingMid", (0, 0, 5.10), 1.03, 0.022, brass, bucket=static)
# The gallery is wider than the lantern cage, making a clear child-readable
# silhouette rather than a straight white cylinder with a bulb on top.
cylinder("GalleryNeck", (0, 0, 4.81), 0.73, 0.08, slate, 12, bucket=static)
# 4.77..4.85: starts 5 mm above the lip top.

# --- Merge static geometry by material ---------------------------------------
def merge_groups(objects, prefix):
    groups = {}
    for obj in list(objects):
        key = obj.data.materials[0].name if obj.data.materials else "unmaterialed"
        groups.setdefault(key, []).append(obj)
    merged = []
    for key, objs in groups.items():
        bpy.ops.object.select_all(action="DESELECT")
        for obj in objs:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            bpy.ops.object.join()
        joined = objs[0]
        joined.name = prefix + key.replace(" ", "_")
        merged.append(joined)
    return merged


merged = merge_groups(static, "Lighthouse_")
for obj in merged:
    obj.data.calc_loop_triangles()
triangles = sum(len(obj.data.loop_triangles) for obj in merged)
vertices = sum(len(obj.data.vertices) for obj in merged)
print("TRIANGLES", triangles)
print("VERTICES", vertices)
print("MESH_INSTANCES", len(merged))

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    use_selection=True,
    export_apply=True,
    export_draco_mesh_compression_enable=False,
)
print("EXPORTED", OUT)
print("BYTES", os.path.getsize(OUT))
