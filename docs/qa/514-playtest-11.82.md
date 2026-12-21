# 514 — live play test of `godot-alpha.11.82` (by hand, normal pace)

21 December 2026, UTC clock. Start 15:17, hard stop 17:07. **Result: BLOCKED — after a
relaunch, a save in Letterleaf Grove plays with the title camera fixed on screen.** The
walk stopped at 17:11 UTC. No code, art, perf or export work in this piece; no game code
edited.

- Build walked: the Desktop stamp `C:\Users\error\Desktop\StarlightHollow-11.82-2026-12-21`
  (EXE SHA-256 `10d3b99e590fdedb1f69537f23a1fd710feadbea3120d474d70eba5eac95969e`, stamped
  `8443c01`, HEAD `71be141`). Desktop folder never launched from and not changed.
- Walk copy: `%TEMP%\sh514-walk\` (Git Bash `/tmp/sh514-walk`), copied from the Desktop
  folder; `sha256sum` of the two EXEs equal before launch. Saves and logs went to
  `…\sh514-walk\data\`; no probe or test state was written into the walk save.
- Launch flags: `StarlightHollow.exe --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`
  (same 720p 150 % desktop reason as 511 D5). Input: real OS keys and mouse through
  `build/qa/514/work/input.ps1` (`SendInput`); screen grabs through `shotc.ps1`. No
  console, no teleport, no scripted walk.
- Session note: the first pass ran 15:17–15:55 UTC and ended when the chat session ended.
  The walk resumed at 16:54 UTC on the same scratch save and continued from there. The
  clock times below are one sequence.
- Stills: `build/qa/514/stills/` (13 PNGs, clock in every name; `build/` is gitignored).
  All other captures are in `build/qa/514/work/` (`w1`–`w106`).

## 1. What happened, in order

| UTC | What the child saw / did |
| --- | --- |
| 15:17:57 | Launch (scratch EXE). |
| 15:18:00 | Loading splash (`1518-loading-splash.png`). |
| 15:18:05–07 | Title card with Play (`1518-title-card.png`). |
| 15:19:12 | `Enter` → Play. |
| 15:19:16 | Opening caption 1: "The lanterns are going out. One by one." (`1519-opening-caption-1-hub-arches-grey.png`, 15:19:17: six hub arches with grey names: Pebblecount Cove, Letterleaf Grove, Tallybrook Falls, Lantern Hollow, Pattern Peaks, Storysong Glade). |
| 15:19:21–32 | Captions 2–4: "The way north is shut. The first lantern is past the market." / "Take what the light leaves. You will need it." / "The first lantern is dark. Its wick hides in the Grove storybook." |
| 15:19:22–23 | Load-in in Sunbeam Meadow, about 10 s after Play, while the captions still ran: child on the ground at spawn (0,30), third person. Card "SUNBEAM MEADOW / Free Mossy Puff from the sleepy vines / ☀ 0 of 3 sunbeams lit"; hint; prompt; legend (`1519-load-in-meadow-0-of-3.png`). |
| 15:20:16 | At the three vine tangles. `Q` → Leafwhisk out, prompt "Q: Leafwhisk tickles vines". |
| 15:20:31 | Held `E` + `W` 1.1 s through the tangles → rescue done. Card "Zap Mossy Puff to wake the sunbeam / 0 of 3"; caption "Mossy Puff is free! Zap your round friend to wake the first sunbeam."; Leafwhisk stowed by itself; prompt "Click: zap Mossy" (`1520-sunbeam-step1-rescue-done-leafwhisk-stowed.png`, 15:20:35). Save `story = [opening-lantern-ask, story-open-told, first-guide-intro, mossy-home]`. |
| 15:21–15:25 | Walked to the Star Tree / market. Mossy Puff stood at his home by the Star Tree with the guide marker over him; prompt "Click: zap Mossy"; card still 0 of 3 (`work/w25.png`, 15:25:29). |
| 15:26:15 | `LMB` with the pale Mossy under the reticle (off-centre dot at ~(675,397) of the 900-wide view) → **1 of 3**. Card "Catch the floating sunbeam / 1 of 3 sunbeams lit"; caption "One sunbeam! Mossy Puff sneezed it out. Two more to find!" (`1526-sunbeam-1-of-3-mossy-sneezed.png`, 15:26:18). Save got `meadow-sunbeam-mossy`. |
| 15:31 | Relaunch (after a window/Start-menu problem in the harness). Spawn (0,30), progress kept. |
| 15:33:58 | Jumped (`Space`) under the floating trail sunbeam → **2 of 3**. Card "Look up and zap the golden bud / 2 of 3 sunbeams lit"; caption "Two sunbeams! One more, explorer!" (`1534-sunbeam-2-of-3-trail-beam.png`, 15:34:02). Save got `meadow-sunbeam-trail`. |
| 15:40 | Relaunch again (same harness reason). Spawn (0,30), progress kept, 2 of 3. |
| 15:42:19 | Under the Star Tree, pitched up, bud under the reticle, `LMB` → **3 of 3**. Card "The lands are open! Follow an arch / 3 of 3 sunbeams lit" (`1542-sunbeam-3-of-3-lands-open-card.png`, 15:42:50). The opening line fired: caption and voice cue "Three sunbeams! The Star Tree is waking up. Look at all those lights!" at 15:42:19 (narration log), followed at 15:42:24 by "The Grove Arch is awake! Walk through when you are ready." Save got `meadow-sunbeam-root`. |
| 15:42:43–15:44:47 | Walked from the market to the Letterleaf Grove arch (-30,-16), round stalls and trees. The Grove arch was open. **Entered Letterleaf Grove at 15:44:47** (save `zone = grove`, rev 30). |
| 15:44:56 | Grove arrival view (`1544-arrival-letterleaf-grove.png`): green land, the Sun Arch with S/U/N sockets, storybook stage, lantern, a Puff friend. Lines in the narration log: "The Grove storybook is just ahead…" 15:44:33; "Letterleaf Grove has lost its letters. Listen, and help…" 15:44:47; "Psst. The little bee knows more than she says." 15:45:22 and 15:45:38. |
| 15:44–15:48 | Walked W+A 2.6 s, W 2.6 s, W 2.5 s from spawn (0,32) north, to about (-12,-1). Passed the `grove-sun` lesson at (-4,-10): "This arch has three empty sockets. Listen: sss… uhh…" (15:46:34) and "Sss… uhh… nnn. That is sun! Zap the stone that says…" repeated at 15:46:59, 15:47:23, 15:47:47, 15:48:11. Saw a purple Puff friend and stations. No letter rescued, none placed, no Grove puzzle finished. |
| 15:48:33 | Relaunch in Grove (pid 22728). Spawn (0,32) facing north; Escape shows the pause card "THE LOST LETTERS • LETTERLEAF GROVE / Take a little break". After Enter ("Keep exploring") the W/S/D keys and mouse look did not change the view. Stills `w75`–`w80`. |
| 15:53–16:54 | Session ended; a process launched at 15:53 was left idle. Walk resumed at 16:54 with that process closed. |
| 16:58:08 | Clean relaunch (pid 15856), 16 s to the title (`w91`, 16:58:22, "Starlight Hollow / Play" over the Grove scene). |
| 16:58:34 | `Enter` → Play, waited 12 s. `w92` (16:58:46): HUD on (✦ 1, legend, reticle) but the view is still the wide title shot of Grove. Then `face:26:34:0` (about 180°) + `W` 2.4 s: view unchanged, ✦ 1 → 2, save rev 34 → 36 (`w93`). |
| 17:00:47 | `D` 1.5 s: view unchanged; `Escape` → pause card (`w95`). |
| 17:05:45 | `Enter` (Keep exploring) + `W` 2.6 s: `w96` looked like a closer view under the child with the prompt "Hold to float down on your sail"; `W` 1.5 s at 17:07:23 (`w98`) and `A` 2.8 s + `W` 1.9 s at 17:08:21 (`w99`) left the wide fixed view unchanged. `W` 2 s at 17:08:57: view unchanged, ✦ 3 → 5 (`w101`). The child was walking and collecting sparkles; the camera did not follow and mouse look did not turn the visible view. |
| 17:10:15 | Final clean relaunch (pid 10416). Title at 17:10:16 (`w102`). |
| 17:10:31 | `Enter` → Play, wait 13 s → `w103`: HUD on (✦ 5, legend, reticle), child standing at spawn, view = the same wide title shot. |
| 17:10:51 | `W` 2.0 s → `w104`: the child walks up the path toward the arch, camera stays at the wide shot. |
| 17:10:54 | `Escape` → pause card "Take a little break" (`w105`). |
| 17:10:59 | `Enter` (Keep exploring) + `W` 1.0 s → `w106`: camera still the fixed wide view. **Walk stopped here, 17:11.** |

Final scratch save: `zone = grove`, rev 36, `stars = []`, `solved = []`,
`story = [opening-lantern-ask, story-open-told, mossy-home, story-grove-arrive, first-guide-intro]`,
`discoveries = [meadow-sunbeam-mossy, meadow-teacup, meadow-first-spark, meadow-sunbeam-trail, meadow-sunbeam-root]`.

## 2. Defects

### D1 — BLOCKER: after a relaunch, a save in Letterleaf Grove loads and plays with the title camera on screen

- **Where:** Letterleaf Grove, any save made in Grove, after quit and relaunch from the
  title screen. Seen in three separate processes: pid 22728 (15:48:33), pid 15856
  (16:58:08) and pid 10416 (17:10:15).
- **State:** save `zone = grove`, rev 34–36, story includes `story-grove-arrive`,
  discoveries as above. Load-in spawn (0,32).
- **Input:** on the title card, `Enter` (Play). Then `W`, `A`, `D`, mouse moves
  (`face`), `Escape` (pause), `Enter` (Keep exploring).
- **What happened:** Play is accepted and the HUD comes on (✦ count, legend, reticle),
  but the screen shows the wide title-screen view of Grove, not the child's third-person
  camera. The child **is** controllable: `W` 2.0 s walks the child up the path (`w104`,
  visible in the wide shot), sparkles go ✦ 1 → 2 → 3 → 5 and the save rev goes 34 → 36.
  The picture does not follow the child. Mouse motion does not turn the visible view
  (the view is the same after a 180° turn and strafe, `w92` → `w99`). Escape opens the
  pause card. Enter on "Keep exploring" closes it, but the camera stays on the wide
  shot (`w103` → `w106`). One capture (17:05:52, `work/w96.png`) looked like a closer
  view under the child with the prompt "Hold to float down on your sail"; the next
  captures were back on the fixed wide view.
- **What should happen:** after Play the child's chase camera is the current camera, the
  view turns with the mouse, and the picture follows the child.
- **Effect:** a child who quits in Grove and comes back sees a screen that does not
  respond to the mouse and does not follow them. They cannot steer by sight or aim.
  The land was normal when entered on foot from the hub in the same run (15:44:47,
  `1544-arrival-letterleaf-grove.png`) and the Meadow relaunches in the same run were
  normal (`w58`), so this is specific to loading a save that starts in Grove, not to
  Grove itself. Not seen on the two Meadow relaunches of this walk (15:31, 15:40).
- **Likely source (not fixed, pointer only):** `godot/world/meadow.gd` `_warm_hidden_views()`
  saves `previous_camera := get_viewport().get_camera_3d()` before the warm-up and
  restores it at the end (lines ~665, 1090–1092). When the game is started from the
  title screen, the current camera at that point is the title camera of
  `intro_cinematic.gd` (`title_shot()`, line 86), so the warm-up hands the title camera
  back and the child's camera never becomes current. Needs a probe that prints
  `get_viewport().get_camera_3d()` before and after `_warm_hidden_views()` on a title
  Play with a Grove save, and the same on a Meadow save (where the walk was normal).
- **Not fixed here** (piece rule: a blocker ends the walk).

### D2 — Note (clarity): no task card is visible in Grove after arrival

- **Where:** Letterleaf Grove, arrival at (0,32) and while walking, 15:44–15:48 and
  16:58–17:11 (`w70`, `w98`).
- **What happened:** the Meadow HUD shows a task card ("SUNBEAM MEADOW / … / ☀ 0 of 3").
  In Grove no card is drawn at the top-left; the HUD shows only ✦, the legend and the
  reticle. The goal comes from the spoken captions and the yellow guide ring around the
  Puff friend (which stayed visible in the same place at the left during the whole
  Grove time). I could not judge how clear that is because I cannot hear the voice.
  Not recorded as a fault, only as an observation for the "does a child know what to
  do next" question.

### D3 — Note (tooling): my own harness caused most relaunches

The two relaunches in Meadow at 15:31 and 15:40 were caused by my input helper and the
Start menu / DPI setup of this machine (same class as 511 D5), not by the game. They are
listed only to explain the clock. `touch_mode` and the off-centre reticle at (675,397)
of the 900-wide view were the same as recorded in the 511/512 notes.

## 3. Checks — status on this walk

1. **Meadow 0 → 3 of 3 by hand:** DONE. Rescue, Mossy at home, trail sunbeam, golden
   bud; card, captions, guide and save updated at each step; guide marker followed the
   live objective (Mossy at home, then the trail beam). The Grove arch opened and was
   used.
2. **All six other lands:** only **Letterleaf Grove** was entered (on foot, 15:44:47).
   Falls, Glade, Peaks, Hollow and Cove were not entered. Grove was not finished: no
   letter rescued or placed, no lesson solved, no star. The walk stopped on D1 when the
   next launch of the Grove save gave no usable camera.
3. **Water rule in every land:** **not tested** in this walk (no pond, sea, river or
   canal edge was walked to). 511's Meadow pond bank result is for build 11.81 and is
   not carried as 11.82 evidence.
4. **Hub arches while locked, walk from hub into a land:** the six grey arch names were
   on screen at 15:19:17 while all lands were locked (`1519-opening-caption-1-hub-arches-grey.png`).
   The walk into Letterleaf Grove worked at 15:44:47. The other five arches were not
   walked in this piece.
5. **Mouse look, flicker, aim:** in Meadow the view turned with the mouse, followed the
   child and aimed: Mossy at home took the `LMB` and woke the sunbeam; the golden bud
   took the `LMB`; the trail beam woke on the jump. No full-screen colour flash, pink or
   other, was seen in Meadow or Grove and none is in any of the 13 stills or the 106
   work captures. Wall/tree corner look and aim was not tested per land (walk stopped
   in Grove). In the D1 state mouse look produced no visible turn at all.
6. **Opening first 60 s:** launch 15:17:57, splash 15:18:00, title 15:18:05, Play
   15:19:12, caption 1 15:19:16, load-in 15:19:22–23 (about 10 s after Play), captions
   ran to 15:19:32. Sane; see table. One extra caption/voice cue at the third sunbeam:
   "Three sunbeams! The Star Tree is waking up. Look at all those lights!" (15:42:19).
7. **Closing card and voice line:** NOT reached. The ending was not reached.
8. **Hit and miss sound:** **not heard.** I cannot hear this machine's audio. Hits and
   misses were read from the reticle, the card, the save and the picture (muzzle flash),
   not from sound. Music and voice lines were read from captions and the narration log
   only; whether the voice line was audible is not judged.
9. **"Pink flash":** none seen in this walk (see item 5). A note in this chat said a
   test tool of the parallel piece 516 puts a full magenta screen card in front of signs
   on this shared desktop. Such a card can look like a game flash, but I did not see it
   in any capture and I cannot say what the game itself does on other machines. The only
   other full-screen colour changes seen were the Windows title bar turning purple when
   the window lost focus (`w63`, `w64`), which is the OS, not the game.

## 4. What this walk proves

- The Desktop 11.82 stamp launches from a scratch copy, same EXE hash, in a sane time,
  and its saves stay in the scratch folder; the Desktop stamp was not changed.
- Sunbeam Meadow can be finished by hand, 0 → 3 of 3: vines and Leafwhisk rescue,
  Mossy Puff at home zappable with the reticle, trail sunbeam jump, golden bud zap;
  card, captions, guide marker and save follow each step (`meadow-sunbeam-mossy`,
  `meadow-sunbeam-trail`, `meadow-sunbeam-root` in the save).
- The "lands are open" step fires, the Grove arch opens, and the walk from the hub
  through the arch into Letterleaf Grove works and loads the Grove with the normal
  chase camera.
- Grove shows its arrival scene, the Sun Arch sockets, the bee and Puff friend, the
  guide ring, and the `grove-sun` lesson captions.
- D1 by hand: after a relaunch with a Grove save, Play leaves the title camera on
  screen; the child moves and acts but the camera does not follow and mouse look does
  not turn the visible view; pause and Keep exploring do not restore it (three launches,
  last one clean and logged, 17:10:15–17:10:59).
- No pink or other full-screen colour flash in any of this walk's captures.

## 5. What this walk does not prove

- Any of Tallybrook Falls, Storysong Glade, Pattern Peaks, Lantern Hollow or
  Pebblecount Cove: load, arrival, goal, pace, clutter, water rule, arches, aim,
  flicker — none entered or tested.
- Finishing Letterleaf Grove (letters S, U, N, the Sun Arch, the star seed) and the
  Grove guide and pacing beyond the arrival minutes.
- The water rule in any land on 11.82.
- The ending, closing card and voice line; the Hollow wish; the Star Tree finale.
- Hit, miss, music and voice audio by ear (I cannot hear the machine's audio).
- Frame rate or any timing beyond the clock times written above.
- Whether D1 also happens on a relaunch with a save in another non-Meadow land, or on a
  Meadow relaunch on this build beyond the two seen normal here (15:31, 15:40); the
  cause is a pointer only, not measured with a probe.
- A human look at the stills; they were captured, not reviewed by another person.

## 6. Stills (`build/qa/514/stills/`, 13 PNGs, clock in every name)

1. `1518-loading-splash.png`
2. `1518-title-card.png`
3. `1519-opening-caption-1-hub-arches-grey.png`
4. `1519-load-in-meadow-0-of-3.png`
5. `1520-sunbeam-step1-rescue-done-leafwhisk-stowed.png`
6. `1525-mossy-at-home-aimed-before-zap-0-of-3.png`
7. `1526-sunbeam-1-of-3-mossy-sneezed.png`
8. `1534-sunbeam-2-of-3-trail-beam.png`
9. `1542-sunbeam-3-of-3-lands-open-card.png`
10. `1544-arrival-letterleaf-grove.png`
11. `1710-defect-grove-reload-after-play-title-camera-hud.png`
12. `1710-defect-grove-reload-child-walks-camera-fixed.png`
13. `1710-defect-grove-reload-pause-card.png`

No ending still exists: the ending was not reached.

## 7. Next step

1. Fix D1: make the child's camera current after Play from the title screen (do not
   hand the title camera back from `_warm_hidden_views()`), with a probe on a Grove save
   relaunch that fails before and passes after, and repeat on a Meadow save.
2. Then repeat the walk from a Grove save relaunch and go on through the six lands and
   the ending, with the water rule and the pink-flash check per land.
