# 519 — live play test of `godot-alpha.11.84` (by hand attempt, from a Letterleaf Grove save)

21 December 2026, UTC clock. Start 20:40:55, target 100 min (22:20), hard stop 22:30. Walk
stopped at 21:18 UTC because **my own input tools could not turn the mouse look**, so I
could not steer or aim by hand. No game code, art, perf number, ceiling or test was edited.

- Build walked: the Desktop stamp `C:\Users\error\Desktop\StarlightHollow-11.84-2026-12-21`
  (EXE `StarlightHollow.exe` 208,630,576 bytes, SHA-256
  `0bdab4827918e708a918cdbc54bccbe31e3bac37460de72856e2ba1ec944b959`; `BUILD.txt`
  `godot-alpha.11.84`, `2026-12-21 20:33 UTC`). `sha256sum -c SHA256SUMS` → exit 0,
  **33/33 OK** (checked 20:41 UTC before launch). The Desktop folder was not launched from
  and not changed.
- Walk copy: `%TEMP%\sh519-walk\` (Git Bash `/tmp/sh519-walk`), copied from the Desktop
  folder; scratch EXE SHA-256 equal to the Desktop EXE before launch. Start save: a copy of
  the 514 walk's Grove save (`zone = grove`, revision 40, `discoveries` =
  `meadow-sunbeam-mossy`, `meadow-teacup`, `meadow-first-spark`, `meadow-sunbeam-trail`,
  `meadow-sunbeam-root`, `story` = `opening-lantern-ask`, `story-open-told`, `mossy-home`,
  `story-grove-arrive`; `stars = []`, `solved = []`) placed at
  `sh519-walk\data\saves\normal\starlight-hollow-adventure-0.json`. Never the real
  `user://` data. Saves and logs stayed in the scratch folder.
- Launch flags: `StarlightHollow.exe --windowed --rendering-driver d3d12 --resolution
  1200x690 --position 0,0` (script `build/qa/519/work/launch.ps1`). After the first launch
  the window was resized to the screen `(9,0)` 1782x1026 with `focus.ps1` (same helper as
  514) so captures are the whole window. Two clean launches were used (20:43 and 21:06).
- Input: real OS keys and mouse through my own PowerShell SendInput script
  `build/qa/519/work/in519.ps1` (correct 40-byte `INPUT` struct; the 514 `input.ps1` had a
  wrong struct and silently sent nothing) and the chat's computer tools (PostMessage
  clicks/keys). **Mouse look could not be driven** — see T-519-1.
- Captures: 39 stills/captures `build/qa/519/work/w001..w039` (gitignored), 9 of them
  committed at `docs/qa/519/stills/` (clock in every name).

## 1. What happened, in order

