# Piece 551 — hand test of `godot-alpha.11.92`

Date: 23 December 2026. Branch `godot-development`, start HEAD `87dfc80` (pulled, tree clean). Walk window 07:27 → 08:43 UTC (76 min; target 90, hard stop 110). QA record, stills and handoff files only. No gameplay, art, scene, prompt, click box, perf bar or version changed; `godot/VERSION` stays `godot-alpha.11.75`; no export, no build. No defect was fixed here.

## 1. Result

| # | Check | Result | Stills |
| --- | --- | --- | --- |
| 1 | Boot, title, Play, first frame, 60 s standing + walking fps; 1280x720 once | **PASS** | `01`, `02`, `17`, `18` |
| 2 | Hub first puzzle, three sunbeams from the screen alone | **PASS (3 guesses)** | `03`–`10` |
| 3 | Lands in order (Grove, Falls, Words, Peaks, Hollow, Cove) | **STOPPED IN GROVE** — Grove entered by the real arch, letter S freed, stopped at letter U | `11`–`16` |
| 4 | Falls wheel and Wick's bench, one normal press each | **NOT REACHED** | — |
| 5 | Closing card from a finished run, reload after it | **NOT REACHED** (ended save loads; card not opened by hand) | `18` |
| 6a | D8 and D9 by hand and by probe | **D9 PASS (hand + probe); D8 probe PASS, by hand FAILED → D28** | `13`, `16` |
| 6b | Peaks and Hollow water rule | **NOT CHECKED** (lands not reached) | — |
| 6c | 529 §5 silent blocks | **NOT CHECKED** (none of the places reached) | — |

**3 checks passed, 1 stopped the walk, 2 not reached; 1 new defect: D28.** D29 and up are unused.

## 2. Build, saves and tools

- Build under test: `C:\Users\error\Desktop\StarlightHollow-11.92-2026-12-22`, copied to `C:\Users\error\freebuff\build\qa\551-scratch`; the Desktop copy was not changed. EXE SHA-256 `1fe7ba3e0ad9b1f998b92285808479da3dacc551b8ec06dd5858385d59fdb224` (Desktop and scratch copies equal), `BUILD.txt` `godot-alpha.11.92`, 208,654,320 bytes, `2026-12-23 07:11 UTC`.
- Window: `StarlightHollow.exe --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0` (window rect (-11,-45)-(1211,701)). 1280x720 pass: `--resolution 1280x720 --position 0,0` → window 1942x1100, i.e. a 1920x1080 client: this desktop is 1920x1080 at 150 % scaling (logical 1280x720), so Windows sizes the 1280x720 window to the whole work area (oddity 3).
- Saves: dev profile in the scratch copy (`data/developer.enabled`). Checks 1–3 ran on a fresh no-save launch. For the 1280x720 pass a copy of the 543 `closing` fixture was put in the scratch save slot (finished run, `ended: true`, five stars, zone `hollow`); the hand-walk save was kept at `data/fixtures/551-hand-grove.json` (scratch only).
- Input: real keys and relative mouse moves through `godot/tools/qa/windows/mouselook.ps1` wrapped by a local script (`build/qa/551-work/act551.ps1`), window capture by a local script, previews by a local viewer. The dev console (tilde) was used for `report` and `inspect` only. No progress, teleport, questreset or unlock command was typed.
- Probe: `qa_526_clarity` on the repo tree (`godot/tools/qa/windows/qa.ps1 -Scenario tools/qa/qa_526_clarity.gd -Out build/qa/551/clarity`), engine `Godot_v4.7.2-stable_win64_console.exe`, 1280x720 window. Raw captures: gitignored `build/qa/551/work/` and `build/qa/551/clarity/`.

## 3. The checks

### Check 1 — Boot, title, Play, first frame, frame rate: PASS

- Fresh launch: title card, real click on Play at desktop (281, 367), first frame = fresh Sunbeam Meadow: card `SUNBEAM MEADOW / Free Mossy Puff from the sleepy vines / 0 of 3 sunbeams lit`, caption "Light it and the path opens. That is all." (`01`, `02`).
- **Conditions:** windowed D3D12 1200x690, 60 Hz vsync, dev profile, fresh scratch copy, desktop otherwise idle.
- **Standing still 60 s in the first frame** (`report` at T+15/30/45/60 s):

| T | fps | process ms | physics ms | draw calls | objects |
| --- | --- | --- | --- | --- | --- |
| +15 s | 60.0 | 16.75 | 1.32 | 902 | 1243 |
| +30 s | 59.0 | 16.87 | 1.56 | 902 | 1330 |
| +45 s | 60.0 | 16.69 | 0.37 | 905 | 1390 |
| +60 s | 60.0 | 16.53 | 1.89 | 904 | 1468 |
| +81 s | 60.0 | 16.61 | 1.32 | 904 | 1468 |

  No spike: no reading below 59.0 and no process time above 17.0 ms while standing.
