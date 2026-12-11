# 177 — the tree is proven, Moss has her own voice, and the light can be seen

Piece 177 closes the two real gaps that the 176 audit named and runs the full
suite on the tree for the first time. No new system, no save change, no movement,
jump, glide, pad or camera number touched, nothing under `godot/build/` touched.

## 1. The full suite, once, on this tree

Started first, at the top of the turn, in `godot/` with

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1 -Out build/qa/177-suite1
```

It ran start to finish in **19 minutes**, 64 entries, and the runner printed
**`SUITE PASSED`** with exit code 0. The logs, read directly:

- **64 log files**, one per entry.
- **3,020 `PASS:` lines**, **0 `ERROR: FAIL`** lines.
- **62 of 64 logs print a failure summary and all 62 say 0 failures**; no log
  anywhere holds a non-zero failure count.
- 18 of them are probe scripts that print `N check(s), 0 failure(s)`.

This is the first green full suite on a tree that carries piece 175 and 176 work:
the 175 runs were red on `opening_smoke` (4 failures) and the trunk before them
had no suite run at all.

Control was re-measured on the idle machine after the suite, three runs of
`qa_175_story`: **7,206 / 7,430 / 7,644 ms**, 20 checks 0 failures each. A fourth
run started while the suite was still using the CPU read **10,240 ms** and failed
the 10-second check, so that number is contention, not the tree, and the three
idle runs are the ones to trust.

## 2. Moss speaks in her own voice

The 176 audit found Moss on `af_heart`, the narrator's voice, so the spine's four
speakers were three. Every Moss line moved to **`am_fenrir`** (warm, low, a little
worried) and was baked again with `scripts/bake-godot-voice.mjs`, then levelled to
-16 LUFS with a -2.4 dBFS limiter. Each clip was re-measured after the last pass,
and an out-of-band clip was pushed with a gentle compressor rather than by
raising the ceiling.

| Line | LUFS | true peak | bytes |
| --- | --- | --- | --- |
| `story-open-one` | -16.49 | -2.29 | 25,289 |
| `story-open-two` | -16.48 | -2.59 | 22,692 |
| `story-open-three` | -16.80 | -2.19 | 33,188 |
| `story-open-four` | -16.41 | -2.25 | 22,322 |
| `story-open-five` | -16.60 | -2.37 | 21,448 |
| `story-first-wick` | -16.91 | -2.17 | 37,312 |
| `moss-light-meadow` | -16.94 | -2.31 | 26,598 |
| `moss-light-grove` | -16.86 | -2.22 | 32,565 |
| `moss-light-hollow` | -16.71 | -2.18 | 28,148 |
| `moss-leave-meadow` | -16.19 | -2.14 | 17,472 |
| `moss-leave-grove` | -16.94 | -2.25 | 20,644 |
| `moss-leave-hollow` | -16.56 | -2.28 | 25,266 |

**12 of 12 in band (-17..-15), range -16.94 to -16.19, highest true peak -2.14
dBTP.** The narrator stays on `af_heart`; the cast table is now in
`docs/VOICE.md`. No text changed, so no caption changed.

## 3. The night's pull-back can be seen

The measured change (fog 0.000350 → 0.000329, ambient 0.550 → 0.572) is kept
exactly as it was, but it is too small to read. The lantern now pays in light a
child can see: on the relight the lantern's glow grows from 0.62 to 1.9 energy
and its range from 6 m to 9 m for a second, and a warm pool spreads out on the
ground over **1.0 s** and settles at 62% of its first spread.

The pool is two flat unshaded discs (2.4 m and 1.25 m radius, one extra draw
each) so the light falls away in a step instead of ending on a hard rim. `tick`
grows `pool_t` from 0 to 1 and `_apply_pool` sets scale and alpha from it; a
save that loads the zone already lit shows the settled pool, never a second
bloom.

Two stills from one camera stand (3.4 m back, 2.2 m above the lantern's foot),
in `docs/qa/177-light/`:

| File | What it is |
| --- | --- |
| `177-01-dark.png` | the lantern dark, no pool, cool ember |
| `177-02-bloom.png` | 0.4 s after the relight, the pool a quarter open |
| `177-03-settled.png` | 1.8 s after, the pool settled |

Measured on a 800×300 band of ground in front of the lantern, sampled every 4
pixels: mean brightness **0.1539** dark, **0.1565** at 0.4 s, **0.1925** at
1.8 s (+25% over dark), and **18.6%** of the band's samples changed by more than
0.03 (|ΔR|+|ΔG|+|ΔB|). The probe is
`godot/tools/qa/qa_177_light.gd`, **9 checks, 0 failures**.

What a person sees: in the dark shot the lantern is a dull orange bead on a
brown post, the same as the grass around it. In the settled shot the paper bulb
and its brass ring are bright cream, the ground in front of the child is a warm
pale patch that fades in one step to the grass, and the lantern casts a soft
warm light on the near rocks. The rim of the patch is still a visible edge, so
it reads as light on the ground rather than a glow in the air.

## 4. What was not proven

- The suite is green on this machine; a green suite is not a playtest.
- Control arrival is measured by a scripted probe, not by a hand on a pad.
- Nobody listened to the new Moss voice. The numbers are in band, but whether it
  sounds warm and worried is a human judgement.
- The pool was judged from stills, not from a playing game, and its cost was not
  measured in a frame-timing run.
