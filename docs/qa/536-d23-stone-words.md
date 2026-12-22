# Piece 536 — D23 fixed (lantern-pattern step-stone word cards) and the Falls wheel checked by hand

Date: 22 December 2026. Branch `godot-development`, start HEAD `1f01c59` (pulled, tree clean). Code commit **`73f301a`** (D23 fix + probe + 2 stills), Falls fixture and hand-check stills commit **`988b57e`**, probe `.uid` commit **`6cfb736`**, record/handoff commit **`b41ca09`** and the small follow-up commit that restores `HANDOFF.md`/`MISSION_STATE.md` and sets these counts (docs only). No build, no export, no art bar change, no perf bar change, no suite list change; D18, D8/D9, the water notes and the answer order untouched. The words, glyphs, answers, order and prompt text are unchanged.

## 1. What covered the letters, and why 533's fix did not show

- The dark stone orb (`stone_orb`, a mesh child of each step-stone word card) was the thing over the letters.
- `island_runtime._batch_static_art()` calls `StaticBatch.merge_group(lesson, false, moving)` on the whole station without excluding the step-stone cards. `_mergeable` batched each card's orb mesh into the station's static batch at the yaw it had when the zone loaded, and hid the live orb (`static_batch_source=true`, `orb_live=false`). The word pictures stayed live `FaceCamera` sprites.
- So what the player saw was the **baked copy** of the orb. The card turns to face the child; the baked orb does not share that turn, so its 0.42 m long axis poked out in front of the picture (z 0.10) from the front and the sides — a dark flattened ellipse across the middle of the word.
- 533 measured `stone_orb.scale.z * radius = 0.42 × 0.18 = 0.0756 m < 0.10` on the **live** orb and passed. That orb was hidden; the probe never cast a camera ray at the letters against what the station actually draws. Piece 536's probe does: from the front standing spot, 45 camera-to-letter rays per card against every visible mesh of the station (batch included), and 10 more views around the station.

## 2. The change (`godot/world/adventure/lesson_station.gd`, `_build_step_stones()`)

- `stone_orb.scale.z = 0.18` (its measured flat bulge, 0.42 × 0.18 = 0.0756 m) and `stone_orb.set_meta("static_batch_keep", true)`.
- `StaticBatch.merge_group` skips the kept orb, so the orb stays a **live child of the `FaceCamera` card** and turns behind the picture (picture z 0.10 > orb bulge 0.074 along its own axis) from the front, either side and at standing height.
- Nothing else moved: no stone, pad, post, word, glyph, answer, order or prompt touched. The change is in the shared builder, so every `physical: "step"` station gets it.

## 3. Probe `godot/tools/qa/qa_536_stone_words.gd` (+ `.uid`)

36 checks: 3 step-stone cards exist; each orb is live, carries `static_batch_keep`, is not a batch source; picture z > bulge + 0.01; from the front standing spot (station-local `STILL_SPOT = (7.2, 0, 1.0)`, eye looking at `(2.85, 1.20, 0.15) + 0.40` up) 45 camera-to-letter rays per card against every visible mesh of the station (batch included), the card's screen rect on screen, width ≥ 4.5 % of the view, no letter ray blocked by any mesh; plus 5 view spots × 2 eye heights (1.15 m, 1.60 m) with a temporary Camera3D (fov 70) checking own/station cover = 0.

| Run | Geometry | Result | Log |
| --- | --- | --- | --- |
| Old (`lesson_station.gd` at `73f301a^`, stashed and restored) | baked orb at load-time yaw | **36 checks, 16 failures, 37 s, exit 1** — 3 orb-not-live, 3 front station cover (9 / 8 / 11 of 45 rays on the three cards), 10 view-spot covers | `godot/build/qa/536/guard-old/qa_536_stone_words.log` |
| New (`73f301a`) | live kept orb | **36 checks, 0 failures, 41 s, exit 0** — every ray own = 0, other = 0, station = 0; front card widths 93.7 / 84.8 / 74.8 px at 1200; all 10 view-spot checks 0 cover | `godot/build/qa/536/guard/qa_536_stone_words.log` |

