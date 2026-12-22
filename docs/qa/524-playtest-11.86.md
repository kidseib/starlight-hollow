# 524 — live hand walk of `godot-alpha.11.86` from the 514/522 Letterleaf Grove save

22 December 2026, UTC clock. Walk ran 02:01–03:09 UTC (68 min of the 100-minute target, hard
stop 03:51; stopped for the record at 03:09, well before the stop). No game code, art, scene,
audio, perf number, ceiling or test was edited. No build or export was made. No suite was
re-run. The Desktop folder was never launched and never edited (scratch copy only).

**Result: D1–D4 are all CONFIRMED FIXED by hand on 11.86 with `mouselook.ps1`. Letterleaf
Grove was finished by hand: S, U and N freed, placed at the Sun Arch, the arch opened and the
Star Seed taken (02:10–02:47 UTC). The Star Seed was planted by the Star Tree in Sunbeam
Meadow at 03:04:27 UTC (second process). Tallybrook Falls was entered at 03:07:54 UTC but
its first paddle was not fitted. The walk did not reach Storysong Glade, Pattern Peaks,
Pebblecount Cove, Lantern Hollow or the ending: the clock was the limit, not a game
blocker. The water rule was checked in one land (Sunbeam Meadow: PASS). No frame rate was
measured. No pink or full-screen colour flash was seen in 196 captures.**

## 1. Build, seal and walk copy

- Build walked: the Desktop stamp `C:\Users\error\Desktop\StarlightHollow-11.86-2026-12-21`.
  - 38 files, 231,551,145 bytes; `sha256sum -c SHA256SUMS`: exit 0, **37/37 OK** (checked
    02:01 UTC).
  - `StarlightHollow.exe` SHA-256
    `ec19f4c76716b4030c6529cb9a1d35e72adc69d1e292ff2e7088edd92fd3bb3a` (equal to the 523
    record and the brief). `BUILD.txt`: `godot-alpha.11.86`.
  - `seal_check.ps1 -Seal '<folder>'`: exit 0, `SEAL LOGS OK`.
  - Ally zip SHA-256 from the brief `a519676410757d1ff236a1a501bb9d27c90da1464a51fd61387d3f161957b876`
    (not re-hashed this piece; the 523 record holds it).
- Walk copy: `%TEMP%\sh524-walk` (`/tmp/sh524-walk`), copied from the Desktop folder; the
  scratch EXE was launched from there. Start save: the 514/522 Grove save (`zone = grove`,
  revision 46, `orbs` 19, `quest_items = []`, `placed = []`, `stars = []`, `story` =
  `opening-lantern-ask`, `story-open-told`, `mossy-home`, `story-grove-arrive`) at
  `sh524-walk\data\saves\normal\starlight-hollow-adventure-0.json`. Saves and logs stay in
  the scratch folder; Desktop untouched.
- Launch flags: `--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`
  (window at (0,0), pointer centre (600,345)).
- Input: only `godot/tools/qa/windows/mouselook.ps1` (`focus`, `clickat`, `key`, `move`
  with `-Steps` in 16-px steps, `lmb`) plus the window grab `build/qa/524/work/cap.sh`
  (`shot.ps1`). Captures at 1200x690: **196 PNG + 196 JPG previews** in gitignored
  `build/qa/524/work/`; **30 committed** at `docs/qa/524/stills/`. Clock (UTC) is in every
  capture name.
- Launches (launcher `build/qa/524/work/launch.ps1` writes `game.pid`): pid 4032 (first),
  pid 7744 (02:05 relaunch for D1), pid 1624 (03:02, second process for the Meadow Star
  Seed). Three launches this piece.

## 2. What happened, in order

