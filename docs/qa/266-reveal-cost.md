# 266 — who owns the second on the reveal frame

**Target (not moved):** `second_pass_bud` and `second_pass_ring` under 100 ms wall,
no frame in the first 60 s above 100 ms, `physical_carry` under 100 ms,
`beat_gate_pass` and its 22.2 ms / 1 bar as written, the 2,500 ms veil.

**Answer so far: no group owns it.** Hiding any one of the six reveal groups for
the whole run changes the bud frame by **−17 to −28 ms**, whether the group is
226 meshes or 12. The cost is therefore not per object and not per group: it is
paid once on that frame, about 20–30 ms for each group's handful of material
keys, and about 800 ms for something else that no group carries.

## 1. The bisect: hide one group, one run each

Switch: `STARLIGHT_QA_HIDE_GROUP=<name>` (`island_runtime._qa_hide_group()`,
off in play, prints `HIDE266 group=… meshes=…`). It hides one direct child of
the zone runtime for the whole run, so the reveal frame's first draw for that
group never happens. All runs: 1920x1080, traced, one at a time, machine load
2.0–2.3 %, route **47 checks / 0 failures** in every one.

| run | hidden group | group meshes | bud (ms) | ring (ms) | bud draws | bud Δ vs base1 |
|---|---|---|---|---|---|---|
| base1 | none | — | 1,015.1 | 1,010.3 | 1,526 | — |
| hideFunPass | `FunPass` | 226 | 987.3 | 983.0 | 1,411 | −27.8 |
| hideCurios | `meadow-curios` | 84 | 988.7 | 1,175.1 | 1,506 | −26.4 |
| hideFriends | `meadow-friends` | 28 | 993.0 | 978.9 | 1,509 | −22.1 |
| hideHour | `IslandHour` | 25 | 997.8 | 985.0 | 1,501 | −17.3 |
| hideLesson | `meadow-color` | 40 | 994.1 | 992.6 | 1,521 | −21.0 |
| hideUnnamed1 | `@Node3D@2598` | 12 | 986.7 | 990.2 | 1,525 | −28.4 |
| base2 | none | — | 1,003.2 | 987.2 | 1,529 | −11.9 |

Two things in that table matter:

- **The size of the group does not set the saving.** 226 meshes buy 28 ms; 12
  meshes buy 28 ms. 264's "3 ms per object" is dead: at 3 ms, 226 objects would
  be 680 ms.
- **The draws move but the time does not follow them.** Hiding the fun pass
  removes **115 draws** and 32,700 primitives (1,526 → 1,411) for 28 ms;
  hiding the unnamed node removes 1 draw for the same 28 ms. Draw count is not
  the owner either.

## 2. What that shape means

A cost that is (a) paid once on the frame, (b) about 25 ms for each group
whatever its size, and (c) not proportional to objects or draws, is the shape of
**a small number of first uses per frame** — a material key, a pipeline, a
texture — not of geometry. Two candidate owners fit, and they are named here to
be tested, not assumed:

1. **One first-use per distinct material** (`StandardMaterial3D` pipeline
   creation on this renderer). Then 25 ms per group is roughly its distinct
   colours, and the remaining ~800 ms is the world's own materials first drawn
   on that frame: terrain, grass, path, trees.
2. **One first-use per new view** — the frame is the first wide look at that
   part of the island, and the cost is a fixed setup for the view (257 measured
   the same shape at the veil: the first wide draw cost 1,386 ms with 29 draw
   calls).

### The material test, run

Switch: `STARLIGHT_QA_SHARE_MATERIALS=1` (`Scenery.material()` returns one
instance for every prop with the same colour and glow; off in play). Two traced
runs, 1920x1080, same route:

| run | materials shared | bud (ms) | ring (ms) |
|---|---|---|---|
| moff1 | no | 996.3 | 986.0 |
| mon1 | yes | 999.9 | 985.4 |

**No change.** So candidate 1 is out: the cost does not follow the count of
*identical* materials either. That agrees with 264, where cutting the island from
481 surfaces to 124 materials also bought nothing.

### What is left, and the one test that names it

Every candidate that scales with *content* is now measured and dead: objects
(265: −50 objects, no change), draws (266: −115 draws, −28 ms), groups (266:
12−226 meshes, all −17 to −28 ms), identical materials (no change). What remains
is a **first-use that every reveal frame pays whatever it draws** — the same
shape 257 measured at the veil, where the first wide draw cost 1,386 ms on 29
draw calls. One more test names it: point a free camera at the bud view at t≈2 s,
inside a probe, and time that frame. If it also costs about a second, the cost is
location-independent and belongs to "this view has never been drawn"; if it is
cheap there and expensive at 36 s, it belongs to something the walk does between
the two (a rebuild's resource state, a pooled resource, a save).

That probe is not in this piece: the bisect and the material test used the whole
window. It is the first item of the next piece and it is written into
`HANDOFF.md`.

## 3. The 1152x648 veil: is it ours?

Read the path, and the answer is **no, it is not ours**.

- The veil's stages are `turn` (two 3D frames from the child's own eye), `labels`
  (each `Label3D` redrawn once with the authored alphabet), `sprites` (off since
  257), `hud` and `unhide`. Of these, only the label and HUD stages draw through
  the 2D canvas, and the project uses `stretch/mode="canvas_items"` with a
  1152x648 base: at 1920x1050 the canvas is drawn at **1.64x** and at 1152x648
  at **1.0x**, so the smaller window does *less* 2D raster work, not more.
- The 3D stages draw the same scene at the same primitive counts. Fewer pixels
  cannot cost more on our side.
- The measured stages agree: at 1152x648 the HUD stage reads 43–61 ms against
  43–62 ms at 1920x1080 (unchanged), and the label stage varies with how many
  labels carry text, not with the window.

So nothing we run scales up when the window gets smaller; the extra ~450–500 ms
is on the other side of the swap chain, which is what 258 measured (DWM's own
CPU at 0.00 cores, a step rather than a gradient, the larger window 460 ms
faster than the smaller one). **Treat it as a known limit at 1152x648, not as a
bug in our code.** It still fails the 2,500 ms ceiling in the shipped runner and
should be written into the limits list.

## 4. The suite

`qa.ps1 -Out build/qa/266-suite` on this tree, one run, nothing else on the
machine:

```
commit=27d6976439bf6cccc7f406a546e1fd537e8d3278
tree=clean
entries=71
pass-lines=3252
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Counted again over the 71 logs: **71 logs, 3,252 `^PASS` lines, 0 `^FAIL`
lines**. The two new switches are off in play, so this is a suite on the same
behaviour 265 shipped.

## 5. What this piece did not run, and why

- **No ABBA pairs.** The brief asks for four traced pairs so a fix can be
  compared; 266 shipped no fix (the bisect is measurement only), so there was no
  side to pair. The eight bisect runs and the two material runs are the record.
- **No stills.** The three standard stills and the six group stills were not
  taken: the bisect used the machine until past the 90-minute mark and the suite
  then held it. 265's stills stand for the same look, because 266 changed no
  visible code, and this note says so rather than implying a new capture.

## 6. Not proved yet

- Whether the ~800 ms that no group carries belongs to the view, to the walk's
  own state, or to something outside both. The probe in §2 is the next test.
- Why hiding the smallest group (12 meshes) and the largest (226 meshes) both
  save about 25 ms. A per-group constant that small cannot be geometry; it is
  most likely one or two material keys per group, which the material test above
  could not separate because those keys are unique to their groups.
