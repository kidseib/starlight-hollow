# 380 — first five minutes flow pass (fresh save, child's eye)

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `c724b2b6c38487a701e4c81fb7333f84a70aa2ee` (tree clean),
version `godot-alpha.11.68`. No version bump, export or seal touched.
Host: Windows, D3D12 Forward+, AMD Radeon Graphics, 1920×1080 screen,
**60.5 Hz cap state** (see §2).

Logs, stills and tools (all gitignored): `godot/build/qa/380/` —
`vsync/` (host state), `run-before/` and `run-after/` (`flow.log`,
`flow.err.log`, `launch.txt` on the after run, 1920×1050 PNG stills),
`view-before/` and `view-after/` (full-size q90 JPEG re-encodes opened for
this pass), `tools/run_flow.ps1`, `tools/stills380.ps1`, `suite/` and
`suite-console.log` (clean-tree suite).

Probe added: `godot/tools/qa/qa_380_flow.gd` (+ `.uid`), not added to
`run_suite.sh`. One code commit: `9b55dc1120f7e127158a132c9fe4d7fc12306c3e`
(`380: let the opening's reward lines speak at the beat`, `godot/world/meadow.gd`
only in runtime code, 20+/8−).

## 1. The opening beats in code order (before any fix)

| # | beat | where it lives | what the child meets |
| --- | --- | --- | --- |
| 1 | launch → title | `meadow._ready()`, `hud.gd` start card, `StartPicture` | packaged boot picture, then the title card over the live title shot: `THE SLEEPING TREE • SUNBEAM MEADOW`, `Starlight Hollow`, tagline `A gentle adventure for curious explorers.`, **Play** button, `Grown-ups`, `Comfort settings`, `Ages 5–7 • Sound on • No reading needed`; the dark sky lantern hangs in the sky |
| 2 | title → Play | `hud.enter_button` → `entered` → `meadow._enter()` | real click; `play_started_ms` starts the clock |
| 3 | opening cinematic | `intro_cinematic.gd`, `opening_timeline.gd`, `opening.cinematic` | black cover + one `✦` + wind; line 1 spoken on the first frame, line 2 at 2.0 s; cover lifts 2.8–4.2 s; `cold_open` at 3.8 s for 0.6 s with no lines/cues; finish at 4.8 s or on any input |
| 4 | first control | `meadow._begin_play()` | explorer active, `PERF control`, HUD start card hidden; `opening-lantern-ask` and `story-open-told` written; camera turned to the dark sky lantern at `(-38, 34, -38)`; `story-open-three` recorded and `story-open-four`, `story-open-five`, `opening.intro_line()` queued |
| 5 | opening arc rules | `_opening_arc()`, `_update_prompt()`, `_refresh_status()` | prompt badge is blank and the top adventure card is hidden while the child is in meadow/grove/words before `star-lantern-lit`; guidance is `▸` the dark sky lantern, Honey's cheers/guide, the floating marker above the current sunbeam, the HUD tally chip and the spoken/captioned lines |
| 6 | first ask | First Spark sapling at `(-6.5, 24.5)`, `opening.spark` | glowing spark above the sapling; zap frees it (`meadow-first-spark`) |
| 7 | first pickup | `fun_pass.gd` `FunPickup` along the path | walking into a sparkle takes it: star flight, `✦ 1` tally chip, chime |
| 8 | Mossy's vines | `opening_quest.gd` tangles around `(-7.8, 15.2)`; `rescue_hint` → `catalog.lines.whisk` | near the vines without the Leafwhisk: "The Leafwhisk! Hold zap near leaves and they will swirl right up."; `Q` switches tool; hold `E` (zap) 3 tangles at 1.35/s (~0.74 s each); `_on_rescue_cleared` places `opening.mossy` ("Mossy Puff is free! Zap your round friend to wake the first sunbeam.") and lifts `puff_target` layer to 2 |
| 9 | first sunbeam | zap Mossy Puff → `opening.collect("meadow-sunbeam-mossy")`; trail wisp at `(5.6, 13.2)` (jump); golden bud at `(0, 4)` (look up, zap) | three sunbeams; each writes `discoveries`; at 3 `opening_ready()` flips, `_opening_complete()` shows the gate bloom, `grove_trail`, expands portals, and records `opening.guide_line()` ("The Grove Arch is awake! Walk through when you are ready.") |
| 10 | first lantern | `island_runtime._add_zone_lantern()` + `zone_lantern.gd`, Meadow at `(-24.54, -1.27, -7.62)` | ten metres in from the Grove arch on the arrival side; aim at the paper and hold zap 1.1 s (`HOLD_TIME`); writes `lantern-meadow` and `lantern_ways["grove"]`, pool of warm light, owner line "One lantern back. The Grove way is open now." |
| 11 | first portal | Meadow portal `grove` at `(-30, -1.02, -16)`; `island_runtime` portal tick (`gap < 2.35`) → `_request_travel` → `_travel_behind_veil` | crossing the open arch raises the travel veil and builds Letterleaf Grove; leaving line "Go on. The Grove is listening." |
| 12 | first new zone | `_travel("grove")` → `_enter_island("grove")` | Letterleaf Grove: spawn path, storybook ahead, Grove zone lantern at the way out, arrival caption |

