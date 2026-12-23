# Piece 543 — hand test of `godot-alpha.11.91`

Date: 23 December 2026. Branch `godot-development`, start HEAD `3d1c1e6` (pulled, tree clean). Walk window 00:34 → 01:41 UTC (66 min; target 80, hard stop 105). QA record, stills, scratch fixtures and handoff files only. No gameplay, art, scene, click box, perf bar or version changed. No defect was fixed here.

## 1. Result

| # | Check | Result | Stills |
| --- | --- | --- | --- |
| 1 | Boot, title, 60 s look-around | **PASS** | `01`–`03` |
| 2 | D18, Hollow rim and Observatory wall | **PASS — D18 closed** | `04`–`11` |
| 3 | Falls cascade, no teal / see-through frame (D27) | **PASS** | `12`–`17` |
| 4 | Hub first puzzle, sunbeam by sunbeam | **PASS** | `18`–`26` |
| 5 | Pattern Peaks start to finish | **PASS** | `27`–`32` |
| 6 | Closing card | **PASS** | `33`–`36` |

**6 checks passed, 0 failed, 0 not reached. New defects: none (so D28 and up are unused). D18 is closed by eye and by movement on the rim and the Observatory wall in 11.91.**

## 2. Build, saves and tools

- Build under test: `C:\Users\error\Desktop\StarlightHollow-11.91-2026-12-22`, copied to `C:\Users\error\freebuff\build\qa\543-scratch`; the Desktop copy was not changed. EXE SHA-256 `bfb45264c1a2d13345888361c6ad24cbeb5a6e5f155f96303d0a6a1b37489db6`, `BUILD.txt` `godot-alpha.11.91` / `2026-12-23 00:15 UTC` (equal to the 542 stamp). Window `--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`.
- Saves: dev profile in the scratch copy (`data/developer.enabled`). See-through fixtures in `data/fixtures/` (scratch only):
  - `hollow-station`: 528 dev save, zone `hollow`, `solved: []`.
  - `falls-sluice-open`: `falls-wheel-done` (539) with gate `falls-mill-sluice` added.
  - `peaks-open`: 528 / `hollow-station` save, zone `peaks`, `peaks-step-pattern` quest and `peaks-pad-*` removed, `peaks` star removed.
  - `closing`: 532 save, zone `hollow`, `solved` includes `hollow-lantern-pattern`, `ended: true`, full gates. Patched after the first load: gate `hollow-wishing-light` added, Grove stations `grove-b/f/sun/m/cat` added to `solved`, `cove-shell-one/two/three` added to `quest_items`, `cove-treasure-dive` added to `quests` (see check 6).
  - Checks 1 and 4 used a fresh no-save launch.
- Input: `godot/tools/qa/windows/mouselook.ps1` (real keys, relative mouse moves, clicks at full-res window pixels) for every move and press. Dev console F10 for `report` and `inspect` only. No progress or teleport command was typed.
- Helpers and raw captures: gitignored `build/qa/543/work/` (60 check-1 captures in `chk1/`, contact sheets `chk1-sheet.jpg`, `rimwalk-sheet.jpg`, `fallscross-sheet.jpg`, console captures).

## 3. The six checks

### Check 1 — Boot, title, 60 s look-around: PASS
- Fresh launch of the scratch copy: title card (`01`), real click on Play at full-res (281, 367), Meadow cold open (`02`): card `SUNBEAM MEADOW / Free Mossy Puff from the sleepy vines / 0 of 3 sunbeams lit`, edge arrow, caption "Light it and the path opens. That is all."
- Turned the view with real mouse steps: 60 captures over ~60 s (three sweeps plus two pitch moves, full turn). Sheet viewed: the view turned smoothly and stopped where the mouse stopped, no pink flash, no flicker on trees or signs, no flat-colour frame. After the sweep: zone `meadow`, pos (0, -0.75, 30), yaw 9.5, pitch -11.7 (`03`).
- Report: `fps=60.0 process=16.93 ms physics=1.44 ms draw_calls=898 objects=1216` (process ranged 16.7–17.0 ms across the reports in this run).
- Conditions: first launch of the fresh scratch copy, empty `data/cache`, `data/settings` cleared before launch, dev profile, desktop otherwise idle, 60 Hz vsync, windowed D3D12 1200x690.

