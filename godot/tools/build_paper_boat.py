"""Build the two Paper Boat finds as one authored GLB for piece 470.

  PaperBoat      - the Words find (words-paper-boat), ordinary warm folded paper
  MoonPaperBoat  - the Hollow find (hollow-paper-boat), same shape recoloured in
                   cooler moonlit paper tones with a soft pale rim

Each root holds one mesh (`Body`), one surface, one material and one painted
128x128 atlas, 1.5k-2k triangles, no animations, no lights, no colliders. The
model is original project work (no CC0 pack piece): a folded paper hull with
pointed bow and stern, a V-folded triangle sail with a centre crease and ink
wish marks, a short mast stub, a little hanging lantern and creased rim tubes.

Run: .toolchain/blender-4.5.3-windows-x64/blender.exe -b \\
     --python godot/tools/build_paper_boat.py
"""
import math
import sys
from pathlib import Path

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from puffs_454_lib import (  # noqa: E402
    Mesh, bounds, export_glb, finish_object, make_atlas, make_material, palette,
)

ROOT = Path(__file__).resolve().parents[1]
GLB = ROOT / "assets/models/paper-boat.glb"
ATLAS_DIR = ROOT / "build/qa/470-work/atlas_src"

HULL_STATIONS = 13
RIM_Z = 0.12
SAIL_BASE_Z = 0.065
SAIL_APEX_Z = 0.585
SAIL_HALF = 0.235
SAIL_FOLD = 0.045
SAIL_THICK = 0.016


def station(t):
    x = 0.42 * t
    w = 0.175 * max(0.0, 1.0 - t * t) ** 0.58
    w = max(0.004, w)
    z_rim = RIM_Z + 0.075 * t ** 4
    z_keel = -0.105 + 0.045 * t * t
    return x, w, z_rim, z_keel


def outer_point(t, s, side):
    x, w, z_rim, z_keel = station(t)
    width = w * (math.cos(s * math.pi * 0.5) ** 0.62)
    z = z_rim + (z_keel - z_rim) * (s ** 0.85)
    return (x, side * width, z)


def inner_point(t, s, side):
    x, w, z_rim, z_keel = station(t)
    width = max(0.0, w - 0.014) * (math.cos(s * math.pi * 0.5) ** 0.62)
    top = z_rim - 0.006
    bottom = z_keel + 0.014
    z = top + (bottom - top) * (s ** 0.85)
    return (x, side * width, z)


def sail_point(u, v, back=False):
    half = SAIL_HALF * (1.0 - v) + 0.006
    x = u * half
    z = SAIL_BASE_Z + v * (SAIL_APEX_Z - SAIL_BASE_Z)
    y = -SAIL_FOLD * (1.0 - abs(u)) * (1.0 - 0.35 * v)
    if back:
        y += SAIL_THICK
    return (x, y, z)


def add_tri(m, a, b, c, cell, va=0.5, vb=0.5, vc=0.5):
    m.add([a, b, c], [(0, 1, 2)], cell, [va, vb, vc])


def add_quad(m, a, b, c, d, cell, v=(0.5, 0.5, 0.5, 0.5)):
    m.add([a, b, c, d], [(0, 1, 2), (0, 2, 3)], cell, list(v))


