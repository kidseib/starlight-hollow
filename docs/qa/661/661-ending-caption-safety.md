# 661 — the caption hold never parks an ending or Storysong line

Date: 2026-12-29 (UTC). Tree: `godot-development`, started at `29adb36`; the
commit sits on `944a183` (High's 660 plinth ring commit, which landed while this
piece was in progress). No export was made; the 11.117 build and `docs/qa/660/`
were not touched. The runs below executed with High's 660 change in the working
tree; it is **not** part of this commit.

Outcome in one line: the risk I raised in `docs/qa/659a-audit.md` was real: a
stalled ending line armed the hold, parked `chapter94-invite` (or `thanks`), and
the next line a child caused cleared the parked slot, so the last line never
played. The hold now applies only to a zone arrival caption; ending lines and
all other lines pop the queue at once as before 659. Opening behaviour is
unchanged (`opening-lantern-words` still holds to its tail and then plays the
Words guide).

## 1. The risk was real

### Exact path (HEAD `29adb36`, before this piece)

1. `_wake_star_tree()` (`meadow.gd`) calls `_record(catalog.lines.ending)`
   (clip `line-e236523d`) and then sets `queued_recording =
   catalog.finale.lines.invite` (`chapter94-invite`). `star_finale.after()` →
   `_speak_after()` emits Honey's after line as `SpeechPolicy.waiting`, so it
   goes into `line_queue` behind the ending line.
2. The ending clip ends during a stalled frame: `voice.finished` →
   `_finish_recording()` → 659's `caption_hold_needed()`: card visible,
   `caption_time > 0.50` (the engine caps the delta at ~0.136 s after a stall,
   so the caption timer is still near 5 s), `queued_recording` non-empty →
   `caption_hold_pending = true`. `invite` stays in `queued_recording`.