Run: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --path godot --audio-driver Dummy --resolution 1200x690 --rendering-driver d3d12 --qa-no-focus-pause --data-root=<scratch> --script res://tools/qa/qa_536_stone_words.gd -- <out>`. Not added to `run_suite.sh` (suite list unchanged).

## 4. Stills (1200x690, real window)

- `docs/qa/536/stills/536-lantern-stones-front.png` — after the fix, from the spot a child stands in front of the station. **Viewed:** the pattern card above reads `moon ★ moth` fully; the three stones read `moon`, the gold star card, and `moth`; each word sits fully readable on its stone disc with nothing over any letter. Prompt banner: "The lanterns wake in a pattern: moon, star, moth. Step the three stones in that order." Card top-left: `The Wishing Lights • Lantern Hollow / Explore by moonlight`; Leafwhisk in the lower right.
- `docs/qa/536/stills/536-lantern-stones-front-old-geometry.png` — same spot on the old geometry. **Viewed:** narrow dark ellipses of the baked orb cross the middle of `moon` and `moth` (`mo…n`, `mo…n`/`m…th`).

## 5. The Falls wheel, paddles and sluice by hand (Desktop 11.89)

- Scratch copy `%TEMP%\sh536-walk` of Desktop `StarlightHollow-11.89-2026-12-22` (Desktop untouched), EXE SHA-256 `28e09bb2dde3f476e9718d76d5ff98f0303019ff5c5d41b7167011fef6ef928e`; window `--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`; `mouselook.ps1` keys/mouse, dev console F10 `status` and `inspect` only (scratch copy), Leafwhisk out with `Q` for every click.
- Fixture `docs/qa/536/falls-wheel-save.json` (copied to the scratch dev slot 1): `profile: dev`, `zone: falls`, `revision: 400`, `quest_items` adds `falls-paddle-one` and `falls-paddle-two` (2/3 fitted), `quests` without `falls-wheel-repair`, `gates` without `falls-mill-sluice`, `stars` without `falls`, `ended: false`.
- Boot: card `The Counting Falls • Tallybrook Falls / Find paddle 3 • 2 / 3 fitted`, 4/5 hearts, ✦101.

| Step | By hand (Leafwhisk out, `Q`, `E`) | What it did | Still |
| --- | --- | --- | --- |
| Paddle 3 at (-4, 21) | reticle on the blue "3" card, pill `✦  Pick up paddle 3`, one `E` | **Worked.** Picked it up: card `Carry the 3 to the Counting Wheel`, pill `✦  Fit paddle 3 to the wheel`, the "3" card carried in the whisk | `build/qa/536/work/falls-10-paddle3-clicked.png` |
| Counting wheel at (0, 18) | reticle on the wheel stand, pill `✦  Fit paddle 3 to the wheel`, one `E` | **Worked.** Fitted paddle 3: plaques 1, 2, 3 green, card `Pull the sluice handle`, caption "The wheel is turning! Pull the golden handle to send water along the crossing.", ✦101 → 107, save rev 402, `quests` gained `falls-wheel-repair`, `quest_items` gained `falls-paddle-three` | `docs/qa/536/stills/536-falls-wheel-fitted.png` |
| Sluice handle at (3.7, 16.7), from the wheel side / front-left | pill `✦  Pull the sluice handle`, reticle locked, `E` ×3 from two spots | **Nothing happened** (whisk swung, no caption, gate stayed closed, save unchanged). `inspect`: the ray hit the **boiler oddity's** target `/root/SunbeamMeadow/@Node3D@1477/Oddities/@Node3D@2611/@StaticBody3D@2636` (layer 2, point (2.91, 1.89, 17.37)), a 2.0 × 2.2 × 1.6 `ZapTarget` without the `whisk` meta sitting in front of the handle's target | `build/qa/536/work/view-falls-35-aim-handle.png` |
| Sluice handle, from its front-right at (5.78, 0.24, 17.46) | `inspect` hit `/MillSluice/@StaticBody3D@2818` (layer 2, point (4.14, 1.83, 17.17)); pill `✦  Pull the sluice handle`, one `E` | **Worked.** Handle swung, gate lifted, caption "Splash! The crossing is open. The Starberry is on the far bank.", card `Find the Starberry`, save slot 1 rev 403, `gates` gained `falls-mill-sluice` | `docs/qa/536/stills/536-falls-sluice-open.png` |

