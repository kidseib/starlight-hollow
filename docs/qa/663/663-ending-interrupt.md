# 663 — a line that interrupts the Star Tree ending must not eat the ending's line or restart it

Branch `godot-development`, base `7731dcd` (662). Dev project, no export. The 659 hold
rule and the 662 intro wait are unchanged (`_hold_clip_allowed()` scope untouched).

## What was wrong (root cause, from the code)

`_wake_star_tree()` records `catalog.lines.ending` (`line-e236523d`), parks
`catalog.finale.lines.invite` (`chapter94-invite`) in `queued_recording` and lets
`star_finale.after()` queue Honey's after line (`honey-it-s-warm-…-25c5358a5bae`) in
`line_queue`. `_begin_ending()` records `story-tree-finale` and parks `thanks`
(`line-08178097`).

The story guards (`story_playing`, `_parked_story_waits()`, the `_speak` guard) all
key on `_is_story_clip()`. Of the ending beat only `story-tree-finale` and
`moss-ending` are `story-*` clips. `line-e236523d`, `chapter94-invite`,
`line-08178097` and Honey's after line are not story clips, so a CUT non-story line
(e.g. `call-site-73fe2768`) passed every guard, reached `_speak`, cleared
`queued_recording` (dropping the invite / thanks) and `_capture_cut` stored the
ending line as `cut_line`, which `_finish_recording` replayed after the interrupting
line: ending twice, invite 0 times. A direct `_speak` caller (station lesson path) or
a Honey chirp (`_speak(null, caption)`) did the same, because the pending clear sits
before the null-clip branch. The 661 probe never saw it: it only injects the zap
after the hold has parked the line.

## Fix (`godot/world/meadow.gd` only)

- `_ending_follow_ids()` / `_is_ending_follow_clip()`: the beat's non-story clips —
  `catalog.lines.ending[0]`, `catalog.lines.get("finale")[0]`,
  `catalog.finale.lines.invite[0]`, `catalog.lines.thanks[0]`, and Honey's
  `key_after` clip id (`HoneyLines.new().clip_id(script("key_after")[0][0])`),
  cached once.
- `_ending_speech_holds()`: true while one of those clips is the voice stream, is in
  `queued_recording`, or is in `line_queue`.
- `_record()` (right after `parsed == null`): while the beat holds, a line that is
  not one of those clips never reaches `_speak`: a WAIT/FORCE line waits in
  `line_queue` behind the beat, a CUT line is dropped with
  `_note_speech_drop(id, "ending_owns_channel")`.
- `_speak()` (top, before the pending clear): the backstop for direct `_speak`
  callers and null-clip chirps: while the beat holds and the incoming clip is not a
  beat clip, drop with `ending_owns_channel` (chirps log `clip=chirp`) and return
  before `queued_recording = []`.

Result: ending line once, invite once after it, Honey's after line once after the
invite; `story-tree-finale` once then thanks once; no cut stored, no replay.

## Probe E — before / after

Driver: `docs/qa/663/scripts/probe_663_ending_interrupt.gd` (real game, headless,
Dummy audio, no stall, real `call-site-73fe2768` line; E1 = Max's Probe E,
E2 = `_begin_ending`, E3 = cut during invite, E4 = cut during Honey's after line,
E5 = direct `_speak(clip, caption)`, E6 = `_speak(null, caption)` chirp).
Probe fixes made after the first before-run (not code under test): the first
before-run did not reset `star_finale.after_spoken` between scenarios (after()
is one-shot, so E4–E6 had no after line in that run; E1, E3, E5 were valid) and
did not set `lantern-meadow` for the T scenarios.

Before (`docs/qa/663/logs/before-probeE.log`, before any 663 code change):

