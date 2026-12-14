# 301 — the faster renderer: measured, the picture nearly holds, and the suite found a real regression in 299

**Outcome in three lines.**

1. **The suite gate was red and it was my fault.** `crown_density` failed with **6
   failures** because 299's flat merge baked the trees. Proven by A/B, fixed by
   removing that no-win pass, and the check now reads **8 / 0** alone.
2. **Both candidate backends are 8–9× faster to the first picture** and both boot
   the build clean: Vulkan and D3D12 land the first game picture in **6.9–11.1 s**
   against GL's **33.6–39.6 s**, with a block of **378–512 ms** against
   **23.6–32.2 s**.
3. **I did not switch the project.** The picture holds in the meadow, the market
   and the Falls, but **night lighting does not**: the lamp glow and the light
   shaft read differently, and one market sign blooms white in D3D12. A renderer
   that changes what the child sees at night, on a gate that is not yet re-run
   green, is not a switch I will make in this piece. The evidence and the exact
   differences are below for you to decide.

No seal folder was touched. No ceiling moved. No build cut.

## 1. The suite, and the regression it caught

Started on this tree early (as asked) and it was still running at the checkpoint.
At **23 of 72 logs** it read **599 `PASS`, 6 `FAIL`** — every failure in one
script, `crown_density`:

```text
ERROR: FAIL: Trees found (0)
ERROR: FAIL: Leaf triangles counted (0)
ERROR: FAIL: The near crown has rays to judge (0)
ERROR: FAIL: The middle band has rays to judge (0)
ERROR: FAIL: Near crown hole share 1.00 is at most 0.18
ERROR: FAIL: Crown filled share 0.00 is at least 0.78
```

**Cause, proven by one A/B on the same tree:**

| run | command | result |
|---|---|---|
| flat merge on | `Godot --headless --path godot --audio-driver Dummy --resolution 1600x900 --qa-no-focus-pause --script res://tools/qa/qa_crown_density.gd -- build/qa/301/crown/flat-on` | `Trees found (0)`, **8 checks / 6 failures** |
| flat merge off | same, `STARLIGHT_QA_NO_FLAT_MERGE=1` | `Trees found (37)`, **8 checks / 0 failures** |

**299's flat merge was the regression:** it baked the world's trees into per-material
batches, so the crown check could no longer find a tree to measure. That pass was
already measured as buying **nothing** (299: 24,285 ms without it, 24,466 ms with
it), so the fix is to remove it, not to paper over the test:

- removed `merge_flat` and its helper from `world/static_geometry_batch.gd`;
- removed its two call sites (`meadow_world._batch_static_art`,
  `island_runtime._batch_static_art`);
- **kept 299's scale bake**, which is inside the per-group merge and which this
  test passes with;
- `crown_density` after the fix: **`Trees found (37)`, `Leaf triangles (46860)`,
  8 checks, 0 failures**.

**The 72-log total is not reported because there is not one.** The suite that was
running had its tree changed underneath it, so its remaining logs cannot be
trusted and a fresh full run did not fit in the box. **The gate on the fixed tree
is owed** and is the first job of the next piece.

## 2. Backend comparison, same build, same probe, one run at a time

`godot/build/qa/299-exe/StarlightHollow.exe` (211,077,736 B, tree `92a25a7`),
1920x1080, `--qa-start294`, `--audio-driver Dummy --qa-no-focus-pause`, absolute
`--qa-out` under `%TEMP%`. "Cold" rows are from piece 300 (first launch on that
backend); "warm" rows are this piece, interleaved GL → D3D12 → Vulkan, three
rounds. Every warm run started from the same cache state: Godot `shader_cache`
**264 directories before and after every run**, AMD `OglCache` **29 files /
78,716,928 B** before and after every run.

| run | backend | load before | `ready_ms` | first picture | **block** |
|---|---|---|---|---|---|
| 300 be-gl-r1 | gl | 20 % | 7,382 | 31,015 | 23,633 |
| 300 be-gl-r2 | gl | 19 % | 6,006 | 29,832 | 23,826 |
| 300 be-gl-r3 | gl | 45 % | 9,927 | 34,382 | 24,455 |
| 301 m-gl-r1 | gl | 47 % | 6,760 | 33,573 | **26,813** |
| 301 m-gl-r2 | gl | 23 % | 7,417 | 39,635 | **32,218** |
| 301 m-gl-r3 | gl | 71 % | 6,452 | 33,787 | **27,335** |
| 300 be-d3d-r1 | d3d12, **cold** | 26 % | 21,190 | 26,609 | **5,419** |
| 301 m-d3d-r1 | d3d12, warm | 68 % | 6,524 | 6,914 | **390** |
| 301 m-d3d-r2 | d3d12, warm | 37 % | 8,277 | 8,716 | **439** |
| 301 m-d3d-r3 | d3d12, warm | 48 % | 6,593 | 6,980 | **387** |
| 300 be-vk-r1 | vulkan, **cold** | 19 % | 25,197 | 52,140 | **26,943** |
| 301 m-vk-r1 | vulkan, warm | 63 % | 6,875 | 7,270 | **395** |
| 301 m-vk-r2 | vulkan, warm | 49 % | 10,738 | 11,121 | **383** |
| 301 m-vk-r3 | vulkan, warm | 59 % | 16,668 | 17,180 | **512** |