| UTC | What happened |
| --- | --- |
| 02:01 | Pull clean, HEAD `81477a8`, tree clean. Seal and hash checked (37/37, seal OK, EXE hash equal). Scratch copy made, Grove save copied in. |
| 02:03 | First session: Esc pause card → `clickat` (281,370) `Keep exploring` → same heading, look works after resume in third person (`020333`, `020350`, `020354`, `020358`) and first person (`020401`, `020426`, `020430`). **D2 confirmed fixed.** |
| 02:05:17 | Relaunch pid 7744. Title `020517-relaunch-title.png`. `Enter` at 02:05:20 → **chase camera behind the child in Letterleaf Grove at 02:05:32**, card `Letterleaf Grove / Find 3 letters and open the Sun Arch / Letters 0/3` with the edge arrow `020532-relaunch-loadin.png`. **D1 confirmed fixed; D3 card on screen from load-in.** |
| 02:05:56 | Reached the S Letterling: tinted ground ring + 3-orb light-wisp over the egg, prompt named the action (`020556-grove-at-s.png`, `020652-grove-s-whisk-prompt.png`). **D4 cues and prompt seen.** |
| 02:10:34 | **S freed** by hand (Leafwhisk out `Q`, held `E` on the egg from first person looking down): `021034-grove-s-zap2.png`, card `Carry letter S / Letters 1/3`. |
| 02:20:30 | **S placed** in the Sun Arch from the north side: `022030-arch-place-s-try.png`, card `Letters 1/3`, S socket filled. |
| 02:26:08 | **U freed** by stepping on the wooden treadle: `022607-u-on-treadle.png`, card `Carry letter U / Letters 2/3`. |
| 02:27:37 | **U placed**: `022737-arch-place-u.png`, socket filled, card 2/3. |
| 02:33:58 | **N freed** by hopping onto the spring cap (`W` 130 ms + `Space`): `023357-n-hop8.png`, card `Carry letter N / Letters 3/3`. |
| 02:43:09 | **N placed** from the arch's side (`024304-carry-n-aimfinal.png`): `024308-arch-place-n9.png`, card `Find the Star Seed beyond the Sun Arch / Letters 3/3`, caption "The grove is singing again! One Starberry is yours." **Sun Arch open.** |
| 02:47:54 | **Star Seed taken**: walked into the glade behind the arch, put the blaster reticle on the pale gold star on the stone pedestal and pressed `E` (`024751-star-aim.png`): `024754-star-taken.png`, caption "You found the Star Seed! Take it through the meadow arch and plant it by the Star Tree.", card `Return through the Sunbeam Meadow arch / Letters 3/3`, save `story` gains `star-shard`. |
| 02:48–02:50 | Turned to the `Sunbeam Meadow` portal arch (0,46), stepped into the ring (bumped the left post first). **Sunbeam Meadow entered 02:50:29 UTC** (save `zone = meadow`, rev 63). Arrival `025033-meadow-loaded2.png`: first-person body view by the boulders. **No task card at any point in Meadow (D5).** |
| 02:51–02:59 | Walked the market row to the Star Tree. **Star Seed plant by hand in this process FAILED** (D6): the gold star sits tiny on the path inside a white ground ring in front of the trunk; with the Leafwhisk out `E` only swings (no `whisk` meta) and `LMB` does nothing; with the blaster out several `E` shots at the tree-base sparkle did not plant. One `✦` pickup near the tree (HUD 12→13). |
| 03:00:28–03:00:37 | **Water rule, Sunbeam Meadow:** turned left to the pond and held `W` 1300 ms then `W` 900 ms more at the bank: the frames are identical (`030033-meadow-water-2.png`, `030037-meadow-water-3.png`) — the child stopped softly at the bank, never on open water. **PASS.** |
| 03:02:21 | **Second process** pid 1624: title `030221-r2-title.png`, `Enter` → **Meadow load-in at 03:02:39** in third person at the spawn by the post office/market, HUD `✦ 13`, no card `030239-r2-meadow-loadin.png`. |
| 03:03:45 | Walked up the path to the Star Tree rings; `F` switched to the blaster; looked down to the white ring + gold star on the path (`030345-r2-walk4.png`, `030401-r2-aim.png`, `030423-r2-aim2.png`). |
| 03:04:27 | **`E` → Star Seed planted** (`030425-r2-zap2.png` flash, `030429-r2-zap2after.png` captions "The Golden Star! It shines like a little sun." and "Water always finds its way downhill.", gold boughs on the tree). Save `starlight-hollow-adventure-1.json`: `story` has `star-planted`, `stars = ["grove"]`. **No task card after planting either (D5)** `030448-r2-after-captions.png`. |
| 03:05–03:07 | Walked back around the market to the Tallybrook Falls path; the arch reads `Tallybrook Falls` from 25 m, then straight on (`030652-r2-lane.png`, `030705-r2-falls-arch.png`). |
| 03:07:54 | **Tallybrook Falls entered** (strafe right inside the arch, stepped into the ring): save `zone = falls` at 03:07:54. Arrival `030756-r2-falls-in2.png`: **card `The Counting Falls • Tallybrook Falls / Find paddle 1 • 0/3 fitted`**, hearts, `✦ 33`, `★ 3/3`, caption "Tallybrook Falls counts every drop. The numbers have tumbled out of order." |
| 03:08:12–03:08:38 | Falls hub: walked toward the water and the berry lesson (`030812-falls-water-view.png`, `030816-falls-water-1.png`, `030820-falls-water-2.png`, `030838-falls-water-3.png`). The blue stream channel across the hub is crossable (walked over it, no bank stop — D7 note). Prompts seen: `Zap a sign`, captions "Water goes down. That is the whole trick. Very advanced." and "How many berries? Zap the group with five berries!". **Paddle 1 of 3 NOT fitted.** |
| 03:09 | Walk stopped for the record. Clock used: 68 min; remaining time went to this record, stills, commit. |