| UTC | What happened |
| --- | --- |
| 20:40:55 | Pull `Already up to date`, HEAD `a22db98` (518, 11.84 record), tree clean. |
| 20:41 | Seal checked: EXE size and SHA-256 match the brief; `SHA256SUMS` 33/33 OK. Walk copy made, 514 Grove save copied in. |
| 20:42:08 | Scratch launch 1 (pid 12476). Title card on screen at 20:42:29: `THE LOST LETTERS / LETTERLEAF GROVE / Starlight Hollow / Play` (scratch `w001`). |
| 20:43:3x | Play pressed (chat click). Loading splash `Gathering starlight` (`w002`), then **third-person chase camera behind the child in Letterleaf Grove**, HUD `✦ 5`, legend `Click ✦ F ↻ Q ♪ R ▤ C ⏸ Esc` (first still 20:44, saved as `2044-grove-after-play-chase-camera.png`). **D1 is gone.** |
| 20:44–20:46 | Input fought: `Enter` and clicks from my 514 `input.ps1` did nothing (bad struct). Title-bar colour, focus and DPI scaling checked. |
| 20:45–20:46 | `Esc` from a fixed SendInput test (`si.ps1`) opened the pause card: `THE LOST LETTERS • LETTERLEAF GROVE / Take a little break / Keep exploring`. |
| 20:52 | `Keep exploring` pressed: the card closed, the **child chase camera was still the shown camera** (`2052-grove-after-keep-exploring-chase-camera.png`), but the view now faced a different heading (a signpost and the path to the left, the Sun Arch on the right). |
| 20:58–21:06 | Input diagnosis (see T-519-1/T-519-2); relaunch 2 at 20:59 (pid 27184). |
| 21:02–21:06 | Relaunch 2: title card (`2102-grove-title-card.png`), Play pressed at 21:06, splash, and by 21:06:23 the chase camera is behind the child in Grove again, HUD `✦ 5`, `Leafwhisk • Basket 0` not yet shown. |
| 21:06:49 | Held `W` 1.4 s with SendInput: the child **walked forward** and the camera followed behind (`2106-grove-after-play-walk-camera-follows.png`). The picture follows the child. |
| 21:07–21:12 | Mouse look attempts (relative SendInput moves, SetCursorPos jumps, drags, PostMessage): **no turn**. Third-person and first-person tested. |
| 21:12 | `V` (PostMessage) toggled first-person: view from the child's eyes, Leafwhisk in hand, the Sun Arch with its three sockets `?` ahead, yellow guide ring (`2111-grove-third-person-arch-ahead.png`, `2112-grove-first-person-sun-arch.png`). |
| 21:14 | `Esc` → pause card; `Keep exploring` pressed: the card closed to the child's first-person camera, but the **view had swung to face roughly west** (Puff friend and trees, the Sun Arch now at the right edge) — start of D2. |
| 21:17–21:18 | `Esc` opened the pause card again (`2117-grove-pause-card.png`); `Keep exploring` clicked several ways, the card stayed open (`2118-grove-pause-card-second.png`). |
| 21:18 | **Walk stopped.** Save after the walk: `zone = grove`, revision 40, same story and discoveries — nothing was saved or progressed. |

## 2. Lands and time

| Land | Loaded / entered | Time on the clock | Finished | Notes |
| --- | --- | --- | --- | --- |
| Letterleaf Grove | Loaded from the Grove save twice (20:43, 21:06) | 20:43–21:18 UTC (35 min; two launches, most of it lost to input tools) | **NO** — 0 of 3 letters, Sun Arch not solved | See §3. |
| Sunbeam Meadow | Not visited (3 of 3 sunbeams are in the start save) | — | (from 514, 11.82) | Not re-checked on 11.84. |
| Tallybrook Falls | Not entered | — | No | — |
| Storysong Glade | Not entered | — | No | — |
| Pattern Peaks | Not entered | — | No | — |
| Lantern Hollow | Not entered | — | No | — |
| Pebblecount Cove | Not entered | — | No | — |
| Ending / closing card / closing voice line | Not reached | — | No | — |

## 3. Letterleaf Grove — the checks asked for

- **Load-in:** correct land both times (green Grove, Sun Arch, storybook stage, Puff friend,
  `✦ 5` kept). No wrong camera. No long black screen: Play → `Gathering starlight` splash →
  world in about 10–12 s (20:43:3x → 20:43:54; 21:06:1x → 21:06:23). No flash.
- **Goal clear within ~30 s:** **NOT confirmed.** The HUD shows only `✦ 5`, the tool chip
  and the legend; there is no task card at the top-left (the same observation as 514 D2).
  The Sun Arch shows `?` in its three sockets and a yellow guide ring marks things. No
  caption or voice line fired in this session: the narration log has one line only
  (`travel to grove`, `cancelled`). I cannot hear audio, so I cannot judge the spoken cue.
- **Pace:** no judgement possible — no objective was completed. Load-in and walking speed
  looked normal (`W` 1.4 s crossed most of the path to the arch).
- **Clutter:** the spawn path to the Sun Arch is clear; grass, low flowers and a tree on the
  right. No prop blocked the walk that was made. The wider land was not walked.
- **Arches to other lands:** not seen on screen (the hub was not visited; only the Sun Arch
  in Grove, which is the Grove puzzle arch).
