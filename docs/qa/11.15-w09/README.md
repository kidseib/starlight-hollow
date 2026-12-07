# 11.15 W-09 evidence — moon observatory and repeated portal arch

**Targets**

- `IslandRuntime._add_portal` — the repeated procedural vault used by every
  island portal. This is the **counted** W-09 replacement, moving 5/10 to 6/10.
- `KINDS.moon` — the last procedural landmark kind, at Lantern Hollow. It is an
authored bonus outside W-09's recorded ten and is **not counted**.

**Models**

| Model | Bytes | Tris | Material surfaces | SHA-256 |
| --- | ---: | ---: | ---: | --- |
| `godot/assets/models/lantern-moon-observatory.glb` | 281,920 | 3,932 | 6 | `1f172fcc90291bb46911092b6dc3e7e033104bc3d3d2c8825413628466a34cf6` |
| `godot/assets/models/island-arch.glb` | 224,768 | 3,040 | 6 | `dc8c6923b348d95b435081a44f83bf7c30b18296c33f2c8e62c524481ebb587c` |

Source: `tools/blender/build_w09_setpieces.py`, SHA-256
`25ce1b58cea32134b6ee54e090dab2ea791b04f41cb91afc17a5ef4305992884`.
Both are original project work made in Blender 4.5.3; no third-party mesh,
texture or reference image is included. Full credits are in
`docs/ASSET_CREDITS.md` and `godot/ASSET_CREDITS.md`.

**Tests**

- `godot/tests/w09_setpieces_smoke.gd` — **0 failures** (`w09-setpieces.log`).
  It covers both model scenes, exact six material surfaces per model, the moon
  base collision, every portal arch on every island, the warmup point, the
  authored preview helper and the missing-model helper's null return. It does
  not force a live missing-import fallback.
- `godot/tools/qa/qa_w09_capture.gd` — **3 checks, 0 failures, 52 s**
  (`capture-after.log`).
- Before capture uses the `a8e7f8c` worktree and the same capture script:
  **3 checks, 0 failures, 50 s** (`capture-before.log`). The pre-fix hidden-node
  error in that log is the existing warmup assignment, fixed in this slice.

**Full suite**

`11.15-w09-suite-6` — **37 scripts, 37/37 PASS, exit 0** (`suite.log`).

**Stills**

- `docs/screenshots/11.15-w09/hollow-moon-before.png` — procedural ring/disc.
- `docs/screenshots/11.15-w09/hollow-moon.png` — authored observatory.
- `docs/screenshots/11.15-w09/hollow-moon-close-before.png` — old close view.
- `docs/screenshots/11.15-w09/hollow-moon-close.png` — authored close view.
- `docs/screenshots/11.15-w09/hollow-arch-before.png` — procedural vault.
- `docs/screenshots/11.15-w09/meadow-arch.png` — authored arch at Meadow.
- `docs/screenshots/11.15-w09/hollow-arch.png` — authored arch in Hollow.
- The `meadow-arch` shot is the first screenshot of the run; the after run had
  to be repeated once because the first engine grab caught the loading frame.
  The stored shot is the completed frame.
