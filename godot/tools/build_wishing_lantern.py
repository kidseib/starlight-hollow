"""Build the original Wishing Lights lantern with Blender's glTF exporter."""
from math import cos, sin, tau
from pathlib import Path
import bpy


def material(name, color, roughness, metallic=0.0):
    out = bpy.data.materials.new(name)
    out.use_nodes = True
    shader = out.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1.0)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metallic
    return out


def lathe(name, profile, surface, sides=32, cap_bottom=True, cap_top=True):
    vertices = [(r * cos(tau * i / sides), r * sin(tau * i / sides), z)
                for z, r in profile for i in range(sides)]
    faces = [(j*sides+i, j*sides+(i+1)%sides, (j+1)*sides+(i+1)%sides, (j+1)*sides+i)
             for j in range(len(profile)-1) for i in range(sides)]
    if cap_bottom:
        faces.append(tuple(reversed(range(sides))))
    if cap_top:
        faces.append(tuple(range(len(vertices)-sides, len(vertices))))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(surface)
    for polygon in mesh.polygons:
        polygon.use_smooth = len(polygon.vertices) == 4


def rib(index, angle, surface):
    curve = bpy.data.curves.new(f"Rib {index}", "CURVE")
    curve.dimensions = "3D"
    curve.bevel_depth = .023
    curve.bevel_resolution = 3
    line = curve.splines.new("BEZIER")
    profile = ((.48, .34), (.66, .50), (1.01, .54), (1.32, .43), (1.49, .30))
    line.bezier_points.add(len(profile)-1)
    for point, (z, r) in zip(line.bezier_points, profile):
        point.co = (r*cos(angle), r*sin(angle), z)
        point.handle_left_type = point.handle_right_type = "AUTO"
    obj = bpy.data.objects.new(curve.name, curve)
    bpy.context.collection.objects.link(obj)
    curve.materials.append(surface)


bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
wood = material("Mulberry enamel", (.14, .07, .18), .79)
trim = material("Brushed apricot brass", (.69, .32, .09), .57, .14)
paper = material("Frosted paper", (.70, .53, .64), .84)
# 462: the Foot's top cap (z .52, r .35) sat on the Gilt lower rim's top
# cap (z .52, r .348): 3,780 cm2 coplanar in the same plane. The rim hides
# the Foot top, so the Foot's top cap is dropped instead of drawn twice.
lathe("Foot", [(0, .32), (.035, .44), (.115, .46), (.15, .41), (.19, .24),
               (.30, .17), (.39, .24), (.44, .39), (.52, .35)], wood, cap_top=False)
lathe("Gilt lower rim", [(.435,.371),(.46,.405),(.499,.401),(.52,.348)], trim)
lathe("Paper", [(.48,.29),(.55,.39),(.67,.475),(.81,.515),(.98,.517),
                (1.13,.49),(1.29,.415),(1.42,.305),(1.49,.26)], paper)
lathe("Crown", [(1.43,.29),(1.46,.34),(1.52,.33),(1.57,.26),
                 (1.64,.14),(1.70,.10),(1.72,.048)], wood)
lathe("Finial", [(1.70,.04),(1.73,.088),(1.77,.105),(1.82,.08),(1.86,.026)], trim)
for i in range(8):
    rib(i, tau*i/8, trim)
bpy.ops.object.select_all(action="SELECT")
bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
bpy.ops.object.convert(target="MESH")
destination = Path(__file__).resolve().parents[1] / "assets/models/wishing_lantern.glb"
bpy.ops.export_scene.gltf(filepath=str(destination), export_format="GLB")