```
PROBE663 E1_playing       ... voice=true clip=line-e236523d queued=[chapter94-invite] line=["honey-it-s-warm-it-was-always-warm-i-j-25c5358a5bae"] cut=[]
PROBE663 E1_zap           ... voice=true clip=call-site-73fe2768 queued=[] line=["honey-it-s-warm-it-was-always-warm-i-j-25c5358a5bae"] cut=[line-e236523d]
PROBE663 E1 counts first=2 follow=0 after=1 bolt=1 idx first=0 follow=-1 after=3 bolt=1
PROBE663 E1 played=["line-e236523d.ogg", "call-site-73fe2768.ogg", "line-e236523d.ogg", "honey-it-s-warm-it-was-always-warm-i-j-25c5358a5bae.ogg"]
PROBE663 E3 counts first=1 follow=2 after=0 bolt=1 idx first=0 follow=1 after=-1 bolt=2
PROBE663 E3 played=["line-e236523d.ogg", "chapter94-invite.ogg", "call-site-73fe2768.ogg", "chapter94-invite.ogg"]
PROBE663 E5 counts first=2 follow=0 after=0 bolt=1
PROBE663 E5 played=["line-e236523d.ogg", "call-site-73fe2768.ogg", "line-e236523d.ogg"]
PROBE663 E6 played=["line-e236523d.ogg", "chirp"]   (queued=[] right after the chirp: invite cleared)
QA probe_663_ending_interrupt: 29 check(s), 17 failure(s), 118 s
```

E1 reproduces Max's Probe E exactly: `queued=[]`, ending played 2 times, invite 0.
E3 (before) shows the invite cut and replayed (invite 2, after 0 in that run).
E5 (before) shows the same hole through a direct `_speak`.

