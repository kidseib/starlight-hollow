# 522 — live hand walk of `godot-alpha.11.85` from a Letterleaf Grove save

22 December 2026, UTC clock. Start 00:13:19, stopped the walk attempt at 00:44 UTC. No game
code, art, scene, audio, perf number or test was edited. No build or export was made.

**Result: D1 and D2 are confirmed fixed by hand on 11.85 in third and first person with
real mouse moves (stills before and after). The walk stopped in Letterleaf Grove with 0 of 3
letters: the mouse tool works, but I could not locate and finish the Grove Letterling
rescues by hand in the time (details in D4 and T-522-1). No other land was entered, so no
water rule, ending, closing card or closing voice line was reached.**

## 1. Build, seal and walk copy

- Build walked: the Desktop stamp `C:\Users\error\Desktop\StarlightHollow-11.85-2026-12-21`.
  - `StarlightHollow.exe` 208,630,896 bytes, SHA-256
    `e5800ec7501e9fbe58a54b11330b881d98f0c60f0519bc2692e622fe80042ce3` (matches the brief).
  - `BUILD.txt`: `godot-alpha.11.85`, `2026-12-22 00:00 UTC`.
  - `sha256sum -c SHA256SUMS`: exit 0, **37/37 OK** (checked 00:13 UTC).
  - `seal_check.ps1 -Seal`: exit 0, `SEAL LOGS OK`.
- Walk copy: `%TEMP%\sh522-walk` (`/tmp/sh522-walk`), copied from the Desktop folder; scratch
  EXE SHA-256 equal to the Desktop EXE before launch. Start save: the 519/514 Letterleaf
  Grove save (`zone = grove`, revision 40, `discoveries` = the five Meadow sunbeam keys,
  `quest_items = []`, `stars = []`, `solved = []`) at
  `sh522-walk\data\saves\normal\starlight-hollow-adventure-0.json`. Desktop folder never
  launched from and not changed.
- Launch flags: `StarlightHollow.exe --windowed --rendering-driver d3d12 --resolution
  1200x690 --position 0,0` (window at (0,0), pointer centre (600,345)).
- Input: only `godot/tools/qa/windows/mouselook.ps1` (focus, clickat, key, move) plus the
  chat window grab `build/qa/522/work/shot.ps1`. Captures at full window 1200x690: 67
  PNGs + JPG previews in gitignored `build/qa/522/work/`; 14 committed at
  `docs/qa/522/stills/`. Clock (UTC) is in every capture name.

## 2. What happened, in order

| UTC | What happened |
| --- | --- |
| 00:13:19 | Pull `Already up to date`, HEAD `33974d2`, tree clean. Seal and hash checked (37/37, seal OK). Scratch copy made, Grove save copied in. |
| 00:15:28 | Launch 1 (pid 7948). Title card `THE LOST LETTERS / LETTERLEAF GROVE / Play` (`001528-title.png`). |
| 00:15:57 | `Enter` (Play), waited 13 s: **Letterleaf Grove, third-person chase camera behind the child**, HUD `✦ 5`, legend. **D1 confirmed** (`001557-grove-play-loadin.png`). |
| 00:16:15 | Held `W` 1.0 s: child walked up the path toward the Sun Arch and the camera followed (`001615-grove-walk-follow.png`). |
| 00:16:18 | Real mouse move right 20×(16 px): view turned right (`001618-grove-look-turned.png`). Mouse look works in third person. |
| 00:16:22 | `Esc`: pause card `Take a little break / Keep exploring` over the frozen view (`001622-grove-pause-card.png`). |
| 00:16:25 | `clickat` (281, 370) on `Keep exploring`: card closed, pointer captured, **view identical to 00:16:18 — no jump** (`001625-grove-after-keep-exploring.png`). **D2 confirmed fixed in third person.** |
| 00:16:41 | `V` → first person; mouse move left 10×(16 px): view turned left (`001641-grove-1p-turned.png`). |
| 00:16:47 | `Esc` → pause card → `Keep exploring` (281, 370): **view identical to 00:16:41 — no jump** (`001647-grove-1p-after-keep-exploring.png`). **D2 confirmed fixed in first person.** |
| 00:16:49 | Mouse move left 5×(16 px) after resume: view turned left, so look still works after capture (`001649-grove-1p-look-after-resume.png`). |
| 00:17–00:44 | Grove exploration on the same session and 4 more relaunches (pids 7948, 23528, 24176, 14136, 3224; launcher `build/qa/522/work/launch.ps1`). Walked the clearing between the Sun Arch, the storybook stage, the west rim, the grove-b lesson round and the hanging ivy bower. Collected 4 floating sparkles (`✦ 5 → 9`, save `orbs` 15 → 20). Found the leaf drift (Leafwhisk, `Q` + `E`): caption "Leaves everywhere! There were sparkles hiding under that drift." Heard the grove-b lesson hint `Ball starts with buh. Buh, buh, ball. Carry the B stone.` after `R` beside the round station (`003012-grove-beeR0.png`). Saw the big guide bee fly out in third person after `R` (`003354-grove-bee-2.png`). Reached the small hanging-pod bower and a pale-lilac egg at the west green; `Q` + held `E` and single `E` on the egg did nothing (`004017-cal2-egg.png`, `004054-cal2-egg-3p.png`); it is not a whisk target and gave no prompt. **No Letterling was rescued; the Sun Arch stayed with its three empty `?` sockets.** Walk stopped at 00:44 UTC. |

