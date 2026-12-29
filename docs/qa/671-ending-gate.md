# Piece 671 — the ending ownership gate (implements `docs/qa/670-663-plan.md`)

Branch `godot-development`, base `be53b67`. Code commit `637285e` (ownership gate,
probe, docs); test-harness commit `56fe522` (adventure and quest_campaign arch
wait); test-harness commit `468c879` (quest_campaign ending-choice press retry).
All pushed. No export, no stamp, no sealed 11.118 folder or Desktop was touched.
No threshold, budget, timeout or probe rule moved, and no existing probe was
edited. Two existing smoke tests (`tests/adventure_smoke.gd`,
`tests/quest_campaign_smoke.gd`) got timing-only harness fixes in `_cross_arch`
and `_use_ending`; no check text or count changed (section 4). The full headless
gate passed on `468c879` (attempt 3, section 4).

## 1. What changed in game code

### `godot/world/meadow.gd` (+411/-36 lines, 447 changed)

Ownership state: `ending_owner` (`""`, `"tree_beat"`, `"finale"`, `"story"` —
the plan lists three owners; the seven-lantern ending is the fourth, `"story"`),
`ending_script`, `ending_step`, `ending_pending`, `story_ending_pending`,
`story_ending_source`, `_ending_writing`, `ending_queue_closed`,
`_ending_line_done`, signal `ending_line_finished`.

The one gate and the one rule:
- `_ending_take(owner, script)` — called at the first frame of each ending. It
  stops any chirp, empties and logs the cut slot, converts `queued_recording` and
  `line_queue` through the ending rule, stops the playing clip only for the beat
  owners (the story ending lets the pre-ending clip finish whole), sets the
  owner/script/step, clears the two hold flags and starts the first script line.
- `_ending_queue_line(line)` — the one rule: a story clip, or a WAIT/FORCE line,
  waits in `ending_pending` in arrival order while the queue is open; every other
  line and every line after the closing card is dropped with
  `SPEECH388 drop ... why=ending_owns_channel`.
- `_ending_advance`, `_ending_play_line`, `_ending_finish_missing_clip`,
  `_ending_start_owned`, `_ending_play_owned`, `_ending_start_next_shot`,
  `_ending_await_shot`, `_ending_wait_channel_idle`, `_ending_release`,
  `_ending_drop_pending`, `_ending_abort_story`, `_set_ending_key_lock`,
  `_honey_after_line`, `_play_honey_after_pose`, `STORY_ENDING_LINES`.
- `_ending_mirror_next()` — see the deviation note below.

Ending entries:
- `_wake_star_tree`: its own script `[ending, invite, Honey's after line]`;
  keeps `progress.ended`, `after_spoken`, Honey's after pose and `region = "after"`;
  no longer writes `queued_recording` or calls `star_finale.after()`.
- `_begin_ending`: script `[finale-or-ending, thanks]` through the gate.
- `_begin_story_ending` / `_ending_start_story` / `_run_story_ending`: a story
  ending asked while another owner holds the channel is remembered
  (`story_ending_pending`, `story_ending_source`) and starts through the gate
  after the beat's own and pending lines. Its three shots
  (`moss-ending`, `boat-ending-one`, `boat-ending-two`) advance on
  `ending_line_finished`; the travel home waits for the pre-ending clip to end
  whole and not paused (`_ending_wait_channel_idle`; `_story_ending_wait_voice`
  and its 4.5 s poll are deleted); pending cues drain before the card;
  `ending_queue_closed` is set as the card opens; release is
  `_ending_abort_story()` in `_return_to_title_from_ending`. `END643` marks keep
  their names, order and format.

