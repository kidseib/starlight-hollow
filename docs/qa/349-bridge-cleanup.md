# 349 — Bridge cleanup: the four 348 audit findings closed

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD: `54f62d0` (348 audit record), tree clean, version `godot-alpha.11.67`.  
Commits: `9d75824` (art trim and duplicate post removal), `9b259f2` (far-gate
still stand and host load logging), `1d2b481` (arch wording and 347 perf
record), plus the record/checkpoint commit on top.  
No version bump, no export, no seal folder touched. Art, layout, dressing, QA
tools and record docs only.

## 1. The four findings

### 1.1 Near-bank double posts

**Finding (348 §8.6):** the old 334 entry lantern posts (along 7.05, across
±2.55, 2.72 m tall) still stood 0.1 m beside the 347 threshold posts (along
6.95, across ±2.45, 3.30 m tall), so the near-bank still showed two pairs of
tall lit posts.

**Done:** removed the four old 334 tall entry-post pieces per side (timber
post, stone base, warm orb, wood cap) and their hanging strip from
`_bridge_read` in `godot/world/meadow_world.gd`. The old 334 low shoulder
posts and rope stay (0.82 m tall, no collider). The 347 threshold pair stays at
across ±2.45 m with its 2.15 m walk corridor and no collider; no collider was
added and the corridor was not narrowed. `QA347_BRIDGE_VIEWS` still reports 22
threshold pieces and 0 collision bodies under them; `bridge_arch` drops from 52
to 44 pieces. `qa_334_places` prints `bridge_arch=44`, chevrons 10.

**Still now shows:** one clear tall lit timber post with a warm orb on each side
of the path, the sagging rope with seven cloth flags between them, the stone
threshold slab across the ground, and the bridge and far gate inside the frame.
The bright pickup orb, the opening-quest vine leaves and the tan creature are
still in the foreground; they are gameplay objects and were not moved.
**The mouth reads as one pair**, not two.

### 1.2 The `347-far-gate` still stand

**Finding (348 §8.5):** the stand sat at the far ramp foot, under the banner,
so the frame showed the banner underside and not the gate crest.

