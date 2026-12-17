# 381 — independent audit of 380 (first five minutes flow pass)

Date: 17 December 2026
Branch: `godot-development`
Audited commits: `9b55dc1120f7e127158a132c9fe4d7fc12306c3e` (code + probe) and
`a547193a42cb6b8131dfb7433d0564a1a0ede8fb` (record), on top of
`c724b2b6c38487a701e4c81fb7333f84a70aa2ee` (379 checkpoint).
Start HEAD = origin = `a547193`, tree clean. Version `godot-alpha.11.68`.
No version bump, export, reseal, art or feature change in this piece.
Audit logs, stills and probes (all gitignored):
`godot/build/qa/381-audit/`.

## Verdict

**PASS WITH CORRECTIONS.** The behaviour change in `godot/world/meadow.gd`
is the three small changes 380 claims, it does what 380 says in the opening
arc, and it does not change speech ordering outside the opening arc. The
before/after table, the 12/0 probe count, the fresh-save isolation, the real
Play click and the stills were reproduced on both trees. The clean-tree
suite passes on the code commit.

The record `docs/qa/380-first-five-flow.md` had wrong sentences. They are
corrected in `f698f22` (docs only), listed in §7. No code defect was found
that needs a fix piece. Two risks are recorded in §2.6 and §2.7: a forced
opening line can cut the zone lantern line if the child lights the lantern
before finishing the three sunbeams, and the third-sunbeam line
`opening-three` is still cut in the same frame by `opening-grove`.

## 1. Commits and scope

`git diff --stat c724b2b..a547193` = 6 files, 748 insertions, 9 deletions:

| file | commit | change |
| --- | --- | --- |
| `godot/world/meadow.gd` | `9b55dc1` | 20+/8−, 5 hunks |
| `godot/tools/qa/qa_380_flow.gd` (+ `.uid`) | `9b55dc1` | new probe, 432 lines, not in `run_suite.sh` |
| `docs/qa/380-first-five-flow.md` | `a547193` | new record, 290 lines |
| `HANDOFF.md`, `MISSION_STATE.md` | `a547193` | 380 entries |

The `meadow.gd` diff is exactly the three claimed changes:

1. `explorer.tool_changed` lambda: `_record(catalog.lines.whisk if whisk else
   catalog.lines.bolt)` now runs only `if not _opening_arc()`.
2. `puff_target.zapped` lambda: `_speak(MOSSY_FACT, MOSSY_CAPTION)` now runs
   only `if not _opening_arc()`.
3. `_opening_found`: `_queue_or_record(line)` → `_record(SpeechPolicy.forced(line))`.
4. `_mossy_tick`: `_speak(MOSSY_FACT, MOSSY_CAPTION)` now runs only
   `if not _opening_arc()`.
5. `_on_rescue_cleared`: the `if voice.playing: queued_recording = line else:
   _record(line)` branch → `_record(SpeechPolicy.forced(line))`.

No other runtime file changed. `godot/VERSION` and `godot/project.godot`
both read `godot-alpha.11.68`. The seal folder
`godot/build/windows-11.68-final/` is untouched: `BUILD.txt` sha256
`cae39c1edc50a18871edd97c00d93b926e714635d889c41fa1afcd860a4b8615` matches
the 379 audit (`cae39c1e…`), file time 02:24 UTC, before 380 started. No
`content.json`, voice, art, save-key, portal, pickup or reachability file
changed.

## 2. `SpeechPolicy.forced` and the speech channel

### 2.1 What the code does

`SpeechPolicy.forced(line)` returns `line + ["must"]` (a new array; the input
is not mutated). `SpeechPolicy.parse` maps `"must"` to `Mode.FORCE`;
`_record` calls `_speak(clip, caption, true)`. In `_speak`, `force` does two
things: it does not clear `queued_recording`, and with a clip it sets
`voice.stream = clip; voice.play()` even when a voice is playing (a CUT line
does the same; a WAIT line queues). With a null clip (chirp) and `force`, it
stops the voice with `suppress_finish` held and shows the caption. This is
the existing FORCE rule already used by `_discover` for secret finds.

