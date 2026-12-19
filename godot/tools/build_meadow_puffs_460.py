"""Build the Sunbeam Meadow Puff for piece 460 (assets/models/meadow-friends.glb).

  Friend1 Bumble Puff - golden-yellow Puff with two petal wings (Petal_2 x2), curled antennae, teal bee bands and a gold chest star

Run: blender -b -P godot/tools/build_meadow_puffs_460.py -- [--out-dir DIR]
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from puffs_454_lib import *  # noqa: E402,F401,F403

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = Path(sys.argv[sys.argv.index("--out-dir") + 1]) if "--out-dir" in sys.argv else ROOT / "build/qa/460-work"
GLB = ROOT / "assets/models/meadow-friends.glb"


def bumble_extra(m, spec):
    # Quaternius Petal_2 petals reshaped into two small bee wings on the back.
    wv, wt = import_pack(QUAT_NATURE / "Petal_2.gltf")
    for sx in (-1.0, 1.0):
        place_piece(m, None, "acc_a", scale=(0.82, 0.94, 0.30),
                    rot=(math.radians(90.0), 0.0, sx * 0.50),
                    at=(sx * 0.23, 0.37, 0.82), anchor="centre", src_verts=wv, src_tris=wt)
    # curled antennae with gold bead tips
    for sx in (-1.0, 1.0):
        pts = [(sx * 0.13, -0.02, 0.99), (sx * 0.17, -0.04, 1.11),
               (sx * 0.25, -0.06, 1.18), (sx * 0.32, -0.07, 1.17)]
        m.tube(pts, [0.016, 0.013, 0.010, 0.008], "ink", sides=5)
        m.ellipsoid((sx * 0.325, -0.075, 1.170), (0.040, 0.040, 0.040), "gold_hi",
                    segs=8, rings=5, v_span=(0.35, 0.98))
    # two teal bee bands around the body
    for z, rx in ((0.34, 0.435), (0.74, 0.455)):
        m.ring_ellipse((0.0, 0.0, z), rx, rx * 0.936, 0.024, "acc_b", segs=18, sides=6, tilt=0.0)
    # gold chest star
    m.star((0.0, -0.468, 0.530), (0.0, -1.0, 0.05), 0.055, 0.024, "gold_hi", thickness=0.010)


MEADOW = [
    dict(id="Friend1", name="BumblePuff",
         cells=palette(body=("FFD86A", "D9A33A"), body_hi=("FFEFA8", "EDC05A"), body_dk=("EEC05A", "B98428"),
                       acc_a=("FFF4D2", "E6C47E"), acc_b=("5FD6C6", "2F8F8A")),
         body=(0.47, 0.44, 0.46), eyes="open", mouth="smile", extra=bumble_extra),
]

if __name__ == "__main__":
    stats = build_family(MEADOW, GLB, OUT_DIR / "atlas_src/meadow", "meadow")
    print("PUFF460_DONE meadow", len(stats))
