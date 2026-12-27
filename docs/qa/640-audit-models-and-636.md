# 640 — audit of `models-art` (`72af23c`) and `636-onboarding` (`90677e3`) before the merge and the next build

Date: 27 December 2026 UTC. Written on `godot-development` in the main tree
(`612a1ee`). Neither worktree was edited. No game process, suite, gate or
export was started. One scratch Godot 4.7.2 project was run outside the repo
for two engine facts (tween, exit-tree); it is named in §9.

**Verdict: GO for the merge, with record-only corrections on `636-onboarding`
and a must-fix list for the next build.** Details and conditions are in §10
and §11.

Labels used below: **PROVE** = shown by code, file diff, GLB dump or log at the
named commit. **CLAIM** = stated by a record but not supported by the evidence.
**FALSE** = contradicted by the code or the evidence.

## 0. Branch and merge state

- `models-art` local = `origin/models-art` = **`72af23c`**, worktree clean.
  `636-onboarding` local = `origin/636-onboarding` = **`90677e3`**, worktree
  clean.
- Merge base of both with `godot-development` (`612a1ee`): `4a8b82be`.
- `git merge-tree --write-tree` exits 0 with no conflict for
  `612a1ee + 636-onboarding`, `612a1ee + models-art` and
  `636-onboarding + models-art`. No changed file is in common between
  `636-onboarding` and `models-art`, and none between `636-onboarding` and
  `godot-development` since `4a8b82be` (empty `comm -12`).
- `godot/VERSION` is `godot-alpha.11.75` on both branches.
- Since the 638 audit (`cb0c111`), `636-onboarding` added `fd5f82c`
  (sky warm), `15ea9d8` (deferred save, prewarm, owed-prompt exemption,
  device words), `5ed43c2`, `348d383`, `bd70c72` (records), `39b7815` (park
  print, ring tween, probe aim) and `90677e3` (record). This audit reads all
  of `4a8b82be..90677e3` for code and checks the six items named in the brief.
- `qa_opening_loop` and `qa_chapter_two` are in `godot/tools/qa/gates.sh`
  (lines 40–44), a manual script, **not** in the 124-entry `run_suite.sh`
  and not called by a workflow. Their red checks do not fail CI; they fail
  their own budgets.

## 1. Model swap (`models-art`, `72af23c`)

Method: parsed the GLB JSON chunks of the old files at `612a1ee` and the new
files in the `models-art` worktree; read `explorer.gd`, `explorer.tscn`,
`meadow_world.gd`, `island_runtime.gd`; read the logs in
`docs/qa/639/logs/`.

**Hero — `godot/assets/models/player.glb`**

- **PROVE — rig, clips and shape are the same contract.**
  - GLB dump at `72af23c`: 24 nodes, 1 mesh (`PlayerBody`), 1 material
    (`Explorer atlas`), 1 embedded PNG, 1 skin with **22 joints**, **18**
    animations: `fall, fall_hold, glide, glide_hold, grab, grab_hold, idle,
    idle_hold, interact, interact_hold, jump_hold, jump_up, land, land_hold,
    pull_up, pull_up_hold, run, run_hold`. The base file at `612a1ee` has the
    same 24 nodes, 1 mesh, 1 material name, 1 image and 18 animation names.
  - The game asks for `idle, run, fall, glide` and their `_hold` twins
    (`explorer.gd:374`) and for `grab, pull_up, glide, jump_up, fall, land,
    interact, run, idle` (`explorer.gd:2102–2129`, `_drive_body`). All 18 are
    present.
  - `qa_448_child_model` at `72af23c` (`docs/qa/639/logs/child_model.log`):
    33 checks, 0 failures. Key PASS lines: "22 bones (expected 22)", "every
    exact rig bone name is present (missing [])", "exactly 18 clips and no
    others (found 18, extra [])", "one surface (1)", "the atlas is a square
    image at least 256 px (512x512)", "the body stands 1.84 m tall (range
    1.60-1.85)", "the soles sit on the origin (0.002 m)", palm gap 0.0402 m
    for both tools.
  - Rest-pose AABB from the GLB accessors: old x −0.319..0.319, y
    0.004..1.814, z −0.281..0.290; new x −0.344..0.344, y 0.002..1.838, z
    −0.320..0.311. The mesh is at most 2.6 cm wider; height is inside the
    guard (1.60–1.85).
  - `godot/player/explorer.tscn` is not in the branch diff. At `72af23c` it
    still declares `CapsuleShape3D` radius 0.33, height 1.5 at y 0.73
    (lines 9–11, 18–20). Collision footprint unchanged.
  - `qa_435_animations` 41/0 and `qa_third_person` 54/0 at the same tree
    (`docs/qa/639/logs/`). Headless boot 37/0, 0 ERROR, 0 SCRIPT ERROR, 0
    WARNING (`headless-final.log:258` and count in the 639 record §5).