Final scratch save: `starlight-hollow-adventure-0.json` `zone = grove`, revision 46, HUD `✦ 9`,
`quest_items = []`, `placed = []`, `stars = []`, `solved = []`, `story` unchanged from the
start save (`opening-lantern-ask`, `story-open-told`, `mossy-home`, `story-grove-arrive`),
`discoveries` unchanged (Meadow keys only). Nothing in the game progress changed except orbs.
(A second file `starlight-hollow-adventure-1.json`, revision 45, appeared in the scratch save
folder during the session; the game wrote it, I did not copy or edit saves.)

## 3. Lands and time

| Land | Entered | Clock time | Goal done | Notes |
| --- | --- | --- | --- | --- |
| Letterleaf Grove | loaded from the Grove save 5 times (00:15, 00:24, 00:27, 00:33, 00:39) | 00:15–00:44 (29 min) | **NO** — 0 of 3 letters, Sun Arch not solved | See §4–§6. |
| Sunbeam Meadow | not entered | — | (3 of 3 sunbeams in the start save) | Grove gates the rest. |
| Tallybrook Falls | not entered | — | No | Locked behind Grove. |
| Storysong Glade | not entered | — | No | Locked behind Grove. |
| Pattern Peaks | not entered | — | No | Locked behind Grove. |
| Lantern Hollow | not entered | — | No | Unlocks after the finale. |
| Pebblecount Cove | not entered | — | No | Locked behind Grove. |
| Ending / closing card / closing voice line | not reached | — | No | — |

## 4. D1 and D2 by hand on 11.85

### D1 (514 blocker) — title camera after relaunch: **CONFIRMED FIXED for the camera and look**

- Five relaunches from the Grove save (pids above): in each, Play (`Enter`) loaded directly
  into the child's third-person chase camera in Letterleaf Grove, HUD on, no wide title
  view, no black screen (title → world in about 10–12 s). No wrong camera.
- `W` walks the child and the camera follows (`001615`). Real mouse moves turn the view in
  third person (`001618`) and first person (`001641`). `Keep exploring` keeps the child
  camera and the heading (`001625`, `001647`).

### D2 (519 defect, LOW) — view jump after `Keep exploring`: **CONFIRMED FIXED**

- Third person: pause at 00:16:22, `Keep exploring` at 00:16:25 → the frame after resume is
  the same heading as before the pause (same Sun Arch/path/market layout, no yaw swing).
- First person: pause and resume at 00:16:47 → same heading; a 5×(16 px) move after resume
  turns the view normally. Probe 520 numbers for this build: `docs/qa/520-resume-look.md`
  (yaw Δ 0.0000, pitch Δ 0.0000) and `docs/qa/521-build-11.85.md` §7.2 (0.0000 rad in Grove
  and Pattern Peaks, third and first person).

## 5. Defects

### D3 (carried from 514/519, still OPEN, severity LOW / clarity, game) — no task card in Letterleaf Grove

- **Where:** Letterleaf Grove HUD, all 67 captures and all 5 launches.
- **What I saw:** the HUD shows only the `✦ N` counter (5 → 9), the legend
  `Click ✦ F ↻ Q ♪ R ▤ C ⏸ Esc`, the reticle, and the `Leafwhisk • Basket 0` chip while
  the whisk is out. There is no task card at the top-left, while Meadow shows
  `SUNBEAM MEADOW / … / ☀ N of 3 sunbeams lit` (514 record). The Sun Arch shows `?` in its
  three sockets. The only wording seen in Grove: station and curio captions from the
  narration log (§8). The goal is not written on screen.
