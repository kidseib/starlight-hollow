# 511 — live play test of `godot-alpha.11.81` (by hand, normal pace)

21 December 2026, UTC clock. Start 10:55, hard stop 12:45. **Result: BLOCKED — the walk
stopped at the first sunbeam.** No code, art, perf or export work in this piece.

- Build walked: the Desktop stamp `C:\Users\error\Desktop\StarlightHollow-11.81-2026-12-21`
  (EXE SHA-256 `05941d91b201e82f97e3c9a061c3c52488dcbe5781d7a86d4b7bd96abca53a26`, source
  `ba96eb8`, stamp `b4a915b`).
- Walk copy: `C:\Users\error\AppData\Local\Temp\sh511-walk\` (same EXE hash before launch,
  `sha256sum` equal). Saves lived in `…\sh511-walk\data\saves\normal\…-0.json`. The Desktop
  folder was not touched and has no `data` folder from this run; no probe state was written
  into the walk save.
- Launch flags: `--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`
  (see D5 for why). One clean run, one game process to the end (pid 3424).
- Input: real OS key and mouse events through the 507/509 helper scripts
  (`build/qa/511/work/input.ps1`, `shotc.ps1`). No console, no teleport, no scripted walk.
- Stills: `build/qa/511/stills/` (11 PNGs, clock in every name); all other captures in
  `build/qa/511/work/`.

## 1. What happened, in order

| UTC | What the child saw / did |
| --- | --- |
| 10:55–11:09 | Copied the stamp to scratch, verified the hash, built the input helper, found the window/DPI setup (D5). |
| 11:10:58 | Launch (scratch EXE). |
| 11:11:04–07 | Loading splash: stars and stripes, progress arc (`00-1108-loading-splash.png`). |
| 11:11:07 | Title card on screen. Clicking Play with the synthetic mouse did not start it (DPI-virtualised coordinates); `Enter` did. |
| 11:11:41 | `Enter` → Play. |
| 11:11:46 | Opening caption 1: "The lanterns are going out. One by one." (`01-1111-opening-caption.png`). |
| 11:11:54 | Opening caption 2: "Light it and the path opens. That is all." |
| 11:12:07 | Load-in: child on the ground at spawn (0, 30), seen from behind, third person. Card "SUNBEAM MEADOW / Free Mossy Puff from the sleepy vines / ☀ 0 of 3 sunbeams lit"; one-time hint "Move with WASD, look with the mouse, and click to fire at the sunbeam!"; prompt "WASD Move • Mouse Look • Q: Leafwhisk tickles vines"; legend row; guide arrow top-left; sunbeam marker. Arches in view with names: Pebblecount Cove, Letterleaf Grove, Tallybrook Falls, Lantern Hollow, Pattern Peaks, Storysong Glade (`02-1112-load-in-meadow-card-hint-prompt.png`). |
| 11:12–11:22 | Walked the meadow with WASD/mouse. Picked up 6 sparkles (`✦ 6`), discovery `meadow-teacup`. Prompts seen: "Shift Duck under", "PASS: the Leafwhisk chip stows itself". Wandered ~10 min without finding the vines (turns through the helper are uneven; the guide arrow/marker points to the sunbeam rise point at (-7.8, 7.8, 15.2), not to the vines at (-7.8, 18.0)). |
| ~11:22:15 | Found the three vine tangles. Prompt: "WASD Move • Mouse Look • Q: Leafwhisk tickles vines". Pressed `Q` (Leafwhisk out, ground ring ~5.7 m). Walked the ring past the three tangles with no click. All three cleared. |
| 11:22:21 | Rescue done: caption "Mossy Puff is free! Zap your round friend to wake the first sunbeam."; card now "Zap Mossy Puff to wake the sunbeam / ☀ 0 of 3 sunbeams lit"; Leafwhisk chip gone (stowed by the game, 509 fix works); prompt "WASD Move • Mouse Look • Click: zap Mossy". Save rev 8, story `[opening-lantern-ask, story-open-told, first-guide-intro, mossy-home]`, no `meadow-sunbeam-mossy` (`03-1122-rescue-done-card-zap-mossy-caption.png`). |
| 11:22–11:33 | Tried to find Mossy. The card says "Zap Mossy Puff" but the guide arrow and marker stayed at the empty rise point by the vines. Mossy ran home 14 m to (4.6, 9.4) by the Star Tree / market (2.8 s tween). Climbed the pond side and the bridge foot, saw the reticle change between hollow ring and nothing useful, no target found. |
| 11:33–11:36 | Pond test (item 2), stills `04`–`06`. |
| 11:36:18 | Found Mossy Puff at home by the Star Tree, facing the child. |
| 11:37:13–11:47:01 | Aimed with the mouse so the centre reticle sat on Mossy (belly at 11:37, head at 11:42). Reticle stayed the hollow ring. Clicked LMB at 11:37:23 (140 ms) and tapped `E` at 11:38:06, 11:39:41: the Starbolt fired (muzzle flash seen at 11:39:41, `q64a`), Mossy did not hop or sneeze, the card stayed "☀ 0 of 3 sunbeams lit" and the save never got `meadow-sunbeam-mossy` (`08`–`10`, `09`). Re-aimed at three pitches, walked closer, tried a second spot. Same result. **Walk stopped here, 11:47.** |

## 2. Defects

### D1 — BLOCKER: Mossy Puff at home cannot be zapped; the first sunbeam cannot wake

- **Where:** Sunbeam Meadow, by the Star Tree / market, Mossy at home (4.6, 9.4).
- **State:** rescue done (`mossy-home` in the save, `rescue_ready` true, Leafwhisk stowed
  by the game, card "Zap Mossy Puff to wake the sunbeam", prompt "Click: zap Mossy").
  Save at the time: rev 12, story `[opening-lantern-ask, story-open-told,
  first-guide-intro, mossy-home]`, discoveries `[meadow-teacup]`, no `meadow-sunbeam-mossy`.
- **Input:** mouse moved so the centre reticle was on Mossy's body (belly and head, ~4–5 m
  away); then LMB (140 ms) once at 11:37:23 and `E` three times (11:38:06, 11:39:41, and
  after re-aiming), always with the Starbolt in hand (HUD chip: no Leafwhisk).
- **What happened:** the reticle stayed the dim hollow ring while sitting on Mossy
  (`08-1137-mossy-home-reticle-hollow-ring-3x-crop.png`,
  `10-1142-mossy-reticle-hollow-again-3x-crop.png`). The shot fired (muzzle flash in
  `work/q64a.png`). Mossy did not hop, no sneeze, the card stayed "☀ 0 of 3 sunbeams lit"
  (`09-1139-zap-attempt-card-still-0-of-3.png`), the save was not written.
- **What should happen:** the reticle turns solid (491 clear state) on Mossy, the zap
  makes him hop and sneeze and wakes the first sunbeam: card "☀ 1 of 3 sunbeams lit",
  save gets `meadow-sunbeam-mossy`, guide moves to the next marker.
- **Effect:** the 495 opening chain cannot start; all lands stay locked; nothing past the
  first sunbeam was reached. The 509 hand run also failed to zap Mossy (Leafwhisk was in
  hand then); the Leafwhisk stow fix works now, but the zap still fails by hand, so the
  headless chain (`opening_smoke`, `qa_453_mossy_puff`) does not carry to the real mouse
  path.
- **Not fixed here** (piece rule: blocker ends the walk). Pointers for the fixer, not a
  diagnosis: `puff_target.collision_layer` is set to 0 at setup (`meadow.gd` 328), to 2
  in `_on_rescue_cleared()` (3635), and `_set_hub_object_active()` (2799–2800, called from
  `_set_hub_active(home)` in `_enter_zone`) rewrites every `StaticBody3D` under
  `mossy_creature` from `hub_layers`/default; the aim ray is `explorer.tscn` `Camera/Aim`
  (mask 3, `collide_with_areas` default off, ZapTarget is a StaticBody3D on layer 2).
  A headless probe should print `puff_target.collision_layer`, `aim.get_collider()` and
  `current_target` at the moment the reticle is on Mossy at home.

### D2 — Minor (clarity): after the rescue the guide points at empty ground

- **Where:** Sunbeam Meadow. After 11:22:21 the card reads "Zap Mossy Puff to wake the
  sunbeam" and the prompt "Click: zap Mossy", but the guide arrow and marker shaft/halo
  stay on the first sunbeam rise point at the vines (-7.8, 7.8, 15.2), 14 m from Mossy at
  home (4.6, 9.4). Cost in this run: about 15 minutes of searching with no direction.
- **What should happen:** the marker should sit on Mossy while he is the objective.

### D3 — Minor (water rule / camera): pond south rim and bridge foot hide the child

- **Where:** Meadow pond (centre (-13, 7.5)), south rim around (-15, 12) and the bridge
  foot near (-10, 11).
- **Input / result:** holding `W` into the pond from the south stops the child softly at
  the rim (`work/q49`→`q51`); `S` moves back freely (`q50`). The child never stood on open
  water. Good. But the rim leaf clumps stand in front of the child: the camera sits inside
  or behind the rim leaves, the child is hidden at the bottom of the frame
  (`05-1134-pond-rim-child-stopped-in-leaves.png`,
  `06-1134-pond-bridge-approach-camera-hid-by-leaves.png`), and pressing `D` along the rim
  slides part-way instead of going round. Finding the bridge's near end from the south
  bank took four tries.
- **What should happen (item 2):** the camera must not sit inside leaves at the pond rim;
  the way onto the bridge from the south bank should read clearly.

### D4 — Note: guide hint and prompt badge wait behind captions

At load-in the one-time hint and the prompt badge appeared at 11:12:07, about 15 s after
Play, because the two opening captions (and later speech) hold `_speech_busy()`. A child
sees the two story captions first and the controls line after. Not wrong, but it is the
reason the badge is not on screen at the first frame.

### D5 — Environment, not a build defect: window on a 720p 150 % desktop

The desktop is 1280x720 with Windows `AppliedDPI=144` (150 %). The default launch makes a
1280x720 logical window whose bottom ~30 px (the legend row) is below the screen edge.
`--resolution 1200x690 --position 0,0` gives a complete 1200x690 window with the whole HUD.
Title "Play" did not respond to the synthetic mouse click at these virtualised coordinates;
`Enter` starts Play.

## 3. Checks 1–9 — status on this walk

1. **Three Meadow sunbeams by hand 0→3:** NOT done, blocked at the first zap (D1).
   Proven by hand: prompt "WASD Move • Mouse Look • Q: Leafwhisk tickles vines", `Q`
   Leafwhisk, ground ring, three tangles cleared free with no click, card then "Zap Mossy
   Puff to wake the sunbeam / ☀ 0 of 3 sunbeams lit", Leafwhisk stowed by itself.
2. **Water rule in each land:** Meadow pond only, partly. Bank stops the child softly, the
   child never stood on open water; camera behind the rim leaves fails (D3). Falls, Cove,
   Words water not tested.
3. **495 first-puzzle guide:** load-in objective line, "☀ 0 of 3", first sunbeam marker
   and edge arrow all present (11:12:07). "Next marker after each sunbeam" and "lands are
   open" line NOT reached. Answer to "could a child tell what to do next": at load-in yes;
   after the rescue, only partly — the card is clear ("Zap Mossy Puff") but the arrow
   points away from Mossy (D2).
4. **Hub arches and walks:** arches stand at the hub and are readable with grey names
   (Tallybrook Falls, Lantern Hollow, Pattern Peaks, Storysong Glade, Pebblecount Cove,
   Letterleaf Grove seen) (`07-1135-hub-arches-grey-names-from-bridge-foot.png`). A walk
   into a land was not tested (locked).
5. **3p aim/reticle (491) and mouse-look flicker (489):** the reticle draws as a hollow
   ring over scenery and did not turn solid on Mossy (see D1). A solid-target hit was not
   achieved by hand, so "hit where the screen centre points" is not proven. Flicker: no
   shimmer or blink noticed in the meadow during turns near the pond, the bridge and the
   Star Tree; no per-land test near walls/trees was done.
6. **Loading splash and first 60 s:** splash 11:11:04–07, title by 11:11:07, Play by 11:11:41,
   caption 1 at 11:11:46, caption 2 at 11:11:54, load-in card + hint + prompt at 11:12:07.
   Sane time to control: about 1 s from Play to the world. Sound not heard (see below).
7. **Zones at pace:** only the Meadow opening. Worst clutter spot: the pond south rim and
   bridge foot (D3); worst confusion: finding the vines and then Mossy at home (D2).
8. **Ending, closing card, voice line:** NOT reached.
9. **Hit and miss sound:** NOT tested — the machine's audio cannot be heard by this run.

## 4. What this walk proves

- The stamp launches and reaches control in a sane time; loading splash shows 11:11:04–07,
  world in ~1 s after Play.
- The child is on the ground at spawn (0, 30), third person.
- 508's tangle promise by hand: prompt line exact, Q → Leafwhisk, ground ring, all three
  tangles clear with no click, Leafwhisk stows by itself (509 fix in this build).
- 495 guide at load-in: card, "0 of 3", marker, edge arrow, one-time hint, prompt, legend.
- 11.81 arches are visible at the hub with grey names while locked.
- Water bank stop in the Meadow pond: child never entered the water.
- Saves stayed in the scratch folder; Desktop stamp untouched.
- **D1 by hand:** with the Starbolt in hand and the reticle on Mossy at home, LMB and `E`
  do not wake the first sunbeam (4 attempts, 11:37–11:47).

## 5. What this walk does not prove

- Any sunbeam at all (0 of 3), the next-marker steps, the "lands are open" line.
- Any land beyond the Meadow hub: Letterleaf Grove, Tallybrook Falls, Storysong Glade,
  Pattern Peaks, Lantern Hollow, Pebblecount Cove — arrival, goal, pace, clutter, water
  rule, aim, flicker: none tested.
- The 3p reticle "clear" state and the hit-at-screen-centre rule on a live target.
- The ending, the closing card, the voice line.
- Sound of any kind (hit, miss, music, voice): not heard.
- Frame rate, or any visual claim about the stills beyond what is written above.
- Why the zap fails: the cause needs the probe named under D1; no game code was changed.

## 6. Next step

1. Find the runtime state of `puff_target.collision_layer` / aim collider at Mossy at home
   and fix D1 with a headless probe that also fails before the fix.
2. Then repeat this walk from Sunbeam Meadow 0→3 and on through the six lands and the ending.