**Read it plainly:** GL's block is **23.6–32.2 s** in every run and its cache never
grows; D3D12's and Vulkan's blocks are **378–512 ms** once their cache exists, and
so is the whole wait before the picture — the game is playable about **27 s
earlier**. Both candidates boot the shipped checks **38 / 0** windowed and produce
their nine stills.

## 3. The picture, zone by zone

Nine stills per backend from the shipped `--qa-build-170` run at 1920x1050, same
camera positions as the sealed 11.59 stills, saved at 960 px in
`godot/build/qa/301/small/` as `gl-…`, `d3d-…`, `vk-…`. I opened **four zones side
by side (GL then D3D12)** and I say exactly which, because five of the nine I did
not open in this piece:

| zone (still) | verdict | what differs |
|---|---|---|
| **Meadow arrival** `170-06` | **holds** | same tree, path, stalls, lanterns, sky. D3D12 is a touch brighter and more saturated on the grass; GL is softer. Nothing missing, nothing black. |
| **Market close** `170-08` | **holds with a fault** | stalls, umbrellas, child and props all match. **The hanging sign board blooms to white in D3D12** where GL shows the painted board, and one bench's pale blue bands read **lavender-grey**. |
| **Falls wide** `170-03` | **holds** | pads, number cards, water basin, mill wheel, rocks, plants all present. D3D12 is slightly darker and more contrasty on the greens. |
| **Words at night** `170-05` | **does not hold** | the night is the problem: the **lamp glow gains a green halo** in D3D12, the distant **light shaft and hill fog read weaker**, and the ground plants sit darker. This is the frame a child sees most in the dark, and it does not match. |
| `170-01` pads sign, `170-02` sun wheel, `170-04` words dusk, `170-07` market path, `170-09` bridge | **not opened** | nine stills exist per backend and are on disk; I ran out of the box before opening these five. **Their verdict is unknown, not "fine".** |

**These four are one frame each, by eye, on one camera.** MSAA edges, debanding
banding, transparency sorting and HUD crispness were **not** measured separately;
the text I could read (captions, number cards, legend) was crisp in both.

## 4. Why I did not switch

The brief's condition is "if one backend holds the picture". **It does not hold at
night**, and the market sign is visibly different in daylight. Add that the suite
gate is red-then-fixed but **not yet re-run green on the fixed tree**, and a
renderer switch this piece would rest on two unproven things at once. So:

- **the shipped backend stays `gl_compatibility`**;
- **both candidates are documented as fallbacks** with their measured numbers
  above: `--rendering-method forward_plus --rendering-driver d3d12` or `… vulkan`,
  about **27 s earlier to the first picture** once warm, at the cost of the
  night-glow and sign differences in §3;
- nothing in `project.godot` was changed.

## 5. What the next piece should do, in order

1. **Re-run the full suite on the fixed tree** — 72 logs, the total, the exit code.
   The crown regression is fixed by A/B, but the gate is still owed.
2. **Then re-open all nine zone stills, plus a night still from each island, on
   both backends.** The night look is the deciding evidence and it is one zone.
3. **If the night glow and the market sign are re-authored or accepted**, the
   switch is worth it: 27 s earlier to play, every launch, measured nine times.
4. Do not re-open the object-count or resolution questions; 299 and 300 closed
   them.

## 6. What I need from you

- **A judgement call on the night look:** the lamp glow and the light shaft change
  with the renderer. Is the D3D12 night acceptable, or must it match GL exactly?
  That single answer decides whether the switch happens.
- Confirmation that a **~27 s earlier start** is worth one re-authored night look
  and one full suite run.

**Nothing was changed to make any of this true.** One regression was found by the
suite, proven by A/B, and removed; six blocks were measured on one EXE with the
cache state and the load beside each; and the renderer is exactly where it was,
because the picture did not hold.