**Star Tree — `godot/assets/models/star_tree_alpha8.glb`**

- **PROVE — `trunk` and its bounds exist and seat the tree.**
  - New GLB: 2 nodes, 2 meshes, 7 materials, 0 images, 0 skins. Nodes are
    `trunk` and `canopy`, both at the origin (no translation, scale or
    rotation). Old GLB: 159 mesh nodes, 10 materials, 0 images.
  - Trunk AABB, new: x −0.3138..0.3137, y 0..2.0388, z −0.315..0.315 (half
    0.315, height 2.039). Old trunk: x −0.2935..0.3207, y −0.0089..2.2111,
    z −5.532..−4.902 with the node offset that `_rebase_tree_parts` removes;
    after the rebase its half-x is 0.307, half-z 0.315, height 2.22.
  - `meadow_world.gd:576–583` builds the tree at `(0, 0, 5.4)`, scale 4.6,
    yaw 0.18 and calls `_rebase_tree_parts`, `_add_tree_collision(1.45,
    5.0)`, `_shape_star_tree`, `_dress_star_tree`, `_fit_tree_face`.
  - `_rebase_tree_parts` (`meadow_world.gd:735–760`): `find_child("trunk")`
    is found; offsets rebased by `trunk.position` (now zero, so no change);
    hides `limb_/root_/thread_/light_/trunk_band` (none exist now, nothing to
    hide); seats the tree on the trunk AABB bottom (`+0.02`, was `+0.02` for
    the old `−0.0089` min). `STATIC263 … kept=star_tree_alpha8` in
    `headless-final.log:21` shows the tree is still kept out of the static
    merge.
  - `_shape_star_tree` (`762–798`): the flat-board heuristic
    (`dims[0] < 0.32` and `dims[2] > 1.0` world metres) does not match the new
    trunk (thinnest side 0.627 m) or canopy (2.81 m). Branch tiers derive from
    the trunk height: old 2.22 × 4.6 = 10.21 m → tiers at 3.68 / 4.70 / 5.72
    m above the trunk base; new 2.039 × 4.6 = 9.38 m → tiers at 3.38 / 4.32 /
    5.25 m. Reach falls from 0.87–1.17 m to 0.80–1.08 m; trunk branch width
    0.20 → 0.19 m. **The runtime lower limbs sit 0.3–0.5 m lower than before.**
    No record states this. The new canopy spans model x −1.452..1.442, y
    −0.007..3.76, z −1.445..1.371 (in game about 4.6 × 2.9 × 2.8 m, 17.3 m
    tall), so the lower tiers still enter it.
  - `_dress_star_tree` (`802–834`) uses only the ground height; unchanged.
  - `_fit_tree_face` (`836–862`): face at ground + 2.12 m, z =
    trunk AABB `end.z` − 0.26. Half-z is 0.315 in both files, so the face lands
    at the same world point (5.4 + 0.315 × 4.6 − 0.26 ≈ 6.59 m before the
    0.18 yaw, the same as before). Old eye/smile nodes are looked up with
    `if old:`; their absence is safe.
  - `island_runtime.gd:2388` lists the camera occluder `star_tree_alpha8/trunk`.
    The node exists. No world script reads `canopy_`, `lobe_`, `limb_`,
    `thread_` or `trunk_band` by name (searched).
- **PROVE — no material or texture path that another scene expects is gone.**
  - Tree materials: old `star_bark, star_bark_light, star_face, star_eye,
    star_cut, star_leaf_dark, star_leaf_mid, star_leaf_light, star_leaf_warm,
    star_lantern`; new the same set without `star_face, star_eye, star_cut`
    (the runtime builds its own face, `meadow_world.gd:847–861`). No file
    references those three names (searched `godot/` without `tools/build_`).
  - Hero: the material name `Explorer atlas` and the embedded PNG are
    unchanged; `explorer.tscn:7` is the only scene reference to
    `res://assets/models/player.glb`. The side-car
    `player_player448_atlas.png` is referenced only by its own `.import`
    (the GLB embeds its image); it was regenerated with the model.
  - `player.glb.import` and `star_tree_alpha8.glb.import` are unchanged (same
    UIDs `uid://dlhfjv0oe1oce`, `uid://bffacqpur7178`).

