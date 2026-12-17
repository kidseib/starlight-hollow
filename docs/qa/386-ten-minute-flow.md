# 386 — minutes 1 to 10 flow pass (fresh save, Grove → Market, find, crouch pickup, puff/glide)

Date: 17 December 2026
Branch: `godot-development`, start HEAD = origin `1998f3296dc8d60c7351c6cbcafae3ea8137395d`
(tree clean), version `godot-alpha.11.69`. No version bump, export, seal, art,
story text, caption, baked voice, ceiling, style pin or reachability change.
Code commit: `d1b2d7a` (`386: let Meadow finds and pickup prompts answer in
minutes 1-10`): `godot/world/meadow.gd` only, **33 changed lines (24
insertions / 9 deletions)**, plus new probe `godot/tools/qa/qa_386_flow.gd`
(864 lines) and its 1-line `.uid`, not in `run_suite.sh`.

Logs and stills (gitignored): `godot/build/qa/386/` — `flow-before/` and
`flow-after/` (`flow.log`, `flow.err.log`, `launch.txt`, 16 PNG stills each),
`view-before/` and `view-after/` (JPG reductions read in this pass; `view-after/`
matches the 16 `flow-after/` stills, but `view-before/` was made at 08:21:30
local from an earlier before-run: 15 of the final `flow-before/` stills, no
`386-01b-glide.jpg`, plus an old `386-10-glide.jpg`; the final `flow-before/`
PNGs were written 08:34:22–08:35:38),
`tools/run_flow386.ps1`, `tools/stills386.ps1`, `tools/run_speech386.ps1`,
`speech380/`, `speech382/`, `speech383/`, `check-*.log`, `suite/`
(`suite-summary.txt`, per-scenario logs).

## 1. Probe `godot/tools/qa/qa_386_flow.gd`

Extends `qa_base.gd`; not in the suite. Fresh isolated save root and default
settings root under the run's folder, windowed 1920×1050, Dummy audio,
`STARLIGHT_QA_GRABBER=0`, the real title card and real Play click, cinematic
not skipped, injected keyboard and mouse only (no teleport, no debug shortcut,
no direct call into the opening or the lantern). Watcher `FlowWatch` samples
every frame and prints `FLOW386 ev=…` with seconds from the Play click:
captions (word count, how long the previous caption stayed, clip id, whether
the voice is playing), prompt changes, hint changes, `caption_card`
visible/hidden (what the bottom HUD band really shows), which hint badge is
really drawn and for how many ms, zone, sparkles, discoveries, sunbeams,
zone-lantern lit, travel, wick carrying, wind solved, find flags, crouching,
gliding, puff hits/misses, and the dead-moment clock (no caption card, no
prompt, no hint badge on screen while the child has control).

Route played in one run:
Play → opening (same shortest route as `qa_380_flow.gd`: First Spark, Leafwhisk
vines, Mossy Puff zap, trail sunbeam, golden bud) → the glide the trail hint
just taught (jump + hold Space) → Meadow zone lantern (aim + hold E) → Grove
arch → Letterleaf Grove storybook wick → Grove zone lantern (hold E, opens
`falls`) → Grove arch back to the Meadow → the Meadow path (PATHS[3]) to the
pinwheel and bramble gate → F puff → Market → the Market honey-drop find (hold
E at the cover) → the Meadow crouch-only `FunPickup39` (stand, stand-walk-in,
Shift duck, crouch walk-in) → a miss puff into empty air → jump + hold Space
while the star wick is carried. 16 stills, one per beat.

Checks fail on the old tree and pass on the new one (`25 check(s)`):

| # | check | old `1998f32` | new `d1b2d7a` |
| --- | --- | --- | --- |
| 1 | The Puff the wind here badge is on screen when the child stands at the pinwheel | FAIL (`hint=[]`) | PASS |
| 2 | The market honey drop shows its Hold to look prompt in minutes 1-10 | FAIL (`prompt=[]`) | PASS (`✦  Hold to look`) |
| 3 | Holding the hand at the market crate finds the honey drop | FAIL (120 frames, `found=false`) | PASS (50 frames, `found=true`) |
| 4 | The low cover shows its Shift Duck under prompt in minutes 1-10 | FAIL (`prompt=[]`) | PASS (`Shift  Duck under`) |
| 5 | The puff hint badge is really drawn on screen long enough to read | FAIL (672 ms) | PASS (1,510 ms) |
| 6–25 | opening, glide, lantern, Grove wick, Grove lantern, gate, crouch-only rule, miss puff (20 checks) | PASS | PASS |