### 2.2 Call sites and guards

- `_opening_found` is connected to `opening.found`. `OpeningQuest` emits
  `found` from `_release` (First Spark) and `collect` (sunbeams). Both return
  early when the id is already in `save.discoveries`; the opening quest only
  runs in the Meadow (`opening.tick` is called only when `island.id ==
  "meadow"`). So `_opening_found` can fire only during the Meadow opening,
  before the three sunbeams are collected. It cannot fire in Grove, Words,
  Hollow or later zones, and cannot fire after `opening_ready()`.
- `_on_rescue_cleared` is connected to `opening.rescue_cleared`, emitted once
  when the three vines are cleared in the Meadow opening. It cannot fire
  outside the opening.
- `_opening_arc()` is true in `meadow`, `grove`, `words` while
  `star-lantern-lit` is false and `opening-lantern-ask` is true. The ask is
  written in `_enter()` on the Play click for a fresh Meadow save, so the
  arc is active from Play until the star lantern is lit. The two guards
  (`tool_changed`, Mossy chirp) are therefore quiet for the whole opening
  arc, including the Grove and Words part of the lantern quest, and return
  to normal after `star-lantern-lit` or on a normal campaign save that never
  had the ask.

### 2.3 Own probe

`godot/build/qa/381-audit/tools/qa_381_speech.gd` (headless, not in the
suite): **21 checks, 0 failures, exit 0, empty stderr**, 8 s. Log:
`godot/build/qa/381-audit/speech/speech.log`. It proves:

- `forced()` appends `"must"`, does not mutate its input, parses as FORCE;
  a plain line parses as CUT; `forced([])` parses to null (no-op).
- The opening arc is active after Play in the Meadow.
- A forced spark line takes the channel at once while `story-open-three` is
  playing, and leaves the story queue (`line_queue`) intact.
- A forced line leaves `queued_recording` pending, and that line plays after
  the forced voice finishes.
- `tool_changed` is quiet during the opening arc and speaks the Leafwhisk
  line again after `star-lantern-lit`.
- The Mossy species chirp is quiet during the opening arc and speaks again
  after `star-lantern-lit`.
- `opening.collect()` after the sunbeam is discovered does not speak again.

### 2.4 Ordering inside the opening arc

The forced lines only cut lines that are playing at the moment of a spark or
sunbeam touch. In the measured after runs that is: `story-open-three` (cut
by the spark line at 7.36 s), the Leafwhisk hint (cut by the rescue line at
14.96 s), `story-open-four` (cut by "One sunbeam!" at 21.88 s), and a Honey
quip (cut by "Two sunbeams!" at 25.02 s). The story lines are not lost:
`story-open-four` plays at 19.56 s after the rescue line finishes, and
`story-open-five` plays at 30.83 s after the opening-complete line finishes.
`_drop_stale_opening_lines` still keeps non-opening lines.

### 2.5 Ordering outside the opening arc

No change. `_opening_found` and `_on_rescue_cleared` cannot fire outside the
opening (§2.2). `_opening_arc()` is false on a normal campaign save, so the
tool tutorial and Mossy chirp behave as before. The existing `_discover`
FORCE path is untouched.

### 2.6 Risk case: lantern line before `opening_ready()`

`ZoneLantern` has no opening gate: the Meadow zone lantern can be lit before
the three sunbeams are collected. If a child lights it and then zaps a
sunbeam within the lantern line's ~2.5 s, the forced opening line cuts "One
lantern back. The Grove way is open now." (and the reverse: the lantern line
is CUT and can cut a forced opening line). The own probe reproduces the cut
(`a forced opening line cuts a playing lantern line (risk case)`). This is
the documented FORCE rule (the reward of the touch that asked for it takes
the channel), the lantern line is flavour and the light itself is the
reward. Not a defect; recorded for the owner. The same class applies to a
secret-find FORCE line found during the opening arc.

