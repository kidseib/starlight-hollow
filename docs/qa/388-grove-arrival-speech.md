# 388 — Grove arrival speech pile-up fix

Date: 17 December 2026
Branch: `godot-development`, start HEAD = origin `a3c44d58c3d0d0050d204d48e584c3719a39dc79`
(tree clean), version `godot-alpha.11.69`. No version bump, export, seal, art,
story text, caption, baked voice, ceiling, style pin or reachability change.

Code commit: `6926e7a408443a330e58a1b26160cba4a793cc61`
(`388: let Grove story lines finish before hints and wick lines`):
`godot/world/meadow.gd` only, **107 changed lines (101 insertions / 6
deletions)**, plus the new probe `godot/tools/qa/qa_388_grove_speech.gd` (431
lines) and its 1-line `.uid` (`uid://ba14kwhtiltas`), not in `run_suite.sh`.

Logs, stills and tools (gitignored): `godot/build/qa/388/` —
`grove-before/` and `grove-after/` (`grove.log`, `grove.err.log`,
`launch.txt`, 3 PNG stills each), `view-before/` and `view-after/` (1280-wide
JPG reductions read in this pass), `tools/run_grove388.ps1`,
`tools/stills388.ps1`, `tools/run_regress388.ps1`, `regress.log`,
`check-*.log`, `probe380/`, `probe382/`, `probe383/`, `suite/`
(`suite-summary.txt`, per-scenario logs), `suite-run.log`,
`godot/build/qa/386/flow-after388/` (the 386 probe rerun).

## 1. Before: the measured pile-up order

Old tree (`a3c44d5`), fresh-save natural run, `grove-before/grove.log`,
seconds from the Play click (`since_play_s`):

| time (s) | clip / event | what happened |
| --- | --- | --- |
| 34.85 | arrival in Grove | `moss-leave-meadow` starts (cuts `moss-light-meadow`, the Meadow lantern line, after 4.6 s of caption) |
| 34.85 | `opening-lantern-grove` | emitted in `star_lantern.refresh_island` inside `_load_island` while the voice was idle: it starts, then `_record(leave)` in `_travel` cuts it in the same frame — never captioned, never heard |
| 36.92 | `story-grove-arrive` | guardian story line starts; cut at 37.49 after **568 ms** by `secret-arch-6b3d7e21` |
| 37.49 | `secret-arch-6b3d7e21` | secret discovery line, shown 3984 ms of a 3751 ms clip; `hour-hint` waits in `line_queue` (depth 1 at 37.46) |
| 41.47 | `hour-hint` | starts when the secret ends; cut at 41.94 after **467 ms** by `event-whisper-2` |
| 41.94 | `event-whisper-2` | whisper tree line, shown 3915 ms of 3988 ms |
| 42.32 | wick taken | `opening-lantern-wick-take` appended behind `opening-lantern-wick-near` in `line_queue` (depth **2**) |
| 45.85 | `opening-lantern-wick-near` | starts 3.53 s **after** the pickup, plays 4552 ms of 4489 ms — the hint is stale |
| 50.40 | `opening-lantern-wick-take` | starts **8.08 s** after the pickup, plays 7062 ms of 5767 ms |

Cues cut short at the Grove: `hour-hint` (467 of 4911 ms). `opening-lantern-grove` was
never heard. Queue depth reached 2.

## 2. What changed (`godot/world/meadow.gd` only)

The design call: a story line that has started playing is never cut by a
hint, quip, chatter line or other non-story cue; a cue that collides with a
story line is dropped, not queued; one pending line at most; a line whose
moment has passed is dropped, not played late.

1. **Travel order** (`_travel` 2844, `_load_island` 2055): `_leaving_line()` is
   read before `_load_island` and recorded inside `_load_island` right after
   `_cancel_narration`, so the leaving line owns the channel first and the
   arriving zone's arrival line is handled behind it instead of being cut in
   the same frame.