After (`docs/qa/663/logs/after1-probeE.log` and `after2-probeE.log`, same probe,
only `godot/world/meadow.gd` changed; `after3-probeE.log` is the same run after the
probe's travel metric was corrected — see the travel section):

```
SPEECH388 drop clip=call-site-73fe2768 playing=line-e236523d why=ending_owns_channel
PROBE663 E1 counts first=1 follow=1 after=1 bolt=0 idx first=0 follow=1 after=2 bolt=-1
PROBE663 E1 played=["line-e236523d.ogg", "chapter94-invite.ogg", "honey-it-s-warm-it-was-always-warm-i-j-25c5358a5bae.ogg"]
PROBE663 E2 counts first=1 follow=1 after=0 bolt=0 idx first=0 follow=1
PROBE663 E2 played=["story-tree-finale.ogg", "line-08178097.ogg"]
PROBE663 E3 counts first=1 follow=1 after=1 bolt=0 idx first=0 follow=1 after=2
PROBE663 E4 counts ending=1 invite=1 after=1 bolt=0
PROBE663 E5 counts first=1 follow=1 after=1 bolt=0 idx first=0 follow=1 after=2
PROBE663 E6 counts first=1 follow=1 after=1 bolt=0 idx first=0 follow=1 after=2
```

Drops logged: `call-site-73fe2768` ×5 (E1–E5, `why=ending_owns_channel`) and
`chirp` ×1 (E6). E2 was already safe before the fix because `story-tree-finale`
is a `story-*` clip; it is in the probe to show the guard keeps it that way.

## The travel cancel (`_travel("meadow", true)` → `_cancel_narration`)

Real. `_run_story_ending` waits at most 4.5 s for the voice, then travels from a
non-meadow zone. `_cancel_narration` stops the voice and clears `queued_recording`,
`line_queue` and `cut_line`. `_story_ending_wait_voice` watches one clip: when the
last lantern's line ends, the wait can pass to the travel while the line that
`_finish_recording` popped behind it (`call-site-73fe2768` queued in `line_queue`
while `moss-light-hollow` played) has just started.

Before, windowed, real audio (`docs/qa/663/logs/before-travel-windowed.log`,
`docs/qa/663/scripts/probe_663_travel.gd`; 7 lantern flags, child in Hollow, quiet
channel, real `zone_lantern._pay()`, a real line recorded right after):

```
PROBE663_TRAVEL T2 paid voice=true clip=moss-light-hollow playing_len=3.61 queued=[] line=[] ending=true
PROBE663_TRAVEL T2 queued_behind voice=true clip=moss-light-hollow queued=[] line=["call-site-73fe2768"]
PROBE663_TRAVEL T2 TRAVEL at=3.62 before(voice=true clip=call-site-73fe2768 pos=0.00 len=3.77) after(voice=false clip=call-site-73fe2768 queued=[] line=[])
END643 mark=tree at=3.65 shot=3.65 plays=1 zone=meadow ...
PROBE663_TRAVEL T2 CUT: the travel cancel cut call-site-73fe2768 at 3.62 s (position 0.00 s of 3.77 s)
QA probe_663_travel: 3 check(s), 1 failure(s), 85 s
```

Before, headless (`docs/qa/663/logs/after1-probeE.log` T2, Dummy): the travel
landed at 3.58 s with `line=[]` and the queued line was never played at all.

Fix (`godot/world/meadow.gd`): `_story_ending_wait_channel(max_seconds)` waits until
`voice.playing` is false, `queued_recording`, `line_queue` and `cut_line` are all
empty (or the cap ends). `_run_story_ending` calls it with 7.0 s inside the
non-meadow branch, after the unchanged 4.5 s `_story_ending_wait_voice(4.5)`, before
`_raise_travel_veil()` / `_travel("meadow", true)`. Total worst-case wait 11.5 s;
if the cap ends with the channel still busy the travel cancels as before (bounded).

After (`docs/qa/663/logs/after-travel-windowed.log`, windowed, real audio):

```
PROBE663_TRAVEL T2 queued_behind voice=true clip=moss-light-hollow queued=[] line=["call-site-73fe2768"]
PROBE663_TRAVEL T2 TRAVEL at=7.42 before(voice=false clip=call-site-73fe2768 pos=0.00 len=3.77) after(voice=false clip=call-site-73fe2768 queued=[] line=[])
END643 mark=tree at=7.46 shot=7.45 plays=1 zone=meadow ...
PROBE663_TRAVEL T2 played=["moss-light-hollow.ogg", "call-site-73fe2768.ogg"]
QA probe_663_travel: 3 check(s), 0 failure(s), 89 s
```

After, headless (`docs/qa/663/logs/after-travel-headless.log`): T2 travels at
7.38 s with `call-site-73fe2768` at 3.72 of 3.77 s — the clip played to its finish
edge (Dummy audio ends during a frame hitch, the wait sees `voice.playing` false the
next frame); the 50 ms tail is the only part stopped. With the finish-edge rule
("cut" = more than 150 ms unheard) T1 and T2 pass in `after3-probeE.log`; before
that rule the combined probe's T1 check flagged the same 85 ms finish edge of
`moss-light-hollow` (3.53 of 3.615 s) in the headless Dummy run twice
(`after1`, `after2`), which is measurement, not a cut line.

## Smoke counts (this tree, `docs/qa/663/logs/smoke-console.txt`)

| Check | Result |
|---|---|
| `qa_third_person` headless | 54 check(s), 0 failure(s), 30 s |
| `qa_third_person` windowed | 56 check(s), 0 failure(s), 48 s |
| boots headless | `BUILD170_EXPORT ok=true checks=37 failures=0` |
| boots windowed | `BUILD170_EXPORT ok=true checks=38 failures=0` |
| `qa_492_hit_miss_guard` headless | 36 check(s), 0 failure(s) (stderr 250 B leak warnings) |
| 659 hold rule probe | 24 PASS / 0 FAIL, `HOLD659 done fails=0` (stderr 399 B leak lines) |
| 661 ending stall probe | 23 check(s), 0 failure(s), 77 s |
| `finale_smoke` | 63 check(s), 0 failure(s) |
| `qa_643_ending` windowed | 69 check(s), 0 failure(s), 77 s |
| Probe 663 (E1–E6 + T) headless | after1: E1–E6 PASS, 29 checks / 1 failure (T1 finish-edge, see above); after2: same E1–E6 PASS, 1 failure (T1 finish-edge); after3 (finish-edge rule): 29 check(s), 0 failure(s), 166 s |

No check failed for host load in this run. `qa_opening_loop` (not a 663 gate) is the
known host-load-sensitive check and was not run.

## 663b — Max's 663a audit: the ending beat can strand (fixed forward)

Max's audit `docs/qa/663a-audit.md` (`b73b062`) measured two new strands from the
663 guard and one inconsistent rule. All are fixed forward in the same
`godot/world/meadow.gd`; nothing was reverted (`7731dcd` base and 662 stay).

### What was wrong (663b, from the code and Max's §2)

1. **E2a — a clip or chirp playing when the ending line starts.** The ending
   line cut it into `cut_line`. When the ending line ended, `_finish_recording`
   called `_record(cut_line)`, the 663 guard dropped it and returned, and
   `_finish_recording` returned too: `queued_recording` kept `chapter94-invite`,
   Honey's after line stayed in `line_queue`, the state stayed
   `voice=false queued=[chapter94-invite] line=[honey-…]`, and every later
   non-beat line was dropped.
2. **E2b — a line already queued ahead of Honey's after line.** When the invite
   ended, `_finish_recording` popped the front line (`call-site-73fe2768`), the
   guard dropped it while `after` was still in `line_queue` (so
   `_ending_speech_holds()` was still true), and `after` was never popped.
3. **CUT story cue during the beat** (`meadow.gd` `_record` guard): a story line
   with the default CUT policy was dropped with `ending_owns_channel` instead of
   queued behind the beat.

### Fix (`godot/world/meadow.gd`, +54/-10 lines)

- `_record` guard: a story line (`_is_story_clip(parsed.clip)`) now waits in
  `line_queue` behind the beat like a WAIT/FORCE line; only a non-story CUT line
  is dropped with `ending_owns_channel`.
- `_finish_recording`: when the cut line of a finished clip is not replayed
  because the beat holds the channel, it is logged and the function falls
  through to the beat chain and the queue drain (no early return). The same
  rule applies to a non-beat parked line in `queued_recording`.
- `_drain_ending_beat_queue()`: while the beat holds the channel, a beat clip
  waiting in `line_queue` is promoted: a non-beat line ahead of it is dropped
  (CUT non-story) or moved behind the beat (WAIT/FORCE or a story line), so
  Honey's after line is never stranded and a story cue queued during the beat
  still plays once behind it. Once the beat has finished the hold is false and
  the queue drains normally.

### Probe 663b — before / after

Driver: `docs/qa/663/scripts/probe_663b_strand.gd` (real game, headless, Dummy
audio, no stall). Scenarios: E1 = Max's Probe E; E2a = a real clip
(`call-site-73fe2768`) plays when `_wake_star_tree()` starts the ending line;
E2b = `call-site-73fe2768` is already in `line_queue` ahead of Honey's after
line; E3 = WAIT story cue (`story-festival`) recorded during the ending line;
E4 = cut line while Honey's after line plays; E5 = CUT-policy story cue
(`story-festival`, no third slot) during the ending line; E6 = cut line during
`chapter94-invite`; E7 = Honey chirp (`_speak(null, caption)`) during the ending
line. Each scenario checks ending/invite/after each once, in that order, the
interrupting line count, and that the end state has `voice=false queued=[]
line=[] cut=[]`.

Before (`docs/qa/663/logs/before-strand.log`, `1c54572` + `b73b062`, probe v1:
53 checks, 10 failures, 164 s):

```
E1  ending=1 invite=1 after=1 bolt=0 idx 0/1/2   end queued=[] line=[]
E2a ending=1 invite=0 after=0 bolt=1 idx ending=1 invite=-1 after=-1
    end voice=false clip=line-e236523d queued=[chapter94-invite] line=["honey-…"]
E2b ending=1 invite=1 after=0 bolt=0 idx ending=0 invite=1 after=-1
    end voice=false clip=chapter94-invite queued=[] line=["honey-…"]
E3  ending=1 invite=1 after=1 bolt=0; story-festival=1 idx=3 after_idx=2
E4  ending=1 invite=1 after=1 bolt=0 idx 0/1/2
E5  SPEECH388 drop clip=story-festival playing=line-e236523d why=ending_owns_channel
    ending=1 invite=1 after=1; story-festival=0
E6  ending=1 invite=1 after=1 bolt=0
E7  ending=1 invite=1 after=1 bolt=0; SPEECH388 drop clip=chirp why=ending_owns_channel
QA probe_663b_strand: 53 check(s), 10 failure(s)
```

E2a and E2b match Max's audit exactly; E5 shows the CUT story cue dropped.
(Probe v1 was run before the probe's E2a expectation was corrected: E2a puts a
real clip on the channel before the wake, so it is heard once and cut by the
ending line, and the probe now expects `bolt=1` before the ending, not replayed.)

After (`docs/qa/663/logs/after1-strand.log`, `after2-strand.log`, and
`after3-strand.log` on the final tree after the null guard; probe v2; each run
158–161 s, stderr 0, 54 checks / 0 failures):

```
E1  ending=1 invite=1 after=1 bolt=0 idx 0/1/2   end voice=false queued=[] line=[] cut=[]
E2a ending=1 invite=1 after=1 bolt=1 idx ending=1 invite=2 after=3 (bolt idx 0, cut, no replay)
    end voice=false queued=[] line=[] cut=[]
E2b ending=1 invite=1 after=1 bolt=0 idx 0/1/2   end voice=false queued=[] line=[] cut=[]
E3  ending=1 invite=1 after=1 bolt=0; story-festival=1 idx=3 after_idx=2  end queued=[] line=[]
E4  ending=1 invite=1 after=1 bolt=0 idx 0/1/2   end voice=false queued=[] line=[] cut=[]
E5  ending=1 invite=1 after=1 bolt=0; story-festival=1 idx=3 after_idx=2  end queued=[] line=[]
E6  ending=1 invite=1 after=1 bolt=0 idx 0/1/2   end voice=false queued=[] line=[] cut=[]
E7  ending=1 invite=1 after=1 bolt=0 idx 0/1/2   end voice=false queued=[] line=[] cut=[]
QA probe_663b_strand: 54 check(s), 0 failure(s)   (after1, after2, after3)
```

Drops logged after: `call-site-73fe2768` in E1, E2a (the cut replay only), E2b
(the queued front line), E4, E6 (`why=ending_owns_channel`), and `chirp` in E7.
E3 and E5 queue `story-festival` behind the beat and play it once after Honey's
after line.

### Smoke counts (this tree, 663b — `docs/qa/663/logs/smoke-console.txt`)

| Check | Result |
|---|---|
| 659 hold rule probe | `HOLD659 done fails=0`, 24 PASS / 0 FAIL, exit 0 (see null-guard note below) |
| `qa_third_person` headless | 54 check(s), 0 failure(s), 30 s |
| `qa_third_person` windowed | 56 check(s), 0 failure(s), 43 s |
| boots headless | `BUILD170_EXPORT ok=true checks=37 failures=0` |
| boots windowed | `BUILD170_EXPORT ok=true checks=38 failures=0` |
| `qa_492_hit_miss_guard` headless | 36 check(s), 0 failure(s) |
| 661 ending stall probe headless | 23 check(s), 0 failure(s), 77 s |
| `finale_smoke` | 63 check(s), 0 failure(s) |
| `qa_643_ending` windowed | 69 check(s), 0 failure(s), 80 s |
| Probe 663b headless | after1/after2/after3: 54 check(s), 0 failure(s) each, 157–161 s, stderr 0 |

Null-guard note: the 659 rule probe builds a bare `Meadow` with `voice == null`.
The first smoke run on the 663b tree had `SCRIPT ERROR: Invalid access to
property or key 'playing' on a base object of type 'Nil'` at `_ending_speech_holds`
(`meadow.gd:1974`) in that probe's stderr (the probe still read
`HOLD659 done fails=0`, exit 0). `_ending_speech_holds()` now checks `voice != null`;
the 659 probe was re-run clean, and one more strand run (`after3-strand.log`) ran on
the final tree with the same result. The other smoke checks ran on the tree just
before that one-line null guard (it changes nothing when `voice != null`).

