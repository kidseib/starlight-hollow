# 663a — independent audit of High's 662 (`7731dcd`) and 663 (`1c54572`)

Date: 2026-12-29. Scope: read-only audit on `godot-development` at HEAD `1c54572`
(both commits pushed). No game file was changed, no export was run, the 11.117
build was not touched. Probes and logs stayed in the system temp folder and are
not committed; only this record is committed.

Verdict: **NO-GO for 11.118** until the 663 queue strand in §2 and §8 is fixed.
663 does close my Probe E, and 662 works on the measured paths. But the 663
`ending_owns_channel` guard introduces two ways for the Star Tree ending beat to
strand: the invite and Honey's after line never play, and all later non-beat
lines are dropped until travel.

## 1. My own Probe E on `1c54572` — measured, passes

Own probe (headless, Dummy audio, no stall, real `call-site-73fe2768` line,
temp script `663a_probe.gd`, 88 s): wake the Star Tree, then record a CUT line
while `line-e236523d` plays (`queued=[chapter94-invite]`,
`line=[honey-it-s-warm-…-25c5358a5bae]`, `cut=[]`).

```
SPEECH388 drop clip=call-site-73fe2768 playing=line-e236523d why=ending_owns_channel
PROBE663A E1 played=["line-e236523d.ogg", "chapter94-invite.ogg", "honey-it-s-warm-it-was-always-warm-i-j-25c5358a5bae.ogg"]
PROBE663A E1 counts ending=1 invite=1 after=1 bolt=0 idx_end=0 idx_inv=1 idx_after=2
PROBE663A E1 captions=[ending caption, invite caption, after caption]
```

Ending once, invite once, Honey's after line once, in order 0/1/2, the CUT line
not heard, no cut stored, three captions. (One check in my probe printed
`pre_ok=false` from a probe-side string-compare formatting bug; the state line
`E1_playing` shows the correct state and the other E1 checks pass.)

## 2. New consequence in 663: the ending beat can strand (measured)

`_ending_speech_holds()` (`meadow.gd:1929`) is true while a beat clip plays, is
in `queued_recording`, or is anywhere in `line_queue`. The guard in `_record`
(`:1525`) drops a non-beat CUT line and returns; the guard in `_speak` (`:1404`)
does the same. `_finish_recording` (`:1681`) calls `_record(again)` for a cut
replay (`:1695-1705`) and returns before its queue drain (`:1706-1715`). Two
measured shapes:

### 2a. A clip was playing when the ending line started (`E2a`)

Setup: record the real `call-site-73fe2768` clip (plays), then `_wake_star_tree()`
(cuts it). State at wake:
`voice=true clip=line-e236523d queued=[chapter94-invite] line=[honey-…] cut=[call-site-73fe2768] cutclip=line-e236523d`.

After 14 s:
`played=[call-site-73fe2768.ogg, line-e236523d.ogg]`,
`counts ending=1 invite=0 after=0`,
state: `voice=false clip=line-e236523d queued=[chapter94-invite] line=[honey-…] cut=[]`.

`SPEECH388 drop clip=call-site-73fe2768 playing=line-e236523d why=ending_owns_channel`
is the cut replay dropped; because `_record` dropped it, `_finish_recording`
returns and never pops `chapter94-invite` or the after line. Because the invite
stays in `queued_recording`, `_ending_speech_holds()` stays true: a later real
line (`A later hint.`) is also dropped (`SPEECH388 drop … why=ending_owns_channel`,
state unchanged; my probe's "later line still plays" check passed only because it
counted the first clip — the log shows the later line dropped). Recovery only on
travel (`_cancel_narration`) or a follow clip such as `_begin_ending`/R guide.

### 2b. A line was already queued ahead of Honey's after line (`E2b`)

Setup: `game._queue_line(["call-site-73fe2768", …])` before wake (channel idle,
so no cut line). At wake: `line=["call-site-73fe2768", "honey-…"]`.

After 16 s: `played=[line-e236523d.ogg, chapter94-invite.ogg]`,
`counts ending=1 invite=1 after=0`,
`SPEECH388 drop clip=call-site-73fe2768 playing=chapter94-invite why=ending_owns_channel`,
stuck state `voice=false queued=[] line=[honey-…]`.

When the invite ends, `_finish_recording` pops the front line (the pre-queued
line); `_ending_speech_holds()` is still true because Honey's after line is in
`line_queue` behind it, so the front line is dropped; `after` is never popped and
every later non-beat line is dropped too.

### 2c. What still works (measured)

- **E3** — a WAIT story cue (`story-festival`, `SpeechPolicy.waiting`) recorded
  during the ending line: queued, played once behind the beat
  (`played=[ending, invite, after, story-festival]`), each once.
- **E4** — `_story_ending_wait_channel(1.0)` with a queue that never empties:
  returns in 1.01 s, queue still present (the cap works; no deadlock).
