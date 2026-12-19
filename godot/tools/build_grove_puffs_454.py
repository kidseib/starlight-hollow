"""Build the four Letterleaf Grove Puffs for piece 454 (assets/models/grove-friends.glb).

  Friend0 Leaf Puff    - leaf-green sleeper in a flower-petal hood (Flower_4_Single petals, Fern_1 fold)
  Friend1 Fuzzle Puff  - cream-yellow Puff with two oversized listening ears (Petal_1 x2, Petal_4 tail)
  Friend2 Violet Puff  - tall violet Puff with petal ears and a spring tail (Petal_3 x2, Fern_1)
  Friend3 Bramble Puff - olive sleeper with a twiggy bramble crown (KayKit Forest Tree_Bare_1, Plant_7 collar)

Run: blender -b -P godot/tools/build_grove_puffs_454.py -- [--out-dir DIR]
"""
import math
import sys
from pathlib import Path

from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from puffs_454_lib import *  # noqa: E402,F401,F403

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = Path(sys.argv[sys.argv.index("--out-dir") + 1]) if "--out-dir" in sys.argv else ROOT / "build/qa/454-work"
GLB = ROOT / "assets/models/grove-friends.glb"


def leaf_extra(m, spec):
    # Flower_4_Single petals reshaped into the four-petal hood behind the head.
    pv, pt = import_pack(QUAT_NATURE / "Flower_4_Single.gltf", "Flowers")
    mn, mx = bounds(pv)
    # The bloom is squashed along its stem axis into a flat rosette and stood
    # behind the head: petals frame the face like a flower-petal hood.
    place_piece(m, None, "acc_a", scale=(1.28, 1.55, 0.30), rot=(math.radians(90.0), 0.0, 0.0),
                at=(0.0, 0.30, 0.66), anchor="centre", src_verts=pv, src_tris=pt)
    # gold flower centre bead on the hood crown, above the forehead
    m.ellipsoid((0.0, 0.15, 1.215), (0.050, 0.042, 0.050), "gold_hi", segs=10, rings=6, v_span=(0.35, 0.98))
    m.ring_ellipse((0.0, 0.15, 1.215), 0.062, 0.062, 0.012, "gold", segs=12, sides=5, tilt=1.15)
    # Fern_1 reshaped into a leaf blanket fold over the left side of the belly
    fv, ft = import_pack(QUAT_NATURE / "Fern_1.gltf")
    fmn, fmx = bounds(fv)
    fs = 0.46 / max(fmx[0] - fmn[0], fmx[1] - fmn[1], 0.01)
    place_piece(m, None, "acc_b", scale=(fs, fs, fs), rot=(math.radians(88.0), math.radians(20.0), math.radians(10.0)),
                at=(-0.16, -0.415, 0.365), anchor="centre", src_verts=fv, src_tris=ft)


def fuzzle_extra(m, spec):
    ev, et = import_pack(QUAT_NATURE / "Petal_1.gltf")
    for sx in (-1.0, 1.0):
        place_piece(m, None, "acc_a", scale=(0.86, 0.86, 0.78), rot=(math.radians(90.0), 0.0, 0.0),
                    at=(sx * 0.305, 0.075, 1.015), anchor="centre", src_verts=ev, src_tris=et)
        # big teal inner ear and a gold rim ring
        m.ellipsoid((sx * 0.305, -0.105, 1.020), (0.088, 0.040, 0.112), "acc_b", segs=10, rings=6, v_span=(0.2, 0.95))
        m.ring_ellipse((sx * 0.305, -0.138, 1.020), 0.150, 0.150, 0.016, "gold", segs=16, sides=6, axis="y")
    # small tail tuft from Petal_4
    tv, tt = import_pack(QUAT_NATURE / "Petal_4.gltf")
    place_piece(m, None, "acc_a", scale=(0.95, 0.95, 0.95), rot=(math.radians(-72.0), 0.0, 0.0),
                at=(0.0, 0.425, 0.37), anchor="centre", src_verts=tv, src_tris=tt)