## Not proven / caveats (663b)

- All 663b probe runs used headless Dummy audio; no windowed 663b run and no real
audio was driven for the new strand shapes. The windowed `qa_643_ending` run (69/0)
covers the normal golden-path ending only.
- E2a puts a real `call-site-73fe2768` clip on the channel before the wake, so it
is heard once and cut by the ending line; the check is that it is not replayed
after the beat (`bolt=1`, index before the ending). E1/E2b/E3/E4/E5/E6/E7 have
`bolt=0` where applicable.
- In `_drain_ending_beat_queue`, a non-beat WAIT/FORCE or story line that was
queued ahead of Honey's after line is moved behind the beat, not dropped; a
CUT non-story line ahead of it is dropped (`ending_owns_channel`). Only E2b's
CUT line ahead of the after line was driven; the WAIT/story-ahead move was read
from code.
- The 7.0 s travel-wait cap and the guard scope (the five beat clips only) are
unchanged from 663.
- `qa_opening_loop` was not run; no export was run (dev project).

## Not proven / caveats

- The ending beat guard is scoped to the five beat clips. It does not claim a
  non-story line never cuts in between the ending's later shots (`moss-ending`,
  `boat-ending-*` are `story-*` and already protected; the gaps between them are
  not guarded, as before).
- The travel wait has a 7.0 s extra cap: a channel busier than that at a non-meadow
  ending start would still be cancelled by the travel.
- Headless Dummy timing has a finish-edge race (clip stopped within ~50–85 ms of
  its end); the windowed real-audio run is the clean proof (pos 0.00 of 3.77 before,
  clip played whole after).
- The 661/662 probes and smokes were run headless/windowed as listed; the 662
  arrival stall hooks are untouched.
