"""Build the original Honey meshes in game coordinates, then export glTF."""
from math import cos, sin, pi, tau
from pathlib import Path

import bpy
import bmesh


def blender_point(point):
    x, y, z = point
    return x, -z, y


def material(name, color, roughness=.78):
    out = bpy.data.materials.new(name)
    out.use_nodes = True
    shader = out.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1)
    shader.inputs["Roughness"].default_value = roughness
    return out


def mesh(name, vertices, faces, surfaces, material_indices=None):
    geometry = bpy.data.meshes.new(name)
    geometry.from_pydata([blender_point(point) for point in vertices], [], faces)
    geometry.update()
    obj = bpy.data.objects.new(name, geometry)
    bpy.context.collection.objects.link(obj)
    for surface in surfaces:
        geometry.materials.append(surface)
    for index, polygon in enumerate(geometry.polygons):
        polygon.use_smooth = len(polygon.vertices) in (3, 4)
        if material_indices:
            polygon.material_index = material_indices[index]
    topology = bmesh.new()
    topology.from_mesh(geometry)
    bmesh.ops.recalc_face_normals(topology, faces=list(topology.faces))
    topology.to_mesh(geometry)
    topology.free()
    return obj


def shell(name, profile, surface, bands=(), elevation=0):
    sides = 48
    vertices = []
    faces = []
    materials = []
    for z, width, height in profile:
        for i in range(sides):
            angle = tau * i / sides
            x = cos(angle) * width * (1 + .035 * sin(angle))
            y = elevation + sin(angle) * height
            ripple = .018 * cos(angle * 2) * min(1, width * 6)
            vertices.append((x, y, z + ripple))
    for j in range(len(profile)-1):
        for i in range(sides):
            current = j*sides + i
            next_around = j*sides + (i+1)%sides
            faces.append((next_around, current, current+sides, next_around+sides))
            materials.append(1 if j in bands else 0)
    faces.extend([tuple(range(sides)), tuple(reversed(range(len(vertices)-sides, len(vertices))))])
    materials.extend([0, 0])
    return mesh(name, vertices, faces, surface, materials)


def stroke(name, points, radius, surface, loop=False):
    curve = bpy.data.curves.new(name, "CURVE")
    curve.dimensions = "3D"
    curve.resolution_u = 6
    curve.bevel_depth = radius
    curve.bevel_resolution = 2
    spline = curve.splines.new("BEZIER")
    spline.bezier_points.add(len(points)-1)
    spline.use_cyclic_u = loop
    for point, position in zip(spline.bezier_points, points):
        point.co = blender_point(position)
        point.handle_left_type = point.handle_right_type = "AUTO"
    obj = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(obj)
    curve.materials.append(surface)
    return obj


def rounded(name, at, dimensions, surface, radius):
    bpy.ops.mesh.primitive_cube_add(size=1, location=blender_point(at))
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = dimensions[0], dimensions[2], dimensions[1]
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(surface)
    bevel = obj.modifiers.new("Sewn round edge", "BEVEL")
    bevel.width = radius
    bevel.segments = 4
    obj.modifiers.new("Soft face normals", "WEIGHTED_NORMAL")
    return obj


def point_on_outline(outline, j, t):
    a, b, c, d = [outline[(j + k) % len(outline)] for k in (-1, 0, 1, 2)]
    return tuple(.5*((2*b[i]) + (-a[i]+c[i])*t
                     + (2*a[i]-5*b[i]+4*c[i]-d[i])*t*t
                     + (-a[i]+3*b[i]-3*c[i]+d[i])*t*t*t) for i in range(2))