### 2.7 Notes from the after runs

- The third-sunbeam line `opening-three` (13 words) is recorded with FORCE
  and then cut in the same frame by `_opening_complete`'s
  `_record(opening.guide_line())` (CUT). This was also never heard before
  380 (it was dropped by `_drop_stale_opening_lines`). The child hears "The
  Grove Arch is awake! Walk through when you are ready." instead.
- The spark line is shown at 7.36 s and cut at 10.87 s (3.5 s shown) by the
  Leafwhisk `rescue_hint` (`_record(catalog.lines.whisk)`, CUT). That is
  pre-existing and gives the next instruction; the first sentence is heard.
- The Honey quip is cut 0.37 s after it starts by "Two sunbeams!". Honey's
  quips vary between runs (380's after run got the 15-word grass quip; the
  audit rerun got the 9-word "This meadow is suspiciously well organised.
  Who mowed it?").
- `tool_changed` is quiet during the opening arc, but the Leafwhisk hint
  still plays once at the vines from `opening.rescue_hint` (10.87 s after;
  10.03 s before). The guard suppresses the Starbolt line on the Q switch
  back (15.21 s after; 14.35 s before).

## 3. Probe rerun on both trees

Own runner `godot/build/qa/381-audit/tools/run_flow381.ps1` (same flags as
380: `--audio-driver Dummy --resolution 1920x1050 --qa-no-focus-pause`,
`STARLIGHT_QA_GRABBER=0`). Old tree: detached worktree at `c724b2b` with the
`qa_380_flow.gd` + `.uid` from HEAD copied in (untracked in the worktree;
worktree removed after the run). New tree: HEAD `f698f22` (docs only after
`a547193`; code identical to `9b55dc1`).

| run | checks | failures | wall | exit | stderr | stills |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| own old (`c724b2b`) | 12 | 0 | 52 s | 0 | 0 B | 14 |
| own new (HEAD) | 12 | 0 | 50 s | 0 | 0 B | 14 |

The 12 checks are the 11 `_check` calls in `_scenario` plus `_press_play`'s
"Play button leaves the title screen". None was weakened or removed. The
Play fallback (`button.pressed.emit()`) did not fire in any of the four runs
(380 before/after and own old/new): the real click worked every time.

Own before/after numbers (seconds from Play):

| beat | own old | own new | 380 before | 380 after |
| --- | ---: | ---: | ---: | ---: |
| launch → title | 6.33 s wall (tick 6.22 s) | 5.89 s wall (tick 5.81 s) | 5.91 s tick | 5.96 s wall |
| title → Play | 1.08 s | 1.00 s | 1.03 s | 1.03 s |
| Play → control | 4.58 s | 4.47 s | 4.50 s | 4.50 s |
| first story line | 0.01 s | 0.01 s | 0.01 s | 0.01 s |
| First Spark freed | 7.61 s | 7.33 s | 7.37 s | 7.36 s |
| first pickup | 9.40 s | 9.03 s | 9.26 s | 9.06 s |
| Mossy's vines freed | 15.47 s | 14.95 s | 14.10 s | 14.96 s |
| first sunbeam | 22.40 s | 21.88 s | 21.01 s | 21.88 s |
| second sunbeam | 25.63 s | 25.03 s | 24.20 s | 25.03 s |
| third sunbeam / opening complete | 27.93 s | 27.25 s | 26.41 s | 27.24 s |
| first lantern lit | 37.50 s | 36.71 s | 35.79 s | 36.58 s |
| first new zone (grove) | 45.07 s | 43.85 s | 43.13 s | 43.76 s |
| probe sortie (Play → Grove) | 47.3 s | 46.0 s | 45.3 s | 45.9 s |

The old run is ~1.3 s slower than 380's before run (old-tree first run, 52 s
vs 50 s); the pattern is identical: old shows the 14-word species card at
the rescue and at the first sunbeam, the Starbolt line cuts the rescue, the
spark line arrives at 31.48 s (after the opening), and the lantern intro
shows for 0.12 s before the species card. New shows the spark line at 7.33 s,
the Leafwhisk hint at 10.86 s, the rescue line at 14.95 s, "One sunbeam!" at
21.88 s, "Two sunbeams!" at 25.03 s, the opening line at 27.25 s, the lantern
intro at 33.60 s, the lantern line at 36.71 s and the leaving line at 43.85 s.
No `ev=prompt` in either own run.

