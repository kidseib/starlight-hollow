# 350 — Independent audit of 349 (the bridge cleanup)

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD: `f00617f` (expected `HEAD = origin = f00617f`, tree clean, version
`godot-alpha.11.67`; no export, no seal folder touched).  
Audit only: no game, art, builder or test change. Record-doc factual
corrections only, plus this audit record.

## 1. State and scope

- `git status --porcelain` is empty. `git rev-parse HEAD` and
  `origin/godot-development` both give
  `f00617fe18997e6e08ac0ba3aeb5d88433164160`. `godot/VERSION` and
  `godot/project.godot` both say `godot-alpha.11.67`; neither changed in
  `54f62d0..f00617f`.
- 349 commits on top of `54f62d0`: `9d75824` (GLB trim + duplicate post
  removal), `9b259f2` (far-gate stand + host load logging), `1d2b481` (arch
  wording + 347 perf record), `f00617f` (349 record + checkpoint). The last
  commit is four record docs only (`git diff --stat 1d2b481..f00617f`:
  CHANGELOG 1, HANDOFF 2, MISSION_STATE 4, 349 record 213 insertions).
- `git diff --stat 54f62d0..f00617f`: 13 files, 352 insertions, 66 deletions —
  `CHANGELOG.md`, `HANDOFF.md`, `MISSION_STATE.md`, `docs/licence-audit.md`,
  `docs/qa/347-bridge.md`, `docs/qa/349-bridge-cleanup.md`,
  `godot/ASSET_CREDITS.md`, `godot/assets/models/meadow-pond-bridge.glb`,
  `godot/tools/qa/qa_347_bridge_perf.gd`, `godot/tools/qa/qa_347_bridge_views.gd`,
  `godot/tools/qa/qa_base.gd`, `godot/world/meadow_world.gd`,
  `tools/blender/build_pond_bridge.py`.
- Code diff is narrow: `meadow_world.gd` removes only the 334 tall entry-post
  block in `_bridge_read` (+4/−18); `build_pond_bridge.py` changes `bevel`
  default `segments=2` → `1` and the arch comment (+4/−3); `qa_base.gd` only
  adds `host_cpu_percent()` and `host_load_text()` (+34/−0); the views probe
  changes only the far-gate stand and its header comment (+8/−5) with no check
  changed; the perf probe adds only `QA347_HOST` prints (+6/−1). No take rule,
  reach, crouch, save, story line, input, portal rule or movement number is in
  the diff. No test bar or threshold moved.
- No export, no seal: `godot/build/windows-11.67-final` has mtimes of
  15 Dec 14:26–14:36 local and `godot/build/StarlightHollow-ally-11.67.zip` is
  15 Dec 14:37, before the 349 GLB rebuild at 17:45:51 and the stills at 17:46.
  Nothing new appeared at the top of `godot/build` or `build/` except QA folders.

## 2. Commands and real totals from this audit

