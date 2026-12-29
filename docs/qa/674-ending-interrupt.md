# Piece 674 — the ending-interrupt defect, closed for real

2026-12-29, branch `godot-development`, start HEAD `2c3930d` (piece 673 audit),
fix commit `5c4ebcb`, probe `docs/qa/674/scripts/probe_ending_overlap.gd`,
runner `docs/qa/674/run-674.sh`, logs `docs/qa/674/logs/`.
No export, no light, no look change, `godot/VERSION` unchanged, no check text,
count, threshold, budget or timeout moved. The full 125-entry gate is **not**
run here (next piece, with the build).

## 1. What was already live

671's ownership gate (`637285e`) was in the tree at `2c3930d`: one owner of the
voice channel (`ending_owner` = `""`, `"tree_beat"`, `"finale"`, `"story"`),
`_ending_take`, `_ending_queue_line`, `_ending_advance`, the story ending's
three-shot script, the key lock (`star_finale.locked`) and the doors in
`_record`/`_speak`/`_cancel_narration`/`_request_travel`/… 671's own probe
(53 checks) covers the overlaps it was built for. 674 does not re-implement
671; it is the dedicated overlap probe of the 671 rule, the faults that probe
found, and their fix.

## 2. The rule chosen, and why

**Rule: the ending waits for a key turn already in flight, and the ending's
own clocks only run while the child is in control.**

Two things had no owner test in 671:

1. **A key turn in flight** (`star_finale.stage == 4`: `turn()` has run,
   `event-key-turn` is playing, `_wake()` is due when that line ends). The
   wake beat it is about to become had not taken the channel yet, so 671's
   `_begin_story_ending` saw an empty owner, started the story ending and
   locked the key. The lock then held the wake back until the title released
   it (`_ending_abort_story`), where `star_finale.tick` woke the tree: Honey's
   ending line played on the card/title, after Moss and the boat, and `invite`
   and `after` were never played (left in `queued_recording`, owner
   `"tree_beat"`).
   Fix at the one point where the story ending asks for the channel
   (`_begin_story_ending`, `godot/world/meadow.gd`): if `_key_turn_in_flight()`
   (stage 4), the story ending is parked as `story_ending_pending`, exactly as
   it already was when a beat owns the channel. The wake beat runs when the
   turn line ends (the lock is not set yet), takes the channel through the
   same `_ending_take("tree_beat")`, and the existing `_ending_advance` starts
   the pending story ending after the beat's own and pending lines. No new
   queue, no new state, no guard chain: the same "the ending waits behind the
   beat that owns the channel" rule, with the in-flight turn counted as the
   beat it is. `_request_travel` refuses while `story_ending_active` too, so
   the child cannot leave Meadow inside that turn window and hide the wake.
2. **The pause card** (explorer inactive while entered). The story ending's
   waits (`_story_ending_wait`) were wall clock only, and `star_finale.tick`
   counted the turn down while the explorer was inactive. Both ran out under
   the pause card and a line started and spoke under it (measured: O4c, O8).
   Fix: `_story_ending_wait` freezes its remaining time while
   `_ending_paused()` (`entered and not explorer.active`), and
   `star_finale.tick` does not count down or wake at stage 4 while the player
   is not active. The key lock still only quiets the key; it never lets a turn
   fire at the title.

Alternatives rejected:
- Wake the tree at once on the last lantern and cut `event-key-turn`: drops the
  child's own action line mid-sentence (must-fix 1).