The dark sky lantern's own 10-minute wick loop (`star_lantern.gd`: wick in
the Grove storybook, plinth in Words) is **not** a first-five-minute beat;
the first lantern a fresh child can actually light is the Meadow zone
lantern at the far gate, and that is the beat timed here.

## 2. Host state (vsync diag, recorded first)

`qa_361_vsync_diag.gd`, 11:03:27–11:04:32 UTC, 180 frames per state,
`godot/build/qa/380/vsync/vsync.log` (QA 3 checks / 0 failures, 62 s,
exit 0, `vsync.err.log` empty). `AUD361_BOOT game_vsync=1 game_max_fps=0
focus=true refresh=120 mode=0 win=1920x1080 screen=1920x1080 name=Windows`.
Host is in the **60.5 Hz cap state** in every state:

| state | fps | ms | over22 |
| --- | ---: | ---: | ---: |
| default | 60.58 | 16.506 | 0 |
| off_windowed_1920 | 60.59 | 16.505 | 0 |
| off_windowed_1920_reassert | 60.60 | 16.501 | 0 |
| off_fullscreen_borderless | 60.56 | 16.513 | 0 |
| off_fullscreen_exclusive | 60.58 | 16.506 | 0 |
| off_windowed_1280x720 | 60.58 | 16.508 | 0 |
| on_windowed_1920 | 60.55 | 16.514 | 0 |
| off_windowed_1920_again | 60.57 | 16.509 | 0 |

Focus stayed true and refresh 120 in all eight states; p95 16.94–17.03 ms,
max 17.22–17.54 ms (one 0.88–1.10 ms min frame in each state). So every
number in this pass is measured at ~60.5 fps, not at an uncapped or slow
host.

## 3. Probe and method

`godot/tools/qa/qa_380_flow.gd` (extends `qa_base.gd`):

- Fresh isolated save base per run (`user://qa-<unix>-<usec>`); the probe
  also calls `StoragePaths.configure_test_root(base.path_join("root"))` so
  comfort settings are the defaults. The host's dev settings file had been
  left with `captions=false, caption_size=3, sensitivity=1.2` by older QA
  runs; a first run without this isolation showed no captions at all and
  was discarded (its stills were not used).
- Real title card and real Play button click (`_press_play()`), cinematic
  not skipped, default play switches, no debug shortcut, no teleport, no
  injected save. QA runner flags only (`run_flow.ps1`):
  `--audio-driver Dummy --resolution 1920x1050 --qa-no-focus-pause`,
  `STARLIGHT_QA_GRABBER=0`.
- Injected keyboard/mouse input only (`_walk_to`, `_turn_to`, `_pitch_to`,
  `_tap`, `_real_zap_at`). A watcher node samples HUD and save state every
  frame and prints `FLOW380 ev=...` with wall-clock time since
  `play_started_ms`.
- Stills are viewport grabs of the live 1920×1050 window (`_shot()`, no
  state change). One still per beat; opened at full size as q90 JPEGs in
  `view-before/` and `view-after/`.