Probe method checked in code and logs:

- Fresh isolated save base per run (`user://qa-<unix>-<usec>`), and
  `StoragePaths.configure_test_root(base.path_join("root"))` in
  `_initialize` after `super._initialize()` (so the game boots with default
  comfort settings; `StoragePaths.configure_test_root` sets the root
  override before the deferred `_boot`).
- `boot_with_play() -> false`, so the base does not click Play; the probe
  calls `_press_play()` itself (real `_click` on the button rect; fallback
  not used).
- Cinematic not skipped: no `_skip_cinematic` call; `beat=play` prints
  `cinematic_playing=true`; control at 4.47–4.58 s.
- Injected input only: `_walk_to`, `_turn_to`, `_pitch_to`, `_tap`,
  `_real_zap_at`; no `explorer.global_position =` or teleport; no injected
  save.
- Stills use `_shot()` (viewport grab, no state change), not `_capture`.
- Not in `run_suite.sh`.

## 4. Stills opened at full size

All 13 before and 14 after stills in `godot/build/qa/380/view-before/` and
`view-after/` were opened at full size. Claims checked:

- `01-title`: title card reads `THE SLEEPING TREE • SUNBEAM MEADOW`,
  `Starlight Hollow`, tagline `A gentle adventure for curious explorers.`,
  Play, Grown-ups, Comfort settings, `Ages 5–7 • Sound on • No reading
  needed`; dark sky lantern top-left; unchanged after. (380's text
  `✦ SUNBEAM MEADOW ✦` was wrong; corrected.)
- `02-first-story-line`: black cover, one `✦`, caption "You came. Good. We
  did not think anyone would come."; unchanged.
- `03-first-control`: spawn view, child on the yellow pad, HUD legend,
  caption "The way north is shut. The first lantern is past the market.";
  unchanged.
- `04-first-ask`: at the sapling, spark overhead, caption still the control
  line; unchanged.
- `04b-first-spark`: before caption is the stale control line; after caption
  is the 2-line spark line. Verified.
- `05-first-pickup` (after only): tally `✦ 1` top right, star flight,
  sparkles, same spark caption, signpost partly in front of the child.
  Verified.
- `06-mossy-vines`: before and after same framing, Mossy Puff left, pale
  awning top right, tally `✦ 2`, caption "The Leafwhisk! Hold zap near
  leaves and they will swirl right up." Verified.
- `07-sunbeam-one`: before camera at the market edge, dark awning fills
  lower-left, child hidden, Mossy Puff by the pond bridge, tally `✦ 4`,
  caption "This is a Mossy Puff…"; after same spot, caption "One sunbeam!
  Mossy Puff sneezed it out. Two more to find!", tally `✦ 4`. Verified.
- `08-golden-bud`: before caption is "This meadow is suspiciously well
  organised. Who mowed it?" (9 words), not "no caption"; after caption is
  "Two sunbeams! One more, explorer!" (5 words), not "same". 380's row was
  wrong; corrected.
- `09-opening-complete`: Star Tree looking up, zone signs visible around the
  tree, tally `✦ 6`, caption "The Grove Arch is awake! Walk through when you
  are ready."; same after. Verified.
- `10-lantern-dark`: before far-bank path, dark lantern in front of the
  Grove arch, waystar posts, Honey by the arch, `Grove` sign cropped at the
  top, tally `✦ 7`, caption the late spark line; after same spot, caption
  "The first lantern is dark. Its wick hides in the Grove storybook."
  Verified.