def wing(name, side, span, drop, skin, vein):
    outline = [(0, 0), (.17, .125), (.49, .15), (.72, .04),
               (.72, -.15), (.53, -.30), (.27, -.24), (.06, -.10)]
    boundary = [point_on_outline(outline, i, j/6) for i in range(len(outline)) for j in range(6)]
    center = (.35, -.061)
    rows = (0.24, .51, .78, 1)
    points = []
    faces = []
    for sign in (1, -1):
        for r in rows:
            for x, z in boundary:
                x = center[0] + (x-center[0])*r
                z = center[1] + (z-center[1])*r
                y = .058 * sin(pi*r*.5) + sign * (.006 + .025 * (1-r))
                points.append((side*x*span, y*span+drop, z*span))
    n = len(boundary)
    half = n*len(rows)
    for sign_index in range(2):
        base = sign_index * half
        for j in range(len(rows)-1):
            for i in range(n):
                q = base+j*n+i
                q_next = base+j*n+(i+1)%n
                face = (q, q_next, q_next+n, q+n)
                faces.append(face if (side > 0) == (sign_index == 0) else tuple(reversed(face)))
        cap = tuple(base+i for i in range(n))
        faces.append(tuple(reversed(cap)) if (side > 0) == (sign_index == 0) else cap)
    for i in range(n):
        a = half-n+i
        b = half-n+(i+1)%n
        edge = (a, b, b+half, a+half)
        faces.append(edge if side > 0 else tuple(reversed(edge)))
    parent = mesh(name, points, faces, [skin])
    for index, trace in enumerate([
        [(0, .012, 0), (.18, .045, -.044), (.41, .067, -.067), (.66, .061, -.082)],
        [(.20, .052, -.053), (.34, .066, -.128), (.48, .062, -.207), (.57, .061, -.235)],
        [(.33, .066, -.056), (.43, .066, .016), (.59, .060, .075)],
    ]):
        marking = stroke(name + " vein " + str(index),
                         [(side*x*span, y*span+drop, z*span) for x,y,z in trace], .007*span, vein)
        marking.parent = parent


bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
gold = material("Honeycomb gold", (.76, .39, .07))
amber = material("Toasted amber", (.40, .13, .033))
rose = material("Wildberry cloth", (.56, .085, .17))
cloth_light = material("Wildberry selvedge", (.81, .26, .34))
leather = material("Warm russet leather", (.29, .13, .065))
leather_light = material("Russet edge", (.44, .23, .11))
bronze = material("Sun clasp", (.81, .46, .12), .46)
membrane = material("Pearl wing", (.67, .80, .89), .45)
vein = material("Pearl vein", (.43, .59, .69), .55)

shell("Thorax", [
    (-.365,.018,.024),(-.34,.13,.14),(-.29,.24,.241),(-.246,.284,.288),
    (-.229,.300,.31),(-.176,.33,.339),(-.154,.34,.35),(-.095,.355,.36),
    (-.068,.364,.367),(-.009,.36,.367),(.018,.36,.360),(.073,.355,.350),
    (.119,.34,.33),(.163,.322,.31),(.190,.31,.291),(.225,.28,.27),
    (.260,.24,.23),(.295,.178,.179),(.332,.104,.123),(.352,.021,.027),
], [gold, amber], bands=(3,4,5,8,9,12,13,14))

shell("Face", [
    (.102,.02,.025),(.125,.13,.14),(.155,.18,.179),(.196,.232,.215),
    (.252,.271,.245),(.317,.293,.265),(.382,.299,.271),(.444,.289,.258),
    (.504,.263,.225),(.556,.224,.189),(.605,.173,.142),(.638,.111,.095),
    (.66,.056,.057),(.668,.015,.016),
], [gold], elevation=.181)

for j, (z, radius) in enumerate(((.252,.260),(.277,.266),(.302,.263))):
    stroke("Scarf fold " + str(j),
           [(cos(tau*i/20)*radius, .02+sin(tau*i/20)*.231, z-.018*sin(tau*i/20)) for i in range(20)],
           .025, rose if j != 1 else cloth_light, True)
rounded("Scarf knot", (.214,.008,.325), (.132,.105,.105), rose, .035)
stroke("Scarf loose fold", [(.235,-.026,.34),(.294,-.123,.32),(.290,-.23,.27)], .045, rose)
stroke("Scarf hem", [(.234,-.025,.389),(.304,-.122,.364),(.297,-.219,.318)], .008, cloth_light)
rounded("Satchel", (-.322,-.137,.053), (.182,.204,.158), leather, .043)
rounded("Satchel flap", (-.323,-.073,.118), (.168,.098,.047), leather_light, .023)
rounded("Satchel clasp", (-.323,-.102,.144), (.042,.038,.018), bronze, .008)
stroke("Satchel strap", [(-.316,-.099,.027),(-.327,.061,.105),(-.244,.193,.24),(-.09,.239,.291)], .012, leather_light)
for side, label in [(-1, "Left"), (1, "Right")]:
    wing(label + "Upper", side, .94, .034, membrane, vein)
    wing(label + "Lower", side, .72, -.104, membrane, vein)

bpy.ops.object.select_all(action="SELECT")
bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
bpy.ops.object.convert(target="MESH")
bpy.ops.export_scene.gltf(
    filepath=str(Path(__file__).resolve().parents[1] / "assets/models/honey_sculpt.glb"),
    export_format="GLB",
)
