"""Build the three Tallybrook Falls Puffs for piece 456 (assets/models/falls-friends.glb).

  Friend0 Splash Puff - sky-blue Puff with a water-splash leaf crown (Plant_1 rosette, foam collar, sneeze droplets)
  Friend1 Pebble Puff - warm-grey Puff with a four-stone cairn hat (Pebble_Round_1, Pebble_Round_4 x2, Pebble_Square_2) and 1-2-3 belly pebbles
  Friend2 Mint Puff   - mint-green Puff with two mint sprigs under a gold band (Clover_1 x2), white peppermint swirl

Run: blender -b -P godot/tools/build_falls_puffs_456.py -- [--out-dir DIR]
"""
import math
import sys
from pathlib import Path

from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from puffs_454_lib import *  # noqa: E402,F401,F403

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = Path(sys.argv[sys.argv.index("--out-dir") + 1]) if "--out-dir" in sys.argv else ROOT / "build/qa/456-work"
GLB = ROOT / "assets/models/falls-friends.glb"


def belly_y(x, z, by=0.44, cz=0.56):
    """Front y of the belly panel ellipsoid at (x, z)."""
    y0 = -(by - 0.125)
    bz = cz - 0.08
    k = 1.0 - ((x - 0.0) / 0.275) ** 2 - ((z - bz) / 0.265) ** 2
    return y0 - 0.160 * math.sqrt(max(0.04, k))


def splash_extra(m, spec):
    # Quaternius Plant_1 rosette reshaped into the water-splash crown behind the head.
    pv, pt = import_pack(QUAT_NATURE / "Plant_1.gltf")
    mn, mx = bounds(pv)
    s = 0.86 / max(mx[0] - mn[0], mx[1] - mn[1], 0.01)
    place_piece(m, None, "acc_a", scale=(s * 1.20, s * 0.62, s * 0.46), rot=(0.0, 0.0, 0.0),
                at=(0.0, 0.21, 1.015), anchor="bottom", src_verts=pv, src_tris=pt)
    # three flung water droplets above the head
    for dx, dy, dz, r in ((0.335, -0.03, 1.185, 0.052), (-0.315, 0.02, 1.115, 0.040), (0.06, -0.07, 1.290, 0.032)):
        m.ellipsoid((dx, dy, dz), (r * 0.86, r * 0.86, r * 1.25), "acc_b", segs=8, rings=6, v_span=(0.25, 0.95))
        m.ellipsoid((dx - r * 0.3, dy - r * 0.7, dz + r * 0.45), (r * 0.26, r * 0.20, r * 0.30), "cream", segs=5, rings=3, v_span=(0.5, 1.0))
    # white foam collar ring under the mouth
    m.ring_ellipse((0.0, 0.0, 0.430), 0.460, 0.430, 0.024, "acc_a", segs=18, sides=6, tilt=0.0)
    # two small sneeze bubbles by the mouth
    for bx, by, bz, r in ((0.165, -0.452, 0.415, 0.032), (0.235, -0.428, 0.465, 0.022)):
        m.ellipsoid((bx, by, bz), (r, r, r), "acc_b", segs=8, rings=5, v_span=(0.3, 0.95))
        m.ellipsoid((bx - r * 0.3, by - r * 0.8, bz + r * 0.35), (r * 0.26, r * 0.2, r * 0.28), "cream", segs=5, rings=3, v_span=(0.5, 1.0))
    # gold chest star
    m.star((0.0, -0.468, 0.520), (0.0, -1.0, 0.05), 0.058, 0.025, "gold_hi", thickness=0.010)