### Check 2 — D18, Lantern Hollow rim and Observatory wall: PASS, D18 closed
- Fixture `hollow-station`. Walked the rim on foot with the mouse:
  - west rim inside the arc at (-32.65, -2.91, 21.89), yaw 0 (`04`); a 12-step rim walk with turns and strafes (`rimwalk-sheet.jpg` viewed);
  - Observatory base at (7.58, -1.64, 24.59), child turned away from the wall, yaw 120, pitch -27 → -30, then a walk along the wall (`05`, `06`);
  - north / outer rim at (20.1–26.3, 26.3–26.7), yaw ~0, pitch down, strafing (`07`, `08`, `09`);
  - east rim at (32.50, -1.87, 20.27), yaw -43.9, pitch -53.8 (`10`, `11`), plus a steep look from the rim edge.
- In every capture the chase camera stayed outside the rock and wall meshes: no flat-teal frame, no frame inside geometry, the child stayed visible. Once the camera pulled in short beside a lantern post at the rim; it did not clip and the child stayed in view.
- **Verdict: D18 holds in 11.91 and is closed.** The 541 probe numbers (arm 3.07–3.93 m, camera 0.22–0.54 m clear, `blocked=true`) agree with what the hand walk saw. Not repeated by hand as numbers: the probe's exact four poses were approximated by the west/east rim walks, the Observatory base and steep pitches; the numerical arm and clearance are the probe's, not re-measured in this piece.

### Check 3 — Falls cascade, D27: PASS
- Fixture `falls-sluice-open`. Spawn at (0, 0.38, 32), walked past the wheel, across the crossing deck, to the far bank (12.79, -1.30), then back across to the landing at (5.97, 0.22, 6.27).
- Captures through the crossing (`13`, `14`, `fallscross-sheet.jpg` viewed) and at the landing at the D27 heading: yaw 22° (≈ 0.39 rad) (`15`), then 45° right (`16`) and 90° right (`17`). No teal or see-through frame appears in any capture; the cascade and the deck read normally. D27 stays fixed.

### Check 4 — Hub first puzzle, sunbeam by sunbeam: PASS
- Fresh Meadow save. Load-in (`18`): card `SUNBEAM MEADOW / Free Mossy Puff from the sleepy vines / 0 of 3 sunbeams lit`, control strip `WASD Move • Mouse Look • Q: Leafwhisk tickles vines`, the white sun marker ahead, edge arrow at the top edge, caption "Light it and the path opens. That is all."
- **Vines → Mossy Puff free:** walked to the vines; `Q` put the Leafwhisk out (strip switches to `... Q: Leafwhisk tickles vines`, `19`); held `E` 3.2 s: Puff freed, caption "Mossy Puff is free! Zap your round friend to wake the first sunbeam.", card `Zap Mossy Puff to wake the sunbeam / 0 of 3 sunbeams lit`, strip `WASD Move • Mouse Look • Click: zap Mossy`, save story `mossy-home` (`20`).
- **Sunbeam 1:** walked to Mossy at (4.2, 3.7), put the reticle on Puff, one `E` click: caption "One sunbeam! Mossy Puff sneezed it out. Two more to find!", card `Catch the floating sunbeam / 1 of 3 sunbeams lit`, marker and edge arrow on the floating sunbeam, strip `WASD Move • Mouse Look • Space: jump`, save discovery `meadow-sunbeam-mossy` (`21`).
- **Sunbeam 2:** walked to (5.4, 12.5) under the floating wisp at (5.6, 13.2) (`22`); `Space` jump caught it: caption "Two sunbeams! One more, explorer!", card `Look up and zap the golden bud / 2 of 3 sunbeams lit`, edge arrow up-right, strip `Click: zap bud`, save discovery `meadow-sunbeam-trail` (`23`).
- **Sunbeam 3:** the golden bud sits high in the Star Tree at (0, 4), rise 16.2. From right under the tree (0.8 m from the trunk) the look-up stops at about 71.5° and the reticle sits below the bud; stepping back to about 7.5 m (x -1.3, z 11.3) brought the gold bud, its white petals and the ring marker into the crown view (`24`, `25`). Three `E` clicks from there woke it: save discovery `meadow-sunbeam-root`, rev 13.
- **Lands open:** voice log `opening-three` "Three sunbeams! The Star Tree is waking up. Look at all …" (01:21:13 s uptime) then `opening-grove` "The Grove Arch is awake! Walk through when you are ready." (01:21:39); caption "The Grove Arch is awake! Walk through when you are ready.", card `SUNBEAM MEADOW / The lands are open! Follow an arch / 3 of 3 sunbeams lit` (`26`), quests `grove=open`.
- **Any step missing or unclear (child who has never seen the game):** no step is missing. Each step said the next action in words on the card or the control strip: free Puff (`Q` hold on the vines), zap Puff, catch the floating sunbeam (`Space: jump`), look up and zap the golden bud, walk through the arch. The one snag is spatial: standing right under the Star Tree the bud is above the highest pitch the view reaches, so a child who walks to the trunk has to step back until the bud comes into view; the edge arrow points up and the card says "Look up and zap the golden bud", and the bud was reachable from 7.5 m without help. Not a defect, noted below.
- Note: the opening step texts were read from the task card and the control strip in these captures; the pill for the vines / Puff / sunbeam steps did not appear in the captures at the distances stood.

