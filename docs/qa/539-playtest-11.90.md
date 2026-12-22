# Piece 539 — hand test of `godot-alpha.11.90`

Date: 22 December 2026. Branch `godot-development`, start HEAD `ca0a32f` (pulled, tree clean). Walk window 19:36 → 20:19 UTC (target 90 min, hard stop 105). Docs + stills only. No game code, art, scene, click box, perf bar or version changed. Defects are written down, not fixed.

## 1. Result

| # | Check | Result | Stills |
| --- | --- | --- | --- |
| 1 | Load in and look around 60 s | **PASS** | `00`, `01` |
| 2 | Lantern station words (D23) | **PASS** | `02` |
| 3 | Falls wheel side, sluice handle click (D24) | **PASS** | `03`, `04` |
| 4 | Paddles 1 and 2 by hand (D24 follow-up) | **PASS** with new defect D26 | `05`–`08` |
| 5 | Behind the finished wheel (D25) | **PASS** | `09`, `10` |
| 6 | Walk on from the wheel for 2 minutes | **PASS** with new defect D27 | `11` |

**6 checks passed, 0 failed, 0 not reached. New defects: D26 (LOW, prompt text), D27 (LOW, camera clip, repeats D18's class). D23, D24, D25 confirmed fixed by hand on screen in 11.90.**

## 2. Build, saves and tools

- Build: scratch copy of Desktop `StarlightHollow-11.90-2026-12-22` in `%TEMP%\sh539-walk` (Desktop folder not changed). EXE SHA-256 `6a1f16426604b0066dff426977a9b843339c5892c893d37f52b3d8610f5b9335` (equal to the 538 stamp), `BUILD.txt` `godot-alpha.11.90` / `2026-12-22 19:21 UTC`. Window `--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`.
- Saves: dev profile in the scratch copy (`data/developer.enabled`). Three scratch fixtures (`build/qa/539/work/fixtures.js`), scratch only:
  - `hollow-station`: 528 dev save, zone `hollow`, `solved: []`.
  - `falls-open`: 528 dev save, zone `falls`, `falls-wheel-repair` and all paddles removed, gate `falls-mill-sluice` absent, `ended: false`.
  - `falls-wheel-done`: `docs/qa/536/falls-wheel-save.json` plus `falls-paddle-three` and `falls-wheel-repair` (wheel quest complete, 3/3 fitted), sluice gate still shut.
  - Check 1 used a fresh no-save launch.
- Input: `godot/tools/qa/windows/mouselook.ps1` (keys, relative mouse move, click) for every click and key. Dev console F10 for `report` and `inspect` only (scratch copy). No progress command was typed; all clicks below are real key/mouse input.

## 3. The six checks

### Check 1 — Load in and look around 60 s: PASS
- Fresh launch: title card (`00`), Play at full-res (281, 367) with a real click, Meadow cold open, card `SUNBEAM MEADOW / Free Mossy Puff from the sleepy vines`, Leafwhisk not yet out (`01`).
- Turned the view with real mouse steps for 60 captures over ~60 s (two pitches, three sweeps, full turn): no pink flash, no flicker on trees or signs, no flat-colour frame. The view turned smoothly and stopped exactly where the mouse stopped (yaw 9.5, pitch -11.7 after the sweep).
- Report: `fps=60.0 process=16.52 ms physics=1.58 ms draw_calls=897 objects=1303`.

### Check 2 — Lantern station (D23): PASS
- `hollow-station` fixture, walked from the Hollow spawn (0, 31) to the front of the station at (-26.0, 6.2).
- On screen at 1200x690 (`02`): the pattern card above the booth reads **`moon` ★ `moth`**; the three step stones read **`moon`** (word card), the **gold star card**, and **`moth`** (word card). Nothing is drawn over any letter. The three answer pads also read star / moth / moon. Caption: "The lanterns wake in a pattern: moon, star, moth. Step the three stones in that order."
- No dark ellipse crosses the words from this front spot. D23 is fixed by hand in 11.90.

### Check 3 — Falls wheel side, sluice handle click (D24): PASS
- Fixture `falls-wheel-done` (wheel complete, 3/3, sluice shut). Walked from (0, 32) to the wheel side at (2.45, 16.87), 1.26 m from the sluice at (3.7, 16.7). `Q` put the **Leafwhisk out**.
- Aimed with the mouse (no console aim): `inspect` showed the aim ray hit `MillSluice/@StaticBody3D@2814` (layer 2) at (3.26, 1.716, 16.77), not the boiler. Pill **`✦  Pull the sluice handle`**, reticle locked (`03`).
- One real `E` click with the Leafwhisk out: the handle swung, the gate lifted, the caption read "Splash! The crossing is open. The Starberry is on the far bank.", the card changed to `Find the Starberry` (`04`), and the save gained gate `falls-mill-sluice`.
- From 3.7 m (outside the 3.4 m prompt range) the reticle also picked the sluice; at pitch 0 the reticle was on the boiler's dome and picked the boiler box, which is correct aim, not a defect. D24 is fixed by hand in 11.90. This is the click 537 could not finish.

### Check 4 — Paddles 1 and 2 by hand (D24 follow-up): PASS with D26
- Fixture `falls-open` (wheel quest open, 0/3, no paddles fitted, sluice shut). Leafwhisk out (`Q`) for every click.
- **Paddle 1** at (-9, 24), lying in the grass on the ridge (`inspect`: `falls-paddle-one` at (-8.43, 1.40, 24.49)). Pill `✦  Pick up paddle 1`; one `E` click picked it up: card `Carry the 1 to the Counting Wheel`, caption "You found a paddle! Bring it back to the counting wheel.", the "1" card in the whisk (`05`). Walked to the wheel and one `E` click fitted it: card `Find paddle 2  •  1 / 3 fitted`, caption "That paddle fits! Find the next glowing number.", save `quest_items` gained `falls-paddle-one` (`06`).
- **Paddle 2** at (9, 23), lying in the grass at the cream-tower base (it stands upright as a "2" card with a blue ring; from the wheel it is hidden behind the tower and takes a look steeply down from close). `inspect`: `falls-paddle-two` at (9.12, 1.20, 22.26). Pill `✦  Pick up paddle 2`; one `E` click picked it up: card `Carry the 2 to the Counting Wheel`, caption "You found a paddle!…", the "2" card in the whisk (`07`). Walked back to the wheel and one `E` click fitted it: card `Find paddle 3  •  2 / 3 fitted`, caption "That paddle fits!…", save `quest_items` gained `falls-paddle-two` (`08`).
- Both paddles were picked up and fitted with real clicks; no fixture had them fitted in this run.
- **New defect D26 (LOW, prompt text):** standing at the wheel at (4.44, 19.19) (within 3.4 m of the sluice) and carrying paddle 2, the pill read **`Repair the wheel to move this handle`** while the reticle was on the counting wheel (`build/qa/539/work/d26-pill-wheel.png`, captured 20:06 UTC). The `E` click still fitted paddle 2 correctly. Cause in code: `meadow.gd` `_update_prompt()` asks `island.sluice.prompt(position)` before `island.quest.nearby_prompt(position)`, and `FallsSluice.prompt()` returns its locked line inside 3.4 m regardless of what the reticle is on (the wheel stand at (0, 18) and the sluice at (3.7, 16.7) are 3.9 m apart, so the ranges overlap on the wheel's east side).

### Check 5 — Behind the finished wheel (D25): PASS
- Fixture `falls-wheel-done` (wheel complete, sluice shut). Walked to (-1.32, 20.39), behind the wheel, and turned toward the sluice. `Q` Leafwhisk out; switched to first person `V` to aim by hand.
- `inspect` from behind the wheel: the ray hit `MillSluice/@StaticBody3D@2814` at (3.26, 1.75, 16.53); it no longer picks the wheel's own dead box. Pill `✦  Pull the sluice handle`, reticle locked on the handle (`09`).
- One real `E` click pulled the handle and opened the crossing: caption "Splash! The crossing is open. The Starberry is on the far bank.", card `Find the Starberry`, save gained gate `falls-mill-sluice` (slot 1 rev 503) (`10`).
- D25 is fixed by hand in 11.90: the finished wheel does not swallow the aim or the click.

### Check 6 — Walk on from the wheel for 2 minutes: PASS with D27
- Walked on from the open crossing at 12:12:05 UTC to 12:14:19 UTC (134 s): across the crossing deck to the far bank, round the far-bank path, back across the deck, round the wheel, and on to the Sunbeam Meadow arch at (2.48, 25.06). Kept the Leafwhisk out for part of the walk.
- No stuck spot (every leg moved; 6 position reports), no prompt stayed on screen, no wrong zone load, no crash. Captions cleared normally. The Sunbeam Meadow arch showed its arrival banner at the arch while the card still read The Counting Falls; no zone change was needed to continue.
- **New defect D27 (LOW, camera, repeats D18's class):** at the far-bank end of the crossing at (5.77, 7.50) the chase camera sat inside the dark-teal rock face and the whole frame was a flat dark-teal wall except the HUD (`11`, capture `build/qa/539/work/chk6-02.png`, 12:12:51 UTC). The next stop at (7.95, -1.04) was normal, and the same spot on the way back with the child facing south was normal (`chk6/04.jpg`). Not reproduced a second time; not fixed.
- Note, not a defect: the Mossy Puff intro line ("This is a Mossy Puff…") was narrated 4 times in ~58 s while walking the far bank and back (each Puff passed introduces itself); captions cleared between them.

## 4. Oddities seen but not fixed

- **D26** (above): pill names the sluice handle while the reticle is on the wheel near the sluice. Click still works.
- **D27** (above): one flat dark-teal chase-camera frame at the crossing's far-bank landing.
- Paddle 2 is easy to miss from the wheel: it lies among the grass at the tower base, behind the tower from the wheel side, and the prompt appears only inside 4.6 m. Not a defect (it was found and clicked), but a child may walk past it.
- The `Q` Leafwhisk hint line "The Leafwhisk! Hold zap near leaves and they will swirl right up." played again at the first `Q` in Falls, as in 11.89.
- The Sunbeam Meadow arch banner appears while the card still says The Counting Falls when walking up to the arch from the Falls side.

## 5. What a child would hit

- D23, D24 and D25 are gone by hand: the lantern words read fully, the sluice handle opens from the wheel side with the Leafwhisk, the finished wheel lets the aim through, and paddles 1 and 2 pick up and fit with a Leafwhisk click.
- The pill can say "Repair the wheel to move this handle" at the wheel when the child stands near the sluice (D26); the click still works, so it only misleads.
- The chase camera can fill the screen with dark teal for one stop at the far-bank landing (D27).
- Paddle 2 needs a close look at the tower base; the "2" card is visible once the child faces the tower from the south.

## 6. Frame rate seen

Report `fps=` (windowed D3D12 1200x690 at (0,0)):

| Zone / state | fps | process ms | draw calls | objects |
| --- | --- | --- | --- | --- |
| Meadow, fresh opening load-in | 60.0 | 16.71 | 902 | 1243 |
| Hollow, at the lantern station | 60.0 | 16.49–16.69 | 86–391 | 396–572 |
| Falls, wheel side / sluice | 60.0 | 16.5–17.0 | 235–347 | 568–724 |
| Falls, behind the wheel (whisk out) | 60.0 | 16.5–16.6 | 339–449 | 769–853 |
| Falls, walk on (captures 01–06) | 59–60.0 (112–120 when facing the cliff/arch) | 8.4–17.0 | 68–292 | 413–815 |

No frame rate was measured on the 7-inch screen or on a low-power handheld.

## 7. Not proven

- No gamepad and no touch by eye (keyboard/mouse only).
- Nothing heard by ear: captions, the prompt pill and the dev narration report only.
- The 7-inch screen was not tested.
- D26 was seen once by hand; D27 once by hand; neither was repeated.
- Paddle 3 was not re-picked in this piece (it was clicked by hand in 536 on 11.89; 11.90 packed probe covers all three).
- The full Meadow → Grove → Falls → Words → Peaks → Cove playthrough was not walked; the Starberry beyond the crossing was not collected.
- D17, D18 (beyond the D27 repeat), D8/D9, the water notes and the answer order were not retested.

## 8. Stills

`docs/qa/539/stills/` (1200x690):

- `00-title.png` — title card of the fresh launch.
- `01-meadow-lookaround.png` — fresh Meadow opening load-in, first look-around capture.
- `02-lantern-stones-front.png` — lantern station from the front: `moon`, gold star card, `moth`, all clear.
- `03-sluice-handle-whisk-aim.png` — wheel side, Leafwhisk out, reticle on the sluice handle, pill `Pull the sluice handle`.
- `04-sluice-handle-clicked-open.png` — after the `E` click: crossing open, caption "Splash! The crossing is open…".
- `05-paddle1-picked-up.png` — paddle 1 picked up, "1" card in the whisk.
- `06-paddle1-fitted.png` — paddle 1 fitted, card `Find paddle 2 • 1 / 3 fitted`.
- `07-paddle2-picked-up.png` — paddle 2 picked up, "2" card in the whisk.
- `08-paddle2-fitted.png` — paddle 2 fitted, card `Find paddle 3 • 2 / 3 fitted`.
- `09-behind-wheel-aim-through-whisk-out.png` — behind the finished wheel, aim reaches the sluice handle (first person, Leafwhisk out).
- `10-behind-wheel-clicked-open.png` — after the click from behind the wheel: crossing open.
- `11-camera-clip-falls-far-bank.png` — the flat dark-teal camera clip at the far-bank landing (D27).

Work captures and helpers: gitignored `build/qa/539/work/` (60 check-1 captures in `chk1/`, walk captures in `chk6/`, console captures, `d26-pill-wheel.png`).

## 9. State at the end

- Committed on `godot-development` with the record, stills, `HANDOFF.md` and `MISSION_STATE.md`; no code change. Game closed; scratch in `%TEMP%\sh539-walk`; Desktop untouched.