- Keep the title-time wake (HEAD's behaviour): lines at the card/title, two
  lines stranded (must-fix 1 and 4).
- Release the lock at the next Play instead of the title: Honey's ending line
  would play after the ending already showed, not once in order.

## 3. Each case, before and after

Same probe, same 39 checks. **Before** = HEAD `2c3930d` (game files only; probe
is the one committed in `5c4ebcb`): `before-headless.log` — 39 checks, **4
failures**, exit 1, 327 s. **After** = `5c4ebcb`: 39 checks, **0 failures**,
headless twice (356 s, 356 s) and windowed with real audio (WASAPI, 392 s).
Each case prints every line that played, in order, from the `NarrationLog`
"playing" events. Ending line = `line-e236523d`, invite = `chapter94-invite`,
after = `honey-it-s-warm-…`.

| Case | What is set up | Before on `2c3930d` | After on `5c4ebcb` |
|---|---|---|---|
| O1a no stall, wake beat | `_wake_star_tree()` in play | PASS: ending, invite, after 1/1/1, idx 0/1/2; queues empty | PASS: same |
| O1b no stall, story ending | `_begin_story_ending` in Meadow | PASS: moss, boat1, boat2 1/1/1, idx 0/1/2; plays 1; card + title; queues empty | PASS: same |
| O2a real clip playing at wake entry | `_record(BOLT)` then `_wake_star_tree()` | PASS: bolt plays once idx 0 (cut, not replayed), then ending/invite/after 1/1/1 idx 1/2/3; cut empty; queues empty | PASS: same |
| O2b real clip playing at story start | `_record(BOLT)` then `_begin_story_ending` | PASS: bolt plays whole once idx 0 before moss, then moss/boat1/boat2 1/1/1 idx 1/2/3; card + title; queues empty | PASS: same |
| O3 line queued ahead of Honey's after line | `_queue_line(BOLT)`, `_queue_line(story-festival)`, `_wake_star_tree()`, `_record(story-festival-thanks)` during ending line | PASS: bolt 0 (dropped, logged), ending/invite/after 1/1/1, festival, thanks 1/1 after, arrival order kept; queues empty | PASS: same |
| O4a wake beat + story ending same frame | `_wake_star_tree()` then `_begin_story_ending()` | PASS: ending/invite/after 1/1/1 idx 0/1/2, then moss/boat1/boat2 1/1/1 idx 3/4/5; plays 1; title; queues empty | PASS: same |
| O4b key turn in flight, then story ending | `sf.turn()` (stage 4, `event-key-turn` playing), then `_begin_story_ending()` | **FAIL**: played `event-key-turn, moss-ending, boat-ending-one, boat-ending-two, line-e236523d` — ending 1 at idx 4 (after the boat, at the card/title), invite 0, after 0; ended with `owner='tree_beat'`, `queued_recording=[chapter94-invite]` | PASS: `event-key-turn, ending, invite, after, moss-ending, boat-ending-one, boat-ending-two` 1 each, idx 0/1/2/3/4/5/6; title; nothing plays after the title; stage 5; queues empty |
| O4c 9.2 s pause during the key's turn line | `sf.turn()`, `_pause()` (longer than the `turn_at` cap 7.2 s), `_enter()` | **FAIL**: the tree woke under the pause card and the ending line started and spoke under it (`woke=true, spoke=true`); all four lines once | PASS: stays at stage 4, no wake, no line under pause; after resume turn/ending/invite/after 1/1/1/1 in order; queues empty |
| O5 key zapped after the ending's travel | real relit from Hollow (`lantern._pay()`), key at stage 3 armed, then `target.zapped.emit()` + `turn()` when `moss-ending` starts | PASS: after travel locked=true, prompt `''`, layer 0; zap causes turn 0, ending 0, invite 0, after 0; `moss-light-hollow` then moss/boat1/boat2 1/1/1; after title stage 3, layer 2, live; queues empty | PASS: same |
| O6 pause during Honey's ending line | `_wake_star_tree()`, `_pause()` 4 s on the ending line, `_enter()` | PASS: paused, caption frozen, nothing speaks/advances; ending/invite/after 1/1/1 in order; queues empty | PASS: same |
| O7 CUT story cue during the beat and during the story ending | wake + story same frame; `_record(story-festival)` during ending line; `_record(story-festival-thanks)` during `boat-ending-one` | PASS: both queued at once, not spoken early; played `ending, invite, after, story-festival, moss, boat1, boat2, story-festival-thanks` — festival 1 after the after line and before moss, thanks 1 after boat2; both before the card; title; plays 1; queues empty | PASS: same |
| O8 pause in the gap between story shots | `_begin_story_ending` in Meadow, `_pause()` 3.5 s in the idle gap before `moss-ending`, `_enter()` | **FAIL**: `moss-ending` started and spoke under the pause card (`played under pause=["moss-ending.ogg"]`) | PASS: no line starts or speaks under pause (played under pause `[]`); after resume moss/boat1/boat2 1/1/1 in order; card + title; queues empty |

Probe-side corrections made before the baseline above (not game faults): O5 had
left `star_finale.stage = 5` from the reload helper, so the key it checked was
already spent; O7 assumed both story cues were pending at once, while the
beat-time cue is played when the story ending starts (after Honey's lines,
before Moss) — both checks now test the real path. O4c was added after the
first probe run and lengthened to 9.2 s so the pause outlasts the `turn_at`
cap; the first after-run of the probe (before `_wait_beat_done` also waited
for stage 4 to clear) is not evidence and its log was overwritten.

## 4. Files changed

- `godot/world/meadow.gd`
  - `_begin_story_ending` (5626): parks the story ending as pending when
    `_key_turn_in_flight()` (5649: `star_finale.stage == 4`), the same branch as
    "a beat owns".
  - `_request_travel` (3456): refuses while `story_ending_active` as well as
    while an owner is set.
  - `_ending_paused` (5692) and `_story_ending_wait` (5698): the story gap
    keeps its remaining time while the pause card is up.
- `godot/world/adventure/star_finale.gd`
  - `tick` stage 4 (155–165): no countdown or `_wake()` while the player is
    not active.

Nothing else changed. No check text, count, threshold, budget or timeout in any
existing probe was touched (the 671 probe log is the unchanged 53 checks).

## 5. Counts owed (all on `5c4ebcb`)

| Run | Result | Log |
|---|---|---|
| 674 probe, headless run a | 39 checks, 0 failures, 356 s, exit 0, stderr 0 | `logs/probe-674-headless-a.log` |
| 674 probe, headless run b | 39 checks, 0 failures, 356 s, exit 0, stderr 0 | `logs/probe-674-headless-b.log` |
| 674 probe, windowed real audio (WASAPI, 1200x690 d3d12) | 39 checks, 0 failures, 392 s, exit 0, stderr 0 | `logs/probe-674-windowed.log` |
| `hold659` | 24 pass, 0 fail (`HOLD659 done fails=0`), exit 0 | `logs/659.log` (stderr 399 B = engine leak/pool notices at exit, exit 0) |
| ending stall 661 | 23 checks, 0 failures, 80 s | `logs/661.log` |
| `finale_smoke` | 63 checks, 0 failures | `logs/finale.log` |
| `qa_643_ending` (windowed) | 69 checks, 0 failures, 78 s | `logs/ending643.log` |
| `qa_third_person` headless | 54 checks, 0 failures | `logs/third_person-headless.log` |
| `qa_third_person` windowed | 56 checks, 0 failures | `logs/third_person-windowed.log` |
| boot headless (`--qa-build-170`) | 37 checks, 0 failures | `logs/boot-headless.log` |
| boot windowed | 38 checks, 0 failures | `logs/boot-windowed.log` |
| `hit_miss` (`qa_492_hit_miss_guard`) | 36 checks, 0 failures | `logs/hit_miss.log` |
| 671 probe (`probe_ending_gate`) | 53 checks, 0 failures, 307 s | `logs/probe671.log` |

Console summary: `docs/qa/674/logs/smoke-console.txt`.

## 6. What is still not proven

- **No human or child listened.** The windowed probe and `qa_643_ending` ran
  with the host's real audio driver (WASAPI) at 1200x690, and the probe prints
  the clips the game started; nobody heard them.
- **No export, no packaged EXE.** Everything ran from the dev project tree.
  The next piece runs the full 125-entry gate and the build.
- **Not a walking playtest.** O4b/O4c drive the real key methods (`sf.turn()`,
  `_begin_story_ending`) with the last lantern already lit; the real relit
  path from Hollow is O5; lighting the meadow lantern by hand inside the 3.7 s
  turn window was not walked.
- **Opening the Codex or a settings modal while an ending line plays** is not a
  674 probe case. The pause card is measured at the ending line (O6), the turn
  line (O4c) and the story gap (O8); 659's hold rule and 671's gates cover the
  other speech paths and were not changed here.
- **A pause during a story shot line** (`moss-ending`, boat lines) is not a
  separate case; the mechanism is the one O6 measures for the beat line
  (`voice.stream_paused`, the finish wait) and the one the last-lantern pause
  uses before travel.
- **A direct `_wake_star_tree()` call while the story ending owns** (not a real
  call site) was not probed. Read from code: the key is locked at stage 3 and
  spent at stage 5 while the story ending owns, and with the in-flight fix
  stage 4 never coexists with a running story ending, so the wake signal has no
  path into an owned story ending.
- **Queue-empty checks** are read one frame after the title and 4 s after each
  beat; a line queued by a call site after that was not exercised (the doors
  that refuse such lines are 671's, covered by its 53 checks).

## 7. Re-run

```bash
docs/qa/674/run-674.sh probe-headless-a probe-headless-b probe-windowed \
  659 661 finale ending643 third_person-headless third_person-windowed \
  boot-headless boot-windowed hit_miss probe671
```