- `11-first-lantern`: lantern lit, warm paper, halo ring, golden pool,
  caption "One lantern back. The Grove way is open now."; same after (lit at
  36.58 s). Verified.
- `12-first-portal`: child facing the Grove arch through the stone pillars,
  Honey ahead, green glow, `Grove` sign underside cropped at the top,
  caption the lantern line; same after. Verified.
- `13-first-new-zone`: Letterleaf Grove arrival, green creature left,
  storybook kiosk and golden ring ahead, Honey right, caption "Go on. The
  Grove is listening."; same after. Verified.

## 5. Word counts

Counted from `content.json` with `godot/build/qa/381-audit/tools/opening.js`
and from the watcher's `words=` field in the logs:

| line | words | shown in the first-five run? |
| --- | ---: | --- |
| `opening-spark-found` | 18 | yes, 7.36 s after |
| `opening-mossy` | 13 | yes, 14.96 s after |
| `MOSSY_CAPTION` | 14 | before only (twice); quiet in the arc after |
| `opening-one` | 11 | yes, 21.88 s after |
| `opening-two` | 5 | yes, 25.02 s after |
| `opening-grove` | 11 | yes, 27.24 s after |
| `opening-three` | 13 | no (cut same frame by `opening-grove`) |
| `opening-bud` | 16 | no (`_guide()` off in the arc) |
| `opening-rescue` | 17 | no (`_guide()` off in the arc) |
| `opening-lantern-grove` | 13 | no (sky lantern storybook line, not reached) |
| `opening-starling` | 16 | no (secret, not on this route) |
| `story-open-three` | 12 | yes, 4.50 s |
| `story-first-wick` | 12 | yes, 33.62 s after |
| `lines.whisk` | 12 | yes, 10.87 s after |
| Honey quip (grass) | 15 | 380 after run only; quips vary |
| Honey quip (mowed) | 9 | 380 before run and audit rerun |

380's list had `opening-bud` at 14 (it is 16), called
`opening-lantern-grove` a "Grove arrival line" (it is the dark sky lantern's
storybook line in `starlight_lantern.gd`), and omitted `opening-three`,
`opening-rescue` and `opening-starling`. Corrected in the record.

## 6. Own checks

- `tests/opening_smoke.gd`: `Opening smoke: 0 failure(s)`, exit 0, empty
  stderr (`godot/build/qa/381-audit/opening_smoke.log`).
- `tests/narration_lifecycle_smoke.gd`: `Narration lifecycle smoke: 0
  failure(s)`, exit 0, empty stderr
  (`godot/build/qa/381-audit/narration_lifecycle_smoke.log`).
- Own speech probe: 21 checks, 0 failures, exit 0, empty stderr (§2.3).
- Clean-tree suite on HEAD `f698f22` (docs only after `a547193`; code
  identical to `9b55dc1`), started 12:09:22 UTC:
  `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/381-audit/suite`
  → `suite run 2026-12-17 12:35:33 UTC`,
  `commit=f698f2282b4b97053e18e070b08cef53d9f96b2d`, `tree=clean`,
  **entries=76, pass-lines=3,461, fail-lines=0, exit=0, verdict=SUITE
  PASSED** (own recount: 76 logs, 3,461 `^PASS`, 0 `^FAIL`, console 76 ok /
  0 FAIL, console exit 0; `close_clean.log` 0 `^ERROR` lines).
  Key logs: `version_stamp.log` 9 PASS / 0 FAIL at `godot-alpha.11.68`
  (`Version stamp smoke: 0 failure(s)`); `game_feel.log` 43 PASS / 0 FAIL
  (`Game feel smoke: 0 failure(s)`); `reachability.log`
  `REACH327_SUMMARY taken=126/126 failures=0`, `QA qa_327_reach: 128
  check(s), 0 failure(s), 214 s`.

## 7. Corrections to `docs/qa/380-first-five-flow.md`

Commit `f698f22` (`380: correct measured details in the first five minutes
record`, docs only):

