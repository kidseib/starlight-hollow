"""Build the four Pebblecount Cove Puffs for piece 454 (assets/models/cove-friends.glb).

  Friend0 Pebble Puff   - sand Puff balancing three flat stones (Pebble_Round_1, Pebble_Round_3, Pebble_Square_1) with a Bush_Common fluff
  Friend1 Shell Puff    - mint-aqua listener with a domed scallop shell on its back (KayKit Adventurers shield_round, modelled ears, Petal_4 fin tail)
  Friend2 Bubble Puff   - pale-blue Puff blowing bubbles with 1-2-3 dots (KayKit Adventurers smokebomb, Pebble_Round_2 cheek bubbles)
  Friend3 Tidepool Puff - sleepy mint Puff with a shallow tidepool shell on its head holding a pearl (Mushroom_Laetiporus, Pebble_Round_3 rim)

Run: blender -b -P godot/tools/build_cove_puffs_454.py -- [--out-dir DIR]
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from puffs_454_lib import *  # noqa: E402,F401,F403

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = Path(sys.argv[sys.argv.index("--out-dir") + 1]) if "--out-dir" in sys.argv else ROOT / "build/qa/454-work"
GLB = ROOT / "assets/models/cove-friends.glb"


def belly_y(x, z, by, cz):
    """Front y of the belly panel ellipsoid at (x, z)."""
    y0 = -(by - 0.125)
    bz = cz - 0.08
    k = 1.0 - ((x - 0.0) / 0.275) ** 2 - ((z - bz) / 0.265) ** 2
    return y0 - 0.160 * math.sqrt(max(0.04, k))


def pebble_extra(m, spec):
    by, cz = 0.44, 0.56
    p1v, p1t = import_pack(QUAT_NATURE / "Pebble_Round_1.gltf")
    place_piece(m, None, "acc_a", scale=(0.95, 0.95, 0.95), at=(0.0, 0.0, 1.035), anchor="centre", src_verts=p1v, src_tris=p1t)
    p3v, p3t = import_pack(QUAT_NATURE / "Pebble_Round_3.gltf")
    place_piece(m, None, "acc_b", scale=(0.62, 0.62, 0.62), at=(0.02, 0.01, 1.105), anchor="centre", src_verts=p3v, src_tris=p3t)
    psv, pst = import_pack(QUAT_NATURE / "Pebble_Square_1.gltf")
    place_piece(m, None, "acc_c", scale=(0.42, 0.42, 0.42), rot=(0.0, 0.0, 0.5), at=(-0.01, 0.0, 1.160), anchor="centre", src_verts=psv, src_tris=pst)
    # Bush_Common clump reshaped into a little sand-coloured fluff beside the hat
    bv, bt = import_pack(QUAT_NATURE / "Bush_Common.gltf", decimate=0.25)
    bmn, bmx = bounds(bv)
    bs = 0.34 / max(bmx[0] - bmn[0], bmx[1] - bmn[1], 0.01)
    place_piece(m, None, "acc_d", scale=(bs, bs, bs), at=(0.315, 0.225, 0.925), anchor="centre", src_verts=bv, src_tris=bt)
    # teal painted band on the belly, a clean oval stripe
    m.ring_ellipse((0.0, -0.474, 0.425), 0.205, 0.048, 0.022, "teal", segs=16, sides=5, axis="y")


def shell_extra(m, spec):
    by, cz = 0.44, 0.56
    # KayKit Adventurers round shield reshaped into the domed scallop shell on the back.
    sv, st = import_pack(KAYKIT_ADV / "shield_round.gltf")
    place_piece(m, None, "acc_a", scale=(1.12, 1.12, 1.12), rot=(0.0, 0.0, math.pi), at=(0.0, 0.36, 0.74),
                anchor="centre", src_verts=sv, src_tris=st)
    # teal shell ridges fanning over the dome
    for deg in (90.0, 55.0, 125.0, 20.0, 160.0):
        a = math.radians(deg)
        pts = []
        for r in (0.05, 0.17, 0.29, 0.40, 0.455):
            px = r * sin(a)
            pz = 0.74 + r * cos(a)
            py = 0.36 + 0.19 * math.sqrt(max(0.0, 1.0 - (r / 0.50) ** 2)) + 0.012
            pts.append((px, py, pz))
        m.tube(pts, 0.014, "acc_b", sides=5)
    # gold shell hinge bead at the top
    m.ellipsoid((0.0, 0.50, 1.205), (0.052, 0.048, 0.052), "gold_hi", segs=10, rings=6, v_span=(0.35, 0.98))
    m.ring_ellipse((0.0, 0.50, 1.205), 0.064, 0.064, 0.012, "gold", segs=12, sides=5, tilt=1.15)
    # big listening ears with teal inner ears, clear of the shell behind
    for sx in (-1.0, 1.0):
        m.ellipsoid((sx * 0.300, 0.015, 0.975), (0.105, 0.082, 0.135), "body_hi", segs=12, rings=7, v_span=(0.2, 0.95))
        m.ellipsoid((sx * 0.300, -0.045, 0.975), (0.066, 0.040, 0.088), "acc_b", segs=9, rings=6, v_span=(0.2, 0.95))
    # Petal_4 fin tail at the back
    tv, tt = import_pack(QUAT_NATURE / "Petal_4.gltf")
    place_piece(m, None, "acc_b", scale=(0.95, 0.95, 0.95), rot=(math.radians(-68.0), 0.0, 0.0),
                at=(0.0, 0.435, 0.30), anchor="centre", src_verts=tv, src_tris=tt)
    # teal sea-swirl on the belly
    pts = []
    n = 18
    for i in range(n):
        t = 2.4 * tau * i / (n - 1)
        r = 0.018 + 0.118 * i / (n - 1)
        x = r * cos(t)
        z = 0.50 + r * sin(t)
        pts.append((x, belly_y(x, z, by, cz) - 0.008, z))
    m.tube(pts, 0.015, "teal", sides=5)


def bubble_extra(m, spec):
    # KayKit Adventurers smokebomb reshaped into the large bubble above the right hand.
    bv, bt = import_pack(KAYKIT_ADV / "smokebomb.gltf")
    place_piece(m, None, "starlight", scale=(0.95, 0.95, 0.95), at=(0.36, 0.0, 1.115), anchor="centre", src_verts=bv, src_tris=bt)
    # two cheek bubbles from Pebble_Round_2
    cv, ct = import_pack(QUAT_NATURE / "Pebble_Round_2.gltf")
    for sx in (-1.0, 1.0):
        place_piece(m, None, "starlight", scale=(0.36, 0.36, 0.36), at=(sx * 0.385, -0.245, 0.645), anchor="centre", src_verts=cv, src_tris=ct)
    # three small floating bubbles carrying 1, 2 and 3 ink dots
    for bx_, by_, bz_, r, dots in ((0.475, -0.02, 1.005, 0.048, 1), (0.505, 0.02, 1.195, 0.062, 2), (0.255, -0.05, 1.295, 0.042, 3)):
        m.ellipsoid((bx_, by_, bz_), (r, r, r), "starlight", segs=8, rings=6, v_span=(0.3, 0.98))
        offs = {1: [(0.0, 0.0)], 2: [(0.0, -0.55 * r), (0.0, 0.55 * r)], 3: [(0.0, 0.0), (-0.5 * r, 0.62 * r), (0.5 * r, 0.62 * r)]}[dots]
        for ox, oz in offs:
            m.ellipsoid((bx_ + ox, by_ - r - 0.002, bz_ + oz), (0.011, 0.008, 0.011), "ink", segs=5, rings=3, v_span=(0.2, 0.6))
    # teal collar ring around the neck
    # teal collar ring around the lower body, under the mouth
    m.ring_ellipse((0.0, 0.0, 0.495), 0.490, 0.460, 0.024, "teal", segs=18, sides=6, tilt=0.0)


def tidepool_extra(m, spec):
    by, cz = 0.44, 0.56
    # Mushroom_Laetiporus shelf cap reshaped into the shallow tidepool shelf on top.
    lv, lt = import_pack(QUAT_NATURE / "Mushroom_Laetiporus.gltf", decimate=0.16)
    lmn, lmx = bounds(lv)
    ls = 0.66 / max(lmx[0] - lmn[0], lmx[1] - lmn[1], 0.01)
    place_piece(m, None, "acc_b", scale=(ls, ls, ls), at=(0.0, 0.125, 1.015), anchor="centre", src_verts=lv, src_tris=lt)
    # teal water disc, starlight pearl, gold rim star and pebble rim from Pebble_Round_3
    m.ellipsoid((0.0, 0.095, 1.150), (0.235, 0.190, 0.045), "acc_c", segs=14, rings=8, v_span=(0.25, 0.95))
    m.ellipsoid((0.035, 0.045, 1.170), (0.058, 0.052, 0.055), "starlight", segs=10, rings=6, v_span=(0.45, 1.0))
    m.ring_ellipse((0.035, 0.045, 1.170), 0.070, 0.070, 0.012, "gold", segs=12, sides=5, tilt=0.55)
    m.star((0.0, -0.085, 1.160), (0.0, -1.0, 0.25), 0.046, 0.020, "gold_hi", thickness=0.009)
    rv, rt = import_pack(QUAT_NATURE / "Pebble_Round_3.gltf")
    for px, py, pz, s in ((-0.205, 0.095, 1.135, 0.34), (0.205, 0.125, 1.130, 0.32), (0.0, 0.270, 1.110, 0.30)):
        place_piece(m, None, "acc_a", scale=(s, s, s), at=(px, py, pz), anchor="centre", src_verts=rv, src_tris=rt)


COVE = [
    dict(id="Friend0", name="PebblePuff",
         cells=palette(body=("FFD89F", "C99A5E"), body_hi=("FFE9C4", "E5B878"), body_dk=("E8B877", "B3854D"),
                       acc_a=("D8CDB8", "9A8C73"), acc_b=("C2B59B", "85775E"), acc_c=("A99B82", "6F6250"),
                       acc_d=("FFF0CF", "E0B877")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="smile", extra=pebble_extra),
    dict(id="Friend1", name="ShellPuff",
         cells=palette(body=("B5FFF0", "5FC9BA"), body_hi=("D8FFF8", "8FDCCD"), body_dk=("8FE6D6", "4AA99C"),
                       acc_a=("FFE3D0", "E2B49C"), acc_b=("5FD6C6", "2F8F8A")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="smile", extra=shell_extra),
    dict(id="Friend2", name="BubblePuff",
         cells=palette(body=("C8E7FF", "7FB2D9"), body_hi=("E4F4FF", "A8CFEE"), body_dk=("9FC6E8", "6694C0"),
                       starlight=("E8FFF9", "8FE3EA"), acc_a=("E8FFF9", "8FE3EA")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="open", extra=bubble_extra),
    dict(id="Friend3", name="TidepoolPuff",
         cells=palette(body=("B5FFF0", "5FC9BA"), body_hi=("D8FFF8", "8FDCCD"), body_dk=("8FE6D6", "4AA99C"),
                       acc_a=("D8CDB8", "9A8C73"), acc_b=("F2C98F", "C28A56"), acc_c=("3FB7B0", "1F6F73"),
                       acc_d=("FFF0CF", "E0B877")),
         body=(0.47, 0.44, 0.46), eyes="half", mouth="small", extra=tidepool_extra),
]

if __name__ == "__main__":
    stats = build_family(COVE, GLB, OUT_DIR / "atlas_src/cove", "cove")
    print("PUFF454_DONE cove", len(stats))
