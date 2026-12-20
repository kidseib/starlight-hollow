# 497 — suite repair: five failing scripts

**Result: all five named scripts are green in focused runs after the fixes
(reachability 128/0, adventure 0 failures / 140 PASS, quest 0 failures / 78
PASS, quest_campaign 0 failures / 214 PASS, close_clean 15/0). The full suite
was NOT re-run after the fixes: the run takes about 34 minutes and the 70-minute
stop fell before it could finish. A sixth failure, `collision`, appeared on the
current tree from piece 493's scatter cut and is not fixed here; the suite is
still red on that one.**

Branch `godot-development`, start HEAD = origin `5999e1a` (tree clean). Code
commits: `101160c` (test aim helpers on the camera-centre ray, plus the Meadow
cache key fix) and `dab1d28` (the corrected aim solver on top of the other
chat's `765b744`, piece 496). Logs are in gitignored `godot/build/qa/497-base/`
(baseline suite), `godot/build/qa/497-focus/` (focused before/after logs) and
`godot/build/qa/497-base-console.log`.

## 1. Baseline reproduction

Full Windows suite on the current tree, started at 14:41 local on clean
`5999e1a`; the other chat's docs commit `883981c` (494 record) landed during
the run and its in-flight 496 files made the tree dirty by the end
(`godot/build/qa/497-base/suite-summary.txt`):

```
suite run 2026-12-20 23:16:18 UTC
commit=883981c20eb23d337c255fb870932077257aa320
tree=dirty
entries=98
pass-lines=4398
fail-lines=0
exit=1
verdict=SUITE FAILED: 6 script(s)
```

The six failed scripts and the expected loud-crash fixture:

| Script | Baseline failure |
|---|---|
| `reachability` | 128 checks, **21 failures**, 283 s; `REACH327_SUMMARY taken=106/126 failures=20` |
| `close_clean` | 15 checks, **1 failure**, 14 s; `CACHE227 stale zone=meadow differing=story` |
| `adventure` | **2 failures**: `Completed words-library`, `Opened the scenery for words-library` (138 PASS) |
| `quest` | **13 failures** from `The Leafwhisk frees the first letterling` onward (65 PASS) |
| `quest_campaign` | **aborted** on `SCRIPT ERROR: ... quest_campaign_smoke.gd:56 Invalid access to property or key 'item_nodes' on a base object of type 'Nil'` (31 PASS) |
| `collision` | **5 failures** (new on this tree, see §4) |
| `guard_fixture` | expected loud crash: exit 1, 2 failures (not a defect) |

## 2. What each failure was and what changed

### reachability (`tools/qa/qa_327_reach.gd`)

- **Cause:** piece 491 moved a third-person shot onto the chase camera's centre
  ray, but the probe still aimed the child's old head-look ray (`_aim_at`:
  child yaw and `look_pitch` from the head to the pickup). The camera boom sits
  behind, above and to the side, so at the probe's ~3.5 m stand the centre ray
  missed every elevated pickup; all 20 item failures carried the same note
  `could not aim at the elevated pickup from start 4` (20 of the 24 elevated
  pickups; 106 of 126 items were taken).
- **Fix:** new helper `_aim_shot_at(point)` in `tools/qa/qa_base.gd`. It solves
  the child yaw and `look_pitch` that put the point on the game's own
  third-person ray: it iterates the real chase boom offset
  (`CAM_SIDE 0.85`, `CAM_HEIGHT 1.8`, `CAM_DISTANCE 4.0`, orbit clamp `0.9`,
  head height `1.45 + landing_dip + pad_bob`, `AIM_REACH 16`) against the
  camera-to-target line, then sets `_chase_started = false` so the next physics
  tick aims from the settled camera, not from mid-ease. First person keeps the
  old eye ray. `qa_327_reach.gd` calls `_aim_shot_at` in its two elevated-pickup
  aim calls; the look-input path (`_turn_to`, `_pitch_to`) and the ledge find's
  glide aim are unchanged. No check, threshold or assertion was loosened: the
  probe still requires the same aimed zap, interaction/feedback gain, pop rise,
  hidden orb and puff refusal.
- **Before:** 128 checks, 21 failures, 283 s, taken 106/126.
  **After (focused, `497-focus/reachability.log`):** **128 checks, 0 failures,
  217 s**, `REACH327_SUMMARY taken=126/126 failures=0`. Every elevated pickup is
  reached by the real camera-centre aim; no pickup needed a world change.

### adventure (`tests/adventure_smoke.gd`)

- **Cause:** the test's `_aim()` also aimed the old head ray; `words-library`'s
  target at the side of the station missed under the camera-centre ray, so the
  lesson stayed unsolved and its stage scenery did not open.
- **Fix:** `_aim()` now uses the same camera-centre solver (first person keeps
  the eye ray). The checks (`Completed words-library`, `Opened the scenery for
  words-library`) are unchanged.
- **Before:** 2 failures, 138 PASS. **After (`497-focus/adventure.log`):**
  **0 failures, 140 PASS**.

### quest (`tests/quest_smoke.gd`)

- **Cause:** its private `_aim()` set `explorer.rotation.y` and
  `camera.rotation.x` only, never `look_pitch`; since 491 the chase camera
  rewrites its own rotation every frame, so the camera-centre ray stayed level
  and missed the letterling and later targets. The first failure cascaded into
  the other 12.