def add_hull(m):
    ts = [-1.0 + 2.0 * i / (HULL_STATIONS - 1) for i in range(HULL_STATIONS)]
    rows = [0.0, 0.34, 0.68]
    for side in (-1.0, 1.0):
        for i in range(len(ts) - 1):
            t0, t1 = ts[i], ts[i + 1]
            # Outer paper hull: rim -> upper crease -> lower crease -> keel.
            pts0 = [outer_point(t0, s, side) for s in rows]
            pts1 = [outer_point(t1, s, side) for s in rows]
            for r in range(len(rows) - 1):
                add_quad(m, pts0[r], pts1[r], pts1[r + 1], pts0[r + 1],
                         "body" if r == 0 else "body_dk",
                         (0.92 - 0.22 * r, 0.92 - 0.22 * r, 0.78 - 0.22 * r, 0.78 - 0.22 * r))
            _, _, _, k0 = station(t0)
            _, _, _, k1 = station(t1)
            add_quad(m, pts0[-1], pts1[-1], (station(t1)[0], 0.0, k1), (station(t0)[0], 0.0, k0),
                     "body_dk", (0.52, 0.52, 0.36, 0.36))
            # Inner paper wall, slightly darker where the hull shades itself.
            ir = [0.0, 0.45, 0.85]
            in0 = [inner_point(t0, s, side) for s in ir]
            in1 = [inner_point(t1, s, side) for s in ir]
            for r in range(len(ir) - 1):
                add_quad(m, in0[r], in1[r], in1[r + 1], in0[r + 1], "belly",
                         (0.72 - 0.18 * r, 0.72 - 0.18 * r, 0.56 - 0.18 * r, 0.56 - 0.18 * r))
            add_quad(m, in0[-1], in1[-1], (station(t1)[0], 0.0, k1 + 0.014),
                     (station(t0)[0], 0.0, k0 + 0.014), "belly", (0.38, 0.38, 0.24, 0.24))
            # Folded top lip joining the outer and inner paper sheets.
            add_quad(m, pts0[0], pts1[0], in1[0], in0[0], "cream", (0.96, 0.96, 0.88, 0.88))

        # Rolled pale gunwale tube along the rim.
        rim_pts = []
        for t in ts:
            x, w, z_rim, _ = station(t)
            rim_pts.append((x, side * (w + 0.006), z_rim + 0.006))
        m.tube(rim_pts, 0.0125, "cream", sides=6)
        # Crease tube along the upper fold line of the hull.
        chine_pts = [outer_point(t, 0.34, side) for t in ts]
        chine_pts = [(p[0], p[1] + side * 0.004, p[2]) for p in chine_pts]
        m.tube(chine_pts, 0.0075, "acc_a", sides=5)

    # Keel fold tube along the bottom centreline.
    keel_pts = [(station(t)[0], 0.0, station(t)[3] - 0.002) for t in ts]
    m.tube(keel_pts, 0.008, "acc_a", sides=5)

    # Two little folded tuck shapes where the paper pinches at bow and stern.
    for side in (-1.0, 1.0):
        t = 0.90 * side
        x, w, z_rim, z_keel = station(t)
        tip = (0.42 * side, 0.0, z_rim + 0.02)
        for face in (-1.0, 1.0):
            a = (x, face * w, z_rim)
            b = (x - 0.055 * side, face * w * 1.05, z_rim + 0.004)
            add_tri(m, a, b, tip, "body_hi", 0.90, 0.96, 1.0)


def add_sail(m):
    us = [-1.0, -0.5, 0.0, 0.5, 1.0]
    vs = [0.0, 0.25, 0.5, 0.75, 1.0]
    # Front and back folded paper sheets.
    for j in range(len(vs) - 1):
        for i in range(len(us) - 1):
            u0, u1 = us[i], us[i + 1]
            v0, v1 = vs[j], vs[j + 1]
            f = [sail_point(u0, v0), sail_point(u1, v0), sail_point(u1, v1), sail_point(u0, v1)]
            b = [sail_point(u0, v0, True), sail_point(u1, v0, True), sail_point(u1, v1, True), sail_point(u0, v1, True)]
            add_quad(m, f[0], f[1], f[2], f[3], "acc_b",
                     (0.78 + 0.2 * v0, 0.78 + 0.2 * v0, 0.78 + 0.2 * v1, 0.78 + 0.2 * v1))
            add_quad(m, b[0], b[1], b[2], b[3], "acc_c",
                     (0.55 + 0.2 * v0, 0.55 + 0.2 * v0, 0.55 + 0.2 * v1, 0.55 + 0.2 * v1))
    # Edge strips close the folded sheet: base, left edge, right edge.
    for i in range(len(us) - 1):
        u0, u1 = us[i], us[i + 1]
        add_quad(m, sail_point(u0, 0.0), sail_point(u1, 0.0),
                 sail_point(u1, 0.0, True), sail_point(u0, 0.0, True), "acc_c", (0.5, 0.5, 0.6, 0.6))
    for edge in (-1.0, 1.0):
        for j in range(len(vs) - 1):
            v0, v1 = vs[j], vs[j + 1]
            add_quad(m, sail_point(edge, v0), sail_point(edge, v1),
                     sail_point(edge, v1, True), sail_point(edge, v0, True), "cream", (0.85, 0.95, 0.95, 0.85))
    # Pale crease tubes: the centre ridge and both sail edges.
    ridge = [(sail_point(0.0, v)[0], sail_point(0.0, v)[1] - 0.004, sail_point(0.0, v)[2]) for v in vs]
    m.tube(ridge, 0.008, "cream", sides=5)
    for edge in (-1.0, 1.0):
        edge_pts = [sail_point(edge, v) for v in vs]
        m.tube(edge_pts, 0.006, "cream", sides=5)

    # The wish written on the sail: three short ink wavy strokes.
    for line_v, u_lo, u_hi in ((0.34, -0.60, -0.16), (0.43, -0.56, -0.20), (0.52, -0.50, -0.24)):
        pts = []
        for k in range(4):
            u = u_lo + (u_hi - u_lo) * k / 3.0
            v = line_v + (0.018 if k % 2 else -0.018)
            p = sail_point(u, v)
            pts.append((p[0], p[1] - 0.006, p[2]))
        m.tube(pts, 0.0055, "ink", sides=4)
    # A small gold wish star above the writing.
    p = sail_point(-0.38, 0.66)
    m.star((p[0], p[1] - 0.008, p[2]), (0.0, -1.0, 0.0), 0.034, 0.015, "starlight", thickness=0.007)


