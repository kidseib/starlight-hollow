# 658 — audit of the 657 Words caption-hold fix

Date: 2026-12-29 (UTC). Repo: `godot-development` at `ae78f56` (tree clean apart
from the pre-existing untracked `godot/tools/qa/qa_*.gd.uid`). I changed no game
file, probe or log. Everything below comes from reading the code and from runs I
made myself; the runs and probe scripts are under the gitignored
`godot/build/qa/658/` (`busy.log`, `busy-stderr.log`, `hud.log`, `delta.log`,
`probe_hud.gd`, `probe_delta.gd`, `probe_pause.gd`, `run_busy.sh`).

## Verdict

**NO-GO for 11.118 as it stands.** The fix closes the exact stall High traced
(clip ends in the same frame the caption was set), but the Words arrival caption
still fails on a busy host by the next-door path: the caption gets one drawn
frame, the clip ends on the following frame, and the hold never arms. I
reproduced this on the fixed tree: `qa_opening_loop`, 8 `yes` burners, 1200x690
Dummy audio, HEAD `ae78f56`:

```
WORDS_ARRIVAL t=0.000 caption='The Words glade is full of songs. The dark lantern is waiting past the animals.' card=true caption_time=5.67 voice_playing=false voice_clip=opening-lantern-words queue=1 ... frame=3622
WORDS_ARRIVAL t=0.237 caption='Find the three missing pages. Put the sun first, then the dog, then the hat.' card=true caption_time=5.24 voice_playing=true voice_clip=chapter93-story-guide queue=0 ... frame=3623
ERROR: FAIL: No worksheet instruction is visible at Words arrival
QA qa_opening_loop: 37 check(s), 2 failure(s), 138 s   (exit 1; the other failure is the payoff frame, max 32.9 ms)
```

So the child sees the Words caption for about one frame (0.24 s), then the
worksheet guide replaces it. The 657 record's §4 ("read 0 failures on all
post-fix runs") is not true on this host.

## What I ran

| run | command | result |
|---|---|---|
| my busy probe | `qa_opening_loop.gd`, windowed 1200x690, 8 `yes`, HEAD `ae78f56` | 37 checks / 2 failures, exit 1; Words arrival FAIL, payoff FAIL 32.94 ms (8 over) |
| HUD probe | `probe_hud.gd --headless` on the real `hud.gd` and real `meadow.caption_hold_needed()` | 0 failed checks (20 checks) |
| engine delta probe | `probe_delta.gd --headless`, a 2 s, 6 s and 12 s busy-wait inside one `_process` | next frame's delta = 0.1361, 0.1356, 0.1359 s; caption_time drops by 0.14 s, not by the stall |
| pause probe | `probe_pause.gd --headless`: `AudioStreamPlayer.stream_paused = true`, then `play()` | `play()` clears `stream_paused`; the clip plays at once (`playing=true paused=false pos=0.003`) |

The delta probe matters for the whole question: Godot 4.7.2 caps the process
delta after even a 12 s stall at ~0.136 s, so `caption_time` is never drained by
the stall itself. A stall therefore delays the caption card, and the voice clip
keeps running in wall time on the audio thread.

## 1. Is the hold race-free?

- **Two holds cannot overlap.** `caption_hold_pending` is one bool. It is set only
  in `caption_hold_needed()` (called only from `_finish_recording()`), and
  `_finish_recording()` is reachable three ways: `voice.finished` (meadow.gd:352),
  `_finish_chirp()` (1624, guarded by `seq != _chirp_seq`, 576/B3), and the new
  `_process` release (2402-2405). While pending, the channel is silent, so no
  second `voice.finished` fires; a new line clears the flag in `_speak()` (both
  branches: 1432, 1466) and `_cancel_narration()` (1556) before any new clip can
  finish. A chirp's timer cannot fire under a live hold: the chirp branch itself
  clears the flag, and any `_speak()` clip bumps `_chirp_seq` so old timers are
  ignored.
- **Release before the caption is drawn:** the release condition
  (`not hud.caption_card.visible or hud.caption_time <= 0.35`) cannot fire while
  the unseen card is visible with a normal timer (`>= 2.0 s`, and the delta cap
  is 0.136 s). Probe: `hold_armed` (unseen, 5.69 s) → no release; at the 0.35 s
  tail → release.
- **Release twice / speak twice:** the release clears `caption_hold_pending`
  before calling `_finish_recording()`, and the pop clears `queued_recording` or
  uses `line_queue.pop_front()`, so a second call finds nothing to speak. The
  only re-arm is the tap edge in §2; it can re-arm once and still pops once.