- **Fix:** `_aim()` now solves the camera-centre yaw and `look_pitch` (first
  person keeps the eye ray). All 13 checks are unchanged.
- **Before:** 13 failures, 65 PASS. **After (`497-focus/quest.log`):**
  **0 failures, 78 PASS**.

### quest_campaign (`tests/quest_campaign_smoke.gd`)

- **Cause:** the same stale aim helper. The returned Grove Seed zap after
  returning to the Meadow missed, so the Grove star and the Falls arch stayed
  locked; `_cross_arch("falls")` did not travel, the island was still the
  Meadow (whose `quest` is `Nil`), and line 56 aborted on
  `quest.item_nodes`. **The nil abort was not a game bug and not a stale
  fixture: it was a downstream crash of the stale aim helper in the test.**
- **Fix:** `_aim()` now uses the camera-centre solver. The checks are
  unchanged; the abort path is no longer reached.
- **Before:** aborted with SCRIPT ERROR at line 56, 31 PASS.
  **After (`497-focus/quest_campaign.log`):** **0 failures, 214 PASS, exit 0**.

### close_clean (`tools/qa/qa_234_close_clean.gd`)

- **Cause (a real game bug from piece 495):** `_tick_first_guide()` writes
  `progress.story["first-guide-intro"] = true` while the Meadow is live, to show
  the controls hint once per save. The zone cache fingerprint keeps every story
  key except the arrival key, so the first return to the Meadow saw the cached
  zone as stale and rebuilt it (`CACHE227 stale zone=meadow differing=story`,
  field `story`, key `first-guide-intro` added). No island build reads that key;
  it only gates a HUD hint in `meadow.gd`.
- **Fix (small game fix, named):** `godot/world/meadow.gd`
  `_story_without_arrival()` now also erases `first-guide-intro` from the cache
  fingerprint copy, with a comment naming piece 495 and the HUD-only reason.
  This is the same rule as the arrival key: a key no zone build draws from must
  not free the cached zone. No test check changed.
- **Before:** 15 checks, 1 failure (`the return is the cached node, not a
  rebuild`; `meadow_same=false`), plus the runner's ERROR line.
  **After (`497-focus/close_clean.log`):** **15 checks, 0 failures**, exit 0,
  `meadow_same=true`, no CACHE227 stale line.

## 3. Checks kept and not weakened

- No check was deleted, skipped or made less strict; no threshold or tolerance
  was raised. Reachability still demands the real aimed zap and the same pop and
  reward evidence; adventure, quest and quest_campaign still run the same 140,
  78 and 214 checks; close_clean still demands the cached node identity and no
  ERROR lines.
- No game behaviour changed except the small `meadow.gd` cache-key fix in §2
  (close_clean). The aim helpers are test-only.
- The named green guards were green in the baseline full suite on this tree
  (`first_guide` 89/0, `zone_flow` 7/0, `hub_clarity` 33/0, `flicker` 63/0,
  `hit_miss` 31/0, `aim_491` 41/0, `look_flicker` 15/0). This piece's edits do
  not change `_aim_at` or any file those guards call on that path, but they were
  not re-run focused after the fixes.

## 4. Sixth failure: `collision` (not fixed)

The baseline run also failed `collision` (`tests/collision_smoke.gd`: 5
failures, 5 zones):

| Zone | Solid `StaticBody3D` children under `StorybookScenery` | Required |
|---|---|---|
| grove | 17 | >= 24 |
| falls | 16 | >= 24 |
| peaks | 16 | >= 24 |
| words | 15 | >= 24 |
| cove | 16 | >= 24 |

This is not one of the five named scripts and was not in the 495 run. It comes
from piece 493's `ZONE_FLOW` scatter cut in `world/storybook_scenery.gd`
(`trees` 0.60–0.65, `rocks` 0.50–0.55 in those five zones), which removed solid
authored trees and rocks until fewer than 24 remain. The check is correct (the
solid props really are fewer), so it was not loosened. **Remaining work:** either
restore at least 24 solid authored trees/rocks per zone while keeping 493's
repeatable-prop cut (and re-check `zone_flow` and the 493 primitive numbers), or
have the owner decide the count rule. The suite cannot pass until this is
resolved.

## 5. Suite state and what is not proven

- **No full suite re-run after the fixes.** The baseline run took ~35 minutes;
  the fixes were finished at 15:32 local and the 70-minute stop fell before a
  second ~34-minute run could finish. The tree was also not clean for a second
  run: the other chat committed piece 496 (`765b744`) during this piece and
  still has untracked files (`godot/tools/qa/qa_493_flow_probe.gd.uid`,
  `godot/tools/qa/qa_493_zone_flow.gd.uid`, `scripts/export-godot-puzzle-stages.mjs`).
  The next run must be
  `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/497-fix`
  on a clean tree, after the `collision` question is settled.
- **Not proven:** that the other 93 suite entries stay green after the helper
  edits (they passed in the baseline run; the changed helpers are used only by
  the five scripts above plus unchanged `_aim_at` callers `pad_bed` and `finds`,
  which were not re-run focused); any Windows export, pack, seal or human
  playtest. Focused runs were headless (reachability, close_clean, adventure,
  quest, quest_campaign), so no rendered-frame claim is made.
- **Kit pieces left:** `collision` world/count fix; clean-tree full suite; then
  the next build gate.