Run totals: old `1998f32` **25 checks, 5 failures, exit 1, 108 s**; new
`d1b2d7a` **25 checks, 0 failures, exit 0, 106 s**. Both runs were made back to
back on the same host state with the same probe (the only difference between
the two probe versions is a check threshold lowered from 2,000 to 1,500 ms
after the first new-tree run; the old tree's 672 ms fails either way; the
earlier probe version and its log were not kept). The two flow runs were made
on the editing tree before the commit: `flow-before` launched 16:33:50 UTC and
`flow-after` 16:37:02 UTC, while `d1b2d7a` is dated 16:40:20 UTC.

Titles/launch: title card ready 3.25–3.36 s after init, title→Play (probe
dwell) 575–600 ms, Play→control **4.50–4.57 s** (`time_to_control_ms`
4,443–4,512, cinematic not skipped), first story line 0.01–0.03 s after the
Play tick.

## 2. Beats, timings and what the child sees (seconds from Play click)

Old = `1998f32` (run `flow-before`), new = `d1b2d7a` (run `flow-after`).
`opening_ready` 22.14 → 22.06 s (3 sunbeams), **glide 24.93 → 24.86 s**
(`gliding=true`, 32 frames after a jump + held Space, `glide_starts=1`,
`tries=1`; before this pass the probe tried the glide only at the end while
carrying the wick and it never opened — see §4 item 3; the earlier probe
version and its log were not kept). The 380/382 opening caption
times on this route are unchanged within run noise (control 4.50–4.57 s,
First Spark 5.8–5.9 s, Leafwhisk hint 15.7–15.8 s, rescue line 11.1 s,
One/Two/Three sunbeams 19.9–20.0 / 20.1–20.2 / 21.8 s, Grove Arch guide
26.5–26.6 s, first-lantern intro 30.2 s, Meadow lantern lit 33.5 s
(33.48 / 33.46 s), lantern owner line 34.7–34.8 s, Grove arrival 39.6–40.3 s).

| beat | old `1998f32` | new `d1b2d7a` |
| --- | --- | --- |
| title ready / title→Play | 3.36 s / 600 ms | 3.25 s / 575 ms |
| Play→control | 4.57 s beat (`4512` ms) | 4.50 s beat (`4443` ms) |
| opening_ready (3 sunbeams) | 22.14 s | 22.06 s |
| glide (jump + hold Space, after the opening) | 24.93 s, 32 frames, `starts=1` | 24.86 s, 32 frames, `starts=1` |
| Meadow zone lantern lit | 33.48 s | 33.46 s |
| Grove arrival (zone=grove) | 40.29 s | 39.91 s |
| Grove ready on the ground (after the veil) | 42.06 s | 41.62 s |
| Grove storybook wick taken | 47.84 s (`ev=wick` carrying 47.72 s) | 47.32 s (`ev=wick` carrying 47.21 s) |
| Grove zone lantern lit (hold 68 frames, `ways=["grove","falls"]`) | 57.60 s | 56.97 s |
| back in the Meadow (pos −25.76, −1.02, −13.74) | 62.93 s | 62.21 s |
| pinwheel hint emitted (6 m ring) | 72.43 s | 71.68 s |
| pinwheel stand reached, facing the pinwheel | **79.91 s**, `prompt=[]`, `hint=[]`, `hint_shown=false` | **79.12 s**, `hint=[✧  Puff the wind here]`, `hint_shown=true` |
| puff (F) beat: wind solved | 80.04 s, `wind_solved` 79.93 s, hits 4, misses 0, puffs 1 | 79.25 s, `wind_solved` 79.13 s, hits 4, misses 0, puffs 1 |
| Market path (1.05, 15.82) looking at the Market | 83.33 s | 82.51 s |
| find stand: 1.95 m from the honey drop, facing it | **86.09 s**, `prompt=[]` | **85.29 s**, `prompt=[✦  Hold to look]` |
| hold E at the honey drop | **120 frames (2.0 s) — `found=false`**, beat 88.17 s, `find-market-stall` false | **50 frames (0.83 s) — `found=true`**, beat 86.19 s |
| crouch cover stand: 2.66 / 2.62 m from `FunPickup39` | **98.23 s**, `prompt=[]` | **96.22 s**, `prompt=[Shift  Duck under]` |
| standing walk-in (24 frames, 0.52 / 0.31 m from it) | `taken_standing=false` (correct) | `taken_standing=false` (correct) |
| Shift held: crouching | 1 frame | 1 frame |
| crouch walk-in | 11 frames, taken=true, 100.04 s | 11 frames, taken=true, 97.98 s |
| miss puff (into empty air) | hits 4→4, misses 0→1, `last_found=0` | same |
| jump + hold Space while the star wick is carried | `gliding=false`, 70 frames, `starts_delta=0`, `blocked=true` | same |
| sortie / run | 104.3 s / 108 s | 102.3 s / 106 s |