def add_mast_and_lantern(m):
    # Short mast stub behind the sail with a gold bead on top.
    m.tube([(0.0, 0.062, 0.02), (0.0, 0.062, 0.46)], 0.018, "wood", sides=8)
    m.ellipsoid((0.0, 0.062, 0.478), (0.028, 0.028, 0.030), "gold", segs=8, rings=5)
    # Side arm reaching out past the sail edge, then a little hanging lantern.
    m.tube([(0.0, 0.062, 0.405), (0.105, 0.062, 0.425), (0.160, 0.062, 0.398)],
           0.007, "gold", sides=5)
    lx, ly = 0.160, 0.062
    # Lantern: faceted glowing glass body, gold roof and gold base.
    top_z, bot_z = 0.366, 0.292
    eight = [math.tau * i / 8.0 for i in range(8)]
    ring_top = [(lx + 0.036 * math.cos(a), ly + 0.036 * math.sin(a), top_z) for a in eight]
    ring_bot = [(lx + 0.043 * math.cos(a), ly + 0.043 * math.sin(a), bot_z) for a in eight]
    for i in range(8):
        j = (i + 1) % 8
        add_quad(m, ring_bot[i], ring_bot[j], ring_top[j], ring_top[i], "gold_hi",
                 (0.55, 0.55, 0.95, 0.95))
    # Roof flare and apex.
    apex = (lx, ly, 0.405)
    for i in range(8):
        j = (i + 1) % 8
        add_tri(m, ring_top[i], ring_top[j], apex, "gold", 0.5, 0.5, 0.9)
    # Base plate.
    base_c = (lx, ly, bot_z - 0.010)
    for i in range(8):
        j = (i + 1) % 8
        add_tri(m, ring_bot[j], ring_bot[i], base_c, "gold", 0.5, 0.5, 0.3)
    # Four thin gold cage ribs around the glass.
    for a in (0.0, math.pi * 0.5, math.pi, math.pi * 1.5):
        px = lx + 0.0395 * math.cos(a)
        py = ly + 0.0395 * math.sin(a)
        m.tube([(px, py, bot_z), (px, py, top_z)], 0.0045, "gold", sides=4)


BOATS = [
    dict(
        id="PaperBoat",
        image="paper_boat_atlas",
        cells=palette(
            body=("FFF7E4", "E8D2A8"), body_hi=("FFFCF2", "F3E3BF"), body_dk=("E9D6AF", "C9AE7E"),
            belly=("E3CDA2", "BFA274"), cream=("FFFFFF", "F5EBCF"), ink=("2B2D48", "1A1C2E"),
            gold=("FFD36E", "C98B2E"), gold_hi=("FFF4C0", "FFD873"),
            starlight=("FFF3C6", "FFD36E"), acc_a=("D8C095", "B89A68"),
            acc_b=("FFFDF6", "F4E7C8"), acc_c=("EFE0BF", "CDB88E"),
            wood=("B3855A", "7E5636"),
        ),
    ),
    dict(
        id="MoonPaperBoat",
        image="moon_paper_boat_atlas",
        cells=palette(
            body=("E4EEFF", "B7C9EE"), body_hi=("F4FAFF", "D2E0FA"), body_dk=("B9CCEF", "8DA5D8"),
            belly=("A8BEE6", "7D95C8"), cream=("F7FDFF", "D9ECFF"), ink=("1E2445", "121733"),
            gold=("CFE9FF", "8FC4F0"), gold_hi=("FFFFFF", "CFEBFF"),
            starlight=("FFFFFF", "D8F0FF"), acc_a=("9FB6E0", "7389B8"),
            acc_b=("F2F9FF", "CCDDF8"), acc_c=("C9DAF5", "9FB6E0"),
            wood=("7C88B4", "4E5980"),
        ),
    ),
]


def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ATLAS_DIR.mkdir(parents=True, exist_ok=True)
    roots = []
    meshes = []
    for spec in BOATS:
        image = make_atlas(spec["cells"], spec["image"], ATLAS_DIR / (spec["id"] + ".png"))
        material = make_material(spec["id"] + " atlas", image)
        m = Mesh(spec["cells"])
        add_hull(m)
        add_sail(m)
        add_mast_and_lantern(m)
        mn, mx = bounds(m.verts)
        body = finish_object("Body", m, material)
        # Folded paper reads best with flat facets and crisp creases.
        for poly in body.data.polygons:
            poly.use_smooth = False
        root = bpy.data.objects.new(spec["id"], None)
        bpy.context.collection.objects.link(root)
        body.parent = root
        roots.append(root)
        meshes.append(body)
        print("BOAT470 %s tris=%d verts=%d bounds=[%.3f..%.3f, %.3f..%.3f, %.3f..%.3f]" % (
            spec["id"], len(m.faces), len(m.verts), mn[0], mx[0], mn[1], mx[1], mn[2], mx[2]))
    export_glb(GLB, roots + meshes)
    print("BOAT470_DONE", GLB, GLB.stat().st_size)


if __name__ == "__main__":
    build()
