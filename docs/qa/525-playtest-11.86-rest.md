# 525 — live hand walk of `godot-alpha.11.86`, Tallybrook Falls to the ending (rest of 524)

22 December 2026, UTC clock. Piece ran 03:13–04:05 UTC (target 100 min, hard stop 110). No game
code, art, scene, audio, perf number, ceiling or test was edited. No build or export was made.
No suite was re-run. The Desktop folder was never launched and never edited (scratch copy only).

**Result: Tallybrook Falls NOT finished. The three paddles were found, carried and fitted by
hand (03:21–03:33 UTC) and the sluice was opened (03:33:47 UTC), but the Falls Starberry was
not found or taken in 18 minutes of searching (D11). Storysong Glade was entered at 03:50:32 UTC
and walked for ~8 minutes: no goal card, no spoken line and no caption appeared, and no story
page was taken (D14). Sunbeam Meadow was crossed to its arch hub only (03:58–04:00 UTC).
Pattern Peaks, Lantern Hollow, Pebblecount Cove, the ending, the closing card and any closing
voice line were NOT reached. No frame rate was measured. No pink or full-screen colour flash
was seen in 189 captures. The water rule was tested in a second land: Tallybrook Falls hub pool
is open water and walkable (D13).**

## 1. Build, seal and walk copy

- Build walked: the Desktop stamp `C:\Users\error\Desktop\StarlightHollow-11.86-2026-12-21`
  (same build as 524).
  - 12 top-level entries, `du -sb` 231,551,145 bytes; `sha256sum -c SHA256SUMS` 37/37 OK
    (checked 03:13 UTC).
  - `StarlightHollow.exe` SHA-256
    `ec19f4c76716b4030c6529cb9a1d35e72adc69d1e292ff2e7088edd92fd3bb3a` (equal to the 523/524
    record and to the scratch copy). `BUILD.txt`: `godot-alpha.11.86`.
  - `seal_check.ps1 -Seal '<folder>'`: exit 0, `SEAL LOGS OK`.
