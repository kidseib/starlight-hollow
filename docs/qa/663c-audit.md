# 663c audit — independent read-only re-audit of 663b (`5a57180`)

Repo `StarlightHollow`, branch `godot-development`, HEAD `5a57180`
("663b: the Star Tree ending beat chain always finishes and drains") on top of
`1c54572` (663), which the 663a audit (`b73b062`) judged NO-GO. No game file was
changed, no export was run, and the 11.117 build was not touched. Only this
record is committed. Probes and logs are in temp and are not committed.

## Verdict: NO-GO for 11.118

663b closes both 663a must-fix items. My E2a and E2b pass, the queue strand is
gone, and the required smoke set is green on the final tree (including the
`voice != null` guard). But the hunt found one reachable line-loss during the
ending: the 663 guard drops the story ending's own later shots (`moss-ending`,
`boat-ending-one`, `boat-ending-two`) because they are **not** `story-*` clips,
contrary to the comment at `meadow.gd:1948` and the 663 record caveat. If the
key-turn ending beat overlaps `_run_story_ending`, `moss-ending` and
`boat-ending-one` are dropped with `ending_owns_channel`.

## 1. My probe — E2a and E2b on `5a57180`

Probe: temp `663c_probe.gd`, headless, Dummy audio, real game, no stall.
Result: `QA 663c_probe: 55 check(s), 1 failure(s), 189 s`. The one failure is H4
(`_cut_line_for`, unreachable in normal play — see §2). All E/H checks pass.

| Scenario | Counts | End state |
|---|---|---|
| E1 CUT bolt during ending line | ending=1 invite=1 after=1 bolt=0; idx 0/1/2 | `voice=false queued=[] line=[] cut=[]` |
| **E2a** bolt playing at wake (cut into `cut_line`) | ending=1 invite=1 after=1 **bolt=1**; idx bolt=0, ending=1, invite=2, after=3 | `voice=false queued=[] line=[] cut=[] hold=false owed=false`; a later bolt plays (count 2) |
| **E2b** CUT bolt pre-queued ahead of after | ending=1 invite=1 after=1 **bolt=0**; idx 0/1/2 | `voice=false queued=[] line=[] cut=[]` |
| E3 WAIT story cue during ending | ending=1 invite=1 after=1 story=1; idx story=3 > after=2 | queue empty |
| E5 CUT story cue during ending | ending=1 invite=1 after=1 story=1; idx story=3 > after=2 | queue empty |
| H1 WAIT non-story pre-queued ahead of after | ending=1 invite=1 after=1 bolt=1; idx bolt=3 > after=2 | queue empty (kept, moved behind beat) |
| H2 pre-queued story + story during ending | ending=1 invite=1 after=1; story=1, story2=1 | both heard once, but **order swapped**: `story-festival-thanks` idx 3, `story-festival` idx 4 |
| H3 after line pre-queued in `line_queue` while invite parks | ending=1 invite=1 after=1; idx 0/1/2 | queue empty; invite still plays before after |
| H4 `_cut_line_for(bolt)` during ending line | ending=1 invite=0 after=0 | **stranded**: `voice=false queued=[chapter94-invite] line=[honey-…] cut=[]` |
| H5 `_cancel_narration` during ending line | ending=1, rest cleared | quiet, queues empty (no strand) |

Hunt answers:
- **E2a and E2b pass.** E2a: the cut bolt is heard once before the ending and
  not replayed; the chain finishes and the queue is empty. E2b: the queued CUT
  line is dropped and the chain finishes empty.
- **Beat clip before the invite:** no. `_finish_recording` handles
  `queued_recording` (invite) before the `line_queue` drain; H3 pre-queued the
  after line in `line_queue` and the order was still ending, invite, after.
- **Queue draining twice:** not seen. Every probe scenario played each beat clip
  once and each story/WAIT cue once (E1–E5, H1–H3).
- **After before invite:** no (E1–E5, H1–H3 all idx ending < invite < after).
- **Non-beat line surviving into the ending card:** none in the probe. E3/E5/H1
  hear their queued cue once after the after line and the queue is empty; the
  golden-path windowed `qa_643_ending` has no `ending_owns_channel` drop and
  reaches card and title clean.
- **Strand if the channel is freed by another path:** `_cancel_narration` clears
  the queues (H5: no strand). H4 (`_cut_line_for`) leaves the invite and after
  line stranded because it stops the voice with `suppress_finish` and the
  `_record` guard drops the bolt instead of resuming the beat chain. This path
  is **not reachable in normal play**: `_cut_line_for` has one game caller,
  `starlight_lantern.gd:780` ("opening-lantern-lit", Words opening payoff), and
  travelling to or from Words calls `_cancel_narration`. It is a code-read
  edge, not a must-fix today.

## 2. Must-fix list

### Must-fix 1 — the guard drops the story ending's later shots when the wake beat overlaps the story ending

- Files/lines: `godot/world/meadow.gd:1526-1532` (`_record` guard),
  `:2052-2064` (`_is_story_clip`), comment `:1947-1950`,
  `_run_story_ending` `:5481-5531` (moss at `:5511`, boats at `:5515`, `:5519`).
- What is wrong: `moss-ending`, `boat-ending-one` and `boat-ending-two` match
  none of the story rules (`story-*`, `opening-*`, zone lantern light/leave).
  Measured on `5a57180`: `_is_story_clip("moss-ending") = false`,
  `_is_story_clip("boat-ending-one") = false`, `_is_story_clip("boat-ending-two")
  = false` (also `event-key-turn = false`). While `_ending_speech_holds()` is
  true, `_record` drops them with `ending_owns_channel`.