Doors gated while an ending owns the channel: `_record`, `_speak`,
`_cancel_narration`, `_capture_cut`, `_finish_chirp`, `_cut_line_for`,
`_finish_recording` (owned branch first: never replays `cut_line`, never drains
the shared queues), `caption_hold_needed`, `_caption_hold_process`,
`_defer_opening_line`, `_park_story_line`, `_on_island_narrated`, `_queue_line`,
`_queue_or_record`, `_on_spark_hint` (now through `_queue_line`), `_request_travel`
(refused; the portal's next tick after release travels), and `_set_pending_line`
for the direct `queued_recording =` writes (market, garden, `_complete`,
`_complete_lesson`, `_collect_berry`). `_speech_busy` counts `ending_pending`.

Not changed: `CAPTION_TAIL`, `CAPTION_HOLD_MARGIN`, `_hold_clip_allowed()`,
`_arrival_caption_owed()`, `_story_intro()`'s branch, the 661 release
`_finish_recording(true)`, the 659 hold rules (only the owner test was added to
`caption_hold_needed` / `_caption_hold_process` as the plan states), `hud.gd`.

### `godot/world/adventure/star_finale.gd` (+8/-4 lines, 12 changed)

`locked` flag; `prompt()` empty, `turn()` returns early, `_refresh_target()`
keeps the target layer 0 and `tick()`'s stage-4 retire is skipped while locked.
`_set_ending_key_lock(bool)` in meadow sets it and refreshes the target. After
the title the key is live again at the same stage.

### Deviation from the plan (stated, as the plan and the code disagree)

The plan says ending script lines never sit in the shared `queued_recording`.
The first run of the existing 663/663b probes on this build showed why that
cannot hold unchanged: their "channel quiet" watch reads the shared slots only
(`not voice.playing and line_queue.is_empty() and queued_recording.is_empty()
and cut_line.is_empty()`). With the ending's lines only in `ending_script`, the
one frame between a stream ending and its `finished` signal looked quiet; the
watch stopped 0.6 s later, in the middle of the next owned line (663 E1/E5/E6,
663b E2a/E2b; 26/29 and 48/54 PASS). Existing probes stay byte-identical, so
`_ending_mirror_next()` keeps `queued_recording` pointing at the next owned line
while the ending owns the channel. The ending never reads it back, no other
caller can write it while owned, and `_ending_release()` clears it. After this
change 663 is 29/29 and 663b is 54/54. **What it costs:** while an ending owns
the channel the shared `queued_recording` slot is not empty, so any code or
watch that reads that slot sees the ending's next line; the ending itself never
reads it back, and the slot is cleared at release. Any future probe that treats
`queued_recording` as "a non-ending line is waiting" must check `ending_owner`
first.

The new probe overrides `boot_with_play()` to false and reloads a clean meadow
scene per scenario: (a) the harness boot Play check would make the count 54
instead of the planned 53, and (b) `hud.show_ending_card` builds the card once
per HUD, so a second ending in the same scene never reopens it; a real child
sees the story ending once per save and the next session boots a fresh HUD.
The probe does not touch `hud.gd`. **What it costs:** the probe does not prove
that one HUD can show two ending cards in one session (it cannot today; that
limit is pre-existing and left unchanged), and each scenario pays for a fresh
scene load, so the 53-check run takes about 5-6 minutes.
Both deviations are stated here, not hidden.

## 2. Checks (all counts from this build's runs)

Logs are in `docs/qa/671/logs/`; run script `docs/qa/671/run-671.sh` (`smoke`
adds the third-person windowed and boot smokes with the flags of
`docs/qa/662/scripts/smoke-662.sh`).

| Check | Probe / mode | Result | Log |
|---|---|---|---|
| 659 hold rule | `probe_hold_659.gd` headless | 24 `HOLD659 CHECK PASS`, `HOLD659 done fails=0`, exit 0, stderr 399 B (known exit leak) | `probe_659.log`, `probe_659-stderr.log` |
| 661 ending safety | `probe_661_ending_stall.gd` headless Dummy | 23 PASS, 0 FAIL, exit 0, stderr 0, 82 s | `probe_661-headless.log` |
| 663 ending interrupt | `probe_663_ending_interrupt.gd` headless Dummy | 29 PASS, 0 FAIL, exit 0, stderr 0, 166 s | `probe_663-headless.log` |
| 663b strand | `probe_663b_strand.gd` headless Dummy | 54 PASS, 0 FAIL, exit 0, stderr 0, 160 s | `probe_663b-headless.log` |
| New ending-gate probe, headless run A | `probe_ending_gate.gd` headless Dummy | 53 PASS, 0 FAIL, exit 0, stderr 0, 317 s | `probe_ending_gate_a-headless.log` |
| New ending-gate probe, headless run B | `probe_ending_gate.gd` headless Dummy | 53 PASS, 0 FAIL, exit 0, stderr 0, 369 s | `probe_ending_gate_b-headless.log` |
| New ending-gate probe, windowed real audio | `probe_ending_gate.gd` windowed, real `WASAPI` device, 1200x690 d3d12 | 53 PASS, 0 FAIL, exit 0, stderr 0, 374 s | `probe_ending_gate_w-windowed.log` |
| 662 Words stall runs (x2) + idle | `docs/qa/662/scripts/run-662.sh` (1200x690, Dummy) | each 37 checks / 1 failure (the known non-gate payoff frame on stderr; 36 `PASS:` lines), Words arrival PASS line present; stall runs: `STORY_INTRO ... owed_arrival=true`, tail `hold=true queue=1`, guide at `ct=5.36 voice_clip=chapter93-story-guide queue=0`; idle: `voice_playing=true owed_arrival=false`, guide `ct=5.36` | `words-671-stall-1.log` (147 s), `words-671-stall-2.log` (135 s), `words-671-idle.log` (128 s) |
| 643 ending | suite `ending643` (windowed) | attempt 3 (`468c879`): `QA qa_643_ending: 69 check(s), 0 failure(s), 72 s`, 69 `PASS:` lines, 0 FAIL | `gate-attempt3-ending643.log` |
| Finale smoke | suite `finale` | attempt 3 (`468c879`): `QA finale: 63 check(s), 0 failure(s)`, 0 FAIL | `gate-attempt3-finale.log` |
| Smoke set + speech gate entries | suite (`third_person`, `hit_miss`, `voice_channel`, `story_protection`, `story_gaps`, `speech_gaps`, `opening`, `opening_quiet`, `voice_library`, `voice_preload`) | attempt 3 (`468c879`), all 0 failures: `third_person` 54/0 (30 s), `hit_miss` 36/0, `voice_channel` 8/0 (17 s), `story_protection` 19/0 (34 s), `story_gaps` 16/0 (25 s), `speech_gaps` 12/0 (19 s), `opening` 49 `PASS:` 0 failures, `opening_quiet` 6 `PASS:` 0 failures, `voice_library` 5 `PASS:`, `voice_preload` 708 `PASS:` 0 failures | gate logs |
| Third person, windowed | `qa_third_person.gd` windowed, Dummy audio, 1200x690 d3d12 (`run-671.sh smoke` on `468c879`) | `QA qa_third_person: 56 check(s), 0 failure(s), 41 s`, exit 0, stderr 0, 47 s | `smoke-qa_third_person-windowed.log` |
| Boot smoke, headless | `-- --qa-build-170` (`run-671.sh smoke` on `468c879`) | `BUILD170_EXPORT ok=true checks=37 failures=0`, exit 0, stderr 0, 30 s | `smoke-boot-headless.log` |
| Boot smoke, windowed | `-- --qa-build-170` windowed, 1200x690 d3d12 (`run-671.sh smoke` on `468c879`) | `BUILD170_EXPORT ok=true checks=38 failures=0` (one check more with a display), stills written, exit 0, stderr 0, 53 s | `smoke-boot-windowed.log` |
| Full gate | fresh clone at `468c879` (`build/671-clone3`), `qa.ps1 -Out build/qa/671-gate` | **attempt 3 GREEN**: entries 125, pass-lines 5158, fail-lines 0, exit 0, `SUITE PASSED`, gate end 15:36:36 UTC. Attempts 1 and 2 were red (section 4) | `gate-attempt3-*` |

Key log lines:
- 663 T2: `SPEECH388 drop clip=call-site-73fe2768 playing=moss-light-hollow why=ending_owns_channel`,
  `played=["moss-light-hollow.ogg", "moss-ending.ogg", "boat-ending-one.ogg", "boat-ending-two.ogg"]`,
  `travel at=3.57 was_playing=true was_clip=moss-light-hollow was_pos=3.53/3.61 cut=false`.
- 663 E1: `counts first=1 follow=1 after=1 bolt=0`, `played=[line-e236523d, chapter94-invite, honey-it-s-warm...]`.
- 663b E2a: `counts ending=1 invite=1 after=1 bolt=1`; E2b: `ending=1 invite=1 after=1 bolt=0`.
- 661: A 6/6, B 5/5, C 6/6, D 5/5 checks PASS (hold never parked an ending line, never armed in C).
- 659: 24 PASS, `HOLD659 done fails=0`.

## 3. New probe G1–G13 (53 PASS)

Headless run A (`probe_ending_gate_a-headless.log`): every scenario PASS, 53/53.
The windowed run is the real-audio proof of G4 (pause during the last lantern
line) and G5 (T2 shape); key lines:

```
PROBE671 boot audio_driver=WASAPI island=meadow ending=line-e236523d invite=chapter94-invite after=honey-it-s-warm-...-25c5358a5bae finale=story-tree-finale thanks=line-08178097 moss_clip=moss-ending boat1_clip=boat-ending-one boat2_clip=boat-ending-two
PROBE671 G4 played=["moss-light-hollow.ogg", "moss-ending.ogg", "boat-ending-one.ogg", "boat-ending-two.ogg"] travel={ "travelled": true, "cut": false, "was_playing": false, "clip": "moss-light-hollow", "pos": 3.6053333, "len": 3.6146667 } paused_ok=true resumed_ok=true
PROBE671 G5 played=["moss-light-hollow.ogg", "moss-ending.ogg", "boat-ending-one.ogg", "boat-ending-two.ogg"] travel={ "travelled": true, "cut": false, "was_playing": false, "clip": "moss-light-hollow", "pos": 3.5973334, "len": 3.6146667 } audio_driver=WASAPI
PASS: G4 pause holds the voice and the travel (no travel while paused, stream_paused stayed true)
PASS: G4 after resume the lantern line plays whole to its end (pos 3.61/3.61 at travel, clip moss-light-hollow, played 1)
PASS: G5 the ending travel cuts no line (at travel was_playing=false pos 3.60/3.61)
PASS: G5 the line queued behind the lantern line is dropped by rule, not queued (bolt 0, ending_pending empty true)
PASS: G5 the lantern line plays whole once (played 1, pos 3.60/3.61 at travel)
```

Headless key lines (run A):
```
PROBE671 G3 played=[line-e236523d, chapter94-invite, honey-it-s-warm..., opening-lantern-grove, chapter95-return] cancels=0 travelled=true
PROBE671 G4 played=[moss-light-hollow, moss-ending, boat-ending-one, boat-ending-two] travel={ "travelled": true, "cut": false, "was_playing": true, "clip": "moss-light-hollow", "pos": 3.541, "len": 3.615 } paused_ok=true resumed_ok=true
PROBE671 G5 played=[moss-light-hollow, moss-ending, boat-ending-one, boat-ending-two] travel={ "travelled": true, "cut": false, "was_playing": true, "clip": "moss-light-hollow", "pos": 3.531, "len": 3.615 } audio_driver=Dummy
```

`END643` marks for G1 (wake beat -> story ending, same frame):
```
END643 start plays=1 source=probe_same_frame lit=0 zone=meadow
END643 mark=start at=0.02 ... END643 mark=tree at=0.02 ... END643 mark=star at=1.53 ...
END643 mark=moss_line at=2.33 shot=0.80 ... END643 mark=boat_one at=5.32 shot=3.00 ...
END643 mark=boat_two at=9.22 shot=3.90 ... END643 mark=card at=12.81 shot=3.59 ...
END643 mark=title at=18.82 shot=6.00 plays=1 zone=meadow star=true hum_stopped=true card=false active=false
```

## 4. Gate

All three runs used a fresh shared clone of `origin/godot-development` and
`qa.ps1 -Godot <4.7.2 console exe> -Out build/qa/671-gate`, no flag changed.

### Attempt 1 — commit `637285e`, clone `build/671-clone` (RED, real failures)

`entries=125, pass-lines=5092, fail-lines=0, exit=1, verdict=SUITE FAILED: 2
script(s)`. Failed entries: `adventure` (exit 1, 8 failures) and `quest_campaign`
(exit 1, aborted). Logs: `logs/gate-attempt1/`.

Cause: both smokes run with `--fixed-fps 60` (game time runs fast, audio runs in
real time) and crossed arches right after the Star Tree woke. The plan's rule
(G3) refuses travel while an ending owns the channel, so the travel never
happened inside their 12-18 frame budget; every later check ran on the wrong
island. Not host load: a real result of the new rule. The other 123 entries
passed; `ending643` in that run was `69 check(s), 0 failure(s), 72 s`.

Fix (`56fe522`): `_cross_arch` in `tests/adventure_smoke.gd` and
`tests/quest_campaign_smoke.gd` now waits in real time (bounded 40 s, via
`Time.get_ticks_msec()` and `await physics_frame`) until `game.island.id`
changes after the child is placed in the arch, and every call site awaits it.
The child still travels through the real portal on the first tick after the
ending releases. No check text or count changed. Single reruns: adventure 0
failures (76 s), quest_campaign 0 failures (61 s).

### Attempt 2 — commit `56fe522`, clone `build/671-clone` (RED, one flaky test)

`suite run 2026-12-29 14:34:47 UTC, commit=56fe5229006250625afac00851ec68e2941086a7,
tree=dirty, entries=125, pass-lines=5157, fail-lines=0, exit=1, verdict=SUITE
FAILED: 1 script(s)`. Logs: `logs/gate-attempt2-*`.

- `adventure` passed (the `56fe522` fix works in the gate).
- `quest_campaign` failed: exit 1, 1 failure, `ERROR: FAIL: The audience choice
  changes the scene` at `quest_campaign_smoke.gd:263`, in the first Words visit.
  The second `_use_ending(1)` call (the replay check) selected the ending, so
  the first E press after the teleport did nothing. The log shows the aim ray
  on the target before the press; 4 traced reruns (clone copy, not committed)
  printed `USE_ENDING_DBG ... hit=<the target>` for every press and all passed;
  5 of 6 runs of the file passed. `pass-lines=5157` is exactly the one missing
  `PASS:` line of that failed check (125 entries, 0 fail lines).
- `tree=dirty` in both attempts: `git status --porcelain` in the clone shows
  only 17 untracked `godot/tools/qa/*.uid` sidecars that Godot's `--import` step
  creates (their siblings are tracked; these 17 are the pre-existing 668/669
  untracked clutter in the main tree, not in Git). No tracked file changed.

Fix (`468c879`): `_use_ending` in `tests/quest_campaign_smoke.gd` presses again,
bounded to 3 presses, only while no ending is selected yet (same pattern as
`_zap(point, owner)` already uses for a collectible orb across the line). The
replay call still presses once because an ending is already selected. No check
text or count changed. Two reruns: 0 failures (61 s, 59 s).

### Attempt 3 — commit `468c879`, clone `build/671-clone3` (GREEN)

Started 14:47:17 UTC, ended 15:36:36 UTC. `suite-summary.txt`:

```
suite run 2026-12-29 15:36:36 UTC
commit=468c8790579376908613101f55adf349ecc3ab7d
tree=dirty
entries=125
pass-lines=5158
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Console: the only non-pass line is `ok guard_fixture (expected loud crash:
exit=1 failures=2)`, then `SUITE PASSED`, `GATE_EXIT=0`. No `FAIL` line.
`adventure` and `quest_campaign` both pass. `git status --porcelain` in the
clone shows no tracked change and the same 17 untracked
`godot/tools/qa/*.uid` sidecars (`tree=dirty`).

Counts read from the attempt-3 logs: `ending643` 69 checks / 0 failures (72 s,
69 `PASS:` lines); `finale` 63 / 0; `third_person` 54 / 0 (30 s); `hit_miss`
36 / 0; `voice_channel` 8 / 0 (17 s); `story_protection` 19 / 0 (34 s);
`story_gaps` 16 / 0 (25 s); `speech_gaps` 12 / 0 (19 s); `opening` 49 `PASS:`
lines, 0 failures; `opening_quiet` 6 `PASS:`, 0 failures; `voice_library` 5
`PASS:`; `voice_preload` 708 `PASS:`, 0 failures. Total `^PASS` lines over the
125 logs: 5158.

Logs: `logs/gate-attempt3-suite-summary.txt`, `gate-attempt3-console.log`,
`gate-attempt3-clone.txt`, and the entry logs `gate-attempt3-{ending643,finale,
third_person,hit_miss,adventure,quest_campaign}.log`.

### Smoke set the headless gate does not cover (`468c879`, dev project, `run-671.sh smoke`)

Flags identical to `docs/qa/662/scripts/smoke-662.sh`:

| Smoke | Result | Log |
|---|---|---|
| `qa_third_person` windowed, Dummy audio, 1200x690 d3d12 | `QA qa_third_person: 56 check(s), 0 failure(s), 41 s`, exit 0, stderr 0, 47 s | `smoke-qa_third_person-windowed.log` (+ `-stderr.log`) |
| boot `--qa-build-170` headless | `BUILD170_EXPORT ok=true checks=37 failures=0`, exit 0, stderr 0, 30 s | `smoke-boot-headless.log` (+ `-stderr.log`) |
| boot `--qa-build-170` windowed, 1200x690 d3d12 | `BUILD170_EXPORT ok=true checks=38 failures=0`, stills written, exit 0, stderr 0, 53 s | `smoke-boot-windowed.log` (+ `-stderr.log`) |

`smoke-console.txt` holds the three summary lines. The gate counts here are
the 54 / 56 shape from the plan (headless gate entry 54, the windowed run 56).

## 5. What the windowed real-audio run proved, and what it did not

The windowed run (`run-671.sh new-windowed`) started the real project windowed
at 1200x690 (d3d12) with the host's default audio device, not Dummy. The probe's
boot line prints `audio_driver=WASAPI`, and the clips used their real lengths
(`moss-light-hollow` 3.6147 s, not the Dummy length). It ran the same 53 checks
and all 53 passed, exit 0, stderr 0.

It proved, on this machine's real audio device:
- The tree beat and the finale scripts play their own lines once in order with
  real clip lengths and `finished` delivery: ending, invite, Honey's after line;
  finale, thanks; every interrupt line (bolt, direct `_speak`, chirp,
  `_cut_line_for`, portal, key) is dropped or refused without cutting the
  ending's clip (G1-G3, G6-G7, G9-G10, G12).
- The story ending asks for the channel during the beat (same frame), plays its
  three shots after the beat's own lines and pending cues, shows the card after
  the last cue and returns to the title with the key live again at stage 3 and
  target layer 2 (G1, G2, G8, G11).
- G4, with real lengths: `_pause()` during the last lantern line held the voice
  and the travel for 1.5 s of real time; `_enter()` resumed the line, which
  played whole to 3.605/3.615 s (travel `cut=false`), then moss, one, two played
  once in order, the card showed and the title returned.
- G5, the plan's T2 shape, with real lengths: `_queue_or_record(bolt)` during
  the last lantern line was dropped by rule (`bolt 0`, `ending_pending` empty),
  travel came at 3.597/3.615 s (`cut=false`), the lantern line played whole
  once, moss/one/two once in order, card and title.
- G13: outside an ending the 571 cut-and-replay still cut a real clip and
  replayed it once after the cutting line on real audio.

It did not prove:
- Other audio devices, other machines, Bluetooth latency, or an audio server
  stall; only this machine's default `WASAPI` device was used.
- A real human pause, modal, Codex, alt-tab or focus loss: G4 calls `_pause()`
  and `_enter()` directly inside the windowed process (661 D does the same
  headless); no probe opens a modal over a story shot or takes focus away.
- The portal re-firing through the child's real movement (G3 calls
  `_request_travel` directly), the Words payoff line in real play, or the other
  zones' longer lantern owner lines.
- The Dummy-audio probes (659, 661, 663, 663b, headless G runs) still run
  headless with Dummy; the windowed evidence is this one 53-check run.

## 6. What is still not proven

From the plan's section 5, still read from code / not driven by any probe now:

1. **Real audio timing on other machines.** One windowed run with the host's
   real `WASAPI` device proves clip lengths and `finished` delivery for this
   machine's device. Other devices, Bluetooth latency, or a stalled audio
   server are not covered. All other probes run headless with Dummy audio.
2. **Pause, settings, Codex, alt-tab and focus loss.** 661 D and new G4 prove
   `_pause`/`_enter` in headless (661) and windowed (G4). A real focus-out, a
   modal over a story shot, or Escape on the ending card in a real window is
   read from code, not driven. `_return_to_title_from_ending` sets
   `voice.stream_paused = false`; no probe opens a real focus-loss path.
3. **A stale story line before the card.** Story cues that arrive during the
   ending are queued by rule (G8 shows `story-festival`, `story-festival-thanks`);
   whether an arrival/zone-intro cue could stray into that window in play is a
   policy choice left visible by the plan, not changed here.
4. **Ending length with pending lines.** Each queued story line adds its real
   length before the card; G8 and 663b E3/E5 add one or two. No probe caps the
   total for more lines.
5. **A portal refused during the beat.** G3 calls `_request_travel` directly
   while owned (refused) and again after release (travels). That the real
   portal's per-tick signal re-fires after release is read from
   `island_runtime.gd:955`; no probe walks the child into the real portal.
6. **The Words payoff line during the ending window.** `opening-lantern-lit`
   sent through `_cut_line_for` while an ending owns is dropped (G7 logs the
   same shape); the lantern state still changes. Not driven in real play.
7. **The finish mark is still written at `_begin_story_ending`.** Closing the
   game during the ending skips it on reload, as before; unchanged.
8. **The key after the ending in real input.** G2 proves `turn()`/`prompt()`
   are inert while locked and the target is back at layer 2 / stage 3 after the
   title. No probe injects a real zap at the key during the ending.
9. **Other zones' lantern owner lines.** G4/G5 use Hollow's
   `moss-light-hollow` (3.615 s real length); the design waits on the clip's
   `finished`, not a fixed cap, but the other zones' longer owner lines were
   not measured in a real windowed run.
10. **Post-title caption state.** `_return_to_title_from_ending` clears hold
    flags and releases ownership; no probe checks for a stale caption after
    pressing Play again.
11. **The child's ear.** Line order, captions and counts are proven; whether
    Honey's after line before the story ending, or the story ending right after
    the key beat, feels right is for the owner's ear on a real run.