- **Walking** (40 reports over the whole 1200x690 run, hub and Grove): 59.0–60.0 fps, process 16.47–17.20 ms, draw calls 168–905, physics 0.23–1.94 ms. The four 59.0 readings were single samples (16.70–17.20 ms), each followed by 60.0; no repeatable spike seen.
- **1280x720 once** (`17`, `18`): the window came up at 1920x1080 (see §2). Title laid out normally, Play clicked at desktop (442, 575) → Lantern Hollow at night (the finished-run save loaded): card `The Wishing Lights • Lantern Hollow / Play the bells or explore the Hollow / ♥♥♥♥♥ • ✦ 148`. One report there: `fps=60.0 process=16.81 ms physics=1.08 ms draw_calls=457 objects=721`.

### Check 2 — Hub first puzzle, screen alone: PASS

Fresh Meadow save at 1200x690, third person, real keys and mouse.

| Step | What the screen said | What I did | Guess? |
| --- | --- | --- | --- |
| 1 | Card `Free Mossy Puff from the sleepy vines`; strip `Q: Leafwhisk tickles vines`; caption "Light it and the path opens. That is all." | Walked to the vines; `Q` put the Leafwhisk out | **Yes** — the vines sit among the market stalls and the tent hides the camera from the path; walked past them first (`03`, `04`) |
| 2 | — | Arrived in the reach ring at the vines with the Leafwhisk out: Mossy Puff came free on arrival (no further click or hold needed), Leafwhisk stowed itself, save `mossy-home` | No |
| 3 | Card `Zap Mossy Puff to wake the sunbeam`; strip `Click: zap Mossy` | Searched the stalls for Puff at home (4.6, 9.4); put the ring on Puff and one `E` click → 1 of 3 | **Yes** — Puff is small between the stalls; about 20 min to find it (`05`, `06`) |
| 4 | Card `Catch the floating sunbeam`; strip `Space: jump` | Walked under the wisp at (5.6, 13.2), `Space` → 2 of 3 | No (`07`, `08`) |
| 5 | Card `Look up and zap the golden bud`; strip `Click: zap bud` | Bud is high in the Star Tree crown; from right under the trunk the view stops below it; stepped back to about 7 m, `E` clicks → 3 of 3 → caption "The Grove Arch is awake! Walk through when you are ready." and card `The lands are open! Follow an arch` | **Yes** — had to work out that the bud needs a step back (same snag as 543) (`09`, `10`) |

- Saves: `discoveries` `meadow-sunbeam-mossy`, `meadow-sunbeam-trail`, `meadow-sunbeam-root`, rev 20, `grove` arch open.
- The prompt pill at the bottom did not appear in the hub captures; every step was read from the task card and the control strip, which always named the next action. The prompt pill does appear at Letterlings (check 3).

### Check 3 — Lands in order: STOPPED IN GROVE

- **Meadow → Grove by the real arch:** walked from the hub through the Grove arch at (-30, -16): zone `grove` at (0, 32) (`11`, `12`). Load-in card `LETTERLEAF GROVE / Find 3 letters and open the Sun Arch / Letters 0/3`, caption story-grove-arrive.
- **Letter S (vines bower at -19, 9):** (`13`, `14`, `15`)
  - Stowed: pill `Q  Leafwhisk  •  then Click: free the letter S`. With the Leafwhisk out: pill `Click  zap the letter S free`.
  - A stowed (blaster) click is refused with the whisk hint — correct.
  - With the Leafwhisk out, several `E` clicks at 1–4.5 m missed: the ring sat a few pixels off the egg (third-person camera behind the child, egg low in the frame) and the aim ray is the centre ray. From 4.2 m south of the egg, facing north, ring on the egg, one `E` click freed it: card `Carry the letter S to the Sun Arch / Letters 1/3`, save `rescue-grove-letter-s`, rev 26 (`15`). Time on this one rescue: about 8 minutes.
- **Letter U (fallen-log den and treadle at 24, 19): the walk stops here — see D28** (`16`).
  - Carried S to the letterling U. Standing 1.1–2.0 m beside it: no prompt pill appears. Pressed `R` (Listen) there: the game spoke a Meadow puzzle hint ("Mmm... oss... moss. Say it with me, then zap the stone..."), not the letter caption.
  - Backed off to 2.9 m and 4.8 m, facing it from north and from south: still no pill.
  - `inspect` with the reticle on the letterling: hit `.../grove-letter-u/@StaticBody3D@3460`, script `res://world/zap_target.gd`, layer 2, box `point=(24.447, 1.975, 18.524)` — the ray was on the U letterling's own target.
  - Not done: the treadle lever, freeing U, N, the Sun Arch placements, the Starberry. Falls, Words, Peaks, Hollow (on foot) and Cove were not entered.