Final scratch save (`starlight-hollow-adventure-1.json`): `zone = falls`, `story` =
`opening-lantern-ask`, `story-open-told`, `mossy-home`, `story-grove-arrive`,
`rescue-grove-letter-s/u/n`, `star-shard`, `star-planted`; `stars = ["grove"]`;
`quest_items = [grove-letter-s, grove-letter-u, grove-letter-n]`; `orbs` grown from 19 to at least 28
(meadow sparkles picked up on the walk). `adventure-0.json` lagged one write (rev 66).

## 3. Lands and time

| Land | Entered (UTC) | Time in land | Goal done | Notes |
| --- | --- | --- | --- | --- |
| Letterleaf Grove (start save) | loaded 02:05:32 | 02:05–02:50 (45 min) | **YES** — 3/3 letters, Sun Arch open, Star Seed taken 02:47:54 | D1, D2, D3, D4 all confirmed here. |
| Sunbeam Meadow | 02:50:29 | 02:50–03:07 (17 min, two processes) | **YES** — Star Seed planted 03:04:27 (`star-planted`, `stars = ["grove"]`) | No card in Meadow (D5); plant aiming hard (D6); water rule PASS. |
| Tallybrook Falls | 03:07:54 | 03:07–03:09 (2 min) | **NO** — `Find paddle 1 • 0/3 fitted` | Arrival card and caption read; hub walked; stopped for time. |
| Storysong Glade | not entered | — | No | Arch seen in Meadow from the market; no time. |
| Pattern Peaks | not entered | — | No | Sign seen in Meadow; no time. |
| Pebblecount Cove | not entered | — | No | Arch and sign seen in Meadow (west of the Star Tree); no time. |
| Lantern Hollow | not entered | — | No | Arch and sign seen in Meadow (north-east path); no time. |
| Ending, closing card, closing voice line | not reached | — | No | Needs all lands. |

## 4. D1–D4 by hand on 11.86

### D1 (514 blocker) — title camera after relaunch: **CONFIRMED FIXED**
- Relaunch pid 7744 from the Grove save: title (`020517`) → `Enter` → **chase camera behind
  the child in Letterleaf Grove 12–13 s later**, HUD card and arrow on, no wide title view,
  no black screen (`020532`).
- Second process pid 1624 from the Meadow save: title (`030221`) → `Enter` → **third-person
  chase camera in Sunbeam Meadow** 18 s later (`030239`), HUD `✦ 13`, no wrong camera.
- `W` walked the child and the camera followed throughout; real 16-px mouse steps turned
  the view in third and first person.