**Item 1: PROVE**, with one unrecorded side effect (runtime limbs 0.3–0.5 m
lower) that is a look matter, not a break.

## 2. Ring tween (`starlight_lantern.gd`, `90677e3`)

- **PROVE — built paused, started on the payoff, full length.**
  - `meadow.gd:436–439` creates `star_lantern`, adds it to the tree, then calls
    `setup(self)`. `_build_sky` (`starlight_lantern.gd:132`) therefore runs
    inside the tree: line 349–350 calls `_prepare_payoff_tween()`.
  - `_prepare_payoff_tween` (`353–363`): `create_tween()`, scale → `ONE*9`
    over 1.4 s (`TRANS_QUAD`, `EASE_OUT`), parallel `transparency` → 1 over
    1.4 s, then a callback that frees `payoff_ring`, then `pause()`. Ring is
    visible at scale 0.001 from boot (`343–345`).
  - `_light_lantern` (`737–806`): returns at once if `lit` (`738`); sets
    ring visible, scale `ONE`, transparency 0.0 (`797–799`); prepares the tween
    again only if it is null or invalid (`803–804`); then `play()` (`806`).
  - Only caller of `_light_lantern`: `_check_route` (`688–690`), behind
    `carrying and gap < 5.0 and not payoff_started`; it runs from `_process`,
    so the node is in the tree. There is no skip or cancel path.
  - Scratch engine probe (§9), same tween shape on Godot 4.7.2: built paused
    gives `valid=true running=false`; after 6 idle frames `scale` is still
    0.001; after setting `scale = ONE` and calling `play()`, `running=true`
    and `scale.x` is 1.29 at 0.06 s, 4.84 at 0.68 s, callback at **1.399 s**
    with scale `9.0`. So the start value is taken when the tween plays (not
    when it is built) and it runs the full 1.4 s.
- **PROVE — cannot be left paused after a payoff.** The payoff path always
  calls `play()` (valid tween) or rebuilds then plays (invalid tween). A
  paused tween stays at step 0. `play()` on a finished tween is a harmless
  no-op (probe: `valid=false`, no error).
- **PROVE — reload from a save that already paid.** `setup` reads
  `star-lantern-lit` (`lit=true`), `_check_route` returns at `if zone !=
  "words" or lit` (`677`) and `_light_lantern` returns at `738`. The tween
  stays paused for the node's life; the ring stays visible at 0.001 scale
  (0.4 m × 0.001 = 0.4 mm at 90 m: not visible). The reload boots clean per
  `qa_chapter_two` ("A reloaded lantern arrives already paid", 32-check run).
- **Note (unrecorded, minor):** before 637 the ring was `visible=false` until
  the payoff; now it is one tiny transparent draw whenever `sky.visible` is
  true (opening zones, and every zone once lit). Not player-felt.
- **CLAIM (unproven saving):** the record says the payoff frame `ring` cost
  fell because the tween is pre-built. Run A (no pre-build) `ring=0.8 ms`;
  runs B and C (pre-built) `ring=4.1 ms`. The record notes the 4.1 ms but not
  that the claimed saving is not shown.

**Item 2: PROVE.** The tween always plays on a payoff, runs 1.4 s, and stays
harmlessly paused on a paid reload.

## 3. Deferred save (`starlight_lantern.gd`, `90677e3`)

