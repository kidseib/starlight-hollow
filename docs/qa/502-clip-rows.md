# 502 — clip rows left open by 501

Start HEAD `58c5940`, branch `godot-development`. Small job, stopped at the time stop.
No full suite this time (501 proved it needs ~35 min). Nothing built or exported.

## Commits

| Commit | Asset | Files |
| --- | --- | --- |
| `3a2bc05` | Falls mill wheel | `godot/tools/build_falls_wheel.py`, `godot/assets/models/falls-wheel.glb` |
| `d9deb38` | Falls FindLedge (scene code) | `godot/world/adventure/island_runtime.gd` |
| (this record) | Record | `docs/qa/502-clip-rows.md` |

## Fall 1 — Falls mill wheel (3a2bc05)

Builder changes in `build_falls_wheel.py`:
- `Foot` z centre 0.20 → 0.21 (bottom 0.04, 27 mm above the post bottom 0.02).
- `HeadBeam` z centre 2.62 → 2.66 (2.58..2.74, clears the top paddle 2.56 and far tire 2.566).
- `TallyPointer` height 0.44 → 0.35, centre z 2.36 → 2.325 (top 2.50, 10 mm under the mount 2.51).
- `FlumeFloor` length 4.02 → 3.06 (x ±1.53, 20 mm short of the post inner faces 1.55).
- `FeederLip` / `FeederFloor` raised 100 mm (lips 2.88, floor 2.80), length and y unchanged.
- `Chute` y centre 0.67 → 0.83 (y 0.35..1.31, clears the top paddle far face 0.34).
- `SpokePin` moved from radius 1.02 to 1.205 (a stud on the paddle outer face, size 0.10 × 0.16 × 0.04).
- `PaddleDivider` thickness 0.54 → 0.32 (y −0.11..0.21, clear of both tires), radius unchanged 0.75..1.05.
- `PaddleBracket` removed: any bar from rim to paddle crossed the near tire or the divider.

Scan (`scan_w1.txt` before, `scan_w3.txt` / `scan_w4.txt` after, falls zone, `FallsWheel` nodes):

| Row | Before | After |
| --- | --- | --- |
| Frame oak \| paddle | 10 crossings, 3.37 m | 0 |
| Frame oak \| Rotor paddle | 8 crossings, 1.95 m | 0 |
| Rotor oak \| iron | 25 crossings, 7.61 m + coplanar 13.53 mm 18903 cm² | 0 |
| Rotor paddle \| iron | 10 crossings, 2.37 m | 0 |
| Frame brass \| ink | 2 crossings, 0.32 m | 0 |
| Frame brass \| paddle | 1 crossing, 0.24 m | 0 |
| Frame oak \| Rotor iron | 1 crossing, 0.17 m | 0 |
| Frame oak \| stone | coplanar 13.55 mm 2452 cm² | 0 |

Falls zone totals: coplanar pairs 134 → 133, roof crossing node pairs 51 → 44.
GLB: tris 31568 → 27056, verts 50933 → 41717, bytes 1819196 → 1497204
(24 bracket boxes removed, pins smaller, spokes/bevels unchanged).
No new `FallsWheel` row. All 7 wheel rows closed.

## Fall 2 — Falls FindLedge (d9deb38)

`island_runtime.gd` `_add_find_ledge`:
- Body box height `height` → `height - 0.22`, centred at `(height - 0.22) * 0.5`.
- Cap box centre `height - 0.103` → `height - 0.10` (spans height − 0.20..height).
- Cap top is now the one landing face at `height`; collision box and `top` meta unchanged.

Rows before (`scan_w4`): `@MeshInstance3D@5030 || @MeshInstance3D@5031` 8 crossings
26.93 m (max 7.24 m) and coplanar 3.00 mm 450000 cm².
Rows after (`scan_w5.txt`): 0 FindLedge rows. Falls coplanar 133 → 132, roof pairs 44 → 43.
No other falls row changed.

## Warning: pre-existing puzzle rows now visible

After each rebuild/relayout the scanner misses or shows the pre-existing
12.50 mm / 684.48 cm² `StaticBatch2 || StaticBatch4` pair in `falls-count`
(after the wheel commit) and `falls-more` (after FindLedge). Both pairs exist in
the geometry of both dumps (`copdetail.mjs` on `dump_w1` and `dump_w4` prints the
same triangles at the same vertices); only the global triangle index shifts. They
belong to row 5 (Falls puzzle stages), not to these two assets. Reported, not fixed.

## Guards (from the logs)

Logs are in `godot/build/qa/501-work/guards/` (`flicker_502.log`,
`look_502.log`):
- `qa_458_flicker`: `QA qa_458_flicker: 63 check(s), 0 failure(s), 54 s`, includes
  `PASS: zone falls FindLedge top faces clear of each other` and
  `PASS: zone falls mill wheel paddle and divider faces clear`.
- `qa_489_look_flicker`: `QA qa_489_look_flicker: 15 check(s), 0 failure(s), 44 s`.
- zoom_flow, hub_clarity, hit_miss: not run (no route, pickup, station or hub geometry changed).

## Still open

- Turns 1 (Falls scene layers): LedgeShelf, WindPerch, WindColumn and their
  IslandHour crossings and coplanar rows (unchanged from 501).
- Row 5 puzzle rows: words hollow tree and story-tree, hollow gate stones, falls
  cairn stacked discs, grove sockets and shelf accent, peaks lift shelf, cove
  shell-gate stones (all unchanged; two Falls pairs now show in the scan, above).
- Storysong curtain fold `velvet || velvet_shadow` 0.68 m: older than this work, left alone.

## Not proven

- No full suite verdict; guards only, headless.
- No fps measurement or claim; no human look at any changed model or scene; no pad or touch test; no build or export.
- FindLedge looks the same in numbers only; the 20 mm shadow gap under the cap was not viewed.