- Walk copy: `%TEMP%\sh525-walk` (`/tmp/sh525-walk`), copied from the Desktop folder, then the
  524 scratch `data\` (saves + logs) copied in. Start save: `zone = falls`, `stars = ["grove"]`,
  `story` with `star-planted`, all three Grove letters placed and the 524 paddle-1 work not yet
  done (`placed = []`). Nothing from 524 was redone.
- Launch flags: `--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`.
  One launch this piece (pid 25932, 03:14 UTC).
- Input: only `godot/tools/qa/windows/mouselook.ps1` (`focus`, `key`, `move` with `-Steps` in
  16-px steps) plus the window grab `build/qa/525/work/cap.sh`. Captures: **189 PNG + JPG
  previews** in gitignored `build/qa/525/work/`; **30 committed** at `docs/qa/525/stills/`.
  Clock (UTC) is in every capture name.
- Branch `godot-development`, pull "Already up to date", start HEAD `0742ea1`, tree clean.

## 2. What happened, in order

| UTC | What happened |
| --- | --- |
| 03:14 | Title `031404-title.png`, `Enter` → Falls load-in `031423-falls-loadin.png`: card `The Counting Falls • Tallybrook Falls / Find paddle 1 • 0 / 3 fitted`, hearts, `✦ 33`; caption "Find paddles one, two, and three. Fit them to the counting wheel in that order." |
| 03:17 | `V` to first person (child view), blaster in hand. |
| 03:21:04 | **Paddle 1 taken**: brown paddle on the tan arch at the west bank of the blue splash pool, blue arc + `1` card; prompt `✦ Pick up paddle 1` within 4.6 m; `E` (`032106-p1-take`). Card `Carry the 1 to the Counting Wheel`. |
| 03:24:44 | **Paddle 1 fitted** at the counting-wheel stand (0,18) — the small stand with plaques 1-2-3, not the big mill wheel: `E` aimed at the stand (`032446-fit1-done6.png`): card `Find paddle 2 • 1 / 3 fitted`, plaque 1 green, caption "That paddle fits! Find the next glowing number." |
| 03:25–03:29 | Searched for paddle 2 (data: at (9,23)). `R` once (03:28). Found at 03:29: the paddle lies in the white dish/pool of the cream tower east of the stand, blue arc + `2` card (`032909-p2-aim.png`, `033134`-series). **Paddle 2 taken 03:29:23** (`032925-p2-take.png`). About 4.5 min, 4 walks and 2 pans. |
| 03:30:08 | **Paddle 2 fitted** (`033010-fit2-done.png`): card `Find paddle 3 • 2 / 3 fitted`. Paddle 3 is visible from the stand at the berry lesson by the pond (blue arc + `3`). |
| 03:31:12 | **Paddle 3 taken** (`033114-p3-take2.png`). Card `Carry the 3 to the Counting Wheel`. |
| 03:32:49 | **Paddle 3 fitted** (`033250-fit3-try2.png`): card `Pull the sluice handle`, caption "The wheel is turning! Pull the golden handle to send water along the crossing." One `E` at the wrong angle first (hit a curio line), then right. |
| 03:33:47 | **Sluice handle pulled** (`033335-sluice-near.png` prompt `✦ Pull the sluice handle`, `033351-sluice-open.png`): save `gates = ["falls-mill-sluice"]`, `story` gains `wick-honey`, card `Find the Starberry`, caption "Splash! The crossing is open. The Starberry is on the far bank." |
| 03:33–03:51 | **Starberry hunt — failed (D11).** Walked the crossing deck to the far bank (03:34, `033404-crossing-face.png`, `033713-berry-cross3.png`), swept the north bank both ways (03:34–03:38), then followed the only goal marker on screen: a pale lavender-grey 15 m light column with pale rings (`033958-pan5`, `034024`, `034035-berry-go2.png`). It rises behind / above the tall cream tower east of the hub (the tower next to the 5-signs lesson pad). Walked to the tower base and stood inside the pale ground ring: `034219-berry-go10.png`, `034442-tt3.png`, `034701-cx4.png`. Looked up the column (`034458`), pressed `E` at the ring (`034531`), walked all four sides of the tower (03:44–03:49). **No orb (the rose Starberry ball), no prompt and no pickup ever appeared.** `stars` stayed `["grove"]`. |
| 03:50:32 | Walked through the arch at the hub (sign above it; holder with the yellow ribbon, `035000-arch4.png`): **Storysong Glade entered** (`035032-arch-pass.png`). Zone `words`; `✦ 13`; pink sky. |
| 03:50–03:57 | Walked the entry path to the village (the big tree, stalls, the giant bee, big dark sign boards at the top): `035049-glade1.png`, `035136-glade3.png`, `035158-glade4.png`, `035242-glade6.png`, `035348-glade12.png`. **No card, no caption, no prompt in any of the ~45 captures.** `R` pressed 3 times: no line and no marker appeared. The only quest-like object seen was a pale-yellow tilted square card (0.4–0.7 m) floating by the west arch (`035656-page2.png`): it shows no readable picture from 5–10 m. Two large pale-yellow egg-shaped objects hover by the arch signs (`035736-pt1.png`, `035746-pt4.png`). |
| 03:57 | 360° pan in the Glade: arches with big name boards `Letterleaf Grove`, `Tallybrook Falls`, `Sunbeam Meadow`; one arch with a gold ring open (walked through it at 03:58) and one arch with a violet lattice gate (`035736-pt1.png`, `035746-pt4.png`). |
| 03:58:16 | Back in **Sunbeam Meadow** (arch hub, `035815-back1.png`): HUD shows `✦ 14` only; **no task card (D5 again)**. Walked among the stalls and the north arches (`035833-grove-hub.png`, `035855-grove-in.png`): no card in any Meadow capture. |
| 04:00–04:05 | Stopped the walk for the record. Game closed; record written. |

## 3. Lands and the ending

| Land | Entered | Finished? | Time | Notes |
| --- | --- | --- | --- | --- |
| Tallybrook Falls | 03:14:23 (from 524 save) | **NO** | 03:14–03:50 (36 min) | 3/3 paddles found, carried and fitted by hand; sluice opened 03:33:47; **Starberry not obtained** (D11). |
| Storysong Glade | 03:50:32 | **NO** | ~8 min | No goal card, no line, no caption; no page taken (D14). Goal not clear in 30 s. |
| Sunbeam Meadow | 03:58:16 (hub only) | n/a (already done in 524) | ~2 min | No task card (D5 again). |
| Pattern Peaks | not entered | no | — | — |
| Lantern Hollow | not entered | no | — | — |
| Pebblecount Cove | not entered | no | — | — |
| Ending / closing card / closing voice line | not reached | no | — | Ending needs all five Starberries (`star_order` = grove, falls, peaks, words, cove); Falls was not taken. |

### Tallybrook Falls — the three paddles

- Paddle 1: visible from the stand (blue arc + `1`), prompt at 4.6 m, taken 03:21:04, fitted 03:24:44.
- Paddle 2: **not visible from the stand**. Found after ~4.5 min in the cream tower's dish to the east-north-east (about (9,23)); the blue arc + `2` card is clear once you face it (`032909-p2-aim.png`). Taken 03:29:23, fitted 03:30:08.
- Paddle 3: in plain view from the stand at the berry lesson by the pond (blue arc + `3`), taken 03:31:12, fitted 03:32:49.
- Fitting: `E` with the blaster aimed at the small counting-wheel stand at (0,18); the big golden mill wheel is the landmark and does nothing.

### Storysong Glade — what read and what did not

- Load-in `035032-arch-pass.png`: pink sky, village ahead, HUD `✦ 13`, legend. **No title, no goal, no caption** in the first 30 s or later.
- Arch boards read `Letterleaf Grove`, `Tallybrook Falls`, `Sunbeam Meadow` from the Glade side (`035746-pt4.png`); one board at the top is cut off by the frame edge at 1200x690.
- Clutter: the plaza around the big tree is dense — market stalls with fruit, barrels, fences, a bridge, a giant bee on a bench, the oversized dark sign boards, sun-face discs, lanterns, rows of picture posts. The brown log lies across the tree root (`035242-glade6.png`); from close and above it looks like it floats, from the side it rests on the ground (not filed).
- Flicker or colour flash: none seen. The pink sky is the zone's own dusk palette, constant in every capture.

## 4. Water rule in a second land (Tallybrook Falls)

**Tallybrook Falls hub pool is open water and the child walks in it.** `031754-p1-1p-down.png` and `031810-p1-1p-south.png`: the child stands in the blue splash pool at the berry lesson; the pool's rim, a café table, a fence and a ladder stand in the water and the child walks among them. No bank stop, no prompt, no caption ("splash" line) shown. Seen every time the child walked that way (at least 3 captures: `031754`, `031810`, `031936`). The Falls stream channel is crossed on the sluice's wooden deck only while the gate was shut; after the sluice opened the deck and channel are shallow blue water boards side by side — not tested by walking into the channel.

Code note (read only, no edit): water guards exist only as `PondEdgeGuard` (Meadow, `meadow_world.gd:2208`) and `CoveSeaEdgeGuard` (`island_runtime.gd:3809`); there is no Falls water guard. So the 524 note "Falls hub stream is crossable" is answered plainly: **it is open water, not a marked shallow crossing** (D13, Medium).

## 5. Old defects re-checked this session

| Id | What it is | This session (525) | How often |
| --- | --- | --- | --- |
| D5 | No task card in Sunbeam Meadow | **Shows again.** In the Meadow arch hub 03:58–04:00 UTC the HUD is `✦ 14` + legend only, no title, no goal (`035815-back1.png`, `035833`, `035855`, `g1`–`g3`). | Every Meadow capture (7). |
| D6 | Star Seed plant spot has no prompt; whisk swings silently | **Not re-checked.** The seed is already planted (`star-planted` in the save); the plant state needs a carried seed. | — |
| D8 | Prompt reads `✦ Find the letter S first` while S is carried | **Not re-checked.** The Grove was not reached; all three letters are placed in this save. | — |
| D9 | Foliage hides the Sun Arch from the south | **Not re-checked.** The Grove was not reached. | — |
| D10 | Narration log not flushed during the session | **Did not recur.** `%TEMP%\sh525-walk\data\logs\narration-1797909236.log` = 24,576 bytes, 149 lines (148 `falls`, 1 `boot`), written during the session (last entry 32:58 = 03:46:40 UTC). | — |

## 6. New defects

### D11 (game, CLARITY, severity HIGH — blocker for this walk) — Falls Starberry cannot be found or taken from the screen

- What I did: sluice opened 03:33:47, card changed to `Find the Starberry`, caption "Splash! The crossing is open. The Starberry is on the far bank." Walked the crossing deck to the far bank twice; swept the north bank (03:34–03:38); followed the pale light column and its rings to the cream tower east of the hub; stood inside the pale ground ring at the tower base (`034442-tt3.png`); looked up the column (`034458`); pressed `E` on the ring (`034531`); walked round all four faces of the tower (03:44–03:49).
- What I saw: one 15 m pale lavender-grey translucent column with pale rings, washed out against the sky, rising from behind / above the cream tower (`034035-berry-go2.png`, `034219-berry-go10.png`). **No rose-coloured orb, no label, no `✦` prompt, no pickup** at the ring or anywhere on the far bank. `stars` stayed `["grove"]`, the card stayed `Find the Starberry`.
- How many times: 18 min (03:33–03:51), about 15 approaches, 2 crossings, every angle of the tower.
- Repeats: yes, every approach; not tested in another land.
- Not proven: whether the berry is unreachable by design (code: `_place_berry` sets `at.y = _ground_at(at.x, at.z)`, a layer-1 raycast from y=60 down, and the pickup is `explorer.position.distance_to(berry.position) < 2.3`; a solid over the `berry_unlock` point (6.8, 7.9) would lift the berry out of reach — not verified in a run). Classified as a clarity/blocker defect because the goal marker cannot be told apart from a portal beam and nothing on screen shows what to do.

### D12 (game text / captions, severity LOW) — the current goal line re-speaks every ~30 s, and the sluice line kept repeating for 13 min

- What I did: read the 525 narration log only (I cannot hear; captions match the log lines seen on screen).
- What I saw: `chapter92-wheel-guide` ("Find paddles one, two, and three. Fit them to the counting wheel in that order.") signalled 29 times, from 0:16 to 18:47 (every ~29 s). `chapter92-sluice-opened` ("Splash! The crossing is open. The Starberry is on the far bank.") signalled 21 times, from 19:57 (03:33:42) to 32:58 (03:46:40), every ~30 s; the caption box was on screen in captures `033932`, `034024`, `034154`, `034724`, `035000` and others.
- Repeats: yes, on a ~30 s nudge timer. The caption box sits at the bottom centre and covers the legend area line.

### D13 (game, water rule, severity MEDIUM) — Tallybrook Falls hub pool is open water and walkable

- What I did: walked the hub at the berry lesson and the Splash Puff end of the blue pool (03:16–03:20 UTC).
- What I saw: the child walks in the blue water; a café table, its cups, a fence and a ladder stand in the water (`031810-p1-1p-south.png`). No bank stop, no prompt, no splash caption.
- How many times: every time (3 captures: `031754`, `031810`, `031936`). Repeats: yes.
- Against the rule written for 508: "Open water is not walkable; the bank edge stops the child softly." Only Meadow and Cove have a guard in code (read only).

### D14 (game, CLARITY, severity HIGH — blocker for this land) — Storysong Glade gives no goal and no line on entry; the page card reads blank from a distance

- What I did: entered Storysong Glade at 03:50:32 UTC, walked to the village and across the plaza (~8 min, ~45 captures), pressed `R` 3 times, looked at the only quest-like object (pale yellow square card by the west arch).
- What I saw: **no card, no caption and no prompt at any time** in the Glade; the narration log has no `words` entries at all. The HUD is `✦ 13`/`✦ 14` + legend only. (`meadow.gd`: `hud.adventure_hidden = island.id in ["meadow", "grove", "words"]`.) The page card at 5–10 m is a plain pale-yellow tilted square with no readable picture (`035656-page2.png`); two large yellow egg-shaped objects hover by the arch signs.
- How many times: every Glade capture. Repeats: yes.
- Not clear whether this is by design for the opening zones; filed because a no-audio player cannot learn the goal here any other way.

### T-525-1 (my toolcraft, NOT a game defect)

- First-person dead reckoning with no map or position readout: paddle 2 cost ~4.5 min, the Starberry hunt ~18 min, the Glade story stand was never found (I got into market stalls twice), and about 12 min went to re-finding arches in the Meadow hub. The `R` guide marker (honey bee) was not seen on screen in the Falls or the Glade, so I could not use it. An on-screen coordinate or a visible guide arrow in my toolcraft would have saved most of that time.

## 7. Frame rate, sound, flash

- **Frame rate: no frame rate was measured.** The build shows no FPS counter and I had no proper way to measure it in this piece.
- Sound: **I cannot hear this machine.** All sound notes come from captions on screen and the narration log only; nothing is claimed by ear.
- Narration log: `%TEMP%\sh525-walk\data\logs\narration-1797909236.log` (this session) was written during play: 149 lines, 148 `falls` + 1 `boot`; it holds the Falls lines only (03:14–03:46). The 524 log `narration-1797905109.log` (28,535 bytes) flushed at that game exit. D10 did not recur.
- Pink or full-screen colour flash: **none seen** in 189 captures. The Glade's pink sky and dusk haze are its constant palette, not a flash.

## 8. Proven and not proven

Proven by hand on Desktop `godot-alpha.11.86` (scratch copy):
- Falls: three paddles found, taken and fitted in order; wheel turns; sluice handle prompt and opening; save `gates = ["falls-mill-sluice"]`; card `Find the Starberry`.
- The Falls Starberry was not obtained in 18 min with the on-screen information only.
- The Falls hub pool is walkable open water.
- Storysong Glade entered from the Falls arch; no goal card, caption or prompt; one pale page card seen.
- D5 again in the Meadow arch hub; D10 did not recur.

Not proven / not done:
- Whether the Falls Starberry is reachable at all (D11) — needs a code read or a dev-mode position check.
- Whether the Glade story quest can be done (D14) and its pages' readability close up.
- D6, D8, D9 (not re-testable in this save state / not reached).
- Pattern Peaks, Lantern Hollow, Pebblecount Cove, the ending, the closing card, the closing voice line.
- Any frame rate. Any sound by ear. A second-land water test in Cove or Glade.

## 9. Stills (`docs/qa/525/stills/`, 30 PNG, 1200x690)

1. `031404-title.png` — title card.
2. `031423-falls-loadin.png` — Falls load-in, card `Find paddle 1 • 0 / 3 fitted`.
3. `031754-p1-1p-down.png` — first person in the hub (paddle 1 search).
4. `031810-p1-1p-south.png` — the child standing in the Falls hub blue pool (D13).
5. `032446-fit1-done6.png` — paddle 1 fitted, card `Find paddle 2 • 1 / 3 fitted`.
6. `032909-p2-aim.png` — paddle 2 in the cream tower dish, blue arc + `2`.
7. `032925-p2-take.png` — paddle 2 taken, card `Carry the 2`.
8. `033010-fit2-done.png` — paddle 2 fitted, card `Find paddle 3 • 2 / 3 fitted`.
9. `033114-p3-take2.png` — paddle 3 taken, card `Carry the 3`.
10. `033250-fit3-try2.png` — paddle 3 fitted, card `Pull the sluice handle`.
11. `033335-sluice-near.png` — `✦ Pull the sluice handle` prompt.
12. `033351-sluice-open.png` — sluice open, card `Find the Starberry`.
13. `033404-crossing-face.png` — the crossing deck and the opened sluice.
14. `033713-berry-cross3.png` — on the deck at the far bank.
15. `034035-berry-go2.png` — pale light column behind the cream tower (D11).
16. `034219-berry-go10.png` — the column and its rings at the tower.
17. `034442-tt3.png` — standing inside the pale ring: no orb, no prompt (D11).
18. `034701-cx4.png` — at the tower wall inside the ring: no pickup (D11).
19. `035000-arch4.png` — the arch out of the Falls with the yellow ribbon.
20. `035032-arch-pass.png` — Storysong Glade load-in.
21. `035049-glade1.png` — Glade entry view.
22. `035136-glade3.png` — Glade village.
23. `035158-glade4.png` — the big tree, the giant bee, the stalls.
24. `035242-glade6.png` — the log across the tree root.
25. `035348-glade12.png` — market stalls close up (clutter).
26. `035656-page2.png` — the pale square page card by the west arch (D14).
27. `035736-pt1.png` — Glade arch with the gold ring.
28. `035746-pt4.png` — Glade arch boards `Letterleaf Grove`, `Tallybrook Falls`, `Sunbeam Meadow`.
29. `035815-back1.png` — Sunbeam Meadow hub, no task card (D5 again).
30. `035855-grove-in.png` — Meadow north arches, no card (D5 again).

Working captures and previews stay in gitignored `build/qa/525/work/` (189 PNG). Scratch save and
log: `%TEMP%\sh525-walk\data\saves\normal\starlight-hollow-adventure-1.json`, `%TEMP%\sh525-walk\data\logs\narration-1797909236.log`.

## 10. What to fix first

1. D11 — Falls Starberry: where it really is, a marker a child can tell apart from a portal beam, and the 2.3 m pickup against whatever the `_ground_at` ray hits at (6.8, 7.9). Without it the campaign cannot be finished.
2. D14 — Storysong Glade: a spoken/card goal on entry, and a readable page picture.
3. D13 — the Falls hub pool needs the same bank edge as the Meadow pond, or a clear shallow-crossing look.
4. D12 — the 30 s nudge repeats the same line for 13 minutes.