2. **Cue / story classification** (new helpers, lines 1428–1478):
   `_is_cue_clip()` = `hour-hint`, `opening-lantern-wick-near`,
   `opening-lantern-grove`, `event-*`, `secret-*`, `honey-*`;
   `_is_story_clip()` = zone lantern light and leave lines (`moss-light-*`,
   `moss-leave-*`, …), `story-*`, `opening-*`, excluding the cue list and
   `opening-spark-hint` (kept out so `opening_smoke` still sees the spark hint
   queued); `_is_zone_intro_clip()` = the zone's own `story.intro[0]`
   (`story-grove-arrive`); `_park_story_line()` fills the single
   `queued_recording` slot and logs a dropped older pending line;
   `_note_speech_drop()` prints `SPEECH388 drop clip=… playing=… why=…`.
3. **`_record`** (1312): in the opening arc a cue that would cut a playing
   story line is dropped.
4. **`_on_island_narrated`** (1480): the zone story intro waits in the one
   pending slot behind a playing story line. The 382 Honey drop and zone
   lantern defer are unchanged. Other narrated lines (a choice payoff such as
   `story-page-mossy`, quest lines, secrets) keep their policy and can still
   cut a playing story line — an intermediate version parked every narrated
   `story-*` clip and broke 2 checks of `island_hours_smoke`; the final rule
   parks only the zone intro.
5. **`_queue_or_record`** (3931): in the opening arc while the voice plays, a
   cue meeting a story line is dropped; a story line meeting a story line (or
   a protected opening clip) waits in the one pending slot; a story line
   meeting any other line (e.g. `opening-lantern-wick-take` over a cue, or a
   cue in `island_hours_smoke`) takes the channel at once.

`opening-lantern-grove` is classified as the Grove storybook look-ahead hint
(13 words, over the 12-word project rule already recorded in 380; text not
changed). `opening-lantern-words` stays a story line: it waits behind
`moss-leave-grove` and there is no guardian story line in Words to replace it.

## 3. After: the measured order, drops and why

New tree (`6926e7a`), `grove-after/grove.log`, seconds from the Play click:

| time (s) | clip / event | result |
| --- | --- | --- |
| 35.02 | arrival in Grove | `moss-leave-meadow` starts; `opening-lantern-grove` dropped at 35.02 (`drop clip=opening-lantern-grove playing=moss-leave-meadow why=cue_cuts_story`) |
| 35.02–37.24 | `moss-leave-meadow` | whole, shown 2213 ms of 2279 ms clip (66 ms frame rounding); caption "Go on. The Grove is listening." |
| 37.24–43.44 | `story-grove-arrive` | whole, shown **6205 ms** of **6169 ms** clip; caption "Letterleaf Grove has lost its letters. Listen, and help the little sounds find their homes." |
| during 37.24–43.44 | `hour-hint`, `secret-arch-6b3d7e21`, `opening-lantern-wick-near`, `event-whisper-2` | each dropped (`drop clip=… playing=story-grove-arrive why=cue_cuts_story`), none started |
| 42.73 | wick taken | `opening-lantern-wick-take` parked (`park clip=opening-lantern-wick-take playing=story-grove-arrive`), queue depth 1 |
| 43.44–? | `opening-lantern-wick-take` | starts **0.71 s** after the pickup, whole, shown 7175 ms of 5767 ms clip (caption stays up after the clip ends) |

What was dropped and why:
- `opening-lantern-grove`: the channel was playing `moss-leave-meadow` and the
  guardian's story line follows ~2 s later. **It cannot be heard whole at the
  natural Grove arrival under the design call**: it is the storybook
  look-ahead hint, the king of the moment is the guardian's
  `story-grove-arrive`, and queuing the hint to play after the story would
  play it late and behind the wick line. What plays instead: `moss-leave-meadow`
  whole, then `story-grove-arrive` whole. The child sees the storybook ahead
  and the wick's gold curl, and the take line names the storybook/wick 0.71 s
  after the pickup. On a later visit where the channel is free, the line can
  still play (the drop applies only when a story line is playing).
- `hour-hint` (hourglass proximity hint): collided with the guardian story
  line; dropped, not queued. Had it started with the channel free it would
  play whole.
- `secret-arch-6b3d7e21` (secret discovery line): a non-story discovery line;
  dropped instead of cutting the guardian story line or queueing behind it.
- `opening-lantern-wick-near`: collided with the guardian story line and was
  stale by the time the child held the wick; dropped, **not played late**.
- `event-whisper-2` (whisper tree chatter): a cue; dropped during the story
  line.
- `opening-lantern-wick-take`: not dropped. It waited in the single pending
  slot behind the guardian story line (0.71 s) and then played whole.