- Later ending shots: High's guard is scoped to the five beat clips. After the
  after line finishes the beat hold is false, so `moss-ending`, `boat-ending-*`
  and the `story-festival` lines queued by `_on_lantern_lit` are not affected.
- A CUT `story-*` line recorded through `_record` while the beat holds is
  dropped by the same guard (read from code: `:1525-1532` checks policy only,
  not `_is_story_clip`; only WAIT/FORCE wait). No real CUT story cue is reachable
  in the Meadow beat window that I found, but the rule is inconsistent with the
  396/434 story-parking rule. A WAIT story cue is kept (E3).

## 3. The 663 channel hold and the 7.0 s cap

`_story_ending_wait_channel(max_seconds)` (`meadow.gd:5377`) loops until
`not voice.playing`, `queued_recording` empty, `line_queue` empty and `cut_line`
empty, or the time cap. `_run_story_ending` (`:5441-5450`) runs
`_story_ending_wait_voice(4.5)` first, then the 7.0 s channel wait in the
non-meadow branch before `_raise_travel_veil` / `_travel("meadow", true)`. Total
worst case 11.5 s. If the channel never empties, the loop ends at the cap and
the travel cancels the rest as before — bounded, no deadlock (measured: a 1.0 s
call returns at 1.01 s with the queue intact). On the normal golden path the
second wait finds the channel empty and returns at once: my `qa_643_ending`
windowed run read `END643 mark=start at=0.00`, `mark=tree at=4.60` (High's after
run: 4.63–4.65), `star 6.12`, `moss_line 6.92`, `boat_one 9.91`,
`boat_two 13.80`, `card 17.41`, `title 23.44`, `plays=1`. The ending `start`
mark is before both waits and is not late.

One behavioural note (bounded, not a must-fix): on a seven-lantern ending started
from a non-meadow zone, `story-festival`/`story-festival-thanks` queued by
`_on_lantern_lit` can now play before the travel (up to the 7 s cap) instead of
being cancelled; the child hears them, the Meadow shot can start up to 7 s later.

## 4. 662 — the Words arrival (measured with the 662 stall hook)

Own probe (temp script `663a_words_probe.gd`, headless, `STARLIGHT_QA_ARRIVAL_STALL_MS=4000`,
Dummy audio; each run's only failure is my probe's missing `_complete()` stamp,
all listed checks pass):

| mode | state after travel | result |
|---|---|---|
| `ready` (3 sunbeams done, opening arc active — the real first Words visit) | `ct=5.68 card=true voice=false clip=opening-lantern-words queue=[chapter93-story-guide] hold=true`, t=6.21 s (4 s hook + travel) | guide starts t=11.34 s (5.13 s later), arrival caption stayed the hint text the whole time, guide plays **once**, played `[opening-lantern-words, chapter93-story-guide]`, both captions shown |
| `residual` (`opening_ready=false`, not reachable by play) | hold arms, queue keeps the guide | guide does **not** release at the tail; stays in `line_queue` (not lost) — matches High's read-from-code residual |
| `off` (captions off) | `hold=false`, `card=false`, `ct=5.37` | guide plays at once (t=6.17 s), once; no hold |

Code checks for the other paths the user named:
- **Hold does not arm / append removed (old path)**: the conditions of
  `_arrival_caption_owed()` (`:1736`) are a subset of `caption_hold_needed()`
  (`:1756`) plus the queue append, so whenever `owed_arrival` is true,
  `caption_hold_needed()` returns true and the branch returns; the append-removed
  fallback is effectively dead. If it ever fired, the old behaviour speaks the
  guide at once.
- **Card hidden**: `_arrival_caption_owed()` requires `hud.caption_card.visible`,
  so a hidden card takes the old path (guide at once). Read from code, not driven.
- **Leaving line on the card** (a zone leave line, not an arrival): refused by
  `_hold_clip_allowed()`, so the guide would speak at once and `_speak` would
  clear a parked arrival. Not reachable for the Words first visit in the opening
  arc: no story lantern is lit before Words, so `_leaving_line(previous)` is
  empty; after the arc `story-words-arrive` is already set and `_story_intro()`
  returns false. Read from code.
- The caption text, the 5.69 s timer and the look are unchanged; no new timer.

## 5. 659/661 scope unchanged

`git diff aff1bea..HEAD -- godot/` is one file, `godot/world/meadow.gd`, +126
lines, additions only. No existing line of `_hold_clip_allowed` (`:1724`),
`caption_hold_needed` (`:1756`), `_caption_hold_process` (`:1777`) or
`_finish_chirp` (`:1654`) was edited. The 659 rule probe reads
`HOLD659 done fails=0` (24 checks, exit 0), the 661 ending stall probe reads
23 checks / 0 failures (A ending/invite/after 1/1/1, B finale/thanks 1/1,
C moss/one/two 1/1/1 with no hold, D ending/invite 1/1), and no
`ending_owns_channel` drop appears in any normal smoke log.