def violet_extra(m, spec):
    ev, et = import_pack(QUAT_NATURE / "Petal_3.gltf")
    for sx in (-1.0, 1.0):
        place_piece(m, None, "acc_a", scale=(0.50, 0.56, 1.05), rot=(0.0, sx * 0.24, 0.0),
                    at=(sx * 0.20, 0.06, 1.105), anchor="centre", src_verts=ev, src_tris=et)
    # teal leaf collar around the neck
    for k in range(8):
        a = tau * (k + 0.5) / 8.0
        base = (0.415 * cos(a), 0.370 * sin(a), 0.705)
        direction = (cos(a), sin(a), -0.45)
        m.leaf(base, direction, 0.165, 0.068, 0.016, "acc_c", bend=(0.0, 0.0, -0.045), steps=4)
    # little spring-coil tail at the back (gold coil + tiny fern frond)
    pts = []
    turns = 2.2
    n = 20
    for i in range(n):
        t = turns * tau * i / (n - 1)
        pts.append((0.055 * cos(t), 0.465 + 0.055 * sin(t), 0.455 - 0.040 * t / tau))
    m.tube(pts, 0.017, "gold_hi", sides=5)
    fv, ft = import_pack(QUAT_NATURE / "Fern_1.gltf")
    fmn, fmx = bounds(fv)
    fs = 0.26 / max(fmx[0] - fmn[0], fmx[1] - fmn[1], 0.01)
    place_piece(m, None, "acc_c", scale=(fs, fs, fs), rot=(math.radians(70.0), 0.0, 0.0),
                at=(0.0, 0.40, 0.40), anchor="centre", src_verts=fv, src_tris=ft)
    # gold star on the chest
    m.star((0.0, -0.462, 0.545), (0.0, -1.0, 0.06), 0.060, 0.026, "gold_hi", thickness=0.010)


def bramble_extra(m, spec):
    # KayKit Forest Tree_Bare_1 twig tips splayed as a small bramble crown on the head.
    path = KAYKIT_FOREST / "fbx/Tree_Bare_1_A_Color1.fbx"
    tv, tt = import_pack(path)
    mn, mx = bounds(tv)
    s = 0.31 / max(mx[2] - mn[2], 0.01)
    for sx in (-1.0, 1.0):
        place_piece(m, None, "wood", scale=(s, s, s), rot=(0.0, sx * 0.55, sx * 0.35),
                    at=(sx * 0.165, 0.035, 0.985), anchor="bottom", src_verts=tv, src_tris=tt)
    # Plant_7 leaves as a leaf collar on both shoulders.
    lv, lt = import_pack(QUAT_NATURE / "Plant_7.gltf")
    lmn, lmx = bounds(lv)
    ls = 0.42 / max(lmx[0] - lmn[0], lmx[1] - lmn[1], 0.01)
    for sx in (-1.0, 1.0):
        place_piece(m, None, "acc_b", scale=(ls, ls, ls), rot=(0.0, 0.0, sx * 0.35),
                    at=(sx * 0.365, 0.0, 0.735), anchor="centre", src_verts=lv, src_tris=lt)


GROVE = [
    dict(id="Friend0", name="LeafPuff",
         cells=palette(body=("A5F29F", "5FAE76"), body_hi=("C9F8BF", "7CC48C"), body_dk=("6FB886", "3F7F5E"),
                       acc_a=("FFE4EC", "E8A9BD"), acc_b=("B4EEAA", "58AE80")),
         body=(0.47, 0.44, 0.46), eyes="closed", mouth="yawn", extra=leaf_extra),
    dict(id="Friend1", name="FuzzlePuff",
         cells=palette(body=("FFE8A7", "D4AD62"), body_hi=("FFF3CC", "E8C987"), body_dk=("E0BF82", "B08C4A"),
                       acc_a=("FFF8E6", "EFDCB4"), acc_b=("5FD6C6", "2F8F8A")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="open", extra=fuzzle_extra),
    dict(id="Friend2", name="VioletPuff",
         cells=palette(body=("D2B7FF", "8F74C9"), body_hi=("E8D8FF", "B39CE8"), body_dk=("A98EE6", "6F56B0"),
                       acc_a=("F6ECFF", "D2BEFA"), acc_b=("A98EE6", "6F56B0"), acc_c=("7BDCC0", "2F8F8A")),
         body=(0.46, 0.41, 0.50), cz=0.59, eyes="open", mouth="smile",
         shoes=dict(x=0.21, r=(0.17, 0.20, 0.085), cell="acc_b"), extra=violet_extra),
    dict(id="Friend3", name="BramblePuff",
         cells=palette(body=("C8F089", "86B355"), body_hi=("DFF7B0", "A6CC72"), body_dk=("A3C96E", "6A9440"),
                       wood=("A9754A", "6E4428"), acc_b=("B4EEAA", "58AE80")),
         body=(0.47, 0.44, 0.46), eyes="half", mouth="small", brows=True, nose=True, freckles=True,
         extra=bramble_extra),
]

if __name__ == "__main__":
    stats = build_family(GROVE, GLB, OUT_DIR / "atlas_src/grove", "grove")
    print("PUFF454_DONE grove", len(stats))