3. The next non-forced line (a child's zap, a prompt, a quip) goes through
   `_speak()`, which runs `queued_recording = []` for every line that is not a
   forced line (`meadow.gd:1427-1428`). `capture_cut` does not save a line that
   was never on the channel, so `invite` is gone. Nothing re-queues it:
   `star_finale.after_spoken` is already true and `_wake_star_tree()` runs once.
   A travel during the hold clears it the same way through `_cancel_narration()`.
4. `_begin_ending()` (`meadow.gd:4957`) has the same shape with
   `queued_recording = catalog.lines.thanks` (`line-08178097`).

The same thing could delay the line even when nothing interrupted it: the hold
waits for the caption's 0.35 s tail (about 5 s in the stalled case) before
`invite` starts.

### Proof: `logs/probe-before.log`

`docs/qa/661/scripts/probe_661_ending_stall.gd` (headless, real game, Dummy
audio) wakes the Star Tree, blocks the main thread for 5000 ms during the
ending line, then does what a child's zap does — records a real short line
(`call-site-73fe2768`) — because the hold had parked the ending's queued line:

```
PROBE661 A_wake      hold=false owed=false card=true ct=5.27 voice=true clip=line-e236523d queued=[chapter94-invite] line=["honey-it-s-warm-it-was-always-warm-i-j-25c5358a5bae"]
PROBE661 A_stalled ms=5000
PROBE661 A_stall_f1  hold=true owed=false card=true ct=5.25 voice=false clip=line-e236523d queued=[chapter94-invite] line=["honey-it-s-warm-it-was-always-warm-i-j-25c5358a5bae"]
PROBE661 A parked_by_hold=true (hold=true owed=false queued=[chapter94-invite] ...)
PROBE661 A child_zap=call-site-73fe2768 (the parked line is exposed)
PROBE661 A_zap       hold=false owed=false card=true ct=4.12 voice=true clip=call-site-73fe2768 queued=[] line=["honey-it-s-warm-it-was-always-warm-i-j-25c5358a5bae"]
PROBE661 A played=["line-e236523d.ogg", "call-site-73fe2768.ogg", "honey-it-s-warm-it-was-always-warm-i-j-25c5358a5bae.ogg"]
```

`chapter94-invite` is not in the played list. B (`_begin_ending`) shows the same
with `thanks`:

```
PROBE661 B parked_by_hold=true (hold=true owed=false queued=[line-08178097] line=[])
PROBE661 B played=["story-tree-finale.ogg", "call-site-73fe2768.ogg"]
```

That run read 18 checks / 8 failures, all in A and B (invite/thanks missing,
order, captions, and the held-queue check). C (the seven-lantern story ending)
already passed on the unfixed tree: its lines are recorded directly with waits,
nothing waits behind them, and no hold armed.

## 2. The fix (`godot/world/meadow.gd` only)

- New `_hold_clip_allowed()`: the line that just ended may keep the card for its
  display time only if it is a zone arrival caption: an `opening-*` line, a zone
  lantern owner line (`_is_zone_lantern_clip`), or the zone's story intro
  (`_is_zone_intro_clip`). The ending clips (`line-e236523d`, `story-tree-finale`,
  `chapter94-invite`, `line-08178097`, `moss-ending`, `boat-ending-*`) and every
  Storysong scene line (oddities, keepsake, character beat, fun pass, quest,
  quips) do not match, so they never arm the hold. With no voice stream (the
  659 rule probe) the clip is unknown and the rule is allowed.
- `caption_hold_needed()` returns false when `story_ending_active` or
  `not _hold_clip_allowed()`.
- `_caption_hold_process()`: an armed hold now also releases (with
  `_finish_recording(true)`, no same-call re-arm) when the story ending starts,
  captions are turned off, or the ended clip is no longer allowed. The owed
  branch releases after resume when the hold cannot re-arm; before, a resumed
  hold that could not re-arm stayed owed and left the queue waiting.
- `_finish_chirp()` calls `_finish_recording(true)`: a chirp's caption is never
  held, and its voice stream may still be an earlier arrival clip.
- Opening unchanged: the Words arrival clip is `opening-lantern-words`, which
  starts with `opening-`, so the hold arms and releases by the same 659 rule.
  The 659 hold probe still reads 24 checks / 0 failures.

What the ending does now: at the end of the ending line `_finish_recording()`
pops `queued_recording` (invite / thanks) at once and plays it; Honey's after
line follows from `line_queue`. That is the pre-659 order, with no parked line
to clear.

## 3. Proof

### Ending stall probe after the fix (`logs/probe-after.log`)

Same probe, 5000 ms stall in the same places: **23 checks / 0 failures**, exit 0,
empty stderr.

| part | what the probe does | state and result |
|---|---|---|
| A | `_wake_star_tree`, stall during `line-e236523d` | `A_stall_f2 hold=false owed=false card=true ct=6.22 voice=true clip=chapter94-invite queued=[]`; `parked_by_hold=false`; played `line-e236523d`, `chapter94-invite`, Honey after line, each once, in that order; captions ending → invite → after line |
| B | `_begin_ending`, stall during `story-tree-finale` | `B_stall_f2 hold=false owed=false ct=4.09 voice=true clip=line-08178097`; `parked_by_hold=false`; played `story-tree-finale`, `line-08178097`, each once, in that order |
| C | `_begin_story_ending`, stall during `moss-ending` | `saw_hold=false`; played `moss-ending`, `boat-ending-one`, `boat-ending-two`, each once, in that order; closing card and title shown |
| D | pause (`_pause`) during the ending line, resume (`_enter`) | `D_paused hold=false owed=false card=false ct=5.26 voice=false queued=[chapter94-invite]`; `D_during_pause` same, nothing spoke; `D_resumed ct=5.23 voice=true clip=line-e236523d`; played ending then invite, each once |

`probe-after.log` is the full state at every change (the probe prints `hold`,
`owed`, `card`, `caption_time`, the voice clip, both queues and the caption on
each change).

### Opening busy runs (8 `yes` burners, 1200x690, Dummy audio, `qa_opening_loop.gd`)

Logs: `logs/busy1..4.log`, `logs/busy1..4-stderr.log`, `logs/busy-console.txt`.
Script: `docs/qa/661/scripts/busy-661.sh`.

| run | checks / failures | failing checks | Words arrival check | hold at arrival | caption tail | guide after |
|---|---|---|---|---|---|---|
| busy1 | 37 / 1 | Words arrival (see below) | FAIL | none armed | — | guide at arrival, `t=0.000`, `ct=5.36`, `queue=0`, `hold=false`, `owed=false` |
| busy2 | 37 / 0 | none | PASS | `hold=true`, `t=0.000`, `ct=5.67`, `queue=1`, clip `opening-lantern-words` | `t=6.410 ct=0.35` | `t=6.433` guide, `ct=5.37`, `voice_playing=true`, `queue=0`, `hold=false` |
| busy3 | 37 / 1 | payoff frame only (35.0 ms, 9 over) | PASS | `hold=true`, `t=0.001`, `ct=5.67`, `queue=1` | `t=6.296 ct=0.33` | `t=6.318` guide, `ct=5.36`, `voice_playing=true`, `queue=0` |
| busy4 | 37 / 1 | payoff frame only (45.7 ms, 29 over) | PASS | `hold=true`, `t=0.000`, `ct=5.68`, `queue=1` | `t=6.684 ct=0.34` | `t=6.708` guide, `ct=5.37`, `voice_playing=true`, `queue=0` |

Grove arrival check PASS in all four. PAYOFF_FRAME: busy1 max 21.90 ms
over 0 (pass); busy2 max 19.31 over 0 (pass); busy3 max 34.99 over 9;
busy4 max 45.68 over 29. stderr: busy1 461 bytes (the Words FAIL), busy2 0,
busy3 342 (payoff), busy4 342 (payoff).

So the Words caption still holds to its tail and plays the guide in 3 of 4
busy runs with 8 burners (the requirement was at least twice). The one failure
is **not** the hold and **not** this change; it is the pre-existing
`_story_intro()` direct-speak path described in §5.

### Pause during an ending line

Part D above: the pause card holds the voice (`stream_paused = true`), the
caption timer freezes (5.26), no hold arms or is owed, nothing speaks under the
menu, and `_enter()` clears `stream_paused` and plays on. The queued `invite`
stays queued and plays at the end of the ending line.

## 4. Smoke

Dev project, no export. Logs: `logs/smoke-*.log`, `logs/smoke-console.txt`;
script: `docs/qa/661/scripts/smoke-661.sh`.

| probe | mode | result | sec | stderr |
|---|---|---|---|---|
| `qa_third_person` | headless | 54 checks / 0 failures | 34 | 0 |
| `qa_third_person` | windowed 1200x690 | 56 checks / 0 failures | 43 | 0 |
| boot (`--qa-build-170`) | headless | exit 0, `BUILD170_EXPORT ok=true checks=37 failures=0` | 29 | 0 |
| boot (`--qa-build-170`) | windowed 1200x690 | exit 0, `BUILD170_EXPORT ok=true checks=38 failures=0` | 42 | 0 |
| `qa_492_hit_miss_guard` (`hit_miss`) | headless | 36 checks / 0 failures | 7 | 0 |
| `finale_smoke` (the Star Tree finale gate) | headless | 63 checks / 0 failures | 1 | 0 |
| `qa_643_ending` (the ending probe) | windowed 1200x690 | 69 checks / 0 failures | 75 | 0 |

The normal story ending played exactly as before (`qa_643_ending`, marks from
`logs/smoke-qa_643_ending-windowed.log`): `start at=0.01` → `tree at=4.63` →
`star at=6.14` → `moss_line at=6.94` → `boat_one at=9.91` → `boat_two at=13.81`
→ `card at=17.40` → `title at=23.40`, `plays=1`; all 69 checks PASS (Moss and
the Paper Boat lines in order, star lit, hum stopped, no replay on reload).

## 5. What is not proven / notes

- All runs use Dummy audio; no real output device was measured.
- The stall is a deliberate 5000 ms busy wait in the probe's own frame, the
  same stall shape as 658's delta probe and the 657/659 opening stalls. It is
  not a real GPU hitch.
- The opening busy run `busy1` failed the Words arrival check for a **different,
  pre-existing reason**: its Words travel frame took over 7 s (`WORDS_FARWARM
  ms=6170`, `SKY_WARM ms=1001`), the Dummy Words clip (about 2.4 s) ended
  inside the island build before `_story_intro()` ran, so `_story_intro()`
  found `voice.playing == false` and recorded the guide directly: the state at
  arrival was already the guide, `queue=0`, `hold=false`, `owed=false`. Nothing
  was waiting when the Words clip ended, so the hold rule (659 or 661) could
  not arm; 661 does not touch `_story_intro()` or any opening path. The 657
  record §2 names this path: "If the voice is no longer playing at that
  instant, the guide is spoken at once and cuts the Words line." That path was
  not fixed here; it is recorded as an open opening risk.
- Storysong scene lines: the hold never arms at the end of a scene line (the
  scope rule), so a scene line cannot be delayed by the hold; a scene line that
  arrives while an arrival hold is armed goes through `_speak()` and cuts in at
  once (the hold clears), and the arrival guide stays in `line_queue` in order.
  No Storysong scene was driven under a forced stall; this is read from the code.
- Under a stall the ending's own caption can still be replaced early by the next
  ending line (the line that was on the card ends, the next line starts): no
  line is lost or reordered, and this is the pre-659 behaviour.
- The full headless suite was not run; only the smoke set, the ending probe and
  the finale gate below.

## 6. Commit

`fix(661): never hold an ending line behind the caption` — `godot/world/meadow.gd`
(the hold scope, `_finish_chirp(true)`, the release/owed fix) and
`docs/qa/661/` (this record, `scripts/`, `logs/`). HEAD before this commit was
`944a183` (High's 660 plinth ring commit); High's 660 work and `docs/qa/660/`
were not touched. The busy and smoke runs ran on a working tree that also
contained High's 660 change.