- **Aim and shot:** not tested by hand (mouse look unavailable). `Q`/RMB put the Leafwhisk
  out (`Leafwhisk • Basket 0`); `V` switched first/third person; `F`, `E`, `Space`, `R`,
  `C` were not tested in play.
- **Flicker / colour flash:** none seen in this session's 39 captures (no pink or
  full-screen flash). The only full-window change is the dim overlay of the pause card and
  the loading splash.
- **Water rule:** not tested in any land (no pond, river or sea edge reached).
- **Frame rate:** **not measured** (no FPS command used; nothing claimed).

## 4. Defects

### D1 (514, BLOCKER) — FIXED on 11.84, confirmed by hand as far as my tools allowed

- **Where:** Letterleaf Grove, opening-ready save (3 sunbeams), relaunch, Play from the
  title.
- **Saw:** in two clean launches, Play now gives the child's chase camera (behind the child,
  HUD on), not the wide title shot. `W` 1.4 s moved the child forward and the camera
  followed (`2044-...`, `2106-...`). `Keep exploring` from the pause card kept the child
  camera (third person twice, first person once).
- **Not confirmed by hand:** mouse look turning the shown view (T-519-1). The 517 probe and
  the 518 packed probe cover that with injected look input (36/36). **Verdict: fixed for
  the camera; mouse look by hand remains unproven on 11.84.**

### D2 (new, LOW, game, repeatable 2/2) — the view swings to a new heading after "Keep exploring"

- **Where:** Letterleaf Grove; pause card → `Keep exploring`; seen on two launches.
- **What I did:** `Esc` → pause card → clicked `Keep exploring` with the mouse at the
  button (left side of the card, off-centre).
- **What I saw:** the game resumed into the child's camera (correct), but the heading
  jumped: third person at 20:52 (view went from facing the market/arch to facing the
  signpost and west path), first person at 21:14 (from facing the Sun Arch/north to facing
  about west, a quarter turn). The button is left of the screen centre, so the mouse is
  off-centre when the game re-captures the pointer; the re-capture warp looks like a look
  drag.
- **How many times:** 2 of 2 resumes where I could see the heading before and after.
- **Repeats:** yes.
- **Effect:** a child who pauses and resumes can come back facing a different way and lose
  their bearing. Not a blocker (camera still under control), but worth a fix: warp the
  mouse to centre and feed zero look on the first frame after capture.
- **Caveat:** my clicks were synthetic (PostMessage / SendInput); a real mouse click on the
  button leaves the cursor at the same off-centre spot, so this should reproduce with a
  real mouse — needs a human check.

### D3 (carried from 514 D2, LOW / clarity) — no task card in Grove

- **Where:** Letterleaf Grove HUD, all captures of this session (`2111`, `2112`).
- **What I saw:** only `✦ 5`, the `Leafwhisk • Basket 0` chip, the legend and the reticle.
  The Grove goal is not written on screen; the Sun Arch sockets show `?`. No caption fired
  (`narration-*.log` has one cancelled `travel to grove` line). Whether the voice alone is
  enough could not be judged (no audio here).

### T-519-1 (MY TOOLING, not a game defect) — mouse look could not be driven

- Tried, in both third and first person: relative SendInput mouse moves (`in519.ps1
  mouse`), `SetCursorPos` jumps, the chat tool's middle-button drag (real global mouse
  motion, 20 steps), right-button drag, PostMessage. No view turn in any of ~10 captures
  (`w027`–`w033`, `w036`). The only yaw change ever seen after Play came from the
  pause-resume warp (D2), which proves the game does read a mouse-motion delta when one
  arrives.
- Keyboard worked partly: SendInput held `W` moved the child; PostMessage `Q`, `V`, `Esc`
  worked; SendInput `V`, `Enter`, `Esc` did not. Buttons (Play, Keep exploring) only
  activated with the chat tool's PostMessage click after hover, not with SendInput clicks;
  tool click coordinates are in 1568-wide window pixels. My PowerShell is DPI-virtualised
  (`SetCursorPos(413,560)` lands near physical `(702,974)`).
