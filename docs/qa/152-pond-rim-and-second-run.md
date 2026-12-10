# 152 — the pond rim finished, the look measured, three second-run finds

All numbers below come from probes run on this tree. Nothing here is a human,
child or controller review.

## 1. The pond rim now has the stone its colliders described

The rim was 22–28 invisible cylinder colliders at radius 7.4 / 5.9 around
`(-16, 8)`; W-09 row 4 called it out as "28 identical cylinder colliders with no
visible stone". The shore now carries a stone kerb at those same spots, with the
same gap at the bridge corridor.

- One `MultiMeshInstance3D` named `PondRimStones`: **22 instances, one draw
  call**, no new collider. The water already stops the child.
- Cost: one draw call and the instances of `Rock_1.glb`; no material set, no
  second pass, no shadow casting.
- Proof, from the real chase camera (`qa_look_play.gd`, stand `(-9, -1, 13)`,
  camera at `(-5, 3, 14)`, **13.0 m** to the pond centre):

| measure | value |
|---|---|
| frame samples changed when the ring is hidden | **56 of 2,304 (2.4 %)** |
| mean absolute luminance change | **0.0089** |
| pond band mean, stones shown → hidden | **0.277 → 0.270** |

Stills, committed in `docs/qa/152-pond-rim/`:

| file | SHA-256 |
|---|---|
| `pond-rim-chase.png` (the play view, stones on) | `9329510301a5baec1bc734dece2c0dcf4ddeb1cc26c11f4083ce66a954dce35c` |
| `pond-rim-no-stones.png` (same frame, ring hidden) | `7b5dcdd84a5ab518aca711b3e326d1ac8b3c333f8534209c7c936ad6def948cd` |
| `zone-falls.png` (the weakest zone at play distance) | `f5174751eec957252f87b379abe9d7a78e1c887dc11d3f2ff2a51024844bb9ae` |

## 2. Every zone measured at play distance

`godot/tools/qa/qa_look_play.gd` stands where the child lands in each zone, aims
at that zone's opening lamp and measures the saved still from the chase camera
(about 4.45 m behind the head). Nothing is changed by the probe.

| zone | mean | structure | colours | near |
|---|---|---|---|---|
| cove | 0.578 | **0.142** | 92 | 0.465 |
| grove | 0.436 | 0.126 | 93 | 0.349 |
| words | 0.279 | 0.122 | 65 | 0.268 |
| peaks | 0.341 | 0.110 | 72 | 0.302 |
| **falls** | 0.425 | **0.101** | 72 | 0.361 |

`structure` is the luminance spread of a 32×18 sample and `colours` the distinct
4-bit colours. **Tallybrook Falls reads weakest**: the lowest spread in the set,
and a still that is one flat green field under a third of sky.

### The look pass on the falls: measured, not improved

Three changes were tried on this tree and each was measured with the same probe:

| change | falls structure | falls colours |
|---|---|---|
| before | 0.102 | 76 |
| wider tuft size and a deeper low green | 0.103 | 72 |
| plus a near tuft ring around the island centre | 0.103 | 73 |
| plus a wider falls ground palette (darker low, lighter high) | 0.101 | 72 |

None of them moves the number, and the palette step makes the frame slightly
darker without adding structure, so **all three were reverted**. The honest
finding is that the flat band is the terrain surface itself: the shader mixes
three grass tones over a wide, evenly lit field, and at this stand nothing in the
frame breaks that field. The next step is a terrain-material pass on the falls
(a large-scale patch pattern or a second detail scale), not more scatter and not
a palette nudge. It is **not done**.

## 3. One second-run find in the three strong zones

A `second_run` secret is built only when the zone's star is already in the save.
A first walk is not crowded, nothing signs or marks the find, and a returning
child has one new thing to find in each of the three zones that measure best at
play distance (cove, grove, words).

| zone | id | name | art | place |
|---|---|---|---|---|
| grove | `grove-tin-kettle` | Tin Kettle | kettle | `(16.4, -0.15, 24.6)`, behind the Between Bell |
| words | `words-paper-boat` | Paper Boat | boat | `(5.6, 0.12, 28.9)`, under the gate step |
| cove | `cove-brass-button` | Brass Button | button | `(-6.2, 0.6, 12.4)`, in the sand by the tide line |

Each pays 10 sparks once and leaves the world. `island_runtime.gd` skips any spec
with `second_run` until `checkpoint.stars` holds the zone.

`godot/tools/qa/qa_second_run.gd` proves all of it on one run:

- **absent before the star** — grove, words, cove (3 checks);
- **present after the star** — 3 checks;
- **reachable by walking**, from 4.1 m / 3.5 m / 2.8 m at a walk start, each in
  **0.3–0.5 s** of real movement input;
- **collects, leaves the world, puts its caption on the HUD** — 9 checks;
- **does not return after a reload**, and the reload keeps every paid find.

One probe detail worth recording: the first run started each walk on the spot of
an existing secret, whose caption was still speaking, and the new find's line was
dropped by the one speech channel. The probe now starts clear of the other secret
and waits up to 5 s for the caption. **A real risk remains**: a child who touches
two finds inside one line still loses the second line. That is older than this
pass and is recorded, not fixed.

## 4. The audit and what it changed

One independent audit read this tree. It confirmed the pond rim (22 instances,
one draw call, no new collider) and ran `qa_second_run.gd` itself to **24
checks, 0 failures in 231 s**. It named three real gaps, and two are fixed here:

- **The Codex counted finds a first-run child cannot reach.** `treasure_totals()`
  now skips a `second_run` spec until its zone star is saved, so the total a
  child sees is the one they can act on.
- **The campaign gate would have failed on the gated finds.**
  `qa_full_campaign._collect_zone_secrets()` now skips an unavailable spec and
  does not count it as expected.
- The two probes whose ledger assertion I had loosened to `treasure_totals()`
  are back to their pinned totals.
- **Not fixed: the three finds have no baked voice clip.** The engine prints
  `Missing adventure voice clip` for each. `scripts/bake-godot-voice.mjs` with
  `godot/tools/voice/extra_lines.json` is the path; it needs a `kokoro-js`
  install and a bake, and was not run in this pass.

## 5. Gates on this tree

- Full suite: **SUITE PASSED — 59 of 59 scripts, 0 failures, exit 0**
  (`godot/build/qa/152-suite-green2`).
- Pad probe: **30 checks, 0 failures** (`godot/build/qa/152-pad-final`).
- An earlier suite run (`152-suite-green`) reported one failure, `bridge_cross`
  with `exit=-1`; that was my own stop command killing the engine mid-script, not
  a test result. The clean rerun above is the one to trust.

## 6. What is not proven

- The pond rim still is a chase-camera still on this machine, not a handheld
  screen.
- The falls look pass did not land; see §2.
- The new finds have caption text and no baked voice clip. On this tree their
  lines play as text; whether they speak is not measured.
- No child, human or controller review of any of the above.