def pebble_extra(m, spec):
    # Quaternius pebbles stacked into a counting cairn on the head.
    r1v, r1t = import_pack(QUAT_NATURE / "Pebble_Round_1.gltf")
    place_piece(m, None, "acc_a", scale=(1.55, 1.55, 1.35), at=(0.0, 0.0, 1.020), anchor="centre", src_verts=r1v, src_tris=r1t)
    r4v, r4t = import_pack(QUAT_NATURE / "Pebble_Round_4.gltf")
    place_piece(m, None, "acc_b", scale=(1.32, 1.22, 1.75), rot=(0.0, 0.0, 0.35), at=(0.015, 0.0, 1.085), anchor="centre", src_verts=r4v, src_tris=r4t)
    s2v, s2t = import_pack(QUAT_NATURE / "Pebble_Square_2.gltf")
    place_piece(m, None, "acc_c", scale=(1.34, 1.38, 1.40), rot=(0.0, 0.0, -0.42), at=(-0.01, 0.005, 1.155), anchor="centre", src_verts=s2v, src_tris=s2t)
    place_piece(m, None, "acc_a", scale=(0.92, 0.92, 1.45), rot=(0.0, 0.0, 0.7), at=(0.012, 0.0, 1.212), anchor="centre", src_verts=r4v, src_tris=r4t)
    # three teal belly pebbles counting one, two, three
    for bx, bz, r in ((0.0, 0.505, 0.042), (-0.090, 0.435, 0.036), (0.090, 0.435, 0.036)):
        by_ = belly_y(bx, bz) - 0.004
        m.ellipsoid((bx, by_, bz), (r, 0.016, r * 0.86), "teal", segs=8, rings=5, v_span=(0.25, 0.95))
    m.star((0.0, -0.474, 0.360), (0.0, -1.0, -0.18), 0.050, 0.022, "gold_hi", thickness=0.009)


def mint_extra(m, spec):
    # Quaternius Clover_1 sprigs reshaped into two mint sprigs on the crown.
    cv, ct = import_pack(QUAT_NATURE / "Clover_1.gltf")
    mn, mx = bounds(cv)
    s = 0.31 / max(mx[2] - mn[2], 0.01)
    for sx in (-1.0, 1.0):
        place_piece(m, None, "acc_b", scale=(s * 1.15, s * 1.15, s), rot=(0.0, sx * 0.34, sx * 0.5),
                    at=(sx * 0.155, 0.07, 0.995), anchor="bottom", src_verts=cv, src_tris=ct)
    # gold band tying the two sprigs at the crown
    m.ring_ellipse((0.0, 0.055, 1.040), 0.185, 0.120, 0.018, "gold", segs=14, sides=5, tilt=0.10)
    # white peppermint swirl on the belly
    pts = []
    n = 18
    for i in range(n):
        t = 2.4 * tau * i / (n - 1)
        r = 0.018 + 0.118 * i / (n - 1)
        x = r * cos(t)
        z = 0.500 + r * sin(t)
        pts.append((x, belly_y(x, z) - 0.008, z))
    m.tube(pts, 0.015, "acc_c", sides=5)
    # small gold star on the chest, above the swirl
    m.star((0.0, -0.452, 0.660), (0.0, -1.0, 0.35), 0.046, 0.020, "gold_hi", thickness=0.009)


FALLS = [
    dict(id="Friend0", name="SplashPuff",
         cells=palette(body=("8FD9FF", "4EA6D8"), body_hi=("C2ECFF", "7CC2E8"), body_dk=("6BBCE6", "3B86B8"),
                       acc_a=("E8FBFF", "A6E4F2"), acc_b=("7BE8E0", "2F9FA8")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="open", extra=splash_extra),
    dict(id="Friend1", name="PebblePuff",
         cells=palette(body=("D6CCB4", "9C9079"), body_hi=("EBE3CF", "B8AC93"), body_dk=("C0B59C", "857960"),
                       acc_a=("CFC6B2", "928872"), acc_b=("B7AD98", "7A705D"), acc_c=("DCD4C2", "A2967F")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="smile", extra=pebble_extra),
    dict(id="Friend2", name="MintPuff",
         cells=palette(body=("A6FFD2", "5DC79A"), body_hi=("CFFFE8", "86DDB4"), body_dk=("7FE6B6", "3F9E78"),
                       acc_a=("DFFFE9", "9BE6B8"), acc_b=("6FE0B0", "2F8F7A"), acc_c=("FFFFFF", "D5F3E4")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="smile", extra=mint_extra),
]

if __name__ == "__main__":
    stats = build_family(FALLS, GLB, OUT_DIR / "atlas_src/falls", "falls")
    print("PUFF454_DONE falls", len(stats))
