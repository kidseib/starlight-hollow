# Build 11.45 — the relight's cost, the start's cost, and the build

Cut from `8738075` on `godot-development` with a clean tree, 2026-12-11 18:07
UTC. Version `godot-alpha.11.45` in `godot/VERSION` and `godot/project.godot`.
Engine Godot 4.7.2-stable official, `gl_compatibility`. Nothing older under
`godot/build/` was touched: 11.40–11.44 keep their dates and hashes.

## 1. Frame timing through a relight

Probe `godot/tools/qa/qa_178_relight_perf.gd`: Low quality, 1920×1080, vsync
off, `Engine.max_fps = 0`, one stand facing the dark Meadow lantern. Three
phases sampled by wall clock: **before** (1.5 s), **spread** (the 1.2 s from the
zap), **settled** (2.0 s after). Budget is 22.2 ms (45 fps); the goal is 13.3 ms
(75 fps). Three runs before any change and three after.

### Before the fix — three runs, three spikes

| Run | Phase | mean ms | mean fps | worst ms | frames over 22.2 ms |
| --- | --- | --- | --- | --- | --- |
| 1 | before | 6.42 | 155.7 | 8.70 | 0.0% |
| 1 | spread | 9.38 | 106.7 | **270.75** | 1.6% |
| 1 | settled | 6.77 | 147.8 | 9.06 | 0.0% |
| 2 | before | 8.05 | 124.3 | 9.93 | 0.0% |
| 2 | spread | 12.10 | 82.6 | **324.19** | 2.0% |
| 2 | settled | 8.58 | 116.5 | 11.14 | 0.0% |
| 3 | before | 8.37 | 119.5 | 10.65 | 0.0% |
| 3 | spread | 11.73 | 85.2 | **327.33** | 1.9% |
| 3 | settled | 8.43 | 118.7 | 10.95 | 0.0% |

A 270–327 ms frame in all three runs is a repeatable spike, not a one-off. It is
the **first draw of the two pool discs**: `_pay` switched them on, and this
project has measured before that the cost is per first draw, not per draw.

### The fix

Both discs are built visible with zero alpha and stay drawn from the first
frame, so the first draw happens while the cover is still up. `tick` grows
`pool_t` and alpha from 0. No render setting, no budget, no camera number and no
movement number changed.

### After the fix — three runs, no spike

| Run | Phase | mean ms | mean fps | worst ms | frames over 22.2 ms | frames under 75 fps |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | before | 8.17 | 122.4 | 10.77 | 0.0% | 0.0% |
| 1 | spread | 7.86 | 127.3 | **10.08** | 0.0% | 0.0% |
| 1 | settled | 8.16 | 122.6 | 10.56 | 0.0% | 0.0% |
| 2 | before | 8.23 | 121.6 | 11.29 | 0.0% | 0.0% |
| 2 | spread | 8.20 | 121.9 | **10.59** | 0.0% | 0.0% |
| 2 | settled | 8.39 | 119.1 | 11.47 | 0.0% | 0.0% |
| 3 | before | 8.20 | 121.9 | 10.31 | 0.0% | 0.0% |
| 3 | spread | 8.28 | 120.8 | **10.88** | 0.0% | 0.0% |
| 3 | settled | 8.37 | 119.5 | 11.30 | 0.0% | 0.0% |

`_pay()` itself blocks for **17.43 / 18.18 / 16.32 ms** — one frame, inside the
22.2 ms budget. The spread now holds **120.8–127.3 fps mean**, its worst frame is
10.08–10.88 ms, and **no sampled frame in any phase of any run went over budget
or under 75 fps**.

## 2. Control time, idle and loaded

Same probe as before (`qa_175_story`, 20 checks each), 12-core Windows machine.

| Condition | Control arrival | Veil | Checks |
| --- | --- | --- | --- |
| idle | **7,594 ms** | 3,777 ms | 20 / 0 failures |
| idle | **7,580 ms** | 3,793 ms | 20 / 0 failures |
| idle | **7,571 ms** | 3,778 ms | 20 / 0 failures |
| 8 busy loops | **11,105 ms** | 7,289 ms | 20 / **1 failure** (the 10 s check) |
| 8 busy loops | **11,014 ms** | 7,202 ms | 20 / **1 failure** (the 10 s check) |

