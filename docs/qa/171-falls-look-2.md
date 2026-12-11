# 171 — the Falls draw counts, read from the running scene

Both numbers come from the live game, in one windowed run of
`godot/tools/qa/qa_171_falls_look.gd` at 1920x1080, printed as
`DRESS_DRAWS falls=… pieces=…` and `DRESS_DRAWS peaks=… pieces=…`.

A dress is one `MultiMeshInstance3D` per batch, so each child of the dress node
is **one draw call**, whatever its instance count.

| Dress | Node | Draws | Pieces | Colliders |
|---|---|---|---|---|
| Falls | `FallsDress` | **8** | **532** | **0** |
| Peaks | `PeaksDress` | **7** | **634** | — (not counted this pass) |

## The Falls dress, batch by batch

| Batch | Pieces | What it is |
|---|---|---|
| `FallsDressGrass` | 374 | grass clumps in ten drifts |
| `FallsDressBushes` | 11 | low leafy clumps |
| `FallsDressBoulders` | 13 | rounded ground stone |
| `FallsDressKerb` | 23 | set stones on the worn way and the bank foot |
| `FallsDressFlowers` | 38 | cream and gold blooms |
| `FallsWindRing` | 13 | flag stones at the wind column's foot |
| `FallsWindPosts` | 6 | standing stones on the ring's west arc |
| `FallsPathApron` | **54** | **new in 171: worn flags either side of the way in** |
| **Total** | **532** | **8 draws** |

The Falls was **478 pieces in 7 draws** at 170 (`docs/qa/165-falls-look.md` has
the 165/169 history); 171 adds the one apron batch. Nothing else in the dress
moved.

## The Peaks dress

`PeaksDress` is **7 draws for 634 pieces** — 208 more pieces than the Falls for
one fewer draw. It was recorded nowhere before this pass; the 166 note measured
the Peaks' look and cost but not its draw count.

Note: `PerchDress` (the Falls perch tower's corbels, landing disc and beacon) is
a separate node and is not part of either count.