Measured dead moments (`ev=dead`): longest logged stretch with no caption card, no
prompt and no hint badge on screen while in control — old **11.41 s** (the
child standing at the honey drop during the 2.0 s hold in vain, plus the walk
on), new **6.22 s** (the walk from the Grove arch arrival to the pinwheel
before the puff hint); the probe's own `MEASURE386 dead_max_s` line reads
**11.38 s** old / **6.20 s** new (§4 item 6). Both under 20 s; no dead moment
over 20 s was measured.
Prompt timing: no prompt came too early; the pinwheel hint came at 6 m
(71.7 s) and, after fix 2, waits for the caption card and is on screen at the
stand (79.1 s) instead of dying 0.6 s before the card cleared.

Lines over 12 words on the route (same 10 in both runs; untouched — the
voices are baked): `opening-spark-found` 18, `opening-mossy-*` 13,
`opening-three` 13, `story-grove-arrive` 15, `hour-hint` 15, `event-whisper-2`
13, `opening-lantern-wick-take` 16, `secret-meadow-teacup` 17,
`secret-hidden-b6d6a4d4` (Snuggle Nest) 18, `hollow-asleep-*` 13.

## 3. What was fixed (two measured stumbles, smallest safe change each)

### Fix 1 — Meadow finds were dead in the opening arc, and no find or crouch prompt showed in minutes 1–10

Measured stumble: on a fresh save the opening arc (`_opening_arc()` is true in
Meadow, Grove and Words until the sky lantern in Words is lit) did two things
to the Meadow's own props: (a) both Meadow finds (`MeadowFoundStone`,
`MarketFoundDrop`) were bound with `_opening_arc` as their "hand owner" gate,
so `found_secret.holding()` returned false and `prompt_text()` returned empty
for the whole arc; (b) `_update_prompt()` returned `hud.set_prompt("")` before
the find, bundle and crouch-pickup prompts were asked. On the old tree the
child stands 1.95 m from the honey drop behind the Market crate, holds E for
2.0 s and **nothing happens, with no prompt** (`found=false`), and the low
cover next to the sleeping Hollow arch shows the glowing pickup under it with
**no `Shift  Duck under` prompt** (the crouch itself works: Shift + walk in
takes `FunPickup39` in 11 frames).