**Done:** in `godot/tools/qa/qa_347_bridge_views.gd` the far-gate stand moved
from `BRIDGE - along * (RAMP_OUT + 0.05)` to `BRIDGE - along * (DECK_HALF + 0.4
+ 2.6 + 6.5)` — 6.5 m beyond the gate line on the far bank — and now aims at
`world.arch_point()` (the probe's gate point, 0.4 m beyond the gate line) at
`ground + 5.6 m`, so the third-person camera looks back up at the gate. The header comment is updated. Only `347-far-gate` changed as a
stand; all five after stills were re-shot because the model trim and post
removal also changed the other frames.

**Still now shows:** the full gate from the far bank: two pale gate posts with
warm lamps, the stone beam, the amber banner with its cream band, the crest
mast with the amber and red flags and two long streamers, and the warm crest
orb with its halo ring above. The bridge deck is behind the gate and the child
stands on the far path in the foreground. The crest mast, flags and orb are
all in the frame.

### 1.3 Wording: the arch ring

**Finding (348 §8.2):** `godot/ASSET_CREDITS.md` and `docs/licence-audit.md`
both said “dark arch ring”. The builder keeps the original medium
`BridgeStone` voussoirs and only the keystone became light `BridgeStoneLight`.

**Done:** `godot/ASSET_CREDITS.md` now says “the existing medium-stone arch
ring with a light keystone”; `docs/licence-audit.md` says “dark soffit, light
keystone over the existing stone arch ring”. The builder comment was also
corrected. Rows and covered parts stay; the only other credit edits are the
rebuilt GLB hash, size and triangle count from item 4 below.

### 1.4 The perf claim and the primitive trim

**Finding (348 §6, §8.1):** the untrimmed 347 tree cost about 2–3 fps (3–5%)
at both bridge stands in the audit's matched re-run, with +5,240 primitives
and unchanged draw calls; the 347 record's “no measurable frame cost” was
false.

**Trim:** the authored bridge's box bevel modifier was two segments in
`tools/blender/build_pond_bridge.py`; 349 sets the default to one segment.
Every piece stays (open balustrade with seven eight-sided balusters a side,
end posts, thresholds, dark soffit, existing arch ring with light keystone,
both-face medallions, four corner lantern posts with brackets); only the bevel
tessellation is cheaper. The GLB is rebuilt from that builder:

| | Untrimmed 347 | 349 trimmed |
| --- | ---: | ---: |
| Triangles | 12,568 | **7,704** (−4,864) |
| Surfaces | 7 | **7** |
| Bytes | 774,376 | **453,340** |
| GLB SHA-256 | `bf61d35e…` | `d98c522b1b14438c4cf36939647f71c1569db4057a15a2527bf0c0848588abca` |
| Builder SHA-256 | `2ef2cf84…` | `258f4e4bb3cc71b938e481e8a1952352f7bf41bb527a121f2e55254b67bad4f8` |

The builder also reproduced the 347 in-frame triangle count (12,568) before
the trim. The trim did not need to drop the both-face medallions or the
baluster count: the bevel change alone removes 4,864 triangles, more than the
12,568 → 9,056 pre-347 delta. In-frame primitives are now **below** the
pre-347 tree at both stands: near **753,731** against 754,459 (−728), mid
**603,307** against 604,107 (−800). Draw calls stay **308 / 155**. No fog or
exposure ceiling was changed. Credits carry the rebuilt hash, size and count.

**Matched re-measure (host load in the log):** the probe now records host CPU
load and static memory before and after each stand's 180-frame sample, in the
log itself. `qa_base.gd` adds `host_cpu_percent()` (Windows processor counter
through PowerShell, Linux `/proc/loadavg` fallback) and `host_load_text()`;
`qa_347_bridge_perf.gd` prints `QA347_HOST run=start …` and
`QA347_HOST stand=<name> before=[…] after=[…]`.

Protocol: Low preset, 1920×1080 window / 1152×648 viewport, vsync off, warm
cache; before = extracted `ca2a155` copy with the same probe copied in, after =
clean 349 tree; interleaved order before-a, after-a, after-b, before-b,
after-c, before-c, before-d, after-d. Cache lines in every before log:
`cold=false imported_files=2098 user_shader_cache_files=269`; every after log:
`cold=false imported_files=16910 user_shader_cache_files=269` (the extracted
before copy has fewer imported files; shader cache count is equal). Host load
below is the before → after reading logged at each stand; the run-start load is
also in each log.

| Run | Tree | Host near before → after | Host mid before → after | Near fps | Mid fps | prims near / mid | over22 near / mid |
| --- | --- | --- | --- | ---: | ---: | --- | --- |
| before-a | `ca2a155` | 29% → 18% | 18% → 19% | 59.4 | 61.0 | 754,459 / 604,107 | 2 / 2 |
| after-a | 349 | 12% → 13% | 23% → 21% | 56.0 | 56.9 | 753,731 / 603,307 | 2 / 2 |
| after-b | 349 | 16% → 22% | 15% → 19% | 53.5 | 58.1 | 753,731 / 603,307 | 8 / 2 |
| before-b | `ca2a155` | 20% → 16% | 13% → 17% | 54.2 | 56.1 | 754,459 / 604,107 | 2 / 2 |
| after-c | 349 | 14% → 21% | 31% → 21% | 60.5 | 61.0 | 753,731 / 603,307 | 2 / 2 |
| before-c | `ca2a155` | 21% → 15% | 21% → 17% | 55.8 | 59.4 | 754,459 / 604,107 | 2 / 2 |
| before-d | `ca2a155` | 29% → 14% | 11% → 23% | 53.4 | 59.6 | 754,459 / 604,107 | 7 / 2 |
| after-d | 349 | 29% → 19% | 12% → 20% | 56.2 | 58.2 | 753,731 / 603,307 | 2 / 2 |

- **Means:** before **55.7** near / **59.0** mid fps; after **56.6** near /
  **58.6** mid fps. Change after − before: **+0.9 fps near, −0.5 fps mid**,
  inside the 53.4–61.0 fps run-to-run spread and stand host-load readings of
  11–31% over the sequence (one run-start sample, before-b, logged 40%; 350
  audit note).
- Compared with the audit's untrimmed after mean (54.65 near / 53.5 mid), the
  trimmed tree is higher on both stands, but host conditions differed, so that
  is context, not a controlled pair.
- **The 45 fps floor is met** in every run at both stands (worst mean 53.4 fps,
  worst mean frame time 18.72 ms). `over22` was 2 except after-b near (8) and
  before-d near (7).
- **Did the trim recover the frames?** It removed the primitive increase
  (primitives are now 728 / 800 below the pre-347 tree) and no 3–5% mean cost is
  visible in these eight runs. I cannot prove a zero frame cost from them; the
  honest statement is that before and after are equal inside run-to-run noise,
  with the trim clearly cheaper in primitives and unchanged in draws.

## 2. Stills opened

All five after stills are 1280×720 in `godot/build/qa/349-views/` (HUD hidden;
four from the child's own third-person camera, `347-side` from a free camera
2.2 m above the near-bank ground). The packed `170-09` is 1920×1050 in
`godot/build/qa/349-packed/`, shot through `qa_346_packed.gd`. Every still was
opened from a downscaled JPEG copy; the originals are 1280×720 / 1920×1050.

| Still | File | What it actually shows |
| --- | --- | --- |
| `347-near-bank` | `godot/build/qa/349-views/347-near-bank.png` | The child on path 4 before the bridge. One tall timber post with a warm orb each side of the way (one clear pair), a sagging rope with seven red/cream/amber flags across the path, a pale stone slab on the ground, the open-railed deck and the far gate behind. Foreground still has a bright pickup orb, big vine leaves and two tan/green creatures. |
| `347-mid-span` | `godot/build/qa/349-views/347-mid-span.png` | Standing on the crown facing the far gate: open balustrade with dark curb, pale rail and balusters, cyan pond water through both sides, red deck chevron, two black hanging lanterns on the inner handrail, far gate posts with lamps, amber banner with cream band, crest flags and streamers above the banner. The top of the crest sits at the top edge of this 1280 frame; the crest orb is fully visible in the packed `170-09` and far-gate stills. |
| `347-looking-back` | `godot/build/qa/349-views/347-looking-back.png` | From the crown looking to the near bank: open rails with water both sides, red chevrons on the deck, the near-bank path and busy market stalls, canopy and trees beyond, tan creature at left. The near bank reads as a place to come from. |
| `347-far-gate` | `godot/build/qa/349-views/347-far-gate.png` | From 6.5 m beyond the gate looking back: the full gate with two pale lamp posts, stone beam, amber banner with cream band, crest mast, two flags, two long streamers, and the warm orb with halo ring at the top; bridge deck behind the child in the foreground. This stand is fixed. |
| `347-side` | `godot/build/qa/349-views/347-side.png` | Free camera 2.2 m above near-bank ground: the stone bridge from outside over cyan water, open balustrade, four corner lantern posts with lamps, timber handrail, deck and ramps, far gate banner and crest flags/orb/halo and amber lantern tower behind. The arch ring and keystone are still hidden by the deck from this height. |
| `170-09-bridge-lantern-lit` | `godot/build/qa/349-packed/170-09-bridge-lantern-lit.png` | Packed 170 framing, child on the deck facing the far gate: open rails with water visible on the left side (the right rail is beside vine leaves; 350 audit note), red chevron, gate posts with lamps, banner, crest flags/streamers and crest orb at the top, vines/leaf canopy still covering the lower gate and right side. No duplicate mouth posts in this view. |

## 3. Checks and suite totals

- `qa_347_bridge_views.gd`: **21 checks, 0 failures**; threshold 22 pieces,
  `bridge_arch=44`, crest above 7.15 m, beam above 4.20 m, deck collider
  unchanged, all five 1280×720 stills written.
- `qa_347_bridge_perf.gd`: **4 checks, 0 failures** (two stands, 180 frames
  each; host load now logged).
- `qa_337_bridge.gd`: **14 checks, 0 failures**; visible 1, hidden 0, surfaces
  7, extents along 13.12 m, across 4.76 m, height 6.09 m; deck collider
  unchanged.
- `qa_334_places.gd`: **10 checks, 0 failures**; `bridge_arch=44`, chevrons
  10, `PondBridgeRead` present.
- `qa_bridge_capture.gd`: **6 checks, 0 failures**; visible 1, hidden 0,
  surfaces 7.
- `qa_bridge_cross.gd`: **8 checks, 0 failures**; `CROSS along_start=7.0
  along_end=-6.0 frames_on=76 y_min=-1.61 y_max=-1.26 lateral=0.03 step=0.10
  cam_jump=0.04 fell=false`. The walk is proven by that output.
- `qa_340_crouch.gd`: **94 checks, 0 failures**.
- `qa_346_packed.gd`: **2 checks, 0 failures** (38 inner 170 checks, 9 stills).
- Full suite (`tools/qa/run_suite.sh`, fresh `build/qa/349-suite` on the clean
  committed tree `1d2b481`, 2026-12-16 02:24:07 UTC): **entries=75,
  pass-lines=3459, fail-lines=0, exit=0, verdict=SUITE PASSED**; `art_style`
  44/0, `game_feel` 43/0, `bridge_cross` 8/0, `reachability` 128 PASS / 0 FAIL
  with `REACH327_SUMMARY taken=126/126 failures=0`, `version_stamp` 9/0.
  Recounted from the 75 logs: 75 logs, 3,459 `^PASS`, 0 `^FAIL`. The separate
  `qa_340_crouch.gd` run in `build/qa/349-crouch` is 94/0.

## 4. What could not prove

- A child's (or any human's) read of the bridge. Every still judgement above
  is an adult looking at opened images; there is no child playtest.
