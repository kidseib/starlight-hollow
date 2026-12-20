"""Build the Moss keeper presence model for piece 474.

Moss is the voice that welcomes the child in the opening and speaks at the
Meadow, Grove and Hollow lanterns. She had no body in the 451 plan. This model
gives her a small visual presence beside the Meadow's first lantern: a
lantern-keeper spirit, short and cloaked in moss, with a drooping leaf hood, a
cream face, two long moss strands, and a small warm paper lantern held at her
chest (painted bright in the atlas; no light is added).

Style follows the child (448), Mossy Puff (453), the zone Puffs (454-460), the
Tally wheel (466) and the Paper Boats (470): rounded readable shapes, one
painted 128x128 atlas, one mesh `Body`, one material, 1.5k-2.5k triangles,
origin at the feet, front +Z. It is original project work (MIT); no CC0 pack
piece is used and no texture comes from outside the project.

Run:
  .toolchain/blender-4.5.3-windows-x64/blender.exe -b \
      --python godot/tools/build_moss_keeper.py
"""
import math
import sys
from math import cos, pi, sin, tau
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from puffs_454_lib import (  # noqa: E402
    Mesh, bounds, export_glb, finish_object, make_atlas, make_material, palette,
)

ROOT = Path(__file__).resolve().parents[1]
GLB = ROOT / "assets/models/moss-keeper.glb"
ATLAS_DIR = ROOT / "build/qa/474-work/atlas_src"

CELLS = palette(
    body=("A9CB7C", "5E8A52"),
    body_hi=("C8E59C", "7FA660"),
    body_dk=("6F9A58", "3E6A46"),
    belly=("FFF3D6", "D9BF8F"),
    cream=("FFFBE9", "E8D8B4"),
    ink=("25283D", "11131F"),
    rose=("FF9FB2", "E0607C"),
    gold=("FFE08A", "C2852B"),
    gold_hi=("FFF3C4", "F0B048"),
    teal=("6FD9C4", "2F8F8A"),
    starlight=("FFF8DC", "FFC65A"),
    acc_a=("FFFDF5", "E8E0C8"),
    acc_b=("8FA06A", "566B46"),
    acc_c=("D8F0C8", "9FBF86"),
    acc_d=("3FA7A0", "206E6E"),
    wood=("8A5A3A", "4E3022"),
)


def face_front(x, z):
    """Approximate the cream face front surface (-Y) at (x, z)."""
    k = 1.0 - (x / 0.135) ** 2 - ((z - 0.800) / 0.130) ** 2
    return -0.125 - 0.060 * math.sqrt(max(0.0, k))


def add_cloak(m):
    # Bell skirt and torso.
    m.ellipsoid((0.0, 0.0, 0.210), (0.315, 0.275, 0.215), "body_dk", segs=10, rings=6,
                v_span=(0.05, 0.95))
    m.ellipsoid((0.0, 0.0, 0.500), (0.235, 0.205, 0.235), "body", segs=10, rings=6,
                v_span=(0.05, 0.95))
    # Hem trim ring and a darker shoulder mantle band.
    m.ring_ellipse((0.0, 0.0, 0.055), 0.305, 0.266, 0.020, "acc_b", segs=9, sides=4)
    m.ring_ellipse((0.0, 0.0, 0.655), 0.208, 0.182, 0.022, "body_dk", segs=9, sides=4)
    # Cream front robe panel.
    m.ellipsoid((0.0, -0.175, 0.300), (0.140, 0.090, 0.190), "belly", segs=10, rings=6,
                keep=lambda c: c[1] < -0.130, v_span=(0.1, 0.92))
    # Soft gold ray marks on the robe panel (a lantern-keeper's sun).
    for k in range(5):
        a = pi * (0.15 + 0.7 * k / 4.0)
        px = 0.070 * cos(a)
        pz = 0.340 + 0.075 * sin(a)
        m.ellipsoid((px, face_front(px * 0.9, pz) - 0.205, pz), (0.011, 0.008, 0.011),
                    "gold", segs=5, rings=3, v_span=(0.3, 0.9))
    m.star((0.0, -0.258, 0.340), (0.0, -1.0, 0.0), 0.036, 0.016, "gold_hi", thickness=0.008)

    # Ragged hem leaves around the bottom so the cloak reads as living moss.
    for i in range(8):
        a = tau * (i + 0.5) / 8.0
        nx, ny = cos(a), sin(a)
        base = (0.270 * nx, 0.235 * ny, 0.150)
        direction = (nx * 0.75, ny * 0.75, -1.0)
        cell = "acc_c" if i % 2 == 0 else "body_hi"
        m.leaf(base, direction, 0.170, 0.062, 0.020, cell, bend=(nx * 0.03, ny * 0.03, 0.0),
               steps=3, v_span=(0.20, 0.95))
    # Shoulder moss scales, overlapping like a soft cape.
    for i in range(6):
        a = tau * (i + 0.5) / 6.0
        nx, ny = cos(a), sin(a)
        base = (0.165 * nx, 0.145 * ny, 0.690)
        direction = (nx * 0.80, ny * 0.80, -1.0)
        cell = "body_hi" if i % 2 == 0 else "acc_c"
        m.leaf(base, direction, 0.170, 0.066, 0.022, cell,
               bend=(nx * 0.035, ny * 0.035, 0.0), steps=3, v_span=(0.20, 0.95))