### Check 5 — Pattern Peaks start to finish (least proven by hand): PASS
- Fixture `peaks-open` (pattern quest open, pads unlit). Load-in (`27`): card `The Pattern Keeper • Pattern Peaks / Step on sun • 0/3`, hearts 4/5, ✦ 101, board at (0, 18) straight ahead with the three-picture strip.
- **Sun pad** (-7, 24): stepped on it → card `Step on star • 1/3` (`28`).
- **Star pad** (7, 24): stepped on it → caption "That stone sang! Follow the next picture on the board.", card `Step on leaf • 2/3` (`29`).
- **Leaf pad** (0, 21): stepped on it → caption "You helped the stones remember their song! Follow the little lights to the Starberry.", card `Find the Starberry`; the board shows the solved strip and the little ground lights lead toward the pen (`30`).
- **Starberry** at (2.4, 6): walked the light trail to it, reached (2.73, 6.14) → caption "The peaks are steady again! One Starberry is yours.", card `Return through the meadow arch`, save quest `peaks-step-pattern` done, rev 608 (`31`).
- **Return:** the Sunbeam Meadow arch is the portal at (0, 46); walking into it changed zone to `meadow` (`32`), rev saved. (Two overshoots at the arch and one before it were my steering; the arch and the zone change worked on the first pass through its ring.)
- **Blockers / prompts / clipping / frame drops:** nothing blocked progress; no wrong or missing prompt; the counter advanced 0/3 → 1/3 → 2/3 → done on the first step of each pad; no object clipped or flickered badly in the captures; reports in Peaks read fps 60.0, process 16.71–16.87 ms (one 59.0 / 16.59 ms; 120.0 / 8.5–8.8 ms only at the zone edge outside the arch). No repeatable frame drop was seen.
- Not a defect, noted: the quest marker for the Starberry sat over the pen by the path, and the Starberry itself (pink, ringed) is a few metres beyond it at the pen's near side; both were visible from the little lights.

