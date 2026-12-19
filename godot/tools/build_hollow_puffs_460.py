"""Build the two Lantern Hollow friends for piece 460 (assets/models/hollow-friends.glb).

  Friend0 Lantern Moth - warm amber moth with four petal wings (Petal_1 x4), feathery antennae and a little belly lantern
  Friend1 Dewdrop Puff  - teal-mint Puff under a drooping leaf cap (Plant_1_Big) with hanging dewdrop beads and a gold star

Run: blender -b -P godot/tools/build_hollow_puffs_460.py -- [--out-dir DIR]
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from puffs_454_lib import *  # noqa: E402,F401,F403

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = Path(sys.argv[sys.argv.index("--out-dir") + 1]) if "--out-dir" in sys.argv else ROOT / "build/qa/460-work"
GLB = ROOT / "assets/models/hollow-friends.glb"


def belly_y(x, z, by=0.44, cz=0.56):
    y0 = -(by - 0.125)
    bz = cz - 0.08
    k = 1.0 - ((x - 0.0) / 0.275) ** 2 - ((z - bz) / 0.265) ** 2
    return y0 - 0.160 * math.sqrt(max(0.04, k))


def moth_extra(m, spec):
    # Quaternius Petal_1 petals reshaped into four moth wings behind the body.
    wv, wt = import_pack(QUAT_NATURE / "Petal_1.gltf")
    for sx in (-1.0, 1.0):
        place_piece(m, None, "acc_a", scale=(0.96, 1.10, 0.26),
                    rot=(math.radians(90.0), 0.0, sx * 0.58),
                    at=(sx * 0.365, 0.345, 0.885), anchor="centre", src_verts=wv, src_tris=wt)
        place_piece(m, None, "acc_a", scale=(0.70, 0.80, 0.24),
                    rot=(math.radians(90.0), 0.0, sx * 1.05),
                    at=(sx * 0.295, 0.365, 0.605), anchor="centre", src_verts=wv, src_tris=wt)
    # feathery antennae with gold bead tips
    for sx in (-1.0, 1.0):
        pts = [(sx * 0.115, -0.02, 0.995), (sx * 0.155, -0.035, 1.110),
               (sx * 0.225, -0.055, 1.190), (sx * 0.300, -0.065, 1.185)]
        m.tube(pts, [0.017, 0.014, 0.010, 0.008], "ink", sides=5)
        from mathutils import Matrix
        for k, (fx, fz) in enumerate(((0.0, 0.0), (0.035, 0.035), (0.060, 0.060))):
            m.ellipsoid((sx * (0.185 + fx), -0.050, 1.155 + fz), (0.016, 0.012, 0.040), "acc_c",
                        segs=5, rings=3, rot=Matrix.Rotation(sx * 0.55, 3, "Y"), v_span=(0.3, 0.95))
        m.ellipsoid((sx * 0.305, -0.070, 1.185), (0.040, 0.040, 0.040), "gold_hi",
                    segs=8, rings=5, v_span=(0.35, 0.98))
    # little lantern held by the right hand: starlight glow in a gold ring frame
    lx, ly, lz = 0.430, -0.205, 0.505
    m.tube([(0.395, -0.050, 0.560), (0.425, -0.160, 0.575), (0.430, -0.195, 0.600)], 0.012, "acc_c", sides=5)
    m.ellipsoid((lx, ly, lz), (0.072, 0.060, 0.088), "acc_b", segs=10, rings=6, v_span=(0.25, 0.98))
    m.ring_ellipse((lx, ly, lz), 0.082, 0.100, 0.012, "gold", segs=14, sides=5, axis="y")
    m.ellipsoid((lx, ly - 0.004, lz + 0.098), (0.036, 0.028, 0.020), "gold_hi", segs=8, rings=4, v_span=(0.35, 0.98))
    m.ellipsoid((lx, ly - 0.004, lz - 0.096), (0.024, 0.018, 0.024), "gold_hi", segs=7, rings=4, v_span=(0.35, 0.98))
    # teal collar ring and gold chest star
    m.ring_ellipse((0.0, 0.0, 0.415), 0.462, 0.432, 0.023, "teal", segs=18, sides=6, tilt=0.0)
    m.star((0.0, -0.468, 0.520), (0.0, -1.0, 0.05), 0.055, 0.024, "gold_hi", thickness=0.010)


def dewdrop_extra(m, spec):
    # Quaternius Plant_1_Big rosette reshaped into a drooping leaf cap.
    pv, pt = import_pack(QUAT_NATURE / "Plant_1_Big.gltf")
    mn, mx = bounds(pv)
    s = 0.82 / max(mx[0] - mn[0], mx[1] - mn[1], 0.01)
    place_piece(m, None, "acc_a", scale=(s * 1.06, s * 0.72, s * 0.32), rot=(0.0, 0.0, 0.25),
                at=(0.0, 0.10, 0.975), anchor="bottom", src_verts=pv, src_tris=pt)
    # gold band holding the leaf cap
    m.ring_ellipse((0.0, 0.055, 1.010), 0.205, 0.150, 0.016, "gold", segs=14, sides=5, tilt=0.08)
    # hanging dewdrop beads from the leaf tips and one on the belly
    for dx, dy, dz, r in ((0.315, -0.055, 1.035, 0.040), (-0.300, 0.015, 1.055, 0.034),
                          (0.075, -0.100, 1.215, 0.028), (0.0, belly_y(0.0, 0.445) - 0.010, 0.445, 0.040)):
        m.ellipsoid((dx, dy, dz), (r * 0.88, r * 0.88, r * 1.22), "acc_b", segs=8, rings=5, v_span=(0.3, 0.98))
        m.ellipsoid((dx - r * 0.30, dy - r * 0.72, dz + r * 0.40), (r * 0.26, r * 0.20, r * 0.28), "cream",
                    segs=5, rings=3, v_span=(0.5, 1.0))
    # teal collar ring and gold chest star
    m.ring_ellipse((0.0, 0.0, 0.415), 0.462, 0.432, 0.023, "teal", segs=18, sides=6, tilt=0.0)
    m.star((0.0, -0.468, 0.560), (0.0, -1.0, 0.08), 0.050, 0.022, "gold_hi", thickness=0.009)


HOLLOW = [
    dict(id="Friend0", name="LanternMoth",
         cells=palette(body=("FFD9A0", "D9A45A"), body_hi=("FFECCA", "EDC07E"), body_dk=("EFC180", "C08A42"),
                       acc_a=("FFF0D0", "E4BE86"), acc_b=("E8FFF9", "7DE6D8"), acc_c=("FFE08A", "C2852B")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="small", extra=moth_extra),
    dict(id="Friend1", name="DewdropPuff",
         cells=palette(body=("A8F5E8", "5FC9BC"), body_hi=("D0FFF6", "8FDDD2"), body_dk=("80E3D6", "45A69C"),
                       acc_a=("BFEFDC", "6FB89A"), acc_b=("E8FFF9", "8FE3EA"), acc_c=("3FB7B0", "1F6F73")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="smile", extra=dewdrop_extra),
]

if __name__ == "__main__":
    stats = build_family(HOLLOW, GLB, OUT_DIR / "atlas_src/hollow", "hollow")
    print("PUFF460_DONE hollow", len(stats))