- **Reach:** no jump and no step was needed for paddle 3, the wheel or the sluice. Paddles 1 and 2 were already fitted in the fixture and were not re-picked by hand in this piece (534 guard only). Jump height was not changed.
- **Still of the wheel with the Leafwhisk out:** `docs/qa/536/stills/536-falls-wheel-leafwhisk.png` (1200x690). **Viewed:** the counting wheel with its white ring and gold rim at the left, the Leafwhisk out lower right carrying the "3" card with three dots, the reticle locked on the wheel stand, pill `✦  Fit paddle 3 to the wheel`, card `Carry the 3 to the Counting Wheel`, ✦101. `536-falls-wheel-fitted.png` shows the same view right after the click with the caption and ✦107.

### New defect D24 (found by hand, not fixed in this piece)

| id | class | severity | what | repeats |
| --- | --- | --- | --- | --- |
| D24 | game interaction — a neighbour's zap box covers the sluice handle | MEDIUM | The boiler oddity's `ZapTarget` (2.0 × 2.2 × 1.6, no `whisk` meta, `island_oddities.gd` `_build_contraption()`) sits in front of the Falls sluice handle's target from the wheel side and the front-left. The pill says `✦  Pull the sluice handle` and the reticle locks (it locks on the boiler), but a Leafwhisk `E` does nothing (3/3 from two spots). From the front-right of the handle the click goes through (1/1). A child walking up from the counting wheel will most likely stand in the blocked arc. Not fixed here: out of the piece's scope (lantern station geometry and its probe only). | every visit from the left/front-left |

## 6. Full suite on a clean tree

Command: `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/536-suite`, run at commit **`6cfb736`** (code `73f301a` + Falls fixture/stills `988b57e` + probe `.uid` `6cfb736`, tracked tree clean before and after).

**SUITE PASSED** — run 2026-12-22 17:48:07 UTC, commit `6cfb7369ea1f4c9f2260fb7d9085e42ac94b043b`, `tree=clean`, entries=98, pass-lines=4624, fail-lines=0, exit=0 (`godot/build/qa/536-suite/suite-summary.txt`).

No game code differs between `6cfb736` and this record's commit (docs only: this record, `HANDOFF.md`, `MISSION_STATE.md`).

## 7. Not proven

- No gamepad and no touch by eye (keyboard/mouse only).
- Nothing heard by ear: captions, the prompt pill, the status/inspect console and the save file only.
- No new frame rate measurement in this piece.
- The 7-inch screen was not tested.
- D23's fix was checked in the editor-run window at 1200x690 and by the probe; **no new build or export carries it yet** — Desktop 11.89 still has D23.
- Paddles 1 and 2 were not re-picked by hand (fixture had them fitted); the Starberry beyond the crossing was not collected; the crossing was not walked.
- D24's stowed (Starbolt) behaviour at the same spot was not tried by hand.
- D18, D8/D9, the water notes and the answer order were not touched or retested.

## 8. Files

- Code: `godot/world/adventure/lesson_station.gd` (`_build_step_stones()` only).
- Probe: `godot/tools/qa/qa_536_stone_words.gd`, `godot/tools/qa/qa_536_stone_words.gd.uid`.
- Fixture: `docs/qa/536/falls-wheel-save.json`.
- Stills `docs/qa/536/stills/`: `536-lantern-stones-front.png`, `536-lantern-stones-front-old-geometry.png`, `536-falls-wheel-leafwhisk.png`, `536-falls-wheel-fitted.png`, `536-falls-sluice-open.png`.
- Work captures and helpers: gitignored `godot/build/qa/536/work/`.
