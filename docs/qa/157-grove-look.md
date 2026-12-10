# 157 — the grove look pass

## The process check first

Top CPU on the machine before any measurement: Freebuff (8,990 s), Radeon Software
(8,761 s), msedgewebview2 (5,211 s), Freebuff (3,894 s), msedgewebview2 (3,830 s),
explorer (2,443 s), syncthing (1,385 s), GoogleDriveFS (1,028 s).

**None of them is ours.** No Godot process, no leftover editor, no stray probe, no
hung in-tree exe. The two Freebuff entries are the agent app that runs this chat,
not a game process, so nothing was killed. There was nothing stale to free.

## What made the grove read flat

From the landing spot, chase camera, aimed at the opening lamp:

1. **The path is one wide brown band with nothing on its edges.** It fills the
   lower half of the frame and its green/brown seam is a hard, unbroken line.
2. **The middle distance is bare grass.** Between the child and the arch there is
   nothing at eye level except the lamp glow, so the eye has no depth cue.
3. **The grass is one tone.** Every square metre of the field is the same green,
   so the ground reads as a sheet rather than as land.

## What I tried and what happened

| attempt | result |
|---|---|
| `scree` 0.22 and `runoff` 0.16 added to the grove palette (the same ground layers the falls uses) | 0.131 → 0.130: **no gain**, reverted |
| path-edge stones and standing stones built from `Rock_1.glb` (the pond rim kit) | 0.131 → 0.131 and **nothing appeared in the still**: the glb instances render nothing at this island's scales |
| the same layout built from box stones, pale and large | **0.166** — but they read as marshmallow blocks, too big and too pale |
| box stones toned down (0.40–0.58 m kerb, 0.95–1.27 m standing stones, stone colour mixed 42% toward trunk) | **0.136** — kept |

## What is in the zone now

`_add_grove_edges()`: one `MultiMeshInstance3D` of box stones, one draw call, no
collider.

- a kerb of small stones down both edges of the path from the landing spot to the
  lamp, at 3.3 m either side, so the brown band has a border the eye can follow;
- three standing stones in the grass beside the path at 6–11 m, to give the bare
  middle distance something at eye level.

The zone's own kit: the `edge` palette colour mixed toward `trunk`, and the box
forms the falls steps already use. No movement number, quality default, perf
ceiling, system or scene structure changed.

## Score

| | grove |
|---|---|
| before | 0.131 |
| after | **0.136** |

The gain is real but small (+0.005). The ranking in this session's runs puts the
grove **fourth of five** (peaks 0.113, falls 0.123, words 0.127, grove 0.136,
cove 0.143) — so in this build the grove is **not** the weakest zone; the peaks
is. The probe's own scores drift a few thousandths between runs (0.126–0.131 for
the same grove), which is larger than this gain.

**My honest read of the still:** the kerb gives the path edges and the standing
stones give the middle distance a few verticals, so the frame reads less like a
sheet. But the stones are crude boxes with visible gaps, some sit at angles that
read as floating, and the field is still one green tone. It is better, not good.

## Perf at Low, grove, 5,280 frames

`godot/tools/qa/qa_grove_perf.gd`: Low quality, 1920×1080, vsync off, from the
landing spot, turning slowly. The machine was loaded for these runs, so only
same-session pairs compare.

| run | mean fps | frames under 45 |
|---|---|---|
| with the grove edges | **42.4** | 4,116 |
| control: edges switched off, same session | 42.3 | 4,158 |

The grove runs slow on this machine today (42 fps at Low, 78% of frames under
45) and the control is the same, so **the grove edges cost nothing
measurable**. No ceiling was raised. The number is much lower than the falls'
50 fps in the same session, which is the machine and the zone's trees, not this
change. |

## Stills

`docs/qa/157-grove-look/`:

| file | SHA-256 |
|---|---|
| `grove-chase-before.png` (0.131, no kerb) | `0310130bf65737d3a88d6432e62262f250dffaf86ed89bd54fa7e66593fd8553` |
| `grove-chase-after.png` (0.136, kerb and standing stones) | `809ae3c2305bedee4fbbdac3b09d4befb62555d7f8ace68bbca6e64fef50e6c3` |
| `grove-kerb-close.png` (close on a kerb stone) | `cb1f33b974a245a616a1f344eb15fc93df61ce8eb3884642496d1db9fcf21061` |

## Checks

- Look probe: 7 checks, 0 failures.
- `qa_grove_close` (stills): 3 checks, 0 failures.
- Smoke `qa_third_person`: 46 checks, 0 failures.
- The full suite waits for the zip freeze to lift.

## Not proven

- The gain is smaller than the probe's own run-to-run drift.
- The stones are boxes, not stones; the falls' `Rock_1` kit renders nothing on
  this island, which is a separate defect worth a look.
- No human or child review, and no build: the zip and both build folders were
  left alone during the freeze.