def add_head_and_hood(m):
    # Pale head and brighter face plate.
    m.ellipsoid((0.0, 0.0, 0.800), (0.175, 0.155, 0.165), "cream", segs=10, rings=6,
                v_span=(0.1, 0.95))
    m.ellipsoid((0.0, -0.125, 0.800), (0.135, 0.060, 0.130), "belly", segs=10, rings=5,
                v_span=(0.15, 0.95))
    # Leaf hood: a shell over the back and top of the head, open at the face.
    m.ellipsoid((0.0, 0.035, 0.850), (0.230, 0.220, 0.220), "teal", segs=10, rings=6,
                keep=lambda c: c[1] > -0.095 or c[2] > 0.900, v_span=(0.05, 0.95))
    # Drooping hood point curling back, with a gold bead at the tip.
    tip = [(0.0, 0.030, 1.000), (0.0, 0.075, 1.075), (0.0, 0.140, 1.115), (0.0, 0.205, 1.105)]
    m.tube(tip, [0.075, 0.055, 0.032, 0.014], "teal", sides=5, v_span=(0.2, 0.95))
    m.ellipsoid((0.0, 0.215, 1.102), (0.022, 0.022, 0.022), "gold_hi", segs=5, rings=3)
    # Gold rim around the face opening.
    m.ring_ellipse((0.0, -0.100, 0.825), 0.150, 0.140, 0.017, "gold", segs=9, sides=4,
                   axis="y")
    # A small gold star on the hood brow and two leaf-vein studs.
    m.star((0.0, -0.178, 0.955), (0.0, -1.0, 0.45), 0.036, 0.016, "gold_hi", thickness=0.008)
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * 0.130, -0.145, 0.935), (0.014, 0.010, 0.014), "gold_hi",
                    segs=4, rings=3)

    # Two long moss strands hanging beside the face, gold beads at the ends.
    for sx in (-1.0, 1.0):
        pts = [(sx * 0.172, 0.020, 0.820), (sx * 0.205, 0.010, 0.700),
               (sx * 0.215, -0.005, 0.580), (sx * 0.200, -0.010, 0.490)]
        m.tube(pts, [0.040, 0.036, 0.028, 0.014], "body_dk", sides=4, v_span=(0.1, 0.95))
        m.ellipsoid((sx * 0.198, -0.010, 0.475), (0.024, 0.024, 0.024), "gold",
                    segs=5, rings=3)

    # Face: two big warm ink eyes with cream whites and glints.
    for sx in (-1.0, 1.0):
        ex = sx * 0.060
        ey = face_front(ex, 0.815)
        m.ellipsoid((ex, ey + 0.002, 0.815), (0.042, 0.020, 0.054), "acc_a",
                    segs=6, rings=4, v_span=(0.2, 0.95))
        m.ellipsoid((ex, ey - 0.014, 0.811), (0.027, 0.015, 0.036), "ink",
                    segs=6, rings=4, v_span=(0.15, 0.85))
        m.ellipsoid((ex - 0.010, ey - 0.026, 0.827), (0.011, 0.007, 0.012), "acc_a",
                    segs=4, rings=3, v_span=(0.5, 1.0))
        # Gentle, slightly worried brows.
        bz = 0.873
        by = face_front(ex, bz)
        rot = Matrix.Rotation(sx * 0.20, 3, "Y")
        m.ellipsoid((ex, by + 0.006, bz), (0.040, 0.012, 0.011), "acc_b",
                    segs=6, rings=3, rot=rot, v_span=(0.2, 0.9))
        # Rosy cheeks.
        cx = sx * 0.100
        cz = 0.776
        cy = face_front(cx, cz)
        m.ellipsoid((cx, cy + 0.004, cz), (0.030, 0.014, 0.020), "rose",
                    segs=6, rings=3, v_span=(0.3, 0.95))
    # Small soft smile.
    my = face_front(0.0, 0.762)
    m.ellipsoid((0.0, my + 0.004, 0.762), (0.030, 0.012, 0.013), "ink",
                segs=6, rings=3, v_span=(0.2, 0.85))
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * 0.034, my + 0.002, 0.770), (0.012, 0.010, 0.010), "ink",
                    segs=4, rings=3, v_span=(0.2, 0.8))