- Maximum queue depth at the Grove: **1** (the parked take line at 42.73 s).
  `line_queue` stayed empty; the leave line, the guardian line and the take
  line all went through the one pending slot.

## 4. Probe `godot/tools/qa/qa_388_grove_speech.gd`

Extends `qa_base.gd`; not in the suite. Fresh isolated save root and settings
root, windowed 1920×1050, Dummy audio, `STARLIGHT_QA_GRABBER=0`, the real title
card and Play click, cinematic not skipped, injected keyboard/mouse only, the
same opening route as `qa_380_flow.gd`/`qa_386_flow.gd` to the Meadow lantern
and Grove arch (the glide step is skipped, which only shifts the absolute
times earlier), then the walk to the Grove storybook wick. The `Speech388Watch`
samples every frame: caption start/end with clip id, clip length, shown ms and
word count; arrival; wick taken; queue depth (`line_queue.size()` plus the
pending `queued_recording` slot) and its maximum; 3 stills.

Old `a3c44d5`: **20 checks / 7 failures / 62 s / exit 1**.
New `6926e7a`: **20 checks / 0 failures / 55 s / exit 0**.

| # | check | old `a3c44d5` | new `6926e7a` |
| --- | --- | --- | --- |
| 1 | opening-lantern-grove heard whole, or dropped in favour of a whole story-grove-arrive | FAIL (never started; story-grove-arrive 568 ms) | PASS (dropped; story-grove-arrive whole) |
| 2 | story-grove-arrive heard whole | FAIL (568 of 6169 ms) | PASS (6205 of 6169 ms) |
| 3 | hour-hint heard whole or dropped, never cut | FAIL (started, 467 of 4911 ms) | PASS (never started, dropped) |
| 4 | opening-lantern-wick-near does not play after the wick is taken | FAIL (started 45.85 s, 3.53 s after pickup 42.32 s) | PASS (never started, dropped) |
| 5 | opening-lantern-wick-take starts within 2.5 s of the pickup | FAIL (8.08 s) | PASS (0.71 s) |
| 6 | opening-lantern-wick-take heard whole | PASS (7062 of 5767 ms) | PASS (7175 of 5767 ms) |
| 7 | no hint or chatter cue cut short at the Grove | FAIL (`hour-hint(467/4911)`) | PASS (none) |
| 8 | at most one pending line at the Grove | FAIL (depth 2 at 42.32 s) | PASS (depth 1 at 42.73 s) |

The other 12 route checks (Play button, cinematic hands control, First Spark,
Q Leafwhisk, rescue, three sunbeams, opening ready, Meadow lantern, Grove
portal, wick taken) pass in both runs.

## 5. Stills read with a child's eye

1920×1050 PNGs in `grove-before/` and `grove-after/`; 1280-wide JPGs in
`view-before/` and `view-after/`; all three after stills and the before
approach still were opened.

- `388-01-grove-arrival` (after, 37.0 s): the child stands at the Grove
  spawn facing the path and the glowing gate ring; one caption card at the
  bottom: "Go on. The Grove is listening." No prompt or hint badge. Same
  caption as the before still.
- `388-02-grove-approach` (after, 41.8 s): the storybook stands ahead with the
  guardian and little tree beside it; the caption reads "Letterleaf Grove has
  lost its letters. Listen, and help the little sounds find their homes."
  (two lines, readable). The before still at the same spot (41.5 s) shows
  "A paper star caught in the arch! Somebody wished on it." — the guardian
  line was gone.
- `388-03-grove-wick-take` (after, 45.4 s): the child at the storybook with
  the gold curl beside them; the caption reads "The star wick! It was hiding
  in the storybook's warm pages. The sky lantern needs it." The before still
  is taken at 52.2 s, 9.8 s after the pickup, with the same caption — the
  take line starts 6.96 s later on the old tree (50.40 s vs 43.44 s).

A child's-eye reading: after the fix the arrival reads in two clean turns —
first the Grove welcomes you, then the guardian explains the Grove — and the
wick line answers while the gold curl is still glowing beside the child. On
the old tree the guardian sentence vanished after half a second and the
paper-star and hourglass lines spoke over it, then the wick line came long
after the pickup.

## 6. Regression probes and smokes (working tree on final code, before commit)

