"""Build the original Meadow welcome arch from shaped timber and enamel."""
from math import cos, pi, sin, tau
from pathlib import Path

import bpy
from mathutils import Vector


def material(name, color, roughness=.86):
    surface = bpy.data.materials.new(name)
    surface.use_nodes = True
    shader = surface.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1)
    shader.inputs["Roughness"].default_value = roughness
    return surface


def timber(name, route, radii, surface):
    points = [Vector(point) for point in route]
    sides = 12
    vertices = []
    for index, point in enumerate(points):
        tangent = (points[min(index+1, len(points)-1)] - points[max(0,index-1)]).normalized()
        front = Vector((0, -1, 0))
        lateral = front.cross(tangent).normalized()
        for side in range(sides):
            angle = tau * side / sides
            vertices.append(point + radii[index] * (front * cos(angle) + lateral * sin(angle)))
    faces = [(j*sides+i, j*sides+(i+1)%sides, (j+1)*sides+(i+1)%sides, (j+1)*sides+i)
             for j in range(len(points)-1) for i in range(sides)]
    faces += [tuple(reversed(range(sides))), tuple(range(len(vertices)-sides, len(vertices)))]
    geometry = bpy.data.meshes.new(name)
    geometry.from_pydata(vertices, [], faces)
    geometry.update()
    obj = bpy.data.objects.new(name, geometry)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(surface)
    bpy.context.view_layer.objects.active = obj
    return obj


def cap(name, at, scale, surface):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, location=at)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    obj.data.materials.append(surface)
    for polygon in obj.data.polygons:
        polygon.use_smooth = True
    return obj


bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
wood = material("Chestnut timber", (.31, .142, .078))
edge = material("Oiled trim", (.48, .24, .124))
stone = material("Weathered meadow stone", (.32, .345, .30))
leaf = material("Sage enamel", (.23, .43, .29))
gold = material("Ochre enamel", (.84, .47, .12), .61)
linen = material("Parchment enamel", (.73, .58, .37))

# Blender coordinates are x across, y depth, z up.
for sign in (-1, 1):
    timber("Hand-cut post", [(sign*x,0,z) for x,z in ((3.86,0),(3.85,.12),(3.81,.7),(3.74,2.15),(3.66,3.06),(3.65,3.16))],
           [.25,.29,.24,.22,.25,.215], wood)
    cap("Stone shoulder", (sign*3.85,0,.13), (.46,.39,.24), stone)
    for z in (.31, 2.52, 2.62):
        cap("Carved trim", (sign*(3.82 if z < 1 else 3.71),0,z), (.29,.29,.072), edge)
    timber("Curved brace", [(sign*x,0,z) for x,z in ((3.72,1.74),(3.61,2.18),(3.32,2.58),(2.93,2.86),(2.58,3.01))],
           [.13,.12,.113,.105,.084], edge)
    for i in range(3):
        brass = cap("Joinery pin", (sign*3.72,-.228,2.12+i*.14), (.054,.047,.052), gold)
        brass.rotation_euler.y = .23*i

sweep = [(x,0,3.13+.56*(1-(x/3.72)**2)) for x in [-3.72+i*.31 for i in range(25)]]
timber("Rising lintel", sweep, [.245-.025*abs(p[0])/3.72 for p in sweep], wood)
timber("Painted lintel highlight", [(x,-.20,z+.10) for x,_,z in sweep], [.046]*len(sweep), edge)
cap("Meadow badge", (0,-.23,3.67), (.47,.106,.37), leaf)
cap("Sun centre", (0,-.335,3.67), (.148,.036,.152), gold)
for i in range(9):
    angle = tau*i/9
    ray = cap("Sun ray", (cos(angle)*.234,-.337,3.67+sin(angle)*.242), (.07,.025,.035), linen)
    ray.rotation_euler.y = -angle
for side in (-1, 1):
    for i in range(4):
        x = side * (.79 + .56*i)
        z = 3.39 - abs(x)*.091
        cap("Painted peg", (x,-.212,z), (.081,.044,.075), [linen,gold,leaf,linen][i])
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.normals_make_consistent(inside=False)
bpy.ops.object.mode_set(mode="OBJECT")
bpy.ops.export_scene.gltf(
    filepath=str(Path(__file__).resolve().parents[1] / "assets/models/meadow_welcome_arch.glb"),
    export_format="GLB",
)