1. §1 and §5: title card text is `THE SLEEPING TREE • SUNBEAM MEADOW` with
   the tagline `A gentle adventure for curious explorers.`, not
   `✦ SUNBEAM MEADOW ✦`.
2. §3: the sortie is 45.3 / 45.9 s from Play (40.8 / 41.4 s from control),
   not "from control"; the after-run pickup stop is ~0.6 s, not 0.4 s.
3. §4: the "first ask still 7.2 s" is approximate (no timestamp printed);
   the first story line 0.01 s is the caption tick 9 ms after the play tick
   (the probe's beat print is 0.23 s after a 0.15 s settle); the lantern
   intro was cut 42 ms later, not 40 ms.
4. §5 `08-golden-bud`: before and after both have captions (the Honey quip
   before, "Two sunbeams!" after), not "no caption" / "same".
5. §6.2: `opening-bud` is 16 words, not 14; `opening-lantern-grove` is the
   sky lantern's storybook line; added `opening-three` 13, `opening-rescue`
   17, `opening-starling` 16; noted Honey's quips vary.
6. §7.1 and §7.2: the rescue line was replaced on the beat by the species
   chirp in the measured before run (the `queued_recording` path applies
   when a voice is playing); the Leafwhisk hint still plays once at the
   vines from `opening.rescue_hint` (10.87 s after), and the guard suppresses
   the Starbolt line on the Q switch back (15.21 s after).
7. §10: the never-reached lines counted from `content.json` now include
   `opening-three`, `opening-rescue` and `opening-starling`.

No number in the before/after table, the vsync table, the probe counts or
the suite block was wrong.

## 8. Proven, claimed, false, not proven

**Proven from git, files and own runs:**

- Scope: only the 6 claimed files changed; `meadow.gd` is the three claimed
  changes; version 11.68; seal `BUILD.txt` hash unchanged.
- `SpeechPolicy.forced` semantics and the opening-arc guards (own probe
  21/0); no speech-ordering change outside the opening arc.
- Probe method: fresh save, default settings isolation, real Play click (no
  fallback), cinematic not skipped, injected input, no teleport, not in the
  suite.
- Before/after pattern on both trees (own runs 12/0 each, 52 s / 50 s, exit
  0, empty stderr); the 380 before/after table numbers match its logs.
- All stills opened; visibility claims verified except the two corrected
  rows.
- Word counts verified; the over-limit lines are as listed in §5.
- `opening_smoke` 0, `narration_lifecycle_smoke` 0, clean-tree suite
  76 entries / 3,461 PASS / 0 FAIL / exit 0 / tree=clean on `f698f22`.

**Claimed by 380 and confirmed:** the 60.5 Hz cap state (vsync log matches
the table: 8 states 60.55–60.60 fps, 0 over 22 ms, focus true, refresh 120);
the 380 suite 76/3,461/0, `version_stamp` 9/0, `game_feel` 43/0,
`reachability` 128/0 (recounted from `godot/build/qa/380/suite/`).

**False in the 380 record (corrected in `f698f22`):** the title card text;
`opening-bud` 14 words; `opening-lantern-grove` called a Grove arrival line;
the `08-golden-bud` "no caption" row; the sortie "from control" label; the
40 ms cut (42 ms); the §7.2 "no longer repeats the Leafwhisk line" wording.

**Not proven:**

- No child or human playtest; the probe is a fastest ~46 s path, not five
  minutes of wandering.
- Audio ran on `--audio-driver Dummy`; no voice was listened to.
- The host is in the 60.5 Hz cap state; no frame-time claim.
- The packed EXE was not rebuilt or re-run (no version bump).

## 9. Commits

- start HEAD = origin: `a547193a42cb6b8131dfb7433d0564a1a0ede8fb`
- `f698f22` — `380: correct measured details in the first five minutes record`
  (docs only)
- audit record commit (docs only: this file, `HANDOFF.md`,
  `MISSION_STATE.md`) on top of `f698f22`; the clean-tree suite ran on
  `f698f22` before the audit record commit.