- A zero frame cost. Eight matched runs have equal means inside run-to-run
  noise (+0.9 fps near, −0.5 fps mid) on a host whose stand readings moved
  11–31% (before-b run-start logged 40%; 350 audit note); only two stands were
  sampled and no profiler split was taken.
- That the bridge reads as a high drop: the deck is still about 0.36 m above
  the pond and the deck, collider and ramps were not changed.
- That the story vines and the bright pickup orb no longer crowd the gate and
  near bank. They are existing gameplay objects and were not moved; the far
  gate bottom is still partly behind leaves and the pickup orb is still in
  the near-bank foreground.
- That the arch ring and light keystone look right: they are hidden by the
  deck in every bank-height still (the model keeps the original medium-stone
  ring with the light keystone; only the wording and hashes were fixed).
- That a rebuilt GLB matches the builder byte-for-byte on another machine:
  the builder reproduced the old 12,568-triangle count and the new build ran
  twice with the same result here, but no second host ran Blender.
- That the packed build behaves the same as the live scene: no export or seal
  was made; `170-09` was shot by `qa_346_packed.gd` in the live 1920×1050
  window, not from a sealed EXE.
- No controller, touch, audio-listening, cold-cache or Ally hardware test;
  none of those paths changed. No per-frame allocation profile was taken
  (the diff adds no `_process`, light, shader, fog or exposure change).
- Legal review: the credit/licence changes are document and hash checks, not
  legal advice.