- **How many times:** every capture, reproducible; still like that on 11.85.
- **Effect:** a child who cannot hear the voice has no written statement of the Grove goal.

### D4 (new, TOOLING + clarity observation, severity MEDIUM for a no-audio player) — the Grove letter rescues could not be found by hand from the on-screen cues in 29 min

- **Where:** Letterleaf Grove, all launches.
- **What I did:** walked with calibrated real turns (about 2.1–2.2° per 16-px step measured
  against the stage and the Meadow arch from spawn) and real `W`; used `R` (Listen), `Q`,
  `E` (tap and hold), `V`; checked the save file after each attempt.
- **What I saw:** `R` beside the grove-b round station only replays the B lesson (narration
  log `physical-hint-grove-b`); in open ground in third person `R` once showed the big bee
  flying to the right (`003354-grove-bee-2.png`), in first person no guide marker was seen
  in 8 tries (it may have hovered off-camera; not proven either way). No rescue spot was
  labelled with an on-screen prompt (for comparison Meadow showed `Q: Leafwhisk tickles
  vines` and `Click: zap Mossy`). At the hanging-pod bower and the pale-lilac egg at about
  (-19, 10) the reticle sat on the egg with the Leafwhisk out and held `E` and single `E`
  produced no muzzle flash, no caption and no save change. Whether the egg is a Letterling
  is not proven.
- **How many times:** every attempt 0 of 3 letters, 5 launches; repeats.
- **Class:** not a crash and not a control failure. It is partly my tooling limit (T-522-1:
  no position/heading readout, no map, no prompt at rescue sites) and partly a clarity
  limit of the Grove goal with the voice unavailable to me (same family as D3).
- **Note:** the game itself gave no blocker: input, camera, save, captions, stations and
  arch labels all worked.

### T-522-1 (MY TOOLING, not a game defect) — no position/heading feedback; mouse look gain had to be calibrated

- `mouselook.ps1` worked for every action used: `focus`, `clickat` (Play at 281,365; Keep
  exploring at 281,370), `key` (return, escape, v, w, s, q, e, r, space not used), `move`
  (16-px relative steps). First motion after each Play is dropped by the 520 fix (one step
  lost), as designed.
- Turn gain measured from landmarks: about 2.1–2.2° per 16-px step at 1200x690 window
  (20 steps moved the storybook stage from about −9° to +34° on screen). Early rough
  estimates caused drift; later walks with the calibrated gain landed where predicted
  (west rim/bower, grove-b round).
- No minimap, no position readout; I navigated by screenshots only.

## 6. Checks asked for, per land

- **Load-in (Grove):** correct land every launch, chase camera, no black screen (10–12 s
  title → world), no wrong camera, no colour flash.
- **Goal clear within ~30 s:** **NOT confirmed.** No task card (D3). Chinese whisper: an
  opening caption `The storybook is keeping something warm. Look for the li…` played at the
  lantern on the first session (narration log) but the goal (rescue the three letters, fill
  the Sun Arch) was not written anywhere I could see.
- **Pace:** walking speed normal; the clearing is compact; the path from spawn to the Sun
  Arch is clear. Not judged overall (no goal finished).
- **Clutter:** grass/flowers dense but the paths are clear; the hanging ivy bower and the
  lesson round are readable; no prop blocked a walk.
- **Arches read clearly:** the Sun Arch with three `?` sockets and the gold oval boards
  reads clearly from the path; the `Sunbeam Meadow` portal arch and its big label read
  clearly from the clearing. Other lands' arches not seen (locked).
- **Aim and shot:** mouse aim works; reticle is centred; Leafwhisk out (`Q`), whisked the
  leaf drift and found sparkles; `E` on the egg had no effect (no target).
- **Flicker / colour flash:** none seen in the 67 captures; no pink or full-screen flash.
  Only full-screen changes: the `Gathering starlight` splash (not captured) and the dim
  pause overlay.
- **Water rule:** **not tested** — no pond, river or sea edge reached; Grove has no open
  water.
- **Frame rate:** **no frame rate was measured.** No FPS probe or timer was used; nothing is
  claimed. No obvious stall seen while walking.
