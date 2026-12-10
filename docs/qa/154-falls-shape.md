# 154 — an edge for the falls, a measured layer cost, one probe helper

## 1. Audit of `24e0f7f`

One independent pass, before anything was built on it. It scored spec 7, design
5, correctness 6, quality 5 and confirmed the gates (suite 59/59, pad 30/0, find
22/0) and the voice table itself. No blocker. Its three real findings, all fixed:

1. **The foam path was half-wired.** The uniforms, the layer and the `"foam": 0`
   key were still there with nothing to switch them on, and one palette edit
   would bring back a wash already measured as wrong. **Fixed:** the layer, its
   uniforms and the key are gone.
2. **A forced find could swallow a story line.** `_speak` cleared
   `queued_recording` on entry, so a find touched while the Grove letters chain
   was holding its slot dropped it. **Fixed:** a forced line leaves
   `queued_recording` for its finish handler, and the caption-only path now
   resumes it too.
3. **The speech rule lived in untyped array slots.** **Partly fixed:** `_record`
   now names the three policies in a comment and tests the marker by type before
   comparing, so a string can no longer reach a string-vs-bool compare (the crash
   in `153-find-line5`). The slots are still slots; a typed policy is open.

Left open from the audit: `scenery.gd` still owns five looks behind palette keys,
and the evidence is written twice.

## 2. The falls gets an edge, not another tone

Option B, the silhouette. **Why B and not A:** the falls has no water body in its
art. The mill and its wheel sit on a flat field, so a "water-aware" band would
have had to invent the water and place a pool under an authored prop whose shape
is not measured here. A stone lip needs no water to be true to the place.

`_add_falls_edge()` builds one `MultiMeshInstance3D`: a broken stone lip that
runs along the left of the arrival path from x -4.4 to -14 at z 24, with three
mill-stone posts standing in it at x -4.7, -7.3, -10.4. One draw call, no
collider, coloured from the zone's own `edge` palette entry mixed 28% toward
`trunk`, so it reads as the stone the mill is built from.

| measure | 153 (tone only) | 154 (with the lip) |
|---|---|---|
| structure | 0.103 | **0.113** |
| colours | 75 | **79** |
| mean brightness | 0.423 | 0.428 |
| rank | last of five | **fourth** (peaks 0.112) |

The first lip was too tall and too pale: it read as a row of standing boards and
measured 0.116. It was lowered (slabs 0.42–0.78 m, posts 1.15 m), overlapped
(step 1.2–1.9 m) and warmed, which lost 0.003 and gained the read.

**My honest read of the still:** the lip gives the left of the frame a broken,
uneven edge where there was only grass, and the three posts give the eye a
rhythm going away from the path. It is a modest element at 9–14 m, not a hero
silhouette: it reads as the edge of a worked yard, not as a cliff, and the zone
still has a very large flat green middle. I would not call the falls "solved".

Stills in `docs/qa/154-falls-shape/`:

| file | SHA-256 |
|---|---|
| `falls-chase.png` | `07da52d887c21efec44cefee721830d712743956e5a9189596c7b62292b13be2` |
| `falls-ground-close.png` | `a79aff3f474b342ee88ad98d88a6baa132ea4195ea57d641af5154a49ca0e24a` |

## 3. What the terrain layers cost

New probe `godot/tools/qa/qa_falls_cost.gd`: it stands where the look probe
stands, finds the terrain material by the `scree_strength` uniform, and samples
180 frames with the layers at the zone's strengths and at zero, twice each.

| version | on | off | cost |
|---|---|---|---|
| three detail fetches (scree + run-off, 153) | 64.0 fps (15.61 ms) | 67.7 fps (14.78 ms) | **3.6 fps** |
| both layers riding the two samples the ground already takes | 68.4 fps (14.62 ms) | 68.4 fps (14.62 ms) | **0.0 fps** |

3.6 fps was over the 2 fps budget, so the layers were cut rather than the look
being kept: the scree chips and the run-off wander now use the `grain` and `fine`
samples the ground takes for every zone anyway. The look barely moved
(structure 0.113 before and after, colours 78 → 79).

## 4. One copy of the probe walkers

`qa_base.gd` now owns `_go(zone, via_meadow)`, `_wait_control()`, `_watch()` and
`_heard_soon(text, seconds, tag)`, plus the `captions` and `watching` fields.
`qa_look_play`, `qa_find_line`, `qa_second_run`, `qa_meadow_return` and
`qa_returns_walk` lost their copies.

Behaviour is unchanged, quoted after the move:

- `qa_look_play`: **7 checks, 0 failures** (`153-look-7`), same ranking and the
  same falls figure within noise.
- `qa_find_line`: **22 checks, 0 failures** (`153-find-line7`).

## 5. Gates on this tree

- Full suite: **SUITE PASSED — 59 of 59 scripts, 0 failures** (`154-suite`).
  The first run of this tree failed one script (`qa_third_person`, a parse error:
  the shared caption watcher was named `_watch`, which that probe already uses
  with a frame count). It is `_watch_captions` now, and the suite is green.
- Pad probe: **30 checks, 0 failures** (`154-pad2`).
- `qa_falls_cost`: 3 checks, 0 failures (`153-cost-4`).
- Look probe: 7 checks, 0 failures (`153-look-7`). Find probe: 22/0
  (`153-find-line7`). Third person 46/0, Meadow return 14/0 after the rename.

## 6. Not proven

- The lip is my eye on a chase still, not a child's.
- The cost figure is one stand on this desktop, 180 frames, two passes. It is a
  comparison, not a budget measurement of the whole game.
- No second audit after the lip was added; the tree was audited at `24e0f7f`.