### Check 6 — Closing card: PASS
- Fixture `closing` after the patch described in section 2 (a straight copy of the 532 save reloaded with `ended` false, so the Hollow showed "Explore by moonlight" and no celebration book prompt; see oddity 3). With the fixture patched, `ended` survived reload (readiness script `build/qa/543/work/readiness.js`: all five stars ready).
- Launch: Lantern Hollow at (0, 31), night, card `The Wishing Lights • Lantern Hollow / Play the bells or explore the Hollow / ♥♥♥♥♥ ✦ 148`. Walked to the celebration book at (-3.9, 8.4); nameplate `Celebration book`, pill `✦ Read the celebration book`, lit lanterns and Puff crowd around (`33`).
- Aimed the reticle on the book and pressed `E` once with the Leafwhisk (the book's page post carries `whisk`): the closing card opened (`34`), text read:
  - `★  The Wishing Lights`
  - `Thank you for bringing the light home.`
  - `5 Starberries · 8 discoveries · 0 return lanterns`
  - `Created by kidseib and the Starlight Hollow team`
  - `Godot Engine · Kokoro voice synthesis`
  - `See the download for full asset credits.`
  - `[ Keep exploring ]`
  Matches the expected text. ("8 discoveries" is the fixture's own count.)
- Real click on `[ Keep exploring ]` at full-res (600, 474): card closed, HUD and prompt back, the game carried on (not stuck, no odd state) (`35`).
- Left the game (closed the window) and re-entered the same scratch save (no fixture re-copied): loaded at the Hollow spawn (0, 31) with the finished state intact — card `Play the bells or explore the Hollow`, hearts 5/5, ✦ 148, lanterns lit, moon arch and Puff crowd present, `fps=60.0 process=16.70 ms` (`36`). Reload puts the child back at the zone spawn rather than where they stood, as on other reloads.

## 4. Oddities seen but not treated as defects

1. **Golden bud right under the Star Tree.** At 0.8 m from the trunk the look-up stops at ~71.5° and the reticle cannot reach the bud, which sits almost overhead; the bud is reachable from about 5–7.5 m away. The edge arrow points up and the card names the bud, so the step was clear once the child steps back. No change made (aim/camera untouched by rule).
2. **120 fps / 8.5–8.8 ms reports outside the zone edge** in Peaks (2 reports) and once in Meadow at 59.0 / 16.59 ms; inside the playable area the reports hold at 60.0 / ~16.7 ms. Not a drop; recorded in the frame table.
3. **Fixture note, not a build fault:** the 532 save came from a shortcut fixture, not a hand playthrough. On reload 11.91 derives `ended` from `ended == true` and five ready stars (`adventure_save.gd` `load`), so a save whose stars are not backed by quest items / solved stations loses them and drops out of the ended state. The 11.91 code did exactly what its rule says; the scratch `closing` fixture was made reload-tolerant by adding the missing wish gate, Grove stations, Cove shells and Cove quest. A real hand-finished save should carry those; not tested here.
4. **D26 (prompt order at wheel near sluice)** was not retested in this piece (the walk stayed on the six checks).

## 5. What a child would hit

- D18 is gone by hand on the rim and the Observatory wall: the camera no longer slips into the rock or the wall.
- The cascade shows no teal or see-through frame at the landing where D27 was seen.
- The hub puzzle speaks at every step: free Puff, zap Puff, catch the sunbeam, look up and zap the bud, then the arch is open. The one spot a child could puzzle over is standing under the Star Tree: the bud is out of the camera's up-look from the trunk and needs a few steps back before the zap lands.
- Pattern Peaks reads cleanly from the board to the Starberry and back out through the arch, with no blocker and no repeating frame drop.
- The closing card opens from the book, reads as written, closes with `Keep exploring`, and the Hollow stays in its finished state after leaving and re-entering.

## 6. Frame rate seen

Report `fps=` (windowed D3D12 1200x690 at (0,0), 60 Hz vsync, desktop otherwise idle, dev profile; fresh scratch copy with empty cache for check 1, warm cache for checks 2–6):

| Zone / state | fps | process ms | draw calls | objects |
| --- | --- | --- | --- | --- |
| Meadow, fresh opening 60 s look-around (check 1) | 60.0 | 16.7–17.0 | 898 | 1216 |
| Meadow, opening steps (check 4) | 60.0 | 16.5–16.9 | 204–385 | 555–713 |
| Meadow, after third sunbeam | 60.0 | 16.66 | 230 | 579 |
| Peaks, pads to Starberry | 60.0 (59.0 once) | 16.71–16.87 (16.59) | 94–326 | 350–698 |
| Peaks, beyond the arch at the zone edge | 120.0 | 8.5–8.8 | 32–54 | 334–357 |
| Hollow, closing card run and re-entry | 60.0 | 16.44–16.70 | 119–457 | 338–721 |

No frame rate was measured on the 7-inch screen, a low-power handheld or other hardware.

## 7. Not proven

- No gamepad and no touch by eye (keyboard and mouse only).
- Nothing heard by ear: captions, the prompt pill, the control strip and the dev narration log only.
- The 7-inch screen was not tested.
- No human play by the son; this was one adult hand walk.
- D8/D9 were not retested; the Peaks and Hollow water rule was not judged; D26 (prompt order) was not retested.
- The D18 probe's numerical arm and clearance were not re-measured by hand; the verdict is by eye and movement at approximated poses.
- One full playthrough was not walked; zones were entered with fixtures. The full Meadow → Grove → Falls → Words → Peaks → Cove ending by hand was not walked.
- The closing card was reached from a patched scratch fixture, not from a hand-played campaign; a real finished save was not re-entered.

## 8. Stills

`docs/qa/543/stills/` (1200x690 PNG):

- `01-title.png` — title card of the fresh launch.
- `02-meadow-loadin.png` — fresh Meadow opening load-in, card 0 of 3 sunbeams.
- `03-meadow-lookaround.png` — after the 60 s look-around.
- `04-rim-west-yaw0.png` — Hollow west rim, child yaw 0 against the rocks.
- `05-obs-wall-turn.png` — Observatory base, child turned away from the wall.
- `06-obs-wall-pitch.png` — Observatory wall, pitch lowered.
- `07-rim-outer-yaw0.png` — outer/north rim, yaw ~0.
- `08-rim-outer-pitchdown.png` — outer rim, pitch down.
- `09-rim-outer-strafe.png` — outer rim, strafing.
- `10-rim-steep-cam.png` — east rim, steep look along the rim.
- `11-rim-steep-walk.png` — east rim, walking with the steep camera.
- `12-falls-loadin.png` — Falls crossing load-in (`falls-sluice-open`).
- `13-falls-cross-4.png` — on the crossing deck near the cascade.
- `14-falls-cross-7.png` — far-bank side of the crossing.
- `15-cascade-landing-yaw22.png` — landing at the D27 heading (yaw 22°).
- `16-cascade-landing-right45.png` — landing turned 45° right.
- `17-cascade-landing-right90.png` — landing turned 90° right.
- `18-sunbeam0-loadin.png` — fresh Meadow, 0 of 3, first sunbeam marker and arrow.
- `19-vines-whisk-prompt.png` — Leafwhisk out at the vines, control strip.
- `20-vines-after-hold.png` — Puff freed, card `Zap Mossy Puff to wake the sunbeam`.
- `21-sunbeam1-after.png` — first sunbeam woken, caption and 1 of 3.
- `22-sunbeam2-near.png` — under the floating wisp at (5.4, 12.5).
- `23-sunbeam2-after.png` — second sunbeam caught, 2 of 3, `Look up and zap the golden bud`.
- `24-sunbeam3-aim.png` — golden bud in the Star Tree crown from ~7.5 m.
- `25-sunbeam3-crown.png` — crown view looking up, edge arrow up.
- `26-sunbeam3-lands-open.png` — after the third sunbeam: card `The lands are open! Follow an arch`, caption "The Grove Arch is awake!".
- `27-peaks-loadin.png` — Pattern Peaks load-in, `Step on sun • 0/3`.
- `28-peaks-sun-pad.png` — after the sun pad: `Step on star • 1/3`.
- `29-peaks-star-pad.png` — after the star pad: caption "That stone sang!", `Step on leaf • 2/3`.
- `30-peaks-leaf-pad-done.png` — after the leaf pad: caption "You helped the stones remember their song!", `Find the Starberry`.
- `31-peaks-berry.png` — Starberry collected, card `Return through the meadow arch`.
- `32-peaks-return-meadow.png` — back in Sunbeam Meadow through the arch.
- `33-book-prompt.png` — Hollow finished state, `Celebration book` nameplate, pill `Read the celebration book`.
- `34-closing-card.png` — the closing card.
- `35-after-keep-exploring.png` — after `[ Keep exploring ]`: card closed, HUD back.
- `36-reenter.png` — after leaving and re-entering the same save: Hollow at spawn, finished state, card `Play the bells or explore the Hollow`.

## 9. State at the end

- Committed on `godot-development` with this record, the stills, `HANDOFF.md` and `MISSION_STATE.md`; no code, art, scene, click box, perf bar or version change, no defect fixed.
- The game was closed; the scratch copy stays in `C:\Users\error\freebuff\build\qa\543-scratch`; the Desktop build was not changed.