- **Sound:** **I cannot hear this machine.** Nothing claimed by ear. Read only from the
  narration logs in `%TEMP%\sh522-walk\data\logs\` and on-screen captions:
  `opening-lantern-wick-near` (first session), `physical-hint-grove-b` (B lesson replay),
  `curio-line-e5f8d22f` (leaf drift). Each had `status: playing` in the log.
- **Pink / full-screen colour flash:** none. (The pale-lilac egg close-up at `004220` is a
  world object, not a flash.)

## 7. Proven / not proven

**Proven (by hand, this session, on 11.85, scratch copy):**
- Desktop 11.85 stamp intact (37/37 SHA256SUMS, hash equal, seal OK) and runs from the
  scratch copy; saves stay in the scratch folder; Desktop untouched.
- D1 fixed by hand: relaunch from a Grove save → title → `Enter` → chase camera behind the
  child in Letterleaf Grove (5 launches); `W` walks and the camera follows; real mouse
  moves turn the view in third and first person; `Keep exploring` keeps the camera.
- D2 fixed by hand: pause → `Keep exploring` no view jump in third person and first
  person; look works after resume.
- D3 still open: no task card in Letterleaf Grove on 11.85.
- The mouse tool `mouselook.ps1` drives focus, clicks, keys and relative look moves on
  11.85 as intended.
- No pink or full-screen colour flash in 67 captures.

**Not proven:**
- Any Letterling rescue, the Sun Arch, the Grove Star Seed (0 of 3 letters).
- Sunbeam Meadow plant, Tallybrook Falls, Storysong Glade, Pattern Peaks, Lantern Hollow,
  Pebblecount Cove, the ending, the closing card, the closing voice line.
- The water rule in any land.
- Frame rate or pacing (not measured).
- Any audio by ear; the guide bee in first person; what the pale-lilac egg is.

## 8. Stills committed (`docs/qa/522/stills/`, 14 PNGs, 1200x690, UTC clock in name)

1. `001528-title.png` — title card `THE LOST LETTERS / LETTERLEAF GROVE / Play`.
2. `001557-grove-play-loadin.png` — after relaunch + `Enter`: chase camera in Grove, HUD `✦ 5` (D1).
3. `001615-grove-walk-follow.png` — after `W` 1.0 s: child moved, camera followed.
4. `001618-grove-look-turned.png` — after 20×(16 px) right: view turned (third person, before pause).
5. `001622-grove-pause-card.png` — pause card `Take a little break / Keep exploring`.
6. `001625-grove-after-keep-exploring.png` — after `Keep exploring`: same view as 001618 (D2 fixed).
7. `001641-grove-1p-turned.png` — first person, after 10×(16 px) left (before pause).
8. `001647-grove-1p-after-keep-exploring.png` — after `Keep exploring`: same view (D2 fixed, 1p).
9. `001649-grove-1p-look-after-resume.png` — after 5×(16 px) left: look works after resume.
10. `002047-grove-near-s-sign.png` — first person with Leafwhisk out, Grove path and lesson stones.
11. `003012-grove-beeR0.png` — grove-b round station; HUD `✦ 9`, legend, no task card (D3).
12. `003354-grove-bee-2.png` — third person near the Sun Arch; big guide bee right of the child after `R`.
13. `004017-cal2-egg.png` — first person at the west bower, Leafwhisk out, pale-lilac egg (D4).
14. `004054-cal2-egg-3p.png` — third person of the same spot.

Other captures (`build/qa/522/work/`, gitignored): 67 PNG/JPG pairs. Scratch logs:
`%TEMP%\sh522-walk\data\logs\narration-*.log`.

## 9. Next step

A human at the mouse, or a walk with on-screen prompt text: finish the Grove letters
(S, U, N) and the Sun Arch, plant the Seed in Meadow, then Falls → Peaks → Words → Cove →
tree finale → Hollow ending, with the water rule and a real FPS measurement. Also worth
fixing next: D3 (Grove task card).

## 10. Post-commit check (00:47 UTC)

One more launch (pid 20016) re-walked to the west hanging-pod bower, put the reticle on the
pale-lilac egg with the Leafwhisk out (`Q`), held `E` 1.8 s: no change, no prompt, no
flash, save unchanged (`004719-s-try-on`, `004723-s-try-q`, `004728-s-try-e` in
`build/qa/522/work/`, not committed). The egg does not react to `E` or `Q` + `E`.