### D2 (519 defect, LOW) — view jump after `Keep exploring`: **CONFIRMED FIXED**
- Third person: pause card `020350-grove-pause-card.png` → `clickat` (281,370) on `Keep
  exploring` → `020354-grove-after-keep-exploring.png` is the same heading as before the
  pause; a mouse move after resume turns the view (`020358`).
- First person: `020401` (after `V`) → pause `020426` → `Keep exploring` `020430`: same
  heading; look works after resume.

### D3 (Grove task card): **CONFIRMED FIXED as seen on screen**
- Card present from the first frame after load-in (`020532`, `020333`): `Letterleaf Grove /
  Find 3 letters and open the Sun Arch / Letters 0/3`, with the edge arrow to the target.
- Live counter: `Letters 0/3` → `Carry letter S / Letters 1/3` (02:10:34) → `Carry letter U
  / Letters 2/3` (02:26:08) → `Carry letter N / Letters 3/3` (02:33:58) → `Find the Star
  Seed beyond the Sun Arch / Letters 3/3` (02:43:09) → `Return through the Sunbeam Meadow
  arch / Letters 3/3` (02:47:54) (`021034`, `022607`, `023357`, `024308`, `024754`).
- The arrow pointed left/right/ahead at the next target and disappeared when the target
  was in view (seen at 02:05, 02:48–02:50, 03:05–03:07).

### D4 (Letterling cues and prompts): **CONFIRMED FIXED by hand**
- Cues: a tinted ground ring and a three-orb light-wisp over each sleeping Letterling — S
  (`020556`, `020637`), U (`022251`), N (`022838`, `023005`). After a rescue the cue is
  gone. Depth-tested: the ring/wisp sat on the ground in front of the egg with no
  bleed-through.
- Prompts: named letter and action and were actionable every time: S `Q Leafwhisk • then
  Click: free the letter S` → `021034` held `E` freed it; U `Step on the wooden lever: free
  the letter U` → stepping on the lever freed it (`022607`); N `Hop onto the spring cap:
  free the letter N` → hop freed it (`023357`); arch `place the letter S/U/N in the Sun
  Arch` worked from the arch side (`022030`, `022737`, `024308`).
- All three letters were freed and placed **by hand**; the Sun Arch opened; the Star Seed
  was taken by hand.

## 5. Defects

### D5 (game, CLARITY, severity LOW) — no task card anywhere in Sunbeam Meadow this session
- **Where:** Sunbeam Meadow, first process at arrival (02:50:33) and all the way through
  (025033, 025053, 025138, 025152, 025207, 025455, 025510, 025532, 025545) and after the
  second process loaded and planted (030239, 030448). HUD showed only the `✦` counter and
  the legend.
- **What I saw:** with the Star Seed carried, no card said where to take it; after it was
  planted, no card said what is next. The only written goal was the Grove card (`Return
  through the Sunbeam Meadow arch`) and the caption ("…plant it by the Star Tree"), both
  shown in the Grove / at the plant moment. The Meadow guide card of the opening arc
  (`SUNBEAM MEADOW / … / ☀ n of 3`) was also absent (the save has all three sunbeams).
- **How many times:** every capture in Meadow, both processes; repeats.
- **Effect:** with no card and no arrow, locating the plant spot (a small gold star in a
  white ring on the path in front of the Star Tree, 1.25 m up) took ~14 min (D6).

### D6 (game + my toolcraft, severity LOW) — Star Seed plant target is hard to find and aim at without a prompt
- **Where:** Sunbeam Meadow, path in front of the Star Tree, (0, y+1.2, 9.6) `ZapTarget`
  1.5 × 2.4 × 1.5 with a gold star mesh 0.34 × 0.5 above a glowing 0.62 ring.
- **What I did / saw:** first process 02:51–02:59: tried `E` and `LMB` from the south side
  and over the feet — the Leafwhisk was out, so `E`/`LMB` only swung the whisk (no `whisk`
  meta on this target); after `F` to the blaster, `E` at the tree-base gold sparkle (which
  is NOT the target; the target is the gold star in the white ring on the path between the
  child and the bell lesson ring) did nothing. No prompt appeared near the spot at any
  time. Second process: `F` to the blaster, pitch down ~7–8 steps to the white ring and the
  star inside it, `E` → **planted first try** (03:04:27).