`godot/build/qa/388/regress.log`, all exit 0:

| run | result | notes |
| --- | --- | --- |
| `qa_380_flow.gd` | **12/0**, 52 s | opening_ready 27.95 s, first_new_zone 45.10 s (387's 12/0 run was 52 s, 45.53 s; shift −0.43 s) |
| `qa_382_speech_order.gd` | **20/0**, 58 s | all four 382 fixes hold |
| 383 speech probe (`build/qa/383-audit/tools/qa_383_speech_order.gd`) | **23/0**, 82 s | |
| `qa_386_flow.gd` | **25/0**, 108 s, exit 0 | grove_arrive 40.11 s (387: 39.76 s), wick_taken 47.68 s (387: 47.44 s), grove_lantern_lit 57.51 s (386 after: 56.97 s), dead_max 6.20 s (6.21), puff hint drawn 1544 ms (1530) — within 0.54 s of the earlier runs of the same probe |
| headless `opening_smoke` | 48/0 | |
| headless `narration_lifecycle_smoke` | 15/0 | |
| headless `honey_personality_smoke` | PASS | exit 0 |
| headless `island_hours_smoke` | 288/0 | first intermediate version failed 2 checks (sleepy ending line parked behind `opening-lantern-words`); fixed by parking only the zone intro line |
| headless `adventure_smoke` | 140/0 | |
| headless `narration_smoke` | 6/0 | |
| headless `opening_quiet_smoke` | 6/0 | |

## 7. Full suite on the clean committed tree

`godot/tools/qa/windows/qa.ps1 -Out build/qa/388/suite` on committed
`6926e7a`, run 19:05:48 UTC, `suite/suite-summary.txt`:
`commit=6926e7a408443a330e58a1b26160cba4a793cc61`, `tree=clean`,
**`entries=76`, `pass-lines=3461`, `fail-lines=0`, `exit=0`,
`verdict=SUITE PASSED`**. Inside the suite: `game_feel.log` 43 PASS / 0 FAIL;
`reachability.log` `QA qa_327_reach: 128 check(s), 0 failure(s), 214 s`
(`REACH327 summary: 126/126 taken, 0 failures`). The probe
`qa_388_grove_speech.gd` is not in `run_suite.sh` and adds no suite entry.

## 8. What was not proven

- No child or human playtest and no voice listened to (Dummy audio). The
  probe is the fastest natural route, not a wandering or slow child: a child
  who waits at the Grove spawn before walking gets the same lines with longer
  gaps (guardian line fires later; if it fires after `moss-leave-meadow` ends,
  it plays at once instead of parking — reasoned from code, only the 2.07 s
  trigger case was measured).
- The Words arrival (`opening-lantern-words` behind `moss-leave-grove`) is
  reasoned from code and the existing smokes, not measured in a flow probe.
- Cue drops in zones after the Grove (Words, Falls, Peaks, Cove, Hollow) are
  not measured here; only `island_hours_smoke` exercises the Words hourglass
  and Page Puff lines. The rule is global to `_opening_arc()` (Meadow → Grove →
  Words until `star-lantern-lit`), so the other zones' opening-arc speech was
  not flow-measured in this piece.
- Whether the missing "The Grove storybook is just ahead…" line ever matters
  to a child: the storybook and the gold curl are visible and the take line
  names them; not judged by a child.
- No new performance measurement (no runtime cost expected: string compares
  and prints only; suite runs on the same host). No export, seal, zip, package
  or version bump; no CI or multi-host run.

## 9. Left alone (as the brief asked)

- the `meadow.gd` comment 646 vs 672 ms;
- the stale `found_secret.gd` bind comment;
- `clear_hint()` on wind props;
- hint carry across zone travel;
- the crouch prompt veil gate.

## 10. Commits

- start HEAD: `a3c44d58c3d0d0050d204d48e584c3719a39dc79` (`387: add the
  independent audit of the 386 ten-minute flow pass and correct its record`)
- `6926e7a408443a330e58a1b26160cba4a793cc61` — `388: let Grove story lines
  finish before hints and wick lines` (`godot/world/meadow.gd`,
  `godot/tools/qa/qa_388_grove_speech.gd` + `.uid`)
- record commit (docs only: this document, `HANDOFF.md`, `MISSION_STATE.md`)