- **PROVE — two ticks, then the write.** `_light_lantern` sets
  `progress.story["star-lantern-lit"] = true` in memory (`747`) and
  `payoff_save_due = 2` (`750`). `_process` (`626–633`) decrements on each
  tick and at `<= 0` clears the flag to −1 and calls `progress.write()`. The
  payoff runs in `_check_route` at the end of `_process`, after the countdown
  block, so the write lands on the second later frame: log
  `PAYOFF_SAVE after_payoff_ms=33.5 write_ms=2.05` (run C, 60 fps, two frames).
  The disk checks in the same run pass ("The disk checkpoint, not only memory,
  contains the lit lantern", "keeps the collected star wick").
- **PROVE — quit in the same or the next frame keeps it.** `_exit_tree`
  (`820–823`) writes when `payoff_save_due >= 0` and `progress` is valid, and
  sets the flag to −1 first. Engine probe (§9): a node's `_exit_tree` runs on
  `get_tree().quit()` (probe printed `_exit_tree ran frame=297`).
  `AdventureSave extends RefCounted` (`adventure_save.gd:2`) and is held by
  the game node (`meadow.gd:233`); `star_lantern` is a child of that node
  (`meadow.gd:436–438`), so on teardown `progress` is still alive when the
  lantern exits. The window close path (`meadow.gd:567–575`) first waits
  0.25 s (`_close_game_after_audio`, `2931–2942`), during which the deferred
  flush has already run; `_exit_tree` is the backup.
- **PROVE — cannot fire on a dead node or write stale state.**
  The countdown lives in the lantern's own `_process`; a node out of the tree
  does not process. `_exit_tree` resets the flag before writing, so a
  re-entering node cannot write twice. Nothing clears `star-lantern-lit`
  between the mark and the flush. If another `progress.write()` runs in the
  33 ms window (e.g. a story flag), it already carries the flag, which is
  fine.
- **Limit (unrecorded):** a hard kill (Task Manager, power loss) inside the
  ~33 ms window loses the lantern; no `_exit_tree` runs then. A normal quit
  does not.

**Item 3: PROVE** on code and engine semantics. Not run through the game:
no probe quits inside the window (the 637 record says the same).

## 4. Parked print (`meadow.gd`, `90677e3`)

- **PROVE — narration order is unchanged.** `_park_story_line`
  (`1835–1845`) still sets `queued_recording = line` synchronously before the
  print; the deferred call (`1842`) only prints
  `SPEECH388 park clip=… playing=…` and sets `last_park_print_ms`. Its
  arguments are evaluated at call time. The playback path (`_finish_recording`,
  `1598–1624`) is not touched. Run C log: line 258 `PERF payoff …`, line 259
  `SPEECH388 park clip=opening-lantern-lit playing=opening-lantern-near`,
  then `SPEAK_COST len=0.00 voice=0.84 hud=0.22 ms` when the near line ends
  and the lit line starts, then `HANDOFF caption='I wonder who lit the other
  return lanterns…'` and the two +5 s PASS lines for the next-want caption.
  The lit line plays after `opening-lantern-near` and before the next-want
  line, as before.
- **PROVE — a second payoff cannot park a line forever.** A second payoff is
  blocked by `lit` and `payoff_started` (`738`, `689`). A second
  `_park_story_line` replaces the single slot as before (388 rule); the print
  has no state effect. If the node is freed before the next idle, only the
  print is dropped.
- **FALSE (diagnostic only):** the 637 record §13 says the deferred print
  "cost 0.98 ms (run C) / 1.23 ms (run B) on that next idle". In
  `_light_lantern` (`780`), `perf_park_print_ms` reads `last_park_print_ms`
  **before** the deferred print has run. In run C the value `0.98` belongs to
  an earlier park in the same run (the last one before the payoff is
  `opening-lantern-wick-take`, log line 165). The cost of the payoff print
  itself is not in the log. No player effect.

**Item 4: PROVE** for narration. One record attribution is false (above).

## 5. Device words (`hud.gd`, `explorer.gd`, `90677e3`)

- **PROVE — the helper and its output.** `_device_words` (`hud.gd:1239–1244`):
  pad branch (checked first) replaces `hold E` → `hold X`; touch branch
  (`explorer.touch_mode`) replaces `hold E` → `hold ✦`; otherwise the string
  is returned unchanged. Run C PASS line: `pad='… hold X …' touch='… hold ✦
  …' keyboard='… hold E …' on screen='… hold E …'`.
- **PROVE — reads the live device.** `pad_active` starts false (`211`) and is
  set in `hud._input` (`432`, `463–469`): any joypad button, or an axis over
  0.35, sets true; any key, mouse button or mouse motion sets false. Touch is
  `explorer.touch_mode`: set at boot from `DisplayServer.is_touchscreen_available()`
  or mobile (`explorer.gd:397`) and set true on the first real screen touch
  (`explorer.gd:767–769`).
- **PROVE — on-screen paths.** `say` runs the helper (`hud.gd:625`); prompts
  re-word every frame through `set_prompt` (`1193–1196`); `show_hint` (`1211`)
  and `set_first_guide` (`1021`) run it when called. Nothing writes
  `prompt_text` or `hint_text` directly except clears.
- **PROVE — no double translation.** Captions reach `say` raw; `_speak`
  (`meadow.gd:1447`) does not run the helper. The pad and touch replacements
  do not chain (`hold X` and `hold ✦` contain no other pattern).
- **FALSE as a complete fix — switching input mid-game:**
  - Pad ↔ keyboard works for the next caption and for prompts at once.
  - **`touch_mode` is never reset.** After one screen touch, or at boot on a
    Windows host that reports a touchscreen (this audit host does; see the
    637 §12 run-2 note), a keyboard player still gets the touch words
    (`hold ✦`). A pad after a touch gets pad words because `pad_active` is
    checked first.
  - The caption already on screen is not re-worded if the device changes
    mid-line (set once in `say`). Minor.
  - `explorer.input_device` (piece 599) exists but the helper does not use it;
    the two trackers can disagree (e.g. touch_mode true at boot while no
    touch was ever given).
- **Other prompts and captions with device words:**
  - `hold E` appears in one caption only: `meadow_lantern.gd:40` (`HINT_LINE`).
    The voice manifest carries the same single `hold E` text.
  - `Click`, `Space`, `Mouse`, `WASD`, `Shift  `, `Q  `, `Q:` map as intended
    in the prompts (`opening_quest.gd:620–627`, `island_quest.gd:176–318`,
    `hud.gd:857`) and in the two captions that contain `Click`
    (`grove_story.gd:23`).
  - **Gap (pre-existing captions, unchanged by this branch):**
    `grove_story.gd:23` "…Press Q for the Leafwhisk, then Click: free the
    letter S." and `meadow.gd:4088` "The Star Seed needs the Starbolt. Press
    Q to switch." reach `say` now, but the helper maps only `Q  ` and `Q:`.
    On pad and touch these captions still read **"Press Q"** (`Click` becomes
    `X` / `✦`). Not newly wrong, not double-translated, but not translated.
  - The spoken hint clip still says "hold E" on pad and touch (record §12
    notes this).

**Item 5: PROVE for pad, keyboard and the helper. FALSE for "a player who
switches input mid-game always gets the right text" after any touch. Two
older captions still say "Press Q" on pad and touch.**

## 6. The two probe pins (`touch_mode = false`)

- **PROVE — touch can hold the zap.** `_handle_touch` (`explorer.gd:809–828`)
  sets `zap_finger = event.index` when a touch lands within 54 px of the zap
  button (line 826) and clears it on release (816–817). `zap_held()`
  (`1649–1650`) is `active and (zap_finger >= 0 or (not touch_mode and
  Input.is_action_pressed("zap")))`. `_hold_step` (`meadow_lantern.gd:217–218`)
  reads `explorer.zap_held()`. So a finger kept on ✦ holds the ember.
- **PROVE — the pins hide no check.** `qa_opening_loop.gd:205` and
  `qa_chapter_two.gd:90` set `explorer.touch_mode = false` after control is
  handed over, exactly like `qa_340`. Neither probe injects a screen-touch
  event (they drive `KEY_E`); the boot value is
  `DisplayServer.is_touchscreen_available()` (`explorer.gd:397`), true on
  this host (the 637 run-2 log shows the boot in touch mode failed the key
  hold). `qa_opening_loop` has 37 checks in run C (`run4` log) versus 36 in
  §11; `qa_chapter_two` has 32 versus 18 in the failed §12 run. No check was
  removed or loosened.
- **FINDING against the game (pre-existing, not caused by either branch,
  no record mentions it):** on a Windows handheld with a touchscreen (ROG
  Ally class), `touch_mode` boots true and never clears. In that state
  `zap_held()` ignores the gamepad and the keyboard (`not touch_mode and …`,
  `explorer.gd:1650`). Every hold target then needs a finger on ✦:
  `meadow_lantern.gd` (1.1 s), `found_secret.gd` (0.8 s),
  `meadow_bundle.gd` (0.9 s). The 637 caption tells a pad child "hold X" —
  a button that does nothing on such a host. All three files and
  `explorer.gd:397, 1650` are the same at `612a1ee`. Not tested on the Ally;
  this host itself boots in touch mode.
- **Not proven:** no probe or run held ✦ on a real or injected touch on any
  lantern; touch hold is proven from code only.

**Item 6: the pin is legitimate and touch hold exists. A separate
pre-existing game defect for touchscreen + gamepad is listed as must-fix 1.**

## 7. The payoff frame numbers (judge call)

Evidence: `docs/qa/637/logs/opening_loop-quiet-afterjobs-run4.log`,
`chapter_two-windowed-run2.log`, and the §13 table (runs A, B, C). All three
are 1200×690 windowed D3D12 on this machine, Dummy audio.

**Chapter 1 (opening loop, run C): `PAYOFF_FRAME max=22.08 over_budget=0
over=[] samples=631`.**

- The payoff frame itself: `PAYOFF_COST write=0.01 lit=0.06 audio=0.55
  line=0.11 guide=0.01 ms`; `PERF payoff total=4.9 … ring=4.1 …`; the other
  ~17.2 ms is the base lit Words view.
- Ordinary frames of the same lit view in the same run: `FRAME_SLOW ms=23.18
  game_clock=87.23` (0.24 s after the payoff) and `FRAME_SLOW ms=24.34
  game_clock=96.96`. Run B's turn frame 0.57 s after the payoff was 23.51 ms.
- The payoff frame across the three runs on the same code shape: 22.24 (A,
  one frame 0.04 ms over), 22.80 (B, over), 22.08 (C). The bar is 22.2 ms.
- **Read:** the payoff frame sits on the bar. The 0.12 ms margin is not
  headroom; it is frame noise on a base view that already reaches 23–24 ms in
  the same run. One repeat in three tipped over. A child does not feel one
  22–23 ms frame among 16.7 ms frames.

**Chapter 2 (`qa_chapter_two`, windowed run 2): `payoff_frame_max=25.41
payoff_over=2 paid_samples=161`.**

- `CHAPTER2_OVER ms=25.41 waking=true t=32680` — the payoff frame, 3.21 ms
  over 22.2. `_pay()` (`meadow_lantern.gd:243–249`) still calls
  `game.progress.write()` synchronously on that frame (~2 ms, as measured in
  chapter 1) and applies the lit post for the first time. Chapter 1 deferred
  its write; chapter 2 did not.
- `CHAPTER2_OVER ms=24.60 waking=false t=34507` — 1.83 s later, when the
  flame lands and the sleeper wakes.
- `CHAPTER2_WIDE max=21.39 over=0 samples=99` in the same run: no wide-view
  frame over 21.39 ms.
- **Read:** two single frames in 161 paid frames, 1.8–3.2 ms over the 45 fps
  bar (25.41 ms ≈ 39 fps for one frame). Not a felt hitch: a 25 ms frame
  between 16.7 ms frames is below what a child notices while watching the
  flame leave. It is not pure noise either: the chapter-2 payoff frame has a
  named, repeatable cost (~2 ms save write on the frame) that the chapter-1
  fix removed from the other lantern. One run only, so repeatability is
  judged from the cost, not from a second sample.
- Both numbers describe this machine at 1200×690 with a ~17 ms base. The
  handheld is not measured.

**Item 7: not a repeat a child would feel on this machine.** Chapter 1's pass
is noise-level (not headroom). Chapter 2's two frames are one-off stutters
with a real, fixable cause (sync save on the paid frame).

## 8. What a player would feel that no record mentions

1. **Touchscreen + gamepad hold** (§6): "hold X" caption, no pad hold on a
   host booting in touch mode. Pre-existing; highest player impact on the
   handheld.
2. **Touch_mode is sticky** (§5): after one touch, keyboard captions stay in
   touch words and key holds stop working (`is_zapping`/`zap_held`); pad
   words return after a pad press, but the pad still cannot hold.
3. **Runtime tree limbs sit 0.3–0.5 m lower** (§1) because the new trunk is
   2.039 model units against 2.22 before. Look only; five stills checked by
   the agent.
4. **Chapter-2 payoff still writes the save synchronously** (§7), unlike
   chapter 1.
5. **Ring `ring=` step 4.1 ms** after pre-building the tween (§2): the
   claimed payoff saving is not shown.
6. **`PERF payoff park_print=` is stale** (§4): the record's 0.98 / 1.23 ms
   attribution is not measured.
7. **"Press Q" captions on pad and touch** (§5), pre-existing.
8. **Evidence stamps:** run C's summary file says
   `commit=bd70c72…` while the record §13 table lists the tree as `39b7815`
   (that commit was made 58 s after the run started); the
   `chapter_two-windowed-run2` log has no summary or commit stamp. The record
   header "`bd70c72` plus the changes in `39b7815`" is the accurate wording.
9. **Unmentioned lit frame:** 23.18 ms at 0.24 s after the payoff window
   (run C log) — outside the counted window, same noise family as §7.
10. **`qa_opening_loop` ends 37 / 2** (the two "destination projected on
    screen at the first / second third" checks). Pre-existing and recorded in
    §12/§13; they will stay red in `gates.sh` after the merge.

## 9. Scratch engine probe (outside the repo)

One Godot 4.7.2 headless run of a two-file scratch project in the system temp
folder (`/tmp/a640/probe`, now deleted). It tested engine facts, not the game:

- tween built, paused, later `scale = ONE` and `play()`: start value taken at
  play; callback at 1.399 s; `play()` on a finished tween is a no-op;
- `_exit_tree` runs on `get_tree().quit()`.

Both results are quoted in §2 and §3.

## 10. Must-fix list (ordered by what a player would feel)

1. **Pad/keyboard hold on touchscreen hosts (`explorer.gd:397, 1650`).**
   Pre-existing, not from either branch, but the merged tree will tell a pad
   child "hold X" while `zap_held()` ignores the pad whenever `touch_mode` is
   true (all touchscreen Windows handhelds, this host included). Fix: let
   `zap_held()` accept the pad/keyboard hold whatever `touch_mode` says (or
   reset `touch_mode` when a pad or key is used), and add a probe that holds
   with the pad and with an injected screen touch on the chapter-2 lantern.
   Gate for the next build, not for the merge.
2. **Record corrections on `636-onboarding`** (no code change):
   - §13 table: run C ran and stamped `bd70c72`; it was committed as
     `39b7815` one minute later; `chapter_two-windowed-run2` has no commit
     stamp.
   - §13 park print: `park_print=0.98` is a stale value from an earlier park
     print; the deferred print's own cost was not measured.
   - §6 637: runtime tree limbs are 0.3–0.5 m lower on the new trunk.
   Conditions of the GO.
3. **Chapter-2 payoff frame (25.41 ms).** Defer the `meadow-return-lit` write
   the way chapter 1 does (`meadow_lantern.gd:249`), and check whether the
   lit post can be warmed; then re-run `qa_chapter_two` once on a quiet host
   and record the tree hash.
4. **Chapter-1 payoff margin (22.08 ms, 0.12 ms).** Split the 4.1 ms `ring`
   step and the ~17 ms base frame, or accept the bar as noise-level in the
   record. Do not cite 22.08 as headroom.
5. **Sticky `touch_mode` and device words.** Reset or bypass the touch words
   when a key or pad is the live device (`explorer.input_device`); map
   `Press Q` in `_device_words` or reword the two captions
   (`grove_story.gd:23`, `meadow.gd:4088`).
6. **Owed-prompt test.** The 638 fix (prompt survives a parked story behind a
   scenery clip) is correct in code but still has no probe that exercises it
   (record §12 says so).
7. **Low:** the two `qa_opening_loop` projection reds and the ring's one tiny
   transparent draw from boot.

## 11. GO / NO-GO

**GO for the merge.** No file conflicts, no shared files, both tips clean and
pushed, `godot/VERSION` untouched, the 638 NO-GO items are fixed, the model
swap keeps the rig, clips, capsule and tree contract, and the ring tween,
deferred save and parked print hold under the checks above. The two
record-only corrections in must-fix 2 are conditions of the GO; neither
changes code.

**The next build is not covered by this GO.** Must-fix 1 (pad hold on
touchscreen hosts, the son's handheld) must be fixed and probed before a
build goes to the handheld; must-fix 3–5 should follow in the same pass.

## What was not checked

- No game, probe, suite, gate, export or capture was run. All frame, audio and
  check numbers are quoted from the committed logs; they were not repeated.
- The GLB dumps are mine (accessor min/max and JSON chunk at `72af23c`). The
  stills in `docs/qa/639/stills/` were not viewed again.
- The engine probe is a scratch project, not the game; the quit-inside-the-
  window path and the paid-reload ring were not run through the game.
- No real pad, touch screen, ROG Ally or handheld was used. Pad and touch
  wording is code plus one probe line; touch hold is code only.
- Chapter 2 has one timing run only.
