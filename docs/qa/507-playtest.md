# 507 — live playtest of the 11.80 build (stamped Desktop folder), by hand

Date: 21 December 2026. Branch `godot-development`. Start HEAD = origin `3908f4a`.
Kind: playtest only. No game code, scene, model or test changed. Docs only.

## 1. Build and launch

- Folder: `C:\Users\error\Desktop\StarlightHollow-11.80-2026-12-21\`
- EXE: `StarlightHollow.exe`, 208,636,016 bytes, SHA-256
  `41cf5bf9d9a90f3b2e7ef006b17c2f0e0cd084f344f58ca53307b8e2b685bd08` (checked with `sha256sum`; matches the piece brief).
- Cold: no `data` folder existed before launch.
- Launch: `computer_launch_app` on the EXE with `--windowed --rendering-driver d3d12`
  (same as a double-click from the folder, plus the windowed D3D12 request).
  Window `Starlight Hollow`, pid 27496, 1924 x 1091 at (-2, -45), brought to the front.
- Input: real OS input only — keyboard holds and taps through Win32 `SendInput`
  (script `build/qa/507/input.ps1`), mouse look through relative mouse moves, left
  click through mouse down/up. No headless run, no test harness, no scene shortcut,
  no developer console, no teleport, no debug key.
- No pad: the HUD showed keyboard words all through (`Click`, `Q`, `F`, `R`, `C`,
  `Esc`, "WASD Move • Mouse Look • Q Hold: vines"). No pad glyphs or pad prompts were
  seen. I did not check a device list, so "no pad was connected" is not proven.
- No screen-recording tool exists in this environment. No video was taken.

## 2. Clock (UTC, 21 December 2026)

| Event | Time |
|---|---|
| Cold launch (EXE start) | 06:16:22 |
| Title card on screen, Play clicked | 06:17:02 |
| Opening caption on black | 06:17:02–06:17:20 (still 02) |
| In the world at the Meadow load-in (first actionable play screen) | 06:17:40 (still 03) |
| Pause menu opened | 06:45:20 (still 06) |
| Game closed (Alt+F4 while paused) | 06:45:50 |
| Total | 29 min 28 s from launch; 28 min 10 s in-world |

Target was 95 minutes with a hard stop at 110. The run stopped early at 29.5 min
because of the blocker in section 4 (rule: stuck more than 3 minutes on something
that is not a puzzle decision). No part of the run was rushed.

## 3. What happened, part by part

### Part 1 — Launch cold (06:16:22 → 06:17:40)

- Launch to title: at most 40 s (window ready and title card on screen before Play was
  clicked at 06:17:02). The splash was not seen: the game started in the background,
  the first desktop capture (`01-splash.png` in the work folder) showed the desktop
  window, not the game. Splash time is not measured.
- Title card (still 01): the window title bar is purple; the title card sits over the
  live meadow with the six arch signs visible behind it (Tallybrook Falls, Lantern
  Hollow, Storysong Glade, Pattern Peaks, Letterleaf Grove, Pebblecount Cove). The
  card carries the game name and word buttons with the same look as the pause card
  (a cream rounded box on the focused button). The first button Play was clicked
  at (431, 530) in screen pixels and started the game.
- Clicking Play gave a black screen with a small star and one caption line:
  "You came. Good. We did not think anyone would come." (still 02). A second opening
  line is scripted ("The lanterns are going out. One by one.", `content.json`
  `opening.cinematic`) but I did not see it: the camera was already moving in.
- Then the camera came down into the hub (still 03).

### Part 2 — The hub (Sunbeam Meadow), 06:17:40 → 06:45:20 (27 min 40 s), NOT completed

What the player sees on arrival (still 03):
- Top-left guide card: `SUNBEAM MEADOW` / "Free Mossy Puff from the sleepy vines" /
  "☀ 0 of 3 sunbeams lit".
- A golden guide ring with an arrow at the top edge of the screen.
- Bottom control strip: `Click`, `F`, `Q`, `R`, `C`, `Esc` with small glyphs.
- Bottom hint bar, once the child is in view at ground level: "WASD Move • Mouse
  Look • Q Hold: vines".
- The child is drawn in third person from behind and above; a villager and the arch
  signs stand ahead. Changing the view showed: the Sunbeam Meadow market with
  villagers (a large orange cat, a hedgehog, round huts/stalls), a lotus pond with
  golden star-shaped lotus flowers, lily pads and a sleeping fox, a footbridge with
  red chevron arrows, pink-flowered pot plants, a beehive-like striped bee, small
  pickups (sparkle count "✦ 0" rising to "✦ 4"), and the dirt path.

What I did in the hub, in order:
1. 06:18:00–06:21:34 — walked forward-left from the load-in toward the straw bench
   and pink-flowered pots where the sleeping Mossy Puff is. The hint "WASD Move •
   Mouse Look • Q Hold: vines" appeared. Turned with the mouse to face Mossy and
   held `Q` for 3.5–6 s (several times). The HUD tool line changed from Starbolt to
   `Leafwhisk • Basket 0` (still 04), but nothing else changed: the guide card still
   read "0 of 3 sunbeams lit".
2. 06:26:37 and 06:27:13 — with the Leafwhisk shown, held `Q` and `E` together
   (three 1.3 s holds, then one 5 s hold) close to the straw bench and the sleeping
   Puff. Still "0 of 3 sunbeams lit"; no tangle burst, no sound cue seen, no caption.
   Held left click for 4.5 s later, but by then I had turned away toward the market,
   so that test was not next to the vines.
3. 06:27:49–06:34:00 — could not find Mossy again. Followed the golden guide ring
   (it points at the current sunbeam marker), walked across the market, the pond
   edge and the footbridge, and got repeatedly snagged in the lotus-leaf clumps at
   the pond rim and under the footbridge.
4. 06:34:00–06:38:40 — walked on the pond surface (the child walks on the teal pond
   water among the lotus pads; no barrier, no splash, no sinking) and collected four
   sparkle pickups (`✦ 1` at 06:34:55, `✦ 2` at 06:36:50, `✦ 3` at 06:37:23,
   `✦ 4` at 06:38:17).
5. 06:38:40–06:45:10 — tried to leave the pond rim. Repeated forward (`W`) holds of
   2.5–3 s gave no movement at the east bank clump (06:39:34, 06:40:15, 06:43:32,
   06:44:05), while `D`, `A` and `S` did move the child. Strafing right + forward
   freed the child once, then the same snag happened again. At 06:44:11 the camera
   was inside the footbridge planks (beige boards filled the view). At 06:45:10 the
   camera was behind the big lotus leaves and hid the child (still 07).
6. 06:45:20 — opened the pause menu with `Esc` (still 06): "THE SLEEPING TREE •
   SUNBEAM MEADOW / Take a little break / A gentle adventure for curious explorers.
   / Keep exploring / Grown-ups / Comfort settings / Ages 5–7 • Sound on • No
   reading needed". Closed the game with Alt+F4 at 06:45:50.

Answers for the hub:
- How long: 27 min 40 s, objective still open.
- Did I get stuck: yes, more than 3 minutes on two things that are not puzzle
  decisions: (a) the "Q Hold: vines" prompt does not say the tickle also needs the
  zap button held (click or `E`), so I did not know from the game what the action
  was; (b) the child snagged at the pond-rim leaf clumps and the footbridge edge.
- Did I have to guess: yes, where Mossy was after the first look-away, and what
  "Q Hold: vines" wanted.
- Broken things seen: none (no seam, floating prop, hole or closed door inside the
  short run). The pond surface is walkable. The camera goes inside the bridge planks
  and behind the lotus leaves.
- Camera in the way: yes (two cases above).
- Frame rate: no measurement, no visible hitch in the captures. Not scored.
- Sound or music wrong: I cannot listen in this environment. The opening caption
  appeared; the pause card reads "Sound on". No audio judgement is made.

### Part 3 — The six lands: NOT STARTED

Grove, Falls, Words, Peaks, Hollow and Cove were not entered. Each land time: none.

### Part 4 — Ending: NOT REACHED

## 4. Blocker (stop point)

**B1 — Opening objective "Free Mossy Puff from the sleepy vines" not completed
from the on-screen instruction.**
- Spot: Sunbeam Meadow hub, the straw bench / pink-flowered pots area where Mossy
  Puff sleeps (content position `(-7.8, 0, 15.2)`), then the lotus pond east bank
  beside the footbridge at the end of the run.
- What I see at the stop: Sunbeam Meadow guide card "Free Mossy Puff from the sleepy
  vines", "0 of 3 sunbeams lit", tool `Leafwhisk`, hint "WASD Move • Mouse Look • Q
  Hold: vines", sparkle count `✦ 4`; the child behind the lotus-leaf clump beside the
  footbridge (still 07).
- Why it stopped me: the hint says `Q Hold: vines`. Holding `Q` only puts away the
  Starbolt and shows the Leafwhisk. Reading the game source after the run
  (`godot/world/adventure/opening_quest.gd` lines 642–675) shows the vines shrink
  only while the nearest tangle (within 5.8 m of the camera) is tickled with the
  Leafwhisk shown **and** the zap input held (`Q` + click or `E`). Holding `Q` + `E`
  together for up to 5 s next to the bench did not clear anything on screen, and I
  could not tell from the HUD whether the child was inside that 5.8 m range. So
  whether the tickle works from hand input is **not proven**; what is proven is that
  an adult tester following the on-screen text did not free Mossy in 20 minutes.
- This is the only blocker. It is in the Meadow, the first land.

## 5. Defects and observations (not fixed in this piece)

1. **Hint text omits the zap button** for the vine tickle (`Q Hold: vines` only).
   A child who reads it will hold `Q`, see the Leafwhisk, and wait.
2. **Snag at the pond rim and footbridge edge** (Meadow): forward holds did nothing
   for minutes at a time while strafe and back moved; the child is visually inside
   the leaf clump. Not a full lock (other directions worked), but a child can think
   the game is stuck.
3. **Camera clips into the footbridge planks** next to the bridge (06:44:11) and
   stays behind the lotus-leaf clump with the child hidden (06:45:10, still 07).
4. **Pond surface is walkable**: the child walks on the water among the lotus
   flowers, with no barrier and no reaction.
5. **HUD and save disagree at exit**: HUD showed `✦ 4` pickups at 06:38:17 and at
   the stop; the save file on disk lists three (`meadow:1`, `meadow:7`,
   `meadow:9`) and its last write is 06:30 UTC. Closing with Alt+F4 while the pause
   card was open did not add the fourth pickup. Not proven whether this is a delayed
   write, a lost pickup, or the counter's meaning.
6. The golden guide ring sat on the screen edge or in the top-left corner for most
   of the wander and was hard to read as a bearing in the top-down camera.

## 6. Save and exact place

- Save path: `C:\Users\error\Desktop\StarlightHollow-11.80-2026-12-21\data\saves\normal\starlight-hollow-adventure-0.json`
  (839 bytes, mtime 21 Dec 2026 06:30 UTC). Backup: `...adventure-1.json` (828 bytes).
- Save contents: `zone: "meadow"`, `collected: ["meadow:1","meadow:7","meadow:9"]`,
  `story: ["opening-lantern-ask","story-open-told","first-guide-intro"]`,
  `discoveries: []`, `stars: []`, `solved: []`, `ended: false`, `revision: 6`,
  `version: 1`, profile `normal`, difficulty `auto`.
- Exact place in the world: Sunbeam Meadow, east bank of the lotus pond beside the
  north end of the footbridge (the bridge with red chevron arrows), standing under
  the large lotus-leaf clump, camera behind the leaves; facing west. On the game's
  own coordinates this is east of the hub centre near the pond; the only quest
  position in play was Mossy Puff at `(-7.8, 0, 15.2)`.
- Logs: `data/logs/narration-1797833786.log` is 0 bytes. No engine log was found in
  `data/logs/`; the user-data log path could not be read (command timed out), so
  engine stderr/errors for this live run are **not checked**.

## 7. Stills (saved in `build/qa/507/stills/`, looked at one by one)

- `01-title-first-screen.png` — title card over the live meadow; six arch signs
  readable; Play focused. Window title "Starlight Hollow", purple title bar.
- `02-opening-caption.png` — black screen, small star, caption "You came. Good. We
  did not think anyone would come."
- `03-hub-arrival.png` — hub at load-in: guide card "SUNBEAM MEADOW / Free Mossy
  Puff from the sleepy vines / ☀ 0 of 3 sunbeams lit", the six arch signs, a
  villager ahead, control strip at the bottom, golden guide ring at top right.
- `04-hub-leafwhisk-equpped.png` — third-person child on the grass near the pond
  edge, stall with a glowing lantern to the left, hint bar "WASD Move • Mouse Look
  • Q Hold: vines", tool line `Leafwhisk • Basket 0`, guide card unchanged.
- `05-hub-at-bench-hint.png` — child at the straw bench with pink flowers, a
  golden-lit sleeping Puff beside the trough, hint bar still "Q Hold: vines"
  (captured after the Q+E holds: "0 of 3 sunbeams lit").
- `06-pause-menu.png` — pause card: "THE SLEEPING TREE • SUNBEAM MEADOW / Take a
  little break / A gentle adventure for curious explorers. / Keep exploring /
  Grown-ups / Comfort settings / Ages 5–7 • Sound on • No reading needed"; the lotuses
  and leaves show behind it.
- `07-meadow-stuck-under-leaves.png` — stop point: the big dark lotus leaves cover
  the centre of the view, the child's head shows at the left edge of the clump,
  golden lotus flowers and teal water at right and bottom, footbridge rail at lower
  left, guide card "0 of 3 sunbeams lit", sparkle counter `✦ 4`.
- `08-hub-look-left.png` — first left turn at the load-in: village sign and bench
  with the sleeping Mossy Puff in its glow on the lawn, hedge and path in front.

Recording: not taken (no tool). Work scripts kept in `build/qa/507/`.

## 8. Scorecard (out of 10; no number is given where I did not see enough)

| Item | Score | Reason and evidence |
|---|---|---|
| How it feels to move and turn | 5/10 | Holds and turns registered and the child ran at a good pace. Against that: forward holds gave no movement at the pond-rim clumps four times (06:39:34, 06:40:15, 06:43:32, 06:44:05) while strafe worked, and the child walked on the pond water. |
| How it looks | 7/10 | Stills 01, 03, 04, 05, 06: warm storybook meadow, readable arch signs, lotus pond with star flowers, villagers and the sleeping Puff read clearly. Minus: flat-shaded foliage clumps that swallow the child and bridge planks with flat untextured faces up close. |
| How the zones flow | not scored | Only the Meadow was seen; no land was entered. In the Meadow the guide ring was hard to follow in the top-down view and I lost the first objective twice. |
| How clear the goals are | 4/10 | The card names the goal and the counter is clear. But the prompt "Q Hold: vines" leaves out the zap/click half of the action, and the first target is off the painted path; an adult tester did not finish the first step in 20 minutes. |
| How the puzzles play | not scored | None reached. |
| How the story lands | not scored | Ending not reached. Only the opening caption was seen (still 02). |
| Sound and music | not scored | Cannot listen here; no audio error was visible (pause card reads "Sound on", caption shown). |
| The camera | 4/10 | Third-person chase camera works in the open field, but it went inside the footbridge planks (06:44:11) and hid the child behind the lotus-leaf clump (still 07), and the steep down angle made the guide ring hard to read. |
| Frame rate on this machine | not scored | No measurement taken in this live run. No hitch was visible between captures. |
| How it holds a child's attention | not scored | No child present. An adult tester kept trying for 28 minutes but the repeated snagging and the lost way wore the patience thin. |

## 9. What needs doing, in the order I would do it

1. **Make the vine tickle readable from the screen.** Add the zap button to the
   opening prompt (for example "Q Hold + Click: tickle vines") and/or make a single
   held Q tickle the nearest vine without the second button. Why: this is the very
   first action of the game and its current text is incomplete.
2. **Remove the snag at the pond rim and footbridge edge** (collision of the
   lotus-leaf clump and the bridge edge against the child capsule; test forward
   walking along the rim in all four directions). Why: a child who holds forward
   and does not move thinks the game is broken.
3. **Keep the camera out of the leaf clumps and the bridge planks** (pull in or
   fade geometry between the camera and the child). Why: the child disappears and
   the view is blocked at the pond, where the first land's route passes.
4. **Decide the pond rule**: block the water or give it a reaction (wade/splash).
   Why: the child currently walks on the surface among the lotus pads.
5. **Check the pickup save at exit** (HUD `✦ 4` vs save three pickups, last write
   06:30 UTC, close with Alt+F4 on the pause card). Why: progress may be lost, and
   the number on screen must match the save.
6. **Re-run this playtest by hand past the opening** (hub → Grove → Falls → Words
   → Peaks → Hollow → Cove → ending) once items 1–3 are fixed. Why: none of the six
   lands or the ending has been played live yet.

## 10. Not proven

Not proven: the splash screen; any land beyond the Meadow; any puzzle; the ending;
the vine-tickle mechanic from hand input; frame rate; audio; pad or touch; engine
stderr for this live run; the cause of the `✦ 4` vs three-pickup save difference.

Handoff: continue from **Sunbeam Meadow**, the opening step "Free Mossy Puff from
the sleepy vines" (three tangles around Mossy Puff at `(-7.8, 0, 15.2)`; hold `Q`
and click/`E` next to each). Next land after the three sunbeams: **Letterleaf Grove**.
Save to load: the Desktop folder above, `data/saves/normal/starlight-hollow-adventure-0.json`.