- The probe drives the shortest natural route: 45.3 s from Play to
  Letterleaf Grove on the before run (40.8 s from control) and 45.9 s on the
  after run (41.4 s from control; the after route includes a ~0.6 s stop for
  the first-pickup still). It is a
  fastest-path child, not a five-minute wandering child: every beat in the
  brief is reached inside the first minute except the sky lantern's wick
  loop, which is not part of this arc.

## 4. Beats: before and after numbers

Times are seconds from the Play click (`play_started_ms`) unless marked.
"After" is the same probe on commit `9b55dc1`.

| beat | before | after | note |
| --- | ---: | ---: | --- |
| launch → title | 5.91 s (tick) | **5.96 s** (wall) | before: engine tick at title 5,907 ms (`launch.txt` was empty on the before run; runner fixed before the after run); after: launch 11:28:45.835Z → title visible 11:28:51.796Z, engine tick 5,883 ms |
| title → Play | 1.03 s | 1.03 s | probe dwell: 30 settle frames + `01-title` still + click; not a child's reading time |
| Play → first control | 4.50 s | **4.50 s** | `time_to_control_ms` 4,500 / 4,496; cinematic never skipped |
| first story line | 0.01 s | **0.01 s** | line 1 caption on the first frame after Play: "You came. Good. We did not think anyone would come." (10 words); caption tick 9 ms after the play tick in both runs (the watcher logged it 21 ms before the probe read `play_started_ms`; the probe's own beat print is 0.23 s after a 0.15 s settle); line 2 at 2.00 / 1.99 s (8 words) |
| first in-control line | 4.51 s | **4.50 s** | "The way north is shut. The first lantern is past the market." (12 words) shown at control |
| first ask still | ~7.2 s | ~7.2 s | at the First Spark sapling, just before the zap (no timestamp printed for the still); caption still the control line |
| First Spark freed | 7.37 s | **7.36 s** | caption at **7.36 s** after (before: its line arrived at 30.00 s, 22.6 s late) |
| first pickup (`FunPickup`) | 9.26 s | **9.06 s** | tally chip `✦ 1` + star flight |
| whisk hint caption | 10.03 s | **10.87 s** | "The Leafwhisk! Hold zap near leaves and they will swirl right up." (12 words) |
| Mossy's vines freed | 14.10 s | **14.96 s** | 3 vines, 135 hold frames (~2.25 s) across 3 walks; before: caption "This is a Mossy Puff…" (14 words); after: "Mossy Puff is free! Zap your round friend to wake the first sunbeam." (13 words) at 14.96 s |
| first sunbeam (Mossy) | 21.01 s | **21.88 s** | before: caption repeated "This is a Mossy Puff…" (14 words); after: "One sunbeam! Mossy Puff sneezed it out. Two more to find!" (11 words) at 21.88 s |
| second sunbeam (jump) | 24.20 s | **25.03 s** | before: no payoff line (Honey quip instead); after: "Two sunbeams! One more, explorer!" (5 words) at 25.02 s |
| third sunbeam / opening complete | 26.41 s | **27.24 s** | "The Grove Arch is awake! Walk through when you are ready." (11 words) at 26.41 / 27.24 s |
| **first lantern** lit (held zap 1.13 s) | 35.79 s | **36.58 s** | "One lantern back. The Grove way is open now." (9 words) at the same moment; before: intro line "The first lantern is dark…" showed 20.97 s and was cut 42 ms later; after: it shows at 33.62 s on the walk to the lantern |
| **first portal** (travel starts) | 43.12 s | **43.76 s** | "Go on. The Grove is listening." (6 words); leaving line |
| **first new zone** (island = grove) | 43.13 s | **43.76 s** | beat line printed after veil: 43.39 / 44.02 s; arrival still at +1.2 s |
| probe sortie (control → Grove) | 45.3 s | 45.9 s | 12 checks / 0 failures both runs, 50 s wall including title/cinematic |
| **first HUD prompt badge** | none | **none** | `hud.prompt_text` stays empty through arrival in Grove in both runs: `_update_prompt()` returns early while `_opening_arc()` is true. First HUD hints that do show: "✧ Puff the wind here" 9.30 / 9.10 s, "↑ Hold to float down on your sail" 24.87 / 25.68 s |

## 5. Stills (1920×1050) and what each shows

Both runs: every still was opened at full size (q90 JPEG copies in
`view-before/` and `view-after/`).

| still | before | after |
| --- | --- | --- |
| `01-title` | title card left/centre: `THE SLEEPING TREE • SUNBEAM MEADOW`, `Starlight Hollow`, tagline `A gentle adventure for curious explorers.`, Play, Grown-ups, Comfort settings, `Ages 5–7 • Sound on • No reading needed`; title shot right with the dark sky lantern top-left | unchanged |
| `02-first-story-line` | black cover, one `✦`, caption "You came. Good. We did not think anyone would come." | unchanged |
| `03-first-control` | spawn view at the Star Tree edge, child on the yellow pad, HUD legend bottom, caption "The way north is shut. The first lantern is past the market." | unchanged |
| `04-first-ask` | at the First Spark sapling, spark glowing overhead, caption still the control line; the sapling's own hint did not show before the zap | unchanged |
| `04b-first-spark` | spark burst; caption still the stale control line | spark burst; caption "A little spark sneezed itself loose! It zipped up to the Star Tree. I think it likes you." (2 lines, 18 words) at the beat |
| `05-first-pickup` | — (first pickup came on the next leg; no still in the before run) | tally chip `✦ 1` top right, star flight, sparkles around the child, same caption; signpost partly in front of the child |
| `06-mossy-vines` | at the vines, Mossy Puff left, pale stall awning top right, tally `✦ 2`, caption "The Leafwhisk! Hold zap near leaves and they will swirl right up." | same framing, caption same (12 words) |
| `07-sunbeam-one` | camera looking down from the market edge: big dark awning fills lower-left, child hidden behind it, Mossy Puff by the pond bridge, tally `✦ 4`, caption "This is a Mossy Puff. A Mossy Puff eats sunbeams for breakfast. Munch munch!" (14 words) | same camera spot, caption now "One sunbeam! Mossy Puff sneezed it out. Two more to find!" (11 words), tally `✦ 4` |
| `08-golden-bud` | under the Star Tree looking up at the golden bud, tally `✦ 6`, caption "This meadow is suspiciously well organised. Who mowed it?" (9 words) | same framing, tally `✦ 6`, caption "Two sunbeams! One more, explorer!" (5 words) |
| `09-opening-complete` | Star Tree looking up, zone signs/portals now visible around the tree, tally `✦ 6`, caption "The Grove Arch is awake! Walk through when you are ready." | same |
| `10-lantern-dark` | far-bank path facing the dark zone lantern in front of the Grove arch, waystar posts both sides, Honey by the arch, big `Grove` sign cropped at the top edge, tally `✦ 7`, caption "A little spark sneezed itself loose!…" (the 22.6 s late line) | same spot, caption "The first lantern is dark. Its wick hides in the Grove storybook." (12 words) |
| `11-first-lantern` | lantern lit: warm paper, halo ring, golden pool on the ground; caption "One lantern back. The Grove way is open now." | same (lit at 36.58 s) |
| `12-first-portal` | child facing the Grove arch through the stone pillars, Honey ahead, green arch glow, big `Grove` sign underside cropped at the top, caption the lantern line | same |
| `13-first-new-zone` | Letterleaf Grove arrival: child on the path, green creature left, storybook kiosk and golden ring ahead, Honey right, caption "Go on. The Grove is listening." | same |

## 6. Stumbles found (with numbers)

Measured on the before run (fresh save, default settings):

1. **The opening's instruction and payoff lines were cut or lost in the
   speech channel.** At control, four lines were queued (three story lines +
   the first-lantern line). Every later event either cut in or waited:
   - 14.10 s, the vines freed: caption was the 14-word species card "This is
     a Mossy Puff. A Mossy Puff eats sunbeams for breakfast. Munch munch!"
     (the proximity greet fired on the rescue beat). The rescue instruction
     "Mossy Puff is free! Zap your round friend to wake the first sunbeam."
     never appeared as a caption in the run. When the probe pressed `Q` back
     to the Starbolt 0.25 s later (14.35 s), the tool tutorial line "The
     Starbolt. Zap a sign, a friend or a crystal." cut it.
   - 20.97 s: "The first lantern is dark. Its wick hides in the Grove
     storybook." appeared for 42 ms and was replaced at 21.01 s by the same
     14-word species card when Mossy Puff was zapped.
   - "One sunbeam! Mossy Puff sneezed it out. Two more to find!" and "Two
     sunbeams! One more, explorer!" never appeared in the before run; the
     first sunbeam showed the species card again at 21.01 s and the second
     showed a Honey quip at 24.40 s.
   - The First Spark's line ("A little spark sneezed itself loose! It zipped
     up to the Star Tree. I think it likes you.", 18 words) arrived at
     30.00 s, **22.6 s after the zap at 7.37 s**, while the child stood at
     the dark lantern with the Grove arch ahead.
2. **Lines over the story rule.** Project rule (`docs/qa/175-story.md`,
   `qa_175_story.gd`): story lines are 12 words or fewer. The brief's
   wording is "under 12 words a line". Measured in the first-five run:
   `opening-spark-found` 18 words, `opening-mossy` 13, `MOSSY_CAPTION` 14
   (before only; removed from the opening arc by the fix), and one Honey
   quip "The grass is soft here. I've been told that's not a personality,
   but I disagree." 15 words (24.65 s after the fix; Honey's quips vary: the
   audit rerun got the 9-word "This meadow is suspiciously well organised.
   Who mowed it?"). Opening lines over 12 that never show in the arc:
   `opening-three` 13 (recorded at the third sunbeam and cut in the same
   frame by `opening-grove`), `opening-bud` 16 and `opening-rescue` 17
   (`_guide()` is off while `_opening_arc()`), `opening-lantern-grove` 13
   (the dark sky lantern's storybook line in `starlight_lantern.gd`; not
   reached in this run's first minute), `opening-starling` 16 (a secret,
   not on this route). Three 12-word lines sit exactly on the project limit
   and above the brief's "under 12": `story-open-three`, `story-first-wick`,
   `catalog.lines.whisk` (the Leafwhisk hint). Not changed: the captions are
   paired with baked voice clips, so editing text would desync the audio.
3. **No HUD prompt badge during the opening arc.** `prompt_text` stays empty
   through arrival in Letterleaf Grove in both runs; the top adventure card
   is hidden too. This is deliberate in code ("The first three zones
   demonstrate with a warm stone or prop, never with a line of teacher text
   in the HUD"), and the title card says "No reading needed": the asks are
   voiced, captioned and carried by the floating marker, the tally chip and
   Honey's cheer. With fix §7.1 the instruction lines now land on the beat;
   the quiet prompt layer is kept as designed and recorded here.

Two smaller visual notes, not changed: in `07-sunbeam-one` the follow-the-
creature path (Mossy moves to his home at `(4.6, 9.4)` on rescue) puts the
third-person camera at the market awning edge, which hides the child behind
the dark canopy; and in `09`–`12` the large zone sign over the far gate is
cropped at the top edge when standing close (`Grove` visible, `Letterleaf`
above frame).

## 7. What changed (three small changes, one file)

`godot/world/meadow.gd` only, commit
`9b55dc1120f7e127158a132c9fe4d7fc12306c3e`:

1. **Opening reward lines take the channel at the beat.** `_on_rescue_cleared`
   now records the rescue line with `SpeechPolicy.forced(line)` instead of
   parking it in `queued_recording` when a voice was playing (where the next
   tool switch dropped it; in the measured before run the species chirp
   replaced it on the beat and the Starbolt line cut it 0.25 s later);
   `_opening_found` records each freed-spark / sunbeam line with
   `SpeechPolicy.forced(line)` instead of `_queue_or_record(line)`. This is
   the same rule the `_speak` comment already states for finds: the reward
   of the touch that asked for it takes the channel. Result: the spark line
   at 7.36 s, the rescue line at 14.96 s, "One sunbeam!" at 21.88 s,
   "Two sunbeams!" at 25.02 s.
2. **Tool tutorial lines stay quiet during the opening arc.**
   `explorer.tool_changed` still plays the tool sound and refreshes the HUD
   badge, but only records `catalog.lines.whisk` / `catalog.lines.bolt`
   when `not _opening_arc()`. Result: the Leafwhisk hint still plays once at
   the vines from `opening.rescue_hint` (10.87 s after; 10.03 s before), and
   the `Q` switch back to the Starbolt no longer cuts the rescue line with
   "The Starbolt…" (15.21 s after; 14.35 s before).
3. **Mossy's species chirp stays quiet during the opening arc.**
   `puff_target.zapped` and `_mossy_tick` keep the hop, sneeze, greet wave
   and cooldown, but only speak `MOSSY_FACT` / `MOSSY_CAPTION` when
   `not _opening_arc()`. Result: the 14-word species card is gone from the
   first five minutes (it repeated twice in 6.9 s before) and no longer
   replaces the rescue line or the first-sunbeam line.

No change to pickups, portals, lantern placement, story data, captions,
baked voices, `content.json`, save keys, reachability, art, camera, pin,
ceiling, version or tooling list.

## 8. Verification

- Flow probe before: `godot/build/qa/380/run-before/flow.log` — 12 checks,
  0 failures, 50 s, exit 0, empty stderr.
- Flow probe after: `godot/build/qa/380/run-after/flow.log` — 12 checks,
  0 failures, 50 s, exit 0, empty stderr.
- After stills opened at full size (`view-after/`, 14 stills).
- Headless spot checks after the edit: `tests/opening_smoke.gd` —
  `Opening smoke: 0 failure(s)`; `tests/narration_lifecycle_smoke.gd` —
  `Narration lifecycle smoke: 0 failure(s)`.
- Clean-tree suite (run on commit `9b55dc1`, tree clean):
  `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/380/suite`
  → `suite run 2026-12-17 11:54:02 UTC`, `commit=9b55dc1120f7e127158a132c9fe4d7fc12306c3e`,
  `tree=clean`, **entries=76, pass-lines=3,461, fail-lines=0, exit=0,
  verdict=SUITE PASSED** (own recount: 76 logs, 3,461 `^PASS`, 0 `^FAIL`,
  console 76 ok / 0 FAIL). `version_stamp.log`: 9 PASS / 0 FAIL at
  `godot-alpha.11.68` on all three roads (`Version stamp smoke: 0
  failure(s)`). `game_feel.log`: 43 PASS / 0 FAIL (`Game feel smoke: 0
  failure(s)`). `reachability.log`: `REACH327_SUMMARY taken=126/126
  failures=0`, `QA qa_327_reach: 128 check(s), 0 failure(s), 214 s`.

## 9. What did NOT change

- Pickups, portal positions/needs, the Meadow zone lantern position and
  hold time, all story text and baked voice clips, save keys and
  reachability, `content.json`, the speech-policy code, art, camera,
  controls, title card, HUD layout, version (`godot-alpha.11.68`), export,
  seal, suite list.
- The prompt layer and adventure card stay hidden during the opening arc
  (by design).
- The lines over the word rule stay as text (voice clips are baked).
- The camera/awning framing at Mossy's home and the cropped far-gate sign
  stay as they are.

## 10. What is not proven

- No child or human playtest; this is a probe-driven fastest path, not a
  five-minute wandering child. The probe does not read prose, hear audio or
  judge whether a 7-year-old follows the Leafwhisk hint without the `Q` key
  named on screen.
- Audio ran on `--audio-driver Dummy`: no voice was listened to; the
  caption timings are measured, the voice stream timings are not. Forced
  lines change which clip starts when; whether that sounds right was not
  heard.
- Word counts are measured on captions; lines never reached inside the
  first minute (`opening-three`, `opening-bud`, `opening-rescue`,
  `opening-lantern-grove`, `opening-starling`) were counted from
  `content.json` only.
- Host is in the 60.5 Hz cap state; no frame-time claim is made here.
- The clean-tree suite ran on the code commit `9b55dc1` (tree clean); the
  record commit after it changes docs only. No packed EXE was rebuilt or
  re-run for this piece (no version bump).

## 11. Commits

- start HEAD: `c724b2b6c38487a701e4c81fb7333f84a70aa2ee`
  (`379: checkpoint the 11.68 cut audit`)
- `9b55dc1120f7e127158a132c9fe4d7fc12306c3e` —
  `380: let the opening's reward lines speak at the beat`
  (`godot/world/meadow.gd`, `godot/tools/qa/qa_380_flow.gd` + `.uid`)
- record commit (docs only: this document, `HANDOFF.md`,
  `MISSION_STATE.md`) on top of `9b55dc1`; the clean-tree suite ran on
  `9b55dc1` before the docs commit.