### Check 4 — Falls wheel and Wick's bench: NOT REACHED

The walk stopped in the Grove. No press was made at the wheel or the bench.

### Check 5 — Closing card and reload: NOT REACHED

- The finished-run state does load: the 543 `closing` fixture (`ended: true`, five stars, zone `hollow`) opened at Lantern Hollow at night with card `The Wishing Lights • Lantern Hollow / Play the bells or explore the Hollow / ♥♥♥♥♥ • ✦ 148`, fps 60.0 (`18`).
- Walked from the Hollow spawn (0, 31) toward the celebration book at (-3.9, 8.4) at night: reached (-2.35, 5.76); the view showed dark ground and trees only and the book was not found before the time stop. The closing card was not opened by hand and no reload-after was done.

### Check 6a — D8 and D9: D9 PASS, D8 probe PASS / by hand FAILED → D28

- **What they are (526 §3):**
  - **D8 — prompt and Listen name what is missing.** With the letter S carried beside the next sleeping letterling (U), the prompt must read `✦  Place the letter S in the Sun Arch first` and `R` must caption `Place the letter S in the Sun Arch first.` (both instead of "Find the letter S first"). Source: `island_quest.gd` `_authored_rescue_prompt`, `grove_story.gd` `listen`.
  - **D9 — south aisle to the Sun Arch cleared.** No frame or scatter tree in the Grove's south aisle (`abs(x) < 5.6`, `16.5 < z < 33.5`), the arch sockets answer the aim ray from south stands and the arch is on screen from the south path (four frame trees moved to `(±8.6, 26.2/26.0)` and `(±8.4/8.9, 15.2/15.0)`).
- **By hand:**
  - D9: from (0, 19) just south of the Sun Arch the arch is fully visible, nothing in the way (`13`) → **PASS by eye**.
  - D8: beside the U letterling with S carried, no prompt and no caption appeared (D28) → **FAILED by hand**.
- **By probe** (`qa_526_clarity`, 81 checks, **0 failures**, exit 0, log `godot/build/qa/551/clarity/qa_526_clarity.log`):
  - `G526 D8_PROMPT text='✦  Place the letter S in the Sun Arch first'` (carrying `grove-letter-s`, standing 4.0 m south of the U node, first person).
  - `G526 D8_LISTEN lines='Place the letter S in the Sun Arch first.' gap=4.00 carrying=grove-letter-s` (after a real `R` tap).
  - `G526 D9_TREES aisle=0 nearest_south_frame=8.68 list=[]`; `G526 D9_RAYS blocked=[]`; arch on screen from the south path, sockets answer from five south stands.
- **Verdict:** D9 holds (hand and probe). D8's wording is in the build and the probe gets it in first person at 4.0 m, but in the default third-person hand walk beside the letterling it is silent → D8 stays open with D28.

### Check 6b — Peaks and Hollow water rule: NOT CHECKED

- **The rule (508 §4):** "Open water is not walkable; the bank edge stops the child softly." Meadow pond and Cove sea have a guard; the Falls hub pool guard came in 11.87 (D13). 525 recorded that only Meadow and Cove had a guard in code; 528 recorded the water rule in Peaks and Hollow as not checked by hand.
- This walk did not reach Peaks, and the Hollow was seen only at night for under a minute on the 1280x720 pass (no water edge stood in or near). No evidence added either way.

### Check 6c — 529 §5 silent blocks: NOT CHECKED

None of the §5 places (Falls wheel, Glade choice posts, Cove lens, Star Tree key, sluice handle, Hollow lanterns and celebration book, lessons, stations, sun clock, sky writer, side toys) was reached in the Grove. Carried unchanged from 543: not checked by hand on 11.92.

## 4. New defects

### D28 — Grove, letter U beside the log at (24, 19): no prompt and no Listen caption while S is carried (MEDIUM, soft stop)

- **What I did:** freed S at the vine bower, carried it to the U letterling, stood 1.1–4.8 m from it facing it (north and south sides), Leafwhisk in hand and stowed; pressed `R` at 1.5 m; checked the aim with `inspect`.
- **What happened instead:** the prompt pill stayed empty at every distance and both whisk states; `R` gave a Meadow puzzle hint ("Mmm... oss... moss...") instead of the letter caption; `inspect` showed the reticle ray was on the U letterling's own target (`grove-letter-u`, layer 2, box top 1.975 m).
- **Where:** Letterleaf Grove, the fallen-log den at (24, 19); `island_quest.gd` `nearby_prompt` / `_authored_rescue_prompt` and `grove_story.gd` `listen` read but the cause was not diagnosed. The probe `qa_526_clarity` at the same letterling (first person, 4.0 m south) does get both lines, so the difference is in the hand state (third person, 1.1–4.8 m) and not in the wording.
- **Still:** `16` (`49-near-u.png`: the child on the U letterling, card `Carry the letter S to the Sun Arch / Letters 1/3`, empty prompt band; the lever ring and the log in view).
- **How bad for a child:** soft stop. The child carries S, walks to the next letterling, sees no prompt and hears a lesson hint; nothing says "place the letter S in the Sun Arch first", and I did not find a way to free U from there.