So the start is **7.57–7.59 s on an idle machine** and **11.01–11.11 s with 8 of
12 cores busy**. The load roughly doubles the warm sweep (veil 3.78 s → 7.2 s).
Nothing was tuned to hide this: the target is 10 s and the loaded runs miss it.
The probe's own 10-second check fails in both loaded runs, which is the honest
result. Fixing it is a warm-sweep budget question for the next piece, not a
number to move.

## 3. Build numbers

| Item | Value |
| --- | --- |
| Folder | `godot/build/windows-11.45-story/` (8 flat files) |
| `StarlightHollow.exe` | 208,375,280 bytes |
| EXE sha256 | `dbd5e68dfba97d24e364b04c0510a66bcb724d1cd7e7511fe7c636a3e112aa84` |
| `sha256sum -c SHA256SUMS` | **7 of 7 OK** (EXE, `BUILD.txt`, `ASSET_CREDITS.md`, three licences, `STAMP.md`) |
| Headless boot | exit **0**, `ok=true checks=35 failures=0`, engine reads `version=godot-alpha.11.45` |
| Windowed boot | exit **0**, `ok=true checks=36 failures=0`, four stills written |
| Ally zip | `godot/build/StarlightHollow-ally-11.45.zip`, 132,286,000 bytes |
| Zip sha256 | `9ba3bf8cf544e3256f7647ce822e4e53a30bc4728c9f2903d0eec497a8dd80b6` |
| Zip entries | 8, all flat |
| `sha256sum -c` inside the unzipped copy | **7 of 7 OK** |

## 4. Stills (`docs/qa/178-build/`)

Probe `godot/tools/qa/qa_178_stills.gd`, **13 checks, 0 failures**.

| File | Bytes | What it shows |
| --- | --- | --- |
| `178-01-black-cover-caption.png` | 55,137 | black cover, one star, the first line's caption |
| `178-02-first-control.png` | 1,161,540 | the first frame the child controls |
| `178-03-lantern-dark.png` | 1,139,919 | the Meadow lantern before the zap, no pool |
| `178-04-lantern-pool-settled.png` | 1,144,171 | the same stand, pool settled, "One lantern back. The Grove way is open now." |
| `178-05-meadow-lit.png` | 1,188,784 | the lit Meadow from 7 m back |
| `178-06-grove-dark.png` | 1,115,599 | the Grove, swapped to with `_load_island`, its lantern still dark |

I looked at 04 and 06. In 04 the bulb and its brass ring are bright cream, the
ground in front of the child is a warm pale patch that steps once to the grass,
and the relight line is on screen. In 06 the Grove's lantern is a dull bead on a
brown post with no pool and no glow. The 06 framing came out wide (the camera
stand I set did not hold through the island swap), so the dark lantern is small
in frame; it is evidence of the state, not a good picture of it.

## 5. What 11.45 has that 11.44 does not

- Moss speaks in her own voice (`am_fenrir`), separate from the narrator.
- Moss's 12 clips are re-levelled to -16 LUFS (band -17..-15, ceiling -2.0
  dBTP; measured -16.94 to -16.19 LUFS, highest peak -2.14 dBTP).
- A relit lantern spreads a warm pool of light on the ground over one second,
  then settles, with the lantern's glow swelling to 1.9 energy and 9 m for that
  second.
- The pool's two discs are pre-drawn, so the relight no longer stutters.
- Nothing else: no movement, jump, glide, pad or camera number changed, and the
  save format is the same.

## Still not proven

- The loaded control time (11.01–11.11 s) is over the 10-second target. It is
  measured, not fixed.
- Frame timing ran at Low quality on this machine's GPU, not on a ROG Ally.
  The Ally floor is a proxy here.
- Nobody listened to the new voice or played the build.
