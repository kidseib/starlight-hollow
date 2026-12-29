# 663 — deferred (piece 664, 2026-12-29)

663 (Star Tree ending-beat interrupt fix) and 663b (its follow-up) are dropped
from the 11.118 build. Their code is reverted on `godot-development`; 662
(`7731dcd`, the Words hint wait) stays. `git diff 7731dcd HEAD -- godot/` is
empty. The records, probes and logs in `docs/qa/663/` and
`docs/qa/663a-audit.md`, `docs/qa/663c-audit.md` stay as history.

## The hole

A speech line recorded from another source while the Star Tree ending beat
plays can interrupt the beat. On `1c54572` (663), a line could cut or replay
the ending line, and the ending beat could strand: the ending line, the invite
and Honey's after line did not all finish in order. The same hole exists in
11.117. Leaving 663 out costs the player nothing new tonight.

## What was tried

- **663 (`1c54572`)** — `godot/world/meadow.gd` (+77): a guard in `_record`
  queued or dropped interrupting lines while the ending beat held the channel
  (`_ending_speech_holds()`, `ending_owns_channel`), so the ending line is
  never cut or replayed.
- **663b (`5a57180`)** — `godot/world/meadow.gd` (+56/-11): the guard queued
  WAIT/FORCE/story lines behind the beat and dropped only non-story CUT lines;
  `_finish_recording` fell through to the drain for a non-beat cut replay;
  new `_drain_ending_beat_queue()` moved or dropped lines ahead of a beat clip;
  `_ending_speech_holds()` got a `voice != null` guard.

Both reverts (`c1651d7` for 663b, `40953c1` for 663) land after `010275e`, so
the `voice != null` guard is gone with the reverted code (it belongs to 663:
`_ending_speech_holds()` does not exist at `7731dcd`).

## Max's NO-GO verdicts

| audit | commit | verdict |
|---|---|---|
| 663a audit of 662 and 663 (`docs/qa/663a-audit.md`) | `b73b062` | NO-GO for 11.118: 663 closes Probe E but the `ending_owns_channel` guard strands the invite and Honey's after line (E2a, E2b) and drops later non-beat lines |
| 663b fix | `5a57180` | (fix commit, not an audit) |
| 663c audit of 663b (`docs/qa/663c-audit.md`) | `010275e` | NO-GO for 11.118: 663b fixes E2a/E2b, but the guard drops the story ending's own later shots (`moss-ending`, `boat-ending-one`, `boat-ending-two`) when the wake beat overlaps `_run_story_ending`, and `_drain_ending_beat_queue` swaps two queued story cues (H2) |

Each round of fixes opened a new edge in the ending (first the strand, then
the dropped ending shots and the order swap). 662 is the one real player win
and it is ready; the ending hole is in 11.117 too, so deferring it costs the
player nothing tonight.

## Why deferred

The decision is the owner's: after the third audit round on 663, drop 663 from
11.118, keep 662, and ship the build without the ending-interrupt change. The
hole must be a dedicated piece with its own audit that covers the ending beat,
the story ending's later shots and the story-cue order together.

## State

- `7731dcd` — 662, kept: `_story_intro()` waits for the Words arrival caption
  when its clip ended early.
- `1c54572` — 663, reverted by `40953c1`.
- `5a57180` — 663b, reverted by `c1651d7`.
- `b73b062`, `010275e` — Max's audit records, kept and pushed.
- No export run; the 11.117 build was not touched.