- **The failure is the opposite one:** the hold does not arm at all when the
  caption was drawn once before the clip finished. `caption_unseen()` is false
  once `_caption_drawn` is true (`hud._process`, 407-409). The stalled travel
  frame renders the caption card at its end; the next frame's `voice.finished`
  then sees `caption_unseen() == false`, and `_finish_recording()` pops the guide
  at once. That is my busy run above.

## 2. Can it hold forever?

No path found where the hold itself stalls the queue:

- The release is bounded by `caption_time` counting down (it runs whenever
  `playing or _captioned_hold`; the card is only visible under one of those) or
  by the card being hidden.
- **Child leaves Words mid-hold:** `_travel` → `_load_island` →
  `_cancel_narration("travel to ...")` (meadow.gd:2577) clears
  `caption_hold_pending`, `queued_recording`, `line_queue` and `cut_line`. The
  queued guide is dropped exactly as a cancel always dropped its queue; the new
  zone speaks its own arrival. No stall.
- **Child re-enters Words:** `_load_island` cancels first; `refresh_island`
  queues the Words line again; `_story_intro` sets/reads `story-words-arrive`, so
  the guide is not re-queued (same as before 657).
- **Story flag flips:** the hold never reads any story flag; only
  `_finish_recording`'s pre-existing 382 guard does (`_opening_arc() and not
  progress.opening_ready() and _is_opening_voice_clip(...)`, 1675-1677), which
  returns without popping a line. That guard is unchanged and runs at release
  time on the same ended clip id; 657 neither widens nor narrows it.
- **`_cancel_narration` mid-hold:** clears the hold and all queues (1556-1560).
  The words on the card stay until their timer ends; no line is owed.
- **The new early-release path: pause or a modal during the hold.** `_pause()`
  (1345-1347) and the Codex/book (`hud.gd` `explorer.set_active(false)`) make
  the explorer inactive; the HUD then hides the caption card (probe:
  `paused_one_frame visible=false ... release_cond=true`), so meadow's `_process`
  releases the hold on the next frame and pops the queued line **under the pause
  menu or the Codex**. `_speak` calls `voice.stream = clip; voice.play()`, and the
  probe shows `play()` clears `stream_paused`, so the guide voice plays over the
  menu. `hud.say` does not show the card while inactive, and `caption_time` is
  frozen while inactive, so the guide's caption appears after resume. The child
  does not lose the line, but hears it in the menu. This is new: before 657 the
  guide was already out before the child could pause.
- **Pre-existing stalls (not caused by 657):** `_record` on the popped line can
  drop it under the 392/404 rules; `STARLIGHT_QA_NO_VOICE=1` never calls
  `voice.play()`, so no `finished` ever comes and a queue never drains (QA switch
  only). Neither is a player path.

## 3. Is the normal case unchanged?

Yes. Probe on the real HUD: `say()` sets `_caption_drawn = false`; the first
processed frame with the card visible sets it true; `caption_unseen()` is false
for the rest of the line, so `caption_hold_needed()` returns false at the clip's
natural end and `_finish_recording` takes the old path. Text, look, position,
font, `caption_time = max(2.0, clip + 0.35)` (5.69 s for Words), sample and
thresholds are untouched. High's six idle runs agree (37/1 each, Words arrival
PASS, only the host-sensitive payoff frame fails). On an idle host the hold
never arms.

## 4. Callers of `_finish_recording` and what is subject to the hold

Direct callers: `voice.finished` (meadow.gd:352, every voice clip), `_finish_chirp`
(1624, chirps: Honey quips, Grove listen lines), `meadow._process` (2405, new).
The hold arms only when `hud.caption_unseen()` and one of `cut_line`,
`queued_recording`, `line_queue` is non-empty. Lines that can sit behind a
caption: `_story_intro` guide (all zones with a regional ending; only Words was
measured), zone lantern lines (`starlight_lantern.gd:125/128`), the opening queue
(`story-open-three..five`, meadow.gd:1310-1313), the star-lantern payoff
(`opening-lantern-lit` then WAIT `opening-lantern-next`,
`starlight_lantern.gd:759`), the ending (`_begin_ending` 4907-4908,
`_wake_star_tree` 4939-4940, `moss-ending`/`boat-ending-one/two` 5268-5276),
festival/progress lines (5311-5316), chapter closes (3626-3629), and everything
routed through `island.narrated`, `hour_hinted`, `star_finale.narrated`,
`station.narrated`, `market/workshop/garden/sun_clock.narrated` and the Storysong
Grove/Falls scenes (`grove_story`, `falls_sluice`, `island_oddities`,
`island_keepsake`, `character_beat`, `fun_pass`). All are subject in the same
way; none arms the hold on a normal frame. The ending's own waits
(`_story_ending_wait_voice`) only wait on `voice.playing`, so a held line there
would be no worse than a slow clip.

## 5. Is the fix enough? (other slow paths)

No.

- **Stall longer than the clip, finish in the same frame:** fixed (High's
  `busy4` trace: hold armed at 87.110, caption held 5.67 → 0.15, guide at 94.07).
- **Stall shorter than the clip (the common busy-host case): not fixed.** My
  run: the travel frame rendered the Words caption once, the clip ended on the
  next frame, `caption_unseen()` was false, the guide replaced the caption after
  ~0.24 s. Because the engine caps the delta, `caption_time` at that finish was
  5.67, not 0.35 — the caption had had none of its 5.34 s. The same happens for
  any stall that ends between the frame that draws the caption and the clip's
  end: the caption is shown for at most the remaining clip time (from one frame
  up to nearly 5.34 s); under ~5.0 s of stall it is a flash.
- **Audio disabled:** captions off (`captions_enabled = false`) → no card, no
  hold (probe); the voice still plays. With `STARLIGHT_QA_NO_VOICE` no
  `finished` fires and the queue behaves as before 657. No player setting
  silences the audio thread; volume zero still fires `finished`.
- **The dropped voice in the stalled case:** in the stalled case the clip has
  already played to its end during the freeze, and the hold does not replay it
  (High's note). The child then reads the Words caption in silence, then hears
  the guide. For a 5-7-year-old the words and the guide voice are still there,
  and this is better than the pre-fix state (no caption, guide voice only). It
  is a residual, not a blocker.

## 6. Rule and must-fixes (player-feeling order)

**NO-GO as it stands.** Must-fix before 11.118:

1. **The Words caption still flashes for one frame under load** (reproduced:
   `busy.log`, 37/2, Words FAIL). Change the arm rule so the hold does not
   depend on `caption_unseen()` (one drawn frame). Hold a waiting line at clip
   finish when the caption on the card has not had its own time, e.g. card
   visible and `caption_time > 0.35` with a small margin (normal finish sits at
   ~0.35; a stalled finish sits near 5.5). Keep the existing release at
   `<= 0.35`. Re-run `qa_opening_loop` under 8 `yes` load with the Words check
   as the pass/fail gate, several times.
2. **Pause or a modal during the hold releases it and speaks the queued line
   under the menu** (§2; `play()` clears `stream_paused`). Do not release while
   the explorer is inactive and no captioned hold is on; let the hold resume
   with the card after resume, or clear it in `_pause`/modal open and re-arm on
   resume. Add one check for this.
3. **Tiny re-arm edge:** a tap that sets `caption_time = 0.05` before the
   caption's first processed frame makes the release call re-arm the hold once
   (`caption_unseen()` is still true); it clears next frame and pops once. Not
   reachable in play today (2.0 s minimum and the 0.136 s delta cap), but a
   release that sets the flag false and then calls a function that can set it
   true again is fragile; check `caption_time > 0.0` before re-arming, or split
   "armed" from "release now".
4. **Record correction:** `docs/qa/657/657-words-caption.md` §4 says the Words
   check read 0 failures on all post-fix runs; my busy run at `ae78f56` reads
   FAIL. §7's "stalls shorter than the clip were not measured" is the case that
   still fails. Update the record with the fix and the new run.

The probe change in `996599b` is acceptable: it adds state prints and keeps the
same 1.0 s wall-clock wait and the same `_assert_opening_quiet` check (it also
rewrote one failure message, "Walking the arch carries…" → "The measure walks
through the Words arch").

## What holds / what I could not check

Holds: normal-case behavior unchanged (HUD probe, High's idle logs); no
double-speak or double-release path; no new hold-forever path; travel, cancel
and re-entry clear it; the long-stall case is fixed as High traced it.

Not checked: an idle run of `qa_opening_loop` by me (read from High's six logs);
any other zone's arrival or the ending/Storysong scenes under a forced stall;
real audio hardware (all runs Dummy); a re-run after the must-fixes.

## Commit

This file only: `docs/qa/658-audit.md`.
