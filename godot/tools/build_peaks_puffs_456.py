"""Build the three Pattern Peaks Puffs for piece 456 (assets/models/peaks-friends.glb).

  Friend0 Snow Puff  - ice-white Puff under a frosted pine (Pine_1 needles) on a modelled snow cap with falling snow beads and a teal collar
  Friend1 Star Puff  - gold Puff with a big gold star-petal hood behind the head (Petal_5), gold belly star, floating gold stars
  Friend2 Dream Puff - violet sleeper with two drooping dream bell-flowers (Flower_3_Single x2) and floating dream bubbles

Run: blender -b -P godot/tools/build_peaks_puffs_456.py -- [--out-dir DIR]
"""
import math
import sys
from pathlib import Path

from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from puffs_454_lib import *  # noqa: E402,F401,F403

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = Path(sys.argv[sys.argv.index("--out-dir") + 1]) if "--out-dir" in sys.argv else ROOT / "build/qa/456-work"
GLB = ROOT / "assets/models/peaks-friends.glb"


def snow_extra(m, spec):
    # Quaternius Pine_1 needles reshaped into a small frosted pine on the snow cap.
    pv, pt = import_pack(QUAT_NATURE / "Pine_1.gltf", "Leaves_Pine")
    mn, mx = bounds(pv)
    s = 0.31 / max(mx[2] - mn[2], 0.01)
    place_piece(m, None, "acc_a", scale=(s, s, s), rot=(0.05, 0.0, 0.35), at=(0.015, 0.03, 1.015),
                anchor="bottom", src_verts=pv, src_tris=pt)
    # modelled snow cap under the pine: a soft mound with three scalloped blobs
    m.ellipsoid((0.0, 0.02, 1.000), (0.250, 0.220, 0.078), "acc_a", segs=12, rings=7, v_span=(0.15, 0.95))
    for a in (0.2, 2.3, 4.4):
        m.ellipsoid((0.235 * cos(a), 0.02 + 0.205 * sin(a), 0.990), (0.095, 0.090, 0.060), "acc_a", segs=6, rings=4, v_span=(0.15, 0.9))
    # falling snow beads
    for dx, dy, dz, r in ((0.330, -0.03, 1.160, 0.034), (-0.320, 0.0, 1.105, 0.028), (0.09, -0.08, 1.295, 0.025)):
        m.ellipsoid((dx, dy, dz), (r, r, r), "starlight", segs=6, rings=4, v_span=(0.4, 1.0))
    # teal collar ring and a gold chest star
    m.ring_ellipse((0.0, 0.0, 0.415), 0.462, 0.432, 0.023, "teal", segs=18, sides=6, tilt=0.0)
    m.star((0.0, -0.468, 0.505), (0.0, -1.0, 0.06), 0.055, 0.024, "gold_hi", thickness=0.010)


def star_extra(m, spec):
    # Quaternius Petal_5 4-point petals: one large gold star-petal hood behind the head.
    pv, pt = import_pack(QUAT_NATURE / "Petal_5.gltf")
    place_piece(m, None, "acc_a", scale=(1.18, 1.44, 0.28), rot=(math.radians(90.0), 0.0, 0.0),
                at=(0.0, 0.30, 0.68), anchor="centre", src_verts=pv, src_tris=pt)
    # gold five-point star badge on the belly
    m.star((0.0, -0.468, 0.485), (0.0, -1.0, 0.04), 0.060, 0.026, "gold_hi", thickness=0.011)
    # three floating gold stars over the head
    for dx, dy, dz, r in ((0.330, -0.04, 1.195, 0.054), (-0.315, 0.0, 1.135, 0.044), (0.075, -0.07, 1.295, 0.038)):
        m.star((dx, dy, dz), (0.0, -1.0, 0.12), r, r * 0.44, "gold_hi", thickness=0.010)
    # teal collar ring
    m.ring_ellipse((0.0, 0.0, 0.415), 0.462, 0.432, 0.023, "teal", segs=18, sides=6, tilt=0.0)
    # gold crown bead on the hood top
    m.ellipsoid((0.0, 0.17, 1.230), (0.044, 0.038, 0.044), "gold_hi", segs=8, rings=5, v_span=(0.35, 0.98))


def dream_extra(m, spec):
    # Quaternius Flower_3_Single reshaped into two leaning dream bell-flowers.
    fv, ft = import_pack(QUAT_NATURE / "Flower_3_Single.gltf")
    mn, mx = bounds(fv)
    s = 0.33 / max(mx[2] - mn[2], 0.01)
    for sx in (-1.0, 1.0):
        place_piece(m, None, "acc_a", scale=(s * 1.95, s * 1.95, s), rot=(0.10, sx * 0.42, sx * 0.35),
                    at=(sx * 0.155, 0.06, 0.995), anchor="bottom", src_verts=fv, src_tris=ft)
        # gold bead seed at each flower base
        m.ellipsoid((sx * 0.155, 0.06, 1.015), (0.036, 0.036, 0.030), "gold_hi", segs=7, rings=4, v_span=(0.35, 0.98))
    # floating dream bubbles
    for dx, dy, dz, r in ((0.340, -0.04, 1.180, 0.042), (-0.320, 0.0, 1.130, 0.034), (0.085, -0.08, 1.290, 0.029)):
        m.ellipsoid((dx, dy, dz), (r, r, r), "starlight", segs=8, rings=5, v_span=(0.4, 1.0))
    # teal collar ring and a gold chest star
    m.ring_ellipse((0.0, 0.0, 0.415), 0.462, 0.432, 0.023, "teal", segs=18, sides=6, tilt=0.0)
    m.star((0.0, -0.468, 0.505), (0.0, -1.0, 0.06), 0.055, 0.024, "gold_hi", thickness=0.010)


PEAKS = [
    dict(id="Friend0", name="SnowPuff",
         cells=palette(body=("E4F4FF", "A9CFEA"), body_hi=("F6FBFF", "C6E2F5"), body_dk=("C6E2F5", "8FBAD9"),
                       acc_a=("FFFFFF", "D8ECF8"), acc_b=("BFE6FF", "7FB7DA")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="smile", extra=snow_extra),
    dict(id="Friend1", name="StarPuff",
         cells=palette(body=("FFE08A", "E0A83E"), body_hi=("FFF3C4", "F0C060"), body_dk=("EBC468", "C08A2E"),
                       acc_a=("FFE9A0", "E5B043"), acc_b=("FFF6D0", "F2C868")),
         body=(0.47, 0.44, 0.46), eyes="half", mouth="small", extra=star_extra),
    dict(id="Friend2", name="DreamPuff",
         cells=palette(body=("B49BFF", "7E66D0"), body_hi=("D3C6FF", "A28EE8"), body_dk=("9A84EC", "6550B0"),
                       acc_a=("E6D9FF", "B7A2F0"), acc_b=("A992F2", "6F58B8"), acc_c=("FFE9B8", "E0B877")),
         body=(0.47, 0.44, 0.46), eyes="closed", mouth="small", extra=dream_extra),
]

if __name__ == "__main__":
    stats = build_family(PEAKS, GLB, OUT_DIR / "atlas_src/peaks", "peaks")
    print("PUFF454_DONE peaks", len(stats))