- Full suite on the clean committed tree (`f00617f`):
  `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/350-suite`
  → `suite-summary.txt`: `suite run 2026-12-16 02:48:23 UTC`,
  `commit=f00617fe18997e6e08ac0ba3aeb5d88433164160`, `tree=clean`, `entries=75`,
  `pass-lines=3459`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`.
  Recounted from the 75 logs: 75 logs, 3,459 `^PASS`, 0 `^FAIL`.
  `art_style` 44/0, `game_feel` 43/0, `bridge_cross` 8/0, `reachability`
  128 PASS / 0 FAIL with `REACH327_SUMMARY taken=126/126 failures=0`,
  `version_stamp` 9/0. `bridge_cross` line: `CROSS along_start=7.0
  along_end=-6.0 frames_on=76 y_min=-1.61 y_max=-1.26 lateral=0.03 step=0.10
  cam_jump=0.04 fell=false`.
- My audit probe (`godot/build/qa/350-probe/audit350_probe.gd`, gitignored, not
  committed): `qa.ps1 -Scenario build/qa/350-probe/audit350_probe.gd -Out
  build/qa/350-probe` → **30 PASS, 0 FAIL, exit 0**. (The first run of my probe
  failed one check because I had expected 69 meshes; the scene has 76 mesh
  instances = 84 before minus the 8 removed posts. I fixed my check, not the
  game.)
- GLB check: `.toolchain/node/.../node.exe` JSON parse of the GLB chunk plus
  `sha256sum` and `stat`.
- Independent matched perf: one `before-a, after-a, after-b, before-b` sequence
  of `qa_347_bridge_perf.gd` at Low / 1920×1080 / warm cache, before = the
  `ca2a155` extracted copy in temp with the current probe copied in, after =
  this tree; logs in `C:/Users/error/AppData/Local/Temp/350/perf/`.

## 3. Claim verdicts

| # | Claim | Verdict | Evidence |
| --- | --- | --- | --- |
| 1 | Double posts gone; one tall lit post each side at ±2.45 m; corridor 2.15 m; no collider added or removed; nothing in or beside the corridor | **Proven** (one corridor nuance) | `meadow_world.gd` diff removes the old 334 entry post block (post, base, orb, cap and hanging strip per side); no `entry_post`, `2.72 m` or `7.05` post remains anywhere in `godot/`. Probe: `BridgeThreshold347` has 22 mesh-only pieces — per side a base, a 3.30 m post, an orb and a cap at along 6.95 / across ±2.45 (base radius 0.18 → inner edge 2.27 m > 2.15 m), plus slab, 6 rope segments, 7 flags; `AUDIT350_THRESHOLD_COLLIDERS 0`. `bridge_arch` = 44 pieces. All mouth pieces in `bridge_arch` are the pre-existing 334 low shoulder posts (0.82 m high at along 6.75/8.45, across ±1.98) and their rope segments — no second tall post. `PondBridgeRead` collider count 0; the only body in a 5–10 m / ±3 m box are pre-existing dressing: an inert `StaticBody3D` (layer 0, mask 0) at along 7.20 across 0.06 and a layer-2 pickup at along 8.00 across −0.67. Nuance: the low 334 shoulder posts at ±1.98 m sit 0.17 m inside the 2.15 m clearance band and the 4.60 × 0.55 × 0.08 m slab lies across the path; both are visual only, are unchanged by 349, and the approach walk from the still stand at 9.0 m to the far side passes cleanly (see claim 7). |
| 2 | Far-gate still moved 6.5 m beyond the gate; shows both lamp posts, beam, banner, crest mast, both flags, streamers, orb with halo; all five stills and packed `170-09` re-shot and opened; no still claim contradicted | **Proven** (one packed-still wording error corrected) | Code: `gate_stand = BRIDGE - along * (DECK_HALF + 0.4 + 2.6 + 6.5)` = 6.5 m beyond the gate line; aim point is `world.arch_point()` (the 0.4 m-beyond-gate-line probe point) at `ground + 5.6 m`. Log: `BRIDGE347_STILL 347-far-gate child=(-22.0, -1.0, -3.0) cam=(-25.0, 0.0, -6.0) look=(-18.0, 4.0, 2.0)`. Stills are dated 17:46:28–17:46:35, after the GLB at 17:45:51; packed `170-09` is 17:48:06. I opened all five 1280×720 stills and packed `170-09` (plus zooms); see §4. One wording error in the 349 record's packed row ("water on both sides"): in `170-09` water is visible on the left side only, the right rail is beside vine leaves — corrected in `docs/qa/349-bridge-cleanup.md:159`. Mid-span and looking-back do show water on both sides; the side still hides the arch ring/keystone under the deck as claimed. |
| 3 | Credits and licence wording say "existing medium-stone arch ring with a light keystone"; builder comment corrected; hashes and counts updated | **Proven** | `godot/ASSET_CREDITS.md:372-377` says "the existing medium-stone arch ring with a light keystone" and "Piece 349 trimmed the box bevel modifier from two segments to one … 12,568 → 7,704 triangles, 774,376 → 453,340 bytes; same seven surfaces". `docs/licence-audit.md:87` says "dark soffit, light keystone over the existing stone arch ring". `tools/blender/build_pond_bridge.py:221-223` comment corrected; line 218 keeps `Voussoir…, stone` and line 220 keeps `Keystone … stone_light`. No "dark arch" text remains except the 349 record quoting the old error. |
| 4 | Trim: bevel one segment; GLB 7,704 triangles, 453,340 bytes, 7 surfaces; hashes and numbers in the licence rows | **Proven** (hash verified) | `build_pond_bridge.py:73` `def bevel(obj, width=0.035, segments=1)`; only other builder change is the comment. File: **453,340 bytes**, mtime 2026-12-15 17:45:51, SHA-256 `d98c522b1b14438c4cf36939647f71c1569db4057a15a2527bf0c0848588abca`; builder SHA-256 `258f4e4bb3cc71b938e481e8a1952352f7bf41bb527a121f2e55254b67bad4f8`. GLB JSON parse: 1 mesh, 7 primitives, 7 materials (`BridgeStoneLight`, `BridgeStoneDark`, `BridgeStone`, `BridgeCopper`, `BridgeGlow`, `BridgeTimber`, `BridgeMoss`), **7,704 triangles** (sum of index accessors / 3). Both hashes and all three numbers match `godot/ASSET_CREDITS.md:366-373`; `docs/licence-audit.md:87` carries no hash or count column, only the covered-parts wording, which is right. `349-blender-build.log` prints `TRIANGLES 7704`, `SURFACES 7`, `WROTE … 453340` at 17:45:51; `349-import.log` reimports `meadow-pond-bridge.glb` at 17:45:59. The rebuilt model is live in the QA logs: `PondBridgeRead 69 meshes -> 7 draw(s)` (was 51 in the pre-347 copy) and all three 337 stills read exactly 5,968 primitives lower than the 347 logs (789,426→783,458; 741,685→735,717; 604,631→598,663). I did not run Blender; see §8. |
| 5 | Perf: prims 728 / 800 below pre-347, draws 308 / 155; eight matched interleaved runs, before 55.7 near / 59.0 mid, after 56.6 / 58.6; host load 11–31%; worst mean 53.4 fps; false "no measurable frame cost" line replaced | **Proven** (record arithmetic and honesty confirmed; host range is stand readings only; see §6 and the independent re-run) | Raw logs `349-before-a/b/c/d`, `349-after-a/b/c/d`: every table row in `docs/qa/349-bridge-cleanup.md` matches the log lines exactly (fps, host before→after, prims, draws, over22). Log mtimes confirm the stated order before-a 17:52:36, after-a 17:53:16, after-b 17:53:56, before-b 17:54:32, after-c 17:55:30, before-c 17:56:04, before-d 17:56:40, after-d 17:57:20. Means recomputed: before 55.70 near / 59.03 mid, after 56.55 near / 58.55 mid; worst mean 53.4 fps, worst mean frame time 18.72 ms. Prims 753,731 near / 603,307 mid against pre-347 754,459 / 604,107 (−728 / −800); draws 308 / 155; `over22` 2 everywhere except after-b near (8) and before-d near (7). Cache lines all `cold=false`, shader cache 269 both, imported 2,098 before / 16,910 after. Defect in wording: one `QA347_HOST run=start` sample (before-b) logs **40%**, so the far range of logged host samples is 11–40%, not 11–31% — corrected in the 347/349 records. `docs/qa/347-bridge.md:179-181` now names the old "no measurable frame cost" as unsupported and replaced; it survives only as the quoted error. |
| 6 | Suite 75 / 3,459 / 0 / exit 0 / SUITE PASSED on clean `1d2b481`, sub-scripts as listed, bridge QA logs | **Proven** | `349-suite/suite-summary.txt`: 02:24:07 UTC, `commit=1d2b481344…`, `tree=clean`, 75 / 3,459 / 0 / exit 0 / SUITE PASSED; recount 75 logs, 3,459 PASS, 0 FAIL; `art_style` 44/0, `game_feel` 43/0, `bridge_cross` 8/0, `reachability` 128/0 (`taken=126/126 failures=0`), `version_stamp` 9/0. Separate 349 logs: views 21/0, perf 4/0 each, `qa_337` 14/0, `qa_334` 10/0, `qa_bridge_capture` 6/0, `qa_340_crouch` 94/0, `qa_346_packed` 2/0 with 38 inner checks. My own rerun on clean `f00617f` gives the same 75 / 3,459 / 0 / exit 0 / SUITE PASSED (§2). |
| 7 | The walk: +7.0 → −6.0, 76 frames, lateral 0.03, step 0.10, cam jump 0.04, `fell=false`; deck and ramps same as after 347; no fall, stick or ride | **Proven** | Both the 349 suite log and my 350 suite log carry the exact `CROSS` line. My probe on the rebuilt GLB (30/0): approach 9.0 → −6.11 m (74 deck frames, lateral 0.03, step 0.04, stuck 0, fell false); straight 7.0 → −6.07 (75 frames, lateral 0.03, step 0.05, stuck 0); reverse −6.0 → +6.04 (75, 0.03, 0.06, 0); off-centre −1.25 → −6.07 and +1.25 → −6.07 (75 each, 0.03, 0.05, 0); tall-post line at 2.45 m 7.60 → 6.19; low rope lines at ±1.98 m 8.81 → 6.20 / 6.11; none fell or stuck. Deck collider `box(8.2, 0.18, 3.36)` at `(0, 0, 0)` plus two ramps `box(2.45, 0.2, 3.3)` at `(±5.3, −0.18, 0)` with `rot.z ±0.184543` — identical to the 348 probe log; `PondBridgeRead` and `BridgeThreshold347` both carry 0 colliders. Slab ground −1.36, visual top −1.28, no collider (walk step stays 0.04–0.05 m over it). No moving deck, so nothing can be ridden; y stays on the deck curve (y_min −1.63, y_max −1.26 on the crossing walks). |
| 8 | Scope: only art, dressing, builder, QA tools and record docs changed; take rules, reach, crouch, saves, story lines, input, portal rules and movement numbers untouched | **Proven** | See §1: 13 files, the only gameplay file is `meadow_world.gd` and its diff is the single `_bridge_read` entry-post deletion; builder is the bevel default + comment; QA diffs are additive/move-one-stand only; the rest are records. `VERSION`/`project.godot` unchanged; no export or seal timestamps moved. |

## 4. Stills opened (my own look)

I opened the five 1280×720 PNGs in `godot/build/qa/349-views/` and the
1920×1050 `godot/build/qa/349-packed/170-09-bridge-lantern-lit.png` through
downscaled JPEG copies, plus 2× crops of the near-bank mouth, flags, far gate,
mid-span top, side underside and packed top/right.

- **`347-near-bank`**: child on path 4, one tall timber post with a warm orb on
  each side of the way (one clear pair, no second tall pair), a sagging rope
  carrying **seven** flags (red, cream, amber, red, cream, amber, red) between
  them, the pale threshold slab across the path at the deck foot, the
  open-railed deck and the far gate (banner, lamps, crest flags, lantern
  tower) behind. The pre-existing low 334 shoulder post and rope show on the
  right shoulder (0.82 m, short). Foreground still has the bright pickup orb,
  big vine leaves, the flower pot and the two tan/green creatures. The 349
  record's read is supported.
- **`347-mid-span`**: open balustrade with dark curb, pale rail and balusters,
  cyan water visible on **both** sides through and beyond the rails, red deck
  chevron, two dark hanging lanterns on the inner rail, far gate posts with
  warm lamps, amber banner with cream band, crest flags and streamers above the
  banner. The flags are cut at the top edge and the crest orb is above the
  1280 frame in this still; the record says exactly that (orb fully visible in
  far-gate and packed). Supported.
- **`347-looking-back`**: open rails with cyan water on both sides, red
  chevrons, the near-bank path and a busy market (stalls, canopy, trees,
  balloons/lanterns and a tan creature) beyond; the near bank reads as the
  place to come from. Supported.
- **`347-far-gate`**: from the far bank looking back: both pale gate posts with
  warm lamps, pale stone beam, amber banner with cream band, crest mast with
  crossbar, both flags (red and amber), two streamers below them, and the warm
  crest orb inside its halo ring at the top, the child on the far path and the
  deck behind. The gate is fully framed; the stand now does its job. Supported.
- **`347-side`**: free camera 2.2 m above near-bank ground: the stone bridge
  from outside over cyan water with the open balustrade, four corner lantern
  posts with lamps, timber handrail, deck and ramps, ramps/thresholds at the
  ends, the far gate banner with crest orb+halo and flags, the amber lantern
  tower behind. The arch ring and keystone are **not** visible from this
  height — the deck and balustrade hide them. Supported.
- **packed `170-09`**: child on the deck facing the far gate: open rails with
  cyan water visible on the **left** side (the right rail is beside big vine
  leaves — not water on both sides as the 349 packed row said; corrected),
  red chevron, gate posts with lamps, amber banner with cream band, crest
  mast, flags (partly cut at the top edge), streamers, and the crest orb with
  halo at the top; vines cover the lower gate and right side. No duplicate
  mouth posts in this view. The rest was supported.

## 5. GLB, builder and licence rows

| Item | Value | Check |
| --- | --- | --- |
| File | `godot/assets/models/meadow-pond-bridge.glb` | 453,340 bytes; mtime 2026-12-15 17:45:51 |
| SHA-256 | `d98c522b1b14438c4cf36939647f71c1569db4057a15a2527bf0c0848588abca` | matches `godot/ASSET_CREDITS.md:368`; `ASSET_CREDITS.md:367` says 7,704 triangles, 453,340 bytes, 7 joined surfaces |
| Builder | `tools/blender/build_pond_bridge.py` | SHA-256 `258f4e4bb3cc71b938e481e8a1952352f7bf41bb527a121f2e55254b67bad4f8`, matches `ASSET_CREDITS.md:370` |
| Model contents | 1 mesh, 7 primitives, 7 materials, 7,704 triangles | parsed from the GLB JSON chunk in node; materials `BridgeStoneLight`, `BridgeStoneDark`, `BridgeStone`, `BridgeCopper`, `BridgeGlow`, `BridgeTimber`, `BridgeMoss` |
| Build log | `godot/build/qa/349-blender-build.log` | `TRIANGLES 7704`, `SURFACES 7`, `WROTE … 453340`, 17:45:51 |
| Import log | `godot/build/qa/349-import.log` | `reimport | meadow-pond-bridge.glb`, 17:45:59 |
| Credits | `godot/ASSET_CREDITS.md:366-379` | hash, size, triangle count, piece 349 note, covered parts with "existing medium-stone arch ring with a light keystone" — all correct |
| Licence row | `docs/licence-audit.md:87` | "dark soffit, light keystone over the existing stone arch ring"; the table has no hash or count column, and the covered parts are right |
| Builder source | `tools/blender/build_pond_bridge.py:73,218,220,221-223` | `segments=1`; voussoirs `stone`; keystone `stone_light`; comment corrected |

No stale hash or count from 347 remains outside the historical 347/348/349
records that describe the old build on purpose. The rebuilt GLB is what the
rails render: `PondBridgeRead 69 meshes -> 7 draw(s)` in the 349 logs (77 before
the post removal), 7 surfaces everywhere, and the 337/347 view stills drop by
exactly 5,968 primitives against the 347 logs.

## 6. Perf verdict

- **The 349 record's numbers are honestly reported.** Every table value matches
  the raw log; the arithmetic is right (before mean 55.7 / 59.0, after 56.6 /
  58.6 fps); the run order matches the log timestamps; the cache lines are
  disclosed with the differing imported-file count; the record itself refuses
  to claim zero cost and says "equal inside run-to-run noise, above the 45 fps
  floor". Prims are genuinely 728 / 800 below the pre-347 tree and draws are
  unchanged; the trim removed the +5,240 primitives that the 348 audit flagged.
- **One wording error:** "host load 11–31%" is the range of the stand
  before→after readings; the `before-b` run-start line logs 40%. Corrected in
  `docs/qa/347-bridge.md` and `docs/qa/349-bridge-cleanup.md`; HANDOFF.md line
  1 and MISSION_STATE.md line 1 still say "host load 11–31%" (not edited; same
  stand-only reading).
- **My independent matched check** (`before-a, after-a, after-b, before-b`;
  Low / 1920×1080 / warm, probe with host logging copied into the `ca2a155`
  temp copy; shader cache 269 both, imported 2,098 / 16,946; host 12–24%):

| Run | Tree | Host near | Host mid | Near fps | Mid fps | prims near / mid | over22 near / mid |
| --- | --- | --- | --- | ---: | ---: | --- | --- |
| before-a | `ca2a155` | 14→16% | 20→19% | 63.8 | 63.6 | 754,459 / 604,107 | 2 / 2 |
| after-a | 349 | 19→16% | 18→17% | 59.0 | 59.8 | 753,731 / 603,307 | 2 / 2 |
| after-b | 349 | 20→12% | 15→23% | 57.7 | 59.8 | 753,731 / 603,307 | 2 / 2 |
| before-b | `ca2a155` | 18→13% | 13→18% | 58.0 | 58.8 | 754,459 / 604,107 | 2 / 2 |

  Means: before 60.9 near / 61.2 mid; after 58.4 near / 59.8 mid. The after
  mean is 2.5 fps lower near and 1.4 fps lower mid, but the spread is 57.7–63.8
  fps and the adjacent pair (before-b vs after-b) is 58.0→57.7 near and
  58.8→59.8 mid. This confirms the record's limited claim — before and after
  are equal inside run-to-run noise, and every mean (worst 57.7 fps) is above
  the 45 fps floor — and it does **not** show a cost below noise. It also does
  not support "zero cost": neither the 349 eight runs nor my four can prove
  that. Draws are 308 / 155 in every run; prims match the trimmed tree exactly.

## 7. Findings and notes

1. **Wording, corrected in the records:** 349's "aims at the gate line at
   ground + 5.6 m" — the aim point is `world.arch_point()`, 0.4 m beyond the
   gate line (`docs/qa/349-bridge-cleanup.md:45`); the stand itself is exactly
   6.5 m beyond the gate line. Corrected in the 349 record.
2. **Wording, corrected in the records:** packed `170-09` described as "water
   on both sides" — water shows on the left side only
   (`docs/qa/349-bridge-cleanup.md:159`). Corrected. Mid-span and looking-back
   do show water on both sides; the 347/349 read there is right.
3. **Wording, corrected in the records:** host load "11–31%" is the stand
   readings only; `before-b` run-start logs 40% (`docs/qa/349-bridge-cleanup.md:130,194`,
   `docs/qa/347-bridge.md:213`). `HANDOFF.md:1` and `MISSION_STATE.md:1` still
   say "host load 11–31%" — minor, leave or fix in the next record pass.
4. **Still open from 348 (not in 349's scope, not fixed):**
   - Stale comment `godot/world/meadow_world.gd:1529-1531` still says "only the
     two posts collide, at 2.20 m either side of the line". My probe lists the
     colliders near the bridge: `PondBridgeDeck` and its two ramps, pond rim
     cylinders, rocks and other props — no gate-post collider at 2.20 m.
   - `godot/world/qa_draw_groups.gd:79` still throws `SCRIPT ERROR: Invalid
     call. Nonexistent function 'surface_get_format' in base 'CylinderMesh'`
     through `_variant_key`: 12 lines in every windowed perf log, 349 before and
     after, and in my four runs too. It is not a 349 regression, but it still
     pollutes every perf log.
5. **Corridor note (not a defect):** the 334 low shoulder posts at across
   ±1.98 m (0.82 m high, along 6.75 and 8.45) sit 0.17 m inside the 2.15 m
   clearance band, and an inert `StaticBody3D` (layer 0, mask 0) sits at along
   7.20 across 0.06 under the pre-existing opening-quest dressing. Neither has
   a collider that stops the child; the approach walk from 9.0 m to the far
   side is clean. Do not claim "nothing sits inside the corridor" without this
   note; do not put a collider on them without re-running the walk.
6. **Visual limits unchanged and admitted by 349:** the bridge is still low over
   the pond (deck ~0.36 m above water); the story vines and the bright pickup
   orb still sit in front of the near mouth and lower gate; the arch ring and
   light keystone are not visible in any bank-height or side still, so their
   look is still unverified by eye.
7. **Not independently proven:** the 349 record's line "The builder also
   reproduced the 347 in-frame triangle count (12,568) before the trim"
   (`docs/qa/349-bridge-cleanup.md:91`). The 12,568 count is in
   `godot/build/qa/347-blender-build.log` (16:27:52); there is no separate
   pre-trim 349 build log. The current builder source (segments=1) and the
   349 build log match the shipped file.

## 8. What could not prove

- A child's or any adult's live read of the bridge. All still judgements are an
  adult looking at opened images; there is no child playtest.
- A byte-identical Blender rebuild from the builder on another host, or the
  builder's pre-trim 12,568 reproduction: I did not run Blender (it would
  overwrite the shipped GLB). I verified the GLB, the builder source, the build
  and import logs, and the hashes.
- Zero frame cost: not claimed, and not provable from 4 + 8 runs at two stands.
  My independent means lean slightly lower for the trimmed tree inside the run
  spread.
- The accuracy of the Windows `LoadPercentage` host samples (349's and mine);
  they are one-number readings taken outside the frame window.
- A sealed-build check: no export or seal was made in 349 or by me. Packed
  `170-09` is from `qa_346_packed.gd` in a live 1920×1050 window, not an EXE.
- The look of the arch ring and light keystone: hidden in every opened still.
- The 349 separate probe folders (`qa_347_bridge_views`, `qa_337`, `qa_334`,
  `qa_bridge_capture`, `qa_340_crouch`, `qa_346_packed`) were read from their
  logs, not re-run by me. I re-ran the full suite, my own walk/geometry probe,
  and the bridge perf probe (matched pair). No controller, touch, audio,
  cold-cache or Ally hardware test; none of those paths changed.
- Legal review: the licence check is a document and hash check, not legal
  advice.

## 9. Record changes and commit

- Added `docs/qa/350-audit.md` (this file).
- Corrected three wording points in `docs/qa/349-bridge-cleanup.md` (aim point,
  packed-still water wording, host-load range) and one in
  `docs/qa/347-bridge.md` (host-load range), each marked with a 350 audit note.
- No game, art, builder, probe, bar, version, export or seal file changed.