def add_arms_and_lantern(m):
    # Short moss sleeves and cream mitten hands holding the lantern.
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * 0.205, -0.090, 0.490), (0.070, 0.075, 0.105), "body",
                    segs=8, rings=5, v_span=(0.15, 0.9))
        m.ellipsoid((sx * 0.095, -0.220, 0.425), (0.046, 0.046, 0.046), "cream",
                    segs=6, rings=4, v_span=(0.2, 0.95))
    # Hanging loop from the chest to the lantern cap.
    m.tube([(0.0, -0.200, 0.560), (0.0, -0.225, 0.520)], 0.008, "gold", sides=4)
    # Painted warm glass body: bright at the top, amber below (no light added).
    m.ellipsoid((0.0, -0.235, 0.400), (0.076, 0.070, 0.094), "starlight", segs=8, rings=6,
                v_span=(0.05, 0.95))
    # Gold cap, base and cage ribs.
    m.ellipsoid((0.0, -0.235, 0.503), (0.050, 0.046, 0.030), "gold", segs=7, rings=4,
                v_span=(0.2, 0.95))
    m.ellipsoid((0.0, -0.235, 0.552), (0.020, 0.020, 0.020), "gold_hi", segs=5, rings=3)
    m.ellipsoid((0.0, -0.235, 0.302), (0.044, 0.040, 0.018), "gold", segs=7, rings=3,
                v_span=(0.2, 0.9))
    m.ring_ellipse((0.0, -0.235, 0.488), 0.078, 0.072, 0.009, "gold", segs=9, sides=4)
    m.ring_ellipse((0.0, -0.235, 0.312), 0.074, 0.068, 0.009, "gold", segs=9, sides=4)
    for sx in (-1.0, 1.0):
        m.tube([(sx * 0.078, -0.235, 0.312), (sx * 0.086, -0.235, 0.360),
                (sx * 0.086, -0.235, 0.440), (sx * 0.078, -0.235, 0.488)],
               0.006, "gold", sides=3)
    m.tube([(0.0, -0.305, 0.312), (0.0, -0.315, 0.400), (0.0, -0.305, 0.488)],
           0.006, "gold", sides=3)
    # Bright star cut-out on the lantern glass.
    m.star((0.0, -0.309, 0.400), (0.0, -1.0, 0.0), 0.030, 0.013, "gold_hi", thickness=0.005)

    # Small moss feet peeking under the hem.
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * 0.105, -0.175, 0.042), (0.068, 0.082, 0.042), "body_dk",
                    segs=7, rings=4, v_span=(0.1, 0.9))
        for dx in (-0.030, 0.030):
            m.ellipsoid((sx * 0.105 + dx, -0.242, 0.036), (0.020, 0.018, 0.018), "gold_hi",
                        segs=4, rings=3, v_span=(0.3, 0.95))


def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ATLAS_DIR.mkdir(parents=True, exist_ok=True)
    image = make_atlas(CELLS, "moss_keeper_atlas", ATLAS_DIR / "MossKeeper.png")
    material = make_material("MossKeeper atlas", image)
    m = Mesh(CELLS)
    add_cloak(m)
    add_head_and_hood(m)
    add_arms_and_lantern(m)
    min_z = min(v[2] for v in m.verts)
    if abs(min_z) > 1e-5:
        m.verts = [(v[0], v[1], v[2] - min_z) for v in m.verts]
    mn, mx = bounds(m.verts)
    body = finish_object("Body", m, material)
    root = bpy.data.objects.new("MossKeeper", None)
    bpy.context.collection.objects.link(root)
    body.parent = root
    export_glb(GLB, [root, body])
    print("MOSS474 tris=%d verts=%d bounds=[%.3f..%.3f, %.3f..%.3f, %.3f..%.3f]" % (
        len(m.faces), len(m.verts), mn[0], mx[0], mn[1], mx[1], mn[2], mx[2]))
    print("MOSS474_DONE", GLB, GLB.stat().st_size)


if __name__ == "__main__":
    build()