## 6. Packed-build risks

- Only `godot/world/meadow.gd` changed in game code across 662 and 663.
- **No save-format change**: no new save keys; `progress.story[...]` writes and
  all save paths are unchanged. New state (`_ending_follow_cache`, hold flags)
  is runtime only.
- QA hooks are env-gated and inert when unset: `STARLIGHT_QA_ARRIVAL_STALL_MS`
  (`:2817`) and `STARLIGHT_QA_STORY_TRACE` (`:5199`), same pattern as existing
  QA env hooks. No UI, asset or pack-allowlist change.
- Ordering is deterministic: `line_queue` stays FIFO (E1, E3); `_ending_follow_ids`
  is a fixed set (`catalog.lines.ending` `line-e236523d`, `finale`
  `story-tree-finale`, `finale.lines.invite` `chapter94-invite`, `thanks`
  `line-08178097`, Honey `key_after` — one-line pool, `finale_smoke` asserts
  size 1); no RNG in new code.
- No warning-level or script errors in the smoke logs; the only stderr is the
  known exit-leak lines from the 659 rule probe (399 B, same as High's run).

## 7. Smoke re-run on `1c54572` (this audit)

| Check | Result |
|---|---|
| 659 hold rule probe (`probe_hold_659.gd`) | `HOLD659 done fails=0`, 24 PASS / 0 FAIL, exit 0 |
| `qa_third_person` headless | 54 checks / 0 failures, exit 0, stderr 0 |
| boot `--qa-build-170` headless | `BUILD170_EXPORT ok=true checks=37 failures=0`, exit 0, stderr 0 |
| boot `--qa-build-170` windowed | `BUILD170_EXPORT ok=true checks=38 failures=0`, exit 0, stderr 0 |
| `finale_smoke` headless | 63 checks / 0 failures, exit 0 |
| 661 ending stall probe headless | 23 checks / 0 failures, exit 0 |
| `qa_643_ending` windowed | 69 checks / 0 failures, exit 0 |

## 8. Must-fix list (player-feeling order)

1. **The ending beat strands: invite and Honey's after line never play, and all
   later non-beat lines are dropped until travel.** Two trigger shapes measured
   in §2: (a) any non-beat clip or chirp on the channel when the ending line
   starts — the ending line cuts it into `cut_line`, `_finish_recording` replays
   it, `_record` drops it and returns before popping `queued_recording`, leaving
   `chapter94-invite` parked and `_ending_speech_holds()` permanently true; (b)
   any line already in `line_queue` ahead of Honey's after line — it is popped
   after the invite while `after` is still in `line_queue`, so the guard drops
   the front line and `after` is never popped.
   File/lines at `1c54572`: `godot/world/meadow.gd:1525-1533` (`_record` guard),
   `:1404-1410` (`_speak` guard), `:1929-1937` (`_ending_speech_holds`),
   `:1694-1715` (`_finish_recording` cut replay and queue drain).
   Fix direction: do not let a beat clip that merely waits in `line_queue` behind
   an earlier line keep the guard true (or let the queue front drain while the
   beat still waits); and make `_finish_recording` continue to the
   `queued_recording`/`line_queue` drain when its cut-line replay is dropped.
   Re-probe with both shapes (playing clip at wake; pre-queued line before wake),
   plus my Probe E.
2. **A CUT-policy story line recorded through `_record` during the beat is
   dropped instead of parked/queued.** `godot/world/meadow.gd:1525-1532` checks
   only `parsed.policy`; a `story-*` line with the default CUT policy hits
   `_note_speech_drop(..., "ending_owns_channel")`. Read from code; no reachable
   Meadow cue found in the beat window, but it contradicts the 396/434 story rule
   and is fixed by treating `_is_story_clip(parsed.clip)` like WAIT in that guard
   (queue behind the beat). A WAIT story cue already works (E3).

No other must-fix: 662 is ready, and 663's Probes E, E3, E4 and channel cap are
sound.

## 9. What stays unproven

- Real audio output and a real GPU hitch; all probes used Dummy audio, and the
  Words stall is the 4000 ms QA hook (the state matches 661 busy1 and High's
  logs). One real 3.77 s clip (`call-site-73fe2768`) was cut in E2a.
- A real child zap/key turn producing the §2a cut line: E2a injects the ending
  over a playing real clip; the key-turn/chirp path that reaches the same state
  was read from code, not driven with a controller.
- The 662 "card hidden" path, the leave-line note and the story-CUT drop in §2c
  were read from code, not driven.
- The seven-lantern non-meadow ending with festival lines queued (up to 7 s later
  Meadow shot) was not driven beyond the cap check and `qa_643_ending`.
- Windows export and real hardware were not run (audit scope); `qa_opening_loop`
  was not re-run.
