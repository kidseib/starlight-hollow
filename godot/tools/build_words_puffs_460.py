"""Build the three Storysong Words Puffs for piece 460 (assets/models/words-friends.glb).

  Friend0 Song Puff  - warm amber Puff under a singing mushroom cap (Mushroom_Common), two floating music notes, teal collar, gold star
  Friend1 Page Puff  - cream Puff carrying an open storybook on its head (KayKit Adventurers spellbook_open), cream pages, gold bookmark
  Friend2 Comma Puff - warm brown sleeper with two clover leaves (Clover_2 x2), a modelled belly comma and a gold star

Run: blender -b -P godot/tools/build_words_puffs_460.py -- [--out-dir DIR]
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from puffs_454_lib import *  # noqa: E402,F401,F403

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = Path(sys.argv[sys.argv.index("--out-dir") + 1]) if "--out-dir" in sys.argv else ROOT / "build/qa/460-work"
GLB = ROOT / "assets/models/words-friends.glb"


def belly_y(x, z, by=0.44, cz=0.56):
    y0 = -(by - 0.125)
    bz = cz - 0.08
    k = 1.0 - ((x - 0.0) / 0.275) ** 2 - ((z - bz) / 0.265) ** 2
    return y0 - 0.160 * math.sqrt(max(0.04, k))


def song_extra(m, spec):
    # Quaternius Mushroom_Common cap reshaped into a singing mushroom hat.
    mv, mt = import_pack(QUAT_NATURE / "Mushroom_Common.gltf", decimate=0.9)
    mn, mx = bounds(mv)
    s = 0.64 / max(mx[0] - mn[0], mx[1] - mn[1], 0.01)
    place_piece(m, None, "acc_a", scale=(s, s, s * 0.78), rot=(0.0, 0.0, 0.40),
                at=(0.0, 0.02, 0.985), anchor="bottom", src_verts=mv, src_tris=mt)
    # two floating music notes on the right and one on the left
    for nx, ny, nz, sc in ((0.400, -0.02, 1.040, 1.0), (-0.405, 0.0, 1.095, 0.86), (0.290, -0.05, 1.145, 0.72)):
        hx, hy, hz = nx, ny, nz
        m.ellipsoid((hx, hy, hz), (0.050 * sc, 0.020 * sc, 0.038 * sc), "acc_b",
                    segs=8, rings=5, v_span=(0.2, 0.95))
        m.tube([(hx + 0.043 * sc, hy, hz), (hx + 0.043 * sc, hy, hz + 0.155 * sc)], 0.012 * sc, "acc_b", sides=5)
        m.tube([(hx + 0.043 * sc, hy, hz + 0.155 * sc), (hx + 0.100 * sc, hy, hz + 0.120 * sc),
                (hx + 0.105 * sc, hy, hz + 0.070 * sc)], 0.011 * sc, "acc_b", sides=5)
    # teal collar ring under the mouth and a gold chest star
    m.ring_ellipse((0.0, 0.0, 0.415), 0.462, 0.432, 0.023, "acc_c", segs=18, sides=6, tilt=0.0)
    m.star((0.0, -0.468, 0.505), (0.0, -1.0, 0.06), 0.055, 0.024, "gold_hi", thickness=0.010)


def page_extra(m, spec):
    # KayKit Adventurers open spellbook reshaped into the storybook on Page Puff's head.
    bv, bt = import_pack(KAYKIT_ADV / "spellbook_open.gltf")
    mn, mx = bounds(bv)
    s = 0.64 / max(mx[0] - mn[0], mx[1] - mn[1], 0.01)
    place_piece(m, None, "acc_a", scale=(s, s, s * 0.66), rot=(math.radians(6.0), math.radians(-8.0), math.radians(18.0)),
                at=(0.0, 0.06, 0.975), anchor="bottom", src_verts=bv, src_tris=bt)
    # modelled cream page fans on both sides of the open book
    for sx in (-1.0, 1.0):
        from mathutils import Matrix
        m.ellipsoid((sx * 0.190, 0.055, 1.120), (0.150, 0.026, 0.085), "acc_b",
                    segs=8, rings=5, rot=Matrix.Rotation(sx * 0.22, 3, "Y"), v_span=(0.25, 0.95))
    # gold bookmark ribbon hanging at the front and a gold chest star
    m.tube([(0.055, -0.115, 1.030), (0.075, -0.160, 0.935), (0.070, -0.170, 0.875)], 0.018, "gold",
           sides=5)
    m.ellipsoid((0.070, -0.172, 0.865), (0.028, 0.016, 0.028), "gold_hi", segs=7, rings=4, v_span=(0.35, 0.98))
    m.ring_ellipse((0.0, 0.0, 0.415), 0.462, 0.432, 0.023, "acc_c", segs=18, sides=6, tilt=0.0)
    m.star((0.0, -0.468, 0.505), (0.0, -1.0, 0.06), 0.055, 0.024, "gold_hi", thickness=0.010)


def comma_extra(m, spec):
    # Quaternius Clover_2 rounded leaves as two sleeper sprigs on the crown.
    cv, ct = import_pack(QUAT_NATURE / "Clover_2.gltf", decimate=0.66)
    mn, mx = bounds(cv)
    s = 0.30 / max(mx[2] - mn[2], 0.01)
    for sx in (-1.0, 1.0):
        place_piece(m, None, "acc_a", scale=(s * 1.10, s * 1.10, s), rot=(0.16, sx * 0.38, sx * 0.55),
                    at=(sx * 0.155, 0.075, 0.995), anchor="bottom", src_verts=cv, src_tris=ct)
    # modelled comma mark on the belly: round head and curling tail
    pts = []
    n = 14
    for i in range(n):
        t = i / (n - 1)
        a = math.radians(35.0 + 230.0 * t)
        r = 0.095 - 0.018 * t
        x = 0.045 + r * math.cos(a) * 0.85
        z = 0.505 + r * math.sin(a)
        pts.append((x, belly_y(x, z) - 0.008, z))
    m.tube(pts, 0.022, "acc_b", sides=5)
    m.ellipsoid((0.090, belly_y(0.090, 0.465) - 0.010, 0.465), (0.062, 0.024, 0.056), "acc_b",
                segs=10, rings=6, v_span=(0.25, 0.95))
    # teal collar ring and gold chest star
    m.ring_ellipse((0.0, 0.0, 0.415), 0.462, 0.432, 0.023, "teal", segs=18, sides=6, tilt=0.0)
    m.star((0.0, -0.468, 0.620), (0.0, -1.0, 0.10), 0.048, 0.021, "gold_hi", thickness=0.009)


WORDS = [
    dict(id="Friend0", name="SongPuff",
         cells=palette(body=("FFC27A", "DE9442"), body_hi=("FFDCAC", "F0B264"), body_dk=("EBA95C", "C27A2E"),
                       acc_a=("FFE9C4", "E0B877"), acc_b=("5FD6C6", "2F8F8A"), acc_c=("5FD6C6", "2F8F8A")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="open", extra=song_extra),
    dict(id="Friend1", name="PagePuff",
         cells=palette(body=("FFF0D2", "D8BE90"), body_hi=("FFFAEA", "EAD8B2"), body_dk=("EED9B2", "C2A878"),
                       acc_a=("3FB7B0", "1F6F73"), acc_b=("FFF8E6", "E8D2A8"), acc_c=("5FD6C6", "2F8F8A")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="smile", extra=page_extra),
    dict(id="Friend2", name="CommaPuff",
         cells=palette(body=("D9B382", "A57C4E"), body_hi=("ECCDA0", "C2996A"), body_dk=("C4A070", "8F6A40"),
                       acc_a=("B8EEAA", "58AE80"), acc_b=("FFF3D6", "E2C99B")),
         body=(0.47, 0.44, 0.46), eyes="half", mouth="yawn", extra=comma_extra),
]

if __name__ == "__main__":
    stats = build_family(WORDS, GLB, OUT_DIR / "atlas_src/words", "words")
    print("PUFF460_DONE words", len(stats))