## 5. Oddities seen but not defects

1. **`active=false` in every `report`**, even while walking; walking, clicking and aiming all worked.
2. **Prompt pill absent in the Meadow hub** captures: the card and the control strip named every step; the pill showed at the Grove letterlings.
3. **1280x720 window opens at 1920x1080 here.** `--resolution 1280x720` on this 1920x1080 desktop at 150 % scaling gives a 1942x1100 window; title, menu and HUD laid out normally and Play worked at desktop (442, 575).
4. **Whisk rescue aim is fiddly in third person.** The letter S took about 8 minutes and many clicks because a small offset of the ring on a low, close egg misses; the probe also documents that the aim ray is the centre ray while the ring is near the egg.
5. **Mossy Puff came free on arrival** at the vines with the Leafwhisk out, without the held click 543 saw; not treated as a defect.

## 6. What a child would hit

- Hub: the puzzle is guided step by step on the card and strip; the three guesses are finding the vines, finding Puff among the stalls (the long one), and stepping back from the Star Tree for the golden bud.
- Grove: the letter S rescue needs the Leafwhisk out and a click with the ring on the egg; a few pixels off and nothing happens and the game says nothing about the miss.
- Grove: at the letter U with S carried the screen is silent (D28) — the child who follows the card to the next letter finds nothing to do there.

## 7. What is still not proven

- Letter U and N rescues (treadle, spring), the Sun Arch placements, the Grove Starberry; Falls, Words, Peaks, Hollow (on foot) and Cove starts to finish.
- The Falls wheel and Wick's bench: one normal press each, mouse on target.
- The closing card opened by hand and a reload after it.
- D8 by hand in the default third-person view (probe passes in first person).
- The water rule in Peaks and Hollow (or any land other than those of earlier walks).
- Every 529 §5 silent-block place.
- Pad, touch, audio by ear, 7-inch/Ultrawide, any resolution above the 1920x1080 window here.
- Frame rate in Falls, Words, Peaks, Hollow, Cove on this build.

## 8. Stills (`docs/qa/551/stills/`)

| Still | Shows |
| --- | --- |
| `01-boot.png` | Title card, 1200x690 |
| `02-first-frame.png` | First frame, fresh Sunbeam Meadow, card `0 of 3 sunbeams lit` |
| `03-vines-approach.png`, `04-at-vines.png` | Vines among the market stalls, Leafwhisk out |
| `05-puff-at-home.png`, `06-sunbeam-1-of-3.png` | Puff at home; card after the zap (1 of 3) |
| `07-wisp.png`, `08-sunbeam-2-of-3.png` | Under the wisp; after the jump (2 of 3) |
| `09-bud.png`, `10-lands-open.png` | Golden bud in the Star Tree; card `The lands are open! Follow an arch` |
| `11-grove-arch-approach.png`, `12-grove-loadin.png` | Grove arch at the Meadow edge; Grove load-in card |
| `13-grove-south-arch.png` | D9 by hand: the Sun Arch clear from the south aisle at (0, 19) |
| `14-s-aim.png` | Whisk rescue of S: ring near the egg, card 0/3 |
| `15-s-rescued.png` | Card `Carry the letter S to the Sun Arch / Letters 1/3` |
| `16-near-u.png` | D28: child at the U letterling, S carried, prompt band empty |
| `17-1280-title.png`, `18-1280-hollow-after-play.png` | 1280x720 launch (1920x1080 window): title; Hollow after Play from the ended save |

## 9. State at end

- Scratch save: `closing` fixture loaded for the 1280x720 pass (Hollow, ended state); hand-walk save kept at `data/fixtures/551-hand-grove.json` (grove, S carried, `rescue-grove-letter-s`, rev 26).
- Probe output: `godot/build/qa/551/clarity/` (gitignored): `qa_526_clarity.log` 81 checks / 0 failures, stills `526-grove-carry-s-prompt.png`, `526-grove-south-arch.png`, `526-grove-south-east-arch.png`.
- Tree: only `docs/qa/551/`, `HANDOFF.md`, `MISSION_STATE.md` changed. Next piece: a fix pass for D28 (and a hand re-walk of the Grove from U to the end), not a build.