- **Consequence:** the walk could not turn, aim or solve any puzzle; I did not try to fake
  it with the developer console (`teleport`, `unlockall`, `--qa-no-focus-pause` were not
  used; the game was started with normal flags only).

### T-519-2 (MY TOOLING) — the 514 `input.ps1` was broken, not the game

`input.ps1` marshalled `INPUT` with the wrong union size (36 instead of 40 bytes) so
`SendInput` returned 0; replaced by `in519.ps1`. Listed so the 514 record's "real OS keys
through input.ps1" is not read as proof the same script works today.

## 5. Proven / not proven

**Proven (by hand, this session, on 11.84):**
- The Desktop 11.84 stamp is intact (33/33 sums OK; EXE hash equal to the brief) and runs
  from a scratch copy; saves stay in the scratch folder; Desktop untouched.
- From the 514 Grove save, relaunch → title (Grove backdrop, `Play`) → Play opens directly
  into the child's chase camera in Letterleaf Grove with the HUD on (D1 fixed for the
  camera; two clean launches, 20:43 and 21:06 UTC).
- The picture follows the child: held `W` walked the child forward and the camera stayed
  behind.
- Pause (`Esc`) shows `THE LOST LETTERS • LETTERLEAF GROVE / Take a little break / Keep
  exploring`; `Keep exploring` returns to the child's camera (third person and first
  person).
- D2: the view heading jumps after `Keep exploring` (2 of 2).
- D3: no Grove task card on the HUD; no caption in the narration log.
- No pink or full-screen colour flash in any of the 39 captures.

**Not proven:**
- Mouse look turning the shown view on 11.84 by hand (my input tools cannot produce the
  motion; the 517 probe and 518 packed probe pass with injected look).
- Any Grove puzzle progress, any other land (Falls, Glade, Peaks, Hollow, Cove), the ending,
  the closing card, the closing voice line, the Star Tree finale.
- The water rule in any land on 11.84.
- Hit/miss/voice/music by ear (I cannot hear this machine; narration log only).
- Frame rate or frame pacing (not measured).
- Pause-resume view jump with a real mouse (synthetic clicks only, D2 caveat).
- A child, pad or touch playtest.

## 6. Stills committed (`docs/qa/519/stills/`, 9 PNGs, clock in each name)

1. `2044-grove-after-play-chase-camera.png` — after Play on relaunch 1: chase camera behind the child in Grove, HUD `✦ 5` (1780x1024).
2. `2052-grove-after-keep-exploring-chase-camera.png` — after `Keep exploring`: child chase camera kept, heading changed (D2).
3. `2102-grove-title-card.png` — relaunch 2 title card `THE LOST LETTERS / LETTERLEAF GROVE / Play`.
4. `2106-grove-after-play-walk-camera-follows.png` — after `W` 1.4 s: the child has walked forward, camera behind.
5. `2111-grove-third-person-arch-ahead.png` — third person, Sun Arch ahead, Leafwhisk out.
6. `2112-grove-first-person-sun-arch.png` — first person (`V`): Sun Arch with three `?` sockets, guide ring.
7. `2115-grove-after-keep-exploring-view.png` — after pause → `Keep exploring` in first person: child camera kept, heading swung west (D2).
8. `2117-grove-pause-card.png` — pause card in first person, 21:17.
9. `2118-grove-pause-card-second.png` — pause card still open after further clicks, 21:18.

Other captures (not committed): `build/qa/519/work/w001..w039`; scratch logs in
`%TEMP%\sh519-walk\data\logs\` (`narration-1797885728.log`,
`narration-1797886840.log`).

## 7. Next step

1. Fix D2 (view jump after `Keep exploring`): centre the pointer and drop the first delta
   after mouse capture; add a probe or a hand check with a real mouse.
2. Repeat the walk with a human at the mouse, or an input path that produces real relative
   mouse motion on the Desktop build: start from the Grove save, finish the three letters
   and the Sun Arch, then Falls, Glade, Peaks, Hollow, Cove and the ending, with the water
   rule and pink-flash check per land.