Change (`godot/world/meadow.gd` only):
- new `_find_hands_owned() -> bool: return is_instance_valid(entry_beat)` (the
  travel veil is the only beat that takes the child's hands from a find — the
  same rule `_glide_blocked()` already states for the sail: "the opening arc is
  not one of these: it filters teacher text and leaves her in control");
  `stone.bind(explorer, _find_hands_owned)` and
  `drop.bind(explorer, _find_hands_owned)`.
- `_update_prompt()`: the bundle, find stone, market find, zone find and crouch
  pickup prompts are built first; if one is non-empty it is shown; the
  `_opening_arc()` early return then keeps the rest of the prompt layer quiet
  exactly as before (no teacher/lesson/opening line appears in the arc from
  this change).

After: the honey drop shows `✦  Hold to look` and the hold finds it in 50
frames (0.83 s = the 0.80 s `HOLD_TIME`); the low cover shows
`Shift  Duck under` and the standing walk-in still takes nothing.

Stills: the final `flow-before` PNGs (`386-06`, `386-08`, `386-09`, read as
reduced previews) show no caption card and no badge (card hidden 79.04 s, next
card 90.46 s): `386-08-market-find-cover` before = child at the crate end, no
badge, no card; the earlier `view-before/386-08-market-find-cover.jpg` shows the
Sun Teacup caption instead (and so does the earlier `view-before/386-06`).
`386-09-crouch-cover` before = table with the glowing pickup, no caption, no
badge; after = `Shift  Duck under` badge. `386-08-market-find-cover` after =
`✦  Hold to look` badge; `386-08b-market-find-found` after has no badge
(`prompt=[]` from 85.99 s).

### Fix 2 — the pinwheel's "Puff the wind here" hint was drawn 672 ms and gone before the child reached the gate

Measured stumble: `wind_uses.use_in_sight` fires once at 6 m and the HUD badge
is only drawn while no caption card holds the bottom band (hud.gd: the badge
sits inside the caption band and is hidden while a card is up). On the old
tree the hint fired at 72.43 s with the default 6 s life: drawn 672 ms
(72.44–73.11 s) before the "A Sun Teacup!" caption card took the band
(73.11–79.04 s), the hint text expired at 78.44 s while the card still held
the band — **0.60 s before the card cleared and 1.47 s before `pinwheel_ready`**
(79.91 s, `hint=[]`, `hint_shown=false`; the final `flow-before` still
`386-06-pinwheel-gate-shut` shows no card and no badge). A 7-year-old at the green gate leaf had no
badge.

Change (`godot/world/meadow.gd` only, `_add_wind_uses`):
- `hud.show_hint("✧  Puff the wind here", 12.0)` — the one-time hint lives long
  enough to outlast a caption card (12 s). The same Meadow wind hint also fires
  in the opening (near the first sunbeam, at 6.75 s after / 6.82 s before): with
  12 s it lives 6.75–18.75 s (was 6.82–12.82 s) and still expires under the
  opening caption card, which holds the band continuously from 4.45 s to 65.46 s
  in the after run; it is drawn 0 ms in the opening in both runs (words
  unchanged).
- the hint is cleared when the wind has moved the prop
  (`wind_uses.authored_moved` → `hud.clear_hint()`), so it cannot sit on the
  band in front of the Market find prompt (first after-run still had the stale
  badge at the honey drop; fixed and re-run).

After: the hint fires at 71.68 s (12 s life → 83.68 s), is drawn 657 ms,
waits under the card (72.34–78.28 s), is drawn again 78.28–79.13 s (853 ms)
and is on screen when the child faces the pinwheel at 79.12 s
(`hint_shown=true`, `386-06-pinwheel-gate-shut` after shows the badge). F puffs:
`wind_solved` at 79.13 s (`solved=true`), `pinwheel_puff` beat at 79.25 s with
hits=4, misses=0, and the hint clears in the same frame (`hint=[]`). The next
badge at the Market is `✦  Hold to look`. Total drawn 1,510 ms on the probe's
direct walk (657 + 853 ms); a child who does not puff at once has until
83.68 s before the 12 s life ends.

## 4. What was measured and NOT fixed (for the next piece)

1. **Grove arrival speech is a pile-up and cuts itself** (unchanged by 386,
   same numbers before and after): `opening-lantern-grove` ("The Grove
   storybook is just ahead. Its warm pages are keeping something safe.", 13
   words) is never seen or heard on a fresh-save Grove arrival — it is spoken
   during `_load_island` and cut in the same travel by `moss-leave-meadow`
   ("Go on. The Grove is listening."). Then `story-grove-arrive` (15 words, guardian intro) is shown **571 ms** (old) /
**563 ms** (after) and cut by the proximity secret `secret-arch-6b3d7e21`
line ("A paper star caught in the arch…"); `hour-hint` (15 words) is shown
   **493 ms** and cut by the whisper tree `event-whisper-2` (13 words);
   `opening-lantern-wick-near` ("Look for the little gold curl") plays **3.4 s
   AFTER the wick is already in hand** (wick 47.32 s, wick-near caption
   50.75 s), and `opening-lantern-wick-take` (the reward, 16 words) plays
   **8.5 s after the pickup** (47.32 → 55.80 s; old 47.84 → 56.42 s, 8.6 s).
   All of these lines are emitted through the same `_record` (CUT) /
   `_queue_or_record` path; a safe fix needs a decision about which arrival
   lines are allowed to be dropped, not only queued (queueing them all would
   move the wick reward even later).
2. **The glide hint badge is never drawn** (`glide_hint_drawn_ms=0` both
   trees): `↑  Hold to float down on your sail` fires at 20.8–20.9 s (6 s
   life) while caption cards occupy the band continuously from 5.8 s to 26.5 s
   in the 382 opening; the child's first glide (`glide_started`) then clears
   the hint. Same HUD band rule as fix 2, but the band is never free long
   enough for a time-only fix; needs a HUD-band or opening-queue decision.
3. **The paper sail is closed while the star wick is carried**
   (`_glide_blocked`: carrying): measured `gliding=false` over 70 held-jump
   frames, `starts_delta=0`, `blocked=true`, `carrying=true`. A child who takes
   the wick in the Grove first cannot glide in the rest of minutes 1–10 (the
   glide works before the wick: 24.86 s, 32 frames). Design of 237, unchanged.
4. **Lines over 12 words**: 10 on the route (§2). Baked voices; text untouched.
5. **HUD band priority**: hint badge beats prompt badge; fix 2 clears the wind
   hint on solve so it does not hide the find prompt.
6. Dead moments: `MEASURE386 dead_max_s` 6.20 s after (11.38 s before); longest
   logged `ev=dead` stretch 6.22 s after (11.41 s before); none over 20 s.

## 5. Regression and required checks (on committed code `d1b2d7a`, clean tree)

- `qa_386_flow.gd`: old `1998f32` 25 checks / 5 failures / exit 1 / 108 s; new
  `d1b2d7a` 25 checks / 0 failures / exit 0 / 106 s. These two flow runs were
  made on the editing tree before the commit (16:33:50 and 16:37:02 UTC; commit
  16:40:20 UTC); the checks below ran on committed `d1b2d7a` (16:40:27–16:45:06
  UTC) and the suite from 16:45:47 to 17:06:40 UTC.
- `qa_380_flow.gd`: **12 checks, 0 failures**, 51 s, exit 0 (no Play fallback).
- `qa_382_speech_order.gd`: **20 checks, 0 failures**, 58 s, exit 0.
- 383 audit speech probe (`godot/build/qa/383-audit/tools/qa_383_speech_order.gd`):
  **23 checks, 0 failures**, 82 s, exit 0.
- Headless: `opening_smoke` 48 PASS / 0 failures; `narration_lifecycle_smoke`
  15 PASS / 0 failures; `honey_personality_smoke` PASS; `game_feel_smoke`
  43 PASS / 0 failures.
- Full suite on clean committed `d1b2d7a`: see §6.

## 6. Clean-tree full suite

`powershell.exe … godot/tools/qa/windows/qa.ps1 -Out build/qa/386/suite` on
committed `d1b2d7a` with an empty tree (`godot/build/qa/386/suite/`,
`suite-summary.txt`):

```
suite run 2026-12-17 17:06:40 UTC
commit=d1b2d7ae8c35335991914f1683ac42494d419b06
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Inside that suite: `game_feel.log` 43 PASS lines, "Game feel smoke: 0
failure(s)"; `reachability.log` "QA qa_327_reach: 128 check(s), 0 failure(s), 214
s" (`REACH327_SUMMARY taken=126/126 failures=0`). No tracked file was edited
while the suite ran.

## 7. Proven and not proven

Proven: on this machine the five failures reproduce on old `1998f32` with the
final probe and are gone on `d1b2d7a` (25/0, exit 0); the glide beat passes
before the wick on both trees; the crouch-only rule (standing walk-in takes
nothing, Shift + walk-in takes `FunPickup39`), the puff hit (pinwheel, gate
opens) and miss (hits unchanged, misses +1, `last_found=0`) rules hold; the
three speech probes and the four headless smokes above pass on `d1b2d7a`; only `godot/world/meadow.gd` runtime code changed (24+/9−, six hunks) and the new
probe.

Not proven: Dummy audio only (no listening, no loudness); no child or human
playtest; injected keyboard/mouse/aim input, not a child's hand; the probe
walks a fast direct route (~102 s of play) and not ten minutes of wandering;
host pace varies by a few tenths of a second between runs (all pairs here were
run back to back); no packed EXE run; no version bump/export/seal; the
`opening-lantern-grove` line, the glide hint badge, the carried-wick sail rule
and the >12-word lines are measured but not fixed (§4).

## 8. Reproduce

```
# flow probe, both trees (meadow.gd at 1998f32 vs d1b2d7a), 1920x1050:
# run_flow386.ps1 always runs the main `godot` project and does not switch
# trees; copy the probe into a 1998f32 worktree for `before` (as 382 did).
powershell -NoProfile -ExecutionPolicy Bypass -File godot/build/qa/386/tools/run_flow386.ps1 -Tag before   # or after
powershell -NoProfile -ExecutionPolicy Bypass -File godot/build/qa/386/tools/stills386.ps1 -Tag before   # or after
# speech probes + headless smokes on the committed tree:
powershell -NoProfile -ExecutionPolicy Bypass -File godot/build/qa/386/tools/run_speech386.ps1
# full clean-tree suite:
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/386/suite
```