- **How many times:** first process failed ~10 shots in 8 min; second process worked on the
  second aimed shot. No prompt ever. The target box is directly behind the lesson rings'
  row, and the star is small (~0.5 m) at 1.25 m height, easy to confuse with the many
  glowing sparkles around the Star Tree.
- **Class:** partly my toolcraft (no position readout, Q is the whisk basket, F switches
  tool — I spent minutes on wrong tools). The game side: no card/arrow/prompt points at
  the plant spot and the whisk silently swings at a non-whisk target.

### D7 (observation, LOW, not called a bug) — Tallybrook Falls hub stream is crossable
- At 03:08:16–03:08:38 the child walked straight over the blue stream channel across the
  Falls hub (`030820`, `030838`) with no soft bank stop, while the Meadow pond bank stops
  the child softly (03:00:30–37). It may be a shallow stream by design (caption "Water goes
  down. That is the whole trick."). Recorded for the water-rule pass; not called a defect.

### D8 (carried note from the Grove walk, text, LOW) — `✦ Find the letter S first` while carrying S
- Near the U Letterling and arch while carrying S (before placing S), the prompt line read
  `✦ Find the letter S first`. The next step was to place S at the arch, not to find it;
  wording is confusing (seen around 02:20–02:25, captures `021608`–`022221`). Repeats on
  every visit with that state.

### D9 (game, LOW / visual, carried from the Grove walk) — clearing-cover foliage hides the Sun Arch sockets from the south path
- The huge green "clearing cover" trees and trellis south and south-east of the Sun Arch
  are solid on layer 1 and hide the sockets from the path; N placement failed 7 times from
  the south and centre (`023601`–`024117`) and worked at 02:43:04 standing at the arch's
  side (`024304`). Both walking and the zap ray are blocked. Workaround found; no fix.

### D10 (QA tooling, LOW) — narration log not flushed during the session
- `%TEMP%\sh524-walk\data\logs\narration-1797905109.log` last changed 02:34 UTC (entries
  up to `event-grove-letter`, zone grove, 02:34) while captions kept appearing on screen
  until 03:08 (Star Seed taken 02:47:54, planted 03:04:27, Falls 03:07:54). Sound and
  voice claims here therefore rest on **captions on screen**, not on the log.

### T-524-1 (my tooling, not a game defect)
- `mouselook.ps1` worked for every action used: `focus`, `clickat`, `key` (return, escape,
  v, w, a, s, d, q, f, e, space), `lmb`, `move` 16-px steps. No minus key in its map; no
  position/heading readout; navigation by stills only, ~2.1–2.2° per 16-px step at
  1200x690. `Q` opens the Leafwhisk basket and `F` switches tool — I had those swapped in
  my notes from 522 and lost ~10 min (see D6).

## 6. Checks asked for, per land

- **Load-in.**
  - Grove (02:05:32): right land, chase camera behind the child, 12–13 s title → world, no
    black screen, no wrong camera.
  - Meadow (02:50:29 from the Grove arch; 03:02:39 after relaunch): right land straight
    into the child view (first person at the boulders on the portal crossing, third person
    at spawn on reload), no wrong camera, no long black screen, no colour flash.
  - Falls (03:07:54): right land at the hub, card and caption in the first frame, no wrong
    camera, no long black screen.
- **Goal clear within ~30 s.**
  - Grove: YES — card with goal and `Letters 0/3` from the first frame.
  - Meadow: NO written goal in the land (D5); the goal came from the Grove card.
  - Falls: YES — `Find paddle 1 • 0/3 fitted` within seconds.
- **Pace.** Walking about 6–7 m/s; Grove clearing compact (Sun Arch, stage and letterlings
  within ~30 m); Meadow bigger (arrival arch → market row → Star Tree ≈ 25 m); Falls hub
  compact with named arches around it. No stall or hitch seen.
- **Clutter.** Grove: paths clear, but the clearing-cover trees/trellis hide the Sun Arch
  from the south (D9). Meadow: the market stalls are tight to walk between (fences and
  tables block strafing, 03:05–03:06, 030553–030634). Falls: hub is readable.
- **Arches read clearly.** Grove: Sun Arch with the three sockets and the `Sunbeam Meadow`
  portal arch read clearly. Meadow: the west `Pebblecount Cove` / `Letterleaf Grove`
  signposts, the north `Tallybrook Falls` and `Lantern Hollow` arches and the
  `Pattern Peaks` / `Storysong Glade` signs read clearly from the market (`030508`,
  `030634`, `030652`). Falls: named arch straight ahead, hub arches with signs.
- **Aim and shot.** Reticle centred, real mouse look calibrated, `E`/`LMB` fire the
  blaster, `Q` Leafwhisk. Targets hit when the reticle was on the right spot (S egg, star
  glade, Meadow Star Seed). Aim ray was blocked several times by foliage/stall geometry
  (D9, D6).
- **Flicker / colour flash.** None seen in any of the 196 captures. No pink or full-screen
  colour flash. Only full-screen changes: the portal crossings (Grove ↔ Meadow, Meadow →
  Falls) and the dim pause overlay.
- **Water rule.**
  - Sunbeam Meadow: **PASS** — held `W` 1300 ms then 900 ms more at the pond bank: identical
    frames (`030033`, `030037`), the child stopped softly at the bank, never on the water;
    backed out freely (`S`).
  - Tallybrook Falls: the hub stream is crossable (D7); **no open water test** there, so
    Falls does not count toward the two-land rule. Rule checked in **one** land only.
- **Frame rate:** **no frame rate was measured.** No FPS probe or timer was run; nothing is
  claimed. No obvious stall was seen while walking or on the three load-ins.
- **Sound:** **I cannot hear this machine.** Nothing is claimed by ear. Captions read on
  screen: Grove `The grove is singing again! One Starberry is yours.` (02:43:09), `You
  found the Star Seed! Take it through the meadow arch and plant it by the Star Tree.`
  (02:47:54); Meadow `The Golden Star! It shines like a little sun.` and `Water always
  finds its way downhill.` (03:04:27); Falls `Tallybrook Falls counts every drop. The
  numbers have tumbled out of order.` (03:07:55), `Water goes down. That is the whole
  trick. Very advanced.`, `How many berries? Zap the group with five berries!` (03:08:16,
  03:08:20). The narration log did not flush during the session (D10).
- **Pink / full-screen colour flash:** none; see above.

## 7. Proven / not proven

**Proven by hand (this session, on 11.86, scratch copy):**
- Desktop 11.86 stamp intact (37/37 SHA256SUMS, EXE hash equal, seal OK) and runs from the
  scratch copy; saves stay in the scratch folder; Desktop untouched.
- D1 fixed: relaunch from a Grove save and a Meadow save → title → `Enter` → chase camera
  behind the child in the right land, no wrong camera, no long black screen (pids 7744,
  1624).
- D2 fixed: pause → `Keep exploring` → same heading in third and first person; look works
  after resume.
- D3 fixed: Grove card with goal, live `Letters n/3` and edge arrow from load-in to the
  Star Seed; goal text changes with each step.
- D4 fixed: cue ring + light-wisp seen at S, U and N; prompts named letter and action; S
  egg (whisk + held E), U lever (step), N spring cap (hop) all freed by hand; all three
  placed at the Sun Arch by hand; the arch opened; the Star Seed was taken by hand; the
  Star Seed was planted by the Star Tree by hand (03:04:27), giving `stars = ["grove"]`.
- Letterleaf Grove 3/3 and Sunbeam Meadow planting done by hand; Tallybrook Falls entered
  and its goal card seen.
- The water rule in Sunbeam Meadow: the bank stops the child softly, the child never enters
  the pond.
- No pink or full-screen colour flash in 196 captures.

**Not proven:**
- Tallybrook Falls paddle 1–3, Storysong Glade, Pattern Peaks, Pebblecount Cove, Lantern
  Hollow, the ending, the closing card, the closing voice line.
- The water rule in a second land (Falls stream is crossable; no open water test there).
- Frame rate or pacing (not measured).
- Any audio by ear (captions only; narration log not flushed).
- What `✦ Puff the wind here` under the Sun Tree arch asks for (`030257`, `030319`,
  seen, not tried).

## 8. Stills committed (`docs/qa/524/stills/`, 30 PNGs, 1200x690, UTC clock in name)

1. `020333-grove-state.png` — Grove load-in: task card `Letters 0/3` and the clearing (D3).
2. `020350-grove-pause-card.png` — pause card `Keep exploring` (D2 before).
3. `020354-grove-after-keep-exploring.png` — after resume: same heading (D2 fixed).
4. `020517-relaunch-title.png` — title card, relaunch from the Grove save.
5. `020532-relaunch-loadin.png` — after `Enter`: chase camera in Grove, card `Letters 0/3` (D1, D3).
6. `020556-grove-at-s.png` — S Letterling: ground ring, 3-orb wisp, prompt (D4).
7. `020652-grove-s-whisk-prompt.png` — S prompt with the Leafwhisk out (D4).
8. `021034-grove-s-zap2.png` — S freed, card `Carry letter S / Letters 1/3`.
9. `022030-arch-place-s-try.png` — S placed at the Sun Arch, socket filled.
10. `022251-u-near.png` — U Letterling cue and prompt near the lever (D4).
11. `022607-u-on-treadle.png` — U freed on the wooden treadle, card 2/3.
12. `022737-arch-place-u.png` — U placed in the Sun Arch.
13. `023005-n-hop.png` — N Letterling cue at the spring cap (D4).
14. `023357-n-hop8.png` — N freed by the hop, card `Carry letter N / 3/3`.
15. `024304-carry-n-aimfinal.png` — N placement aim from the arch side (D9 workaround).
16. `024308-arch-place-n9.png` — N placed: Sun Arch open, card `Find the Star Seed beyond the Sun Arch / 3/3`.
17. `024751-star-aim.png` — Star Seed glade, reticle on the star on the pedestal.
18. `024754-star-taken.png` — Star Seed taken: card `Return through the Sunbeam Meadow arch`, caption.
19. `025033-meadow-loaded2.png` — Sunbeam Meadow arrival (first process), no task card (D5).
20. `030033-meadow-water-2.png` — Meadow pond bank after `W` 1300 ms: child stopped at the bank.
21. `030037-meadow-water-3.png` — after `W` 900 ms more: identical frame (water rule PASS).
22. `030239-r2-meadow-loadin.png` — second process: Meadow load-in, third person, HUD `✦ 13`.
23. `030345-r2-walk4.png` — Star Tree lesson rings and the gold star in its white ring on the path (D6).
24. `030425-r2-zap2.png` — blaster shot at the Star Seed plant ring.
25. `030429-r2-zap2after.png` — Star Seed planted: captions and golden boughs (03:04:27).
26. `030448-r2-after-captions.png` — Meadow after planting: still no task card (D5).
27. `030705-r2-falls-arch.png` — the `Tallybrook Falls` arch from the Meadow path.
28. `030756-r2-falls-in2.png` — Tallybrook Falls arrival: card `Find paddle 1 • 0/3 fitted` and caption.
29. `030820-falls-water-2.png` — Falls hub: berry lesson, stream channel at the child's feet (D7).
30. `030838-falls-water-3.png` — across the stream, prompt `Zap a sign`.

Other captures (`build/qa/524/work/`, gitignored): 196 PNG/JPG pairs. Scratch logs:
`%TEMP%\sh524-walk\data\logs\narration-*.log` (not flushed after 02:34, D10).

## 9. Next step

Continue the hand walk from the scratch save (`/tmp/sh524-walk`, `zone = falls`, Star Seed
planted) or from a save in front of Tallybrook Falls: finish Falls (paddles), then
Storysong Glade, Pattern Peaks, Pebblecount Cove, the tree finale, Lantern Hollow ending
and the closing card, with a real FPS measurement and the water rule in a second land.
Worth fixing first: D5 (Meadow card/arrow for the Star Seed and the next goal), D6 (a
prompt or a clearer marker at the plant spot; whisk shouldn't silently swing at it), D9
(Sun Arch hidden by clearing cover from the south).