- Overlap probe (temp `663c_overlap_probe.gd`, headless, Dummy): call
  `_wake_star_tree()` and `_begin_story_ending("probe663c")` on the same frame
  (island meadow), watch 30 s. Result: `QA probe: 2 failure(s)` (moss and boat1);
  `counts ending=1 invite=1 after=1 moss=0 boat1=0 boat2=1`.
  Drops logged:
  - `SPEECH388 drop clip=moss-ending playing=chapter94-invite why=ending_owns_channel`
  - `SPEECH388 drop clip=boat-ending-one playing=honey-it-s-warm-… why=ending_owns_channel`
  `boat-ending-two` plays late after the beat and the card opens right after it
  (`t=19.44`).
- Reachability (code read): `_begin_story_ending` sets `story_ending_active`
  and gates `star_finale.approach` (`meadow.gd:2511-2520`) and caption holds,
  but it does not disable an already-offered key (`stage == 3`). On the ending's
  travel to Meadow, `star_finale.set_active(true)` (`meadow.gd:2795-2796`) calls
  `_refresh_target` (`star_finale.gd:94-100`), which sets the key target to
  collision layer 2 when `stage == 3`; the prompt (`meadow.gd:4118-4119`,
  `:4193-4194`) and `turn()` (`star_finale.gd:184-200`) are not gated by
  `story_ending_active`. A child who heard Honey's key confession, left the key
  unturned, finished the story (last lantern) and zaps the key during the
  ending's shots triggers the wake beat during `_run_story_ending`.
- Fix direction: make the later ending-shot clips protected like story lines
  (queue them behind the beat instead of dropping them), and/or block the key
  during `story_ending_active` so the wake beat and `_run_story_ending` cannot
  overlap; make sure the wait/card cannot open over lines queued behind the beat.

### Must-fix 2 — `_drain_ending_beat_queue` swaps the order of two story cues

- File/lines: `godot/world/meadow.gd:1740-1759` (pop + append of a kept front
  line).
- What is wrong: with a story line already queued before the after line and a
  second story cue recorded during the beat, the queue is
  `[story1, after, story2]`. The drain moves `story1` behind the beat and records
  `after`, leaving `[story2, story1]`, so `story2` plays first. Measured in H2:
  both play once, `story-festival-thanks` idx 3 and `story-festival` idx 4.
- Severity: low (no line lost, order inverted only when a non-beat story line
  is already queued before the beat starts). Fix: rotate in a way that keeps the
  relative order of kept lines, e.g. collect the kept lines and append them in
  their original order before/after recording the beat clip.

## 3. Question 2 — does the drain drop rule lose a line on the normal path?

No on the normal path without the ending beat: when `_ending_speech_holds()` is
false, `_drain_ending_beat_queue()` simply records the front line as before
(no drop, no change). With the ending beat active, the drain keeps story and
WAIT/FORCE lines and drops only non-story CUT lines ahead of a beat clip (E2b,
intended by Probe E). No normal-path line was lost in E1–E5, H1, H3, or the
golden-path `qa_643_ending`. The loss found in Must-fix 1 is in the `_record`
guard drop (663), not in `_drain_ending_beat_queue()`.

## 4. Smoke on the final tree (`5a57180`, with the `voice != null` guard)

All runs headless/Dummy unless noted; logs are in temp.

| Check | Result |
|---|---|
| 659 hold rule probe (`docs/qa/659/scripts/probe_hold_659.gd`) | exit 0, `HOLD659 done fails=0`, 24 PASS / 0 FAIL, stderr 399 B (only exit leak lines; no SCRIPT ERROR) |
| `qa_third_person` headless | 54 check(s), 0 failure(s), 30 s |
| boots headless | `BUILD170_EXPORT ok=true checks=37 failures=0` |
| boots windowed | `BUILD170_EXPORT ok=true checks=38 failures=0` |
| `finale_smoke` headless | 63 check(s), 0 failure(s) |
| 661 ending stall probe headless | 23 check(s), 0 failure(s), 78 s |
| `qa_643_ending` windowed | 69 check(s), 0 failure(s), 76 s; marks `start 0.01 → tree 4.90 → star 6.42 → moss_line 7.23 → boat_one 10.24 → boat_two 14.23 → card 17.90 → title 24.11`, `plays=1`; no `ending_owns_channel` drop |

## 5. 662 confirmation on this tree

`git diff 7731dcd..5a57180 -- godot/` touches `meadow.gd` only, and the 662
functions (`_arrival_caption_owed`, `_story_intro`, caption hold) are unchanged.
My Words arrival probe (temp `663c_words_probe.gd`,
`STARLIGHT_QA_ARRIVAL_STALL_MS=4000`, headless Dummy) on `5a57180`:

- **ready** (3 sunbeams, opening arc): after travel `ct=5.68`, `hold=true`,
  `queue=[chapter93-story-guide]`; guide starts at `t=11.41`, `ct=5.37`, once;
  both captions shown; exit 0.
- **residual** (`opening_ready=false`): hold arms; guide stays in `line_queue`,
  not lost; exit 0.
- **off** (captions off): no hold; guide starts at `t=6.26`, once; exit 0.

## 6. What stays unproven

- Must-fix 1 overlap was driven by calling `_wake_star_tree()` and
  `_begin_story_ending()` directly in the same frame, headless, not by a real
  zap during a windowed ending; reachability by a real key zap is from code read.
- All strand and overlap probes ran headless with Dummy audio. No windowed or
  real-audio run drove the E2a/E2b/strand shapes; windowed real-audio coverage is
  the golden-path `qa_643_ending` only.
- H4 (`_cut_line_for` strand) and H2 (story order swap) were not driven in real
  play; H4's only game caller is the Words opening lantern.
- `qa_opening_loop` was not run (host-load sensitive; not a 663 gate).
- No export was run.
