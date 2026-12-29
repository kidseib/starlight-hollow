# 662a — audit of piece 661 (`fix(661): never hold an ending line behind the caption`)

Date: 2026-12-29. Scope: read-only audit of commit `aff1bea` on
`godot-development`. No game file was changed. Every code line below was read
with `git show aff1bea:<path>`, not from the working tree. The one probe run in
§5 ran while the working tree was clean at `aff1bea` (`git hash-object
godot/world/meadow.gd` = `70f16e61c20f13c25c31cbdb553aac157aaf8eb1` =
`git rev-parse aff1bea:godot/world/meadow.gd`, before and after the run). The
probe script and its log stayed in the system temp folder and are not committed.

Verdict: **GO for 661 in build 11.118**, with two remaining line-drop paths that
661 does not close (both exist in 11.117 as well; neither is a regression of
661). Details in §1 and §2.

## 1. `_hold_clip_allowed()`: what may hold, what may not, and the flag order

Code at `aff1bea`, `godot/world/meadow.gd:1703`: the ended clip must be one of
three families, else the hold is refused:

| allowed (may keep the caption card) | source |
|---|---|
| every `opening-*` clip (e.g. `opening-lantern-words`) | `ended.begins_with("opening-")` |
| the seven zone lantern owner lines: `moss-light-meadow`, `moss-light-grove`, `tally-light-falls`, `tally-light-peaks`, `boat-light-words`, `boat-light-cove`, `moss-light-hollow` | `_is_zone_lantern_clip` ← `IslandRuntime.ZONE_LANTERNS[zone]["light"][0]` |
| the current island's story intro, `island.definition.story.intro[0]` (e.g. `story-words-arrive`) | `_is_zone_intro_clip` |
| no stream at all (`ended == ""`) | rule probe only (see below) |

| refused (never held) | examples |
|---|---|
| Star Tree wake and ending lines | `line-e236523d` (ending), `chapter94-invite`, Honey's after line `honey-it-s-warm-…`, `event-key-turn` |
| `_begin_ending` lines | `story-tree-finale`, `line-08178097` (thanks) |
| seven-lantern story ending | `moss-ending`, `boat-ending-one`, `boat-ending-two` (also blocked by `story_ending_active`) |
| Storysong scene lines | `story-grove-bramble-nap` (character beat), other `story-*` (not the current island's intro), `call-site-*` quips, `chapter93-story-guide`, `story-festival` |
| zone leave lines | `moss-leave-*`, `tally-leave-*`, `boat-leave-*` |

The `ended == ""` allow is reachable only in the 659 rule probe (no voice
stream). In play, `_finish_recording()` without `skip_hold` is called only from
`voice.finished`, which needs a stream; the two other call sites
(`_finish_chirp`, `_caption_hold_process`) pass `skip_hold = true`, so they never
call `caption_hold_needed()`. `caption_hold_needed()` is called only at
`meadow.gd:1668` and `:1760` (checked with grep on `aff1bea`).

### Can an ending line reach the hold? No. Exact flag order:

- **Star Tree wake** (`_wake_star_tree`, `meadow.gd:4999`). `story_ending_active`
  is never set here. Order: `progress.ended = true` → `progress.write()` →
  `_update_tree()` → `_refresh_status()` → `_celebrate(sockets)` →
  `honey.region = "after"` → `mossy_creature.react(...)` →
  `_record(catalog.lines.ending)` (ending clip plays) → `queued_recording =
  catalog.finale.lines.invite` → `star_finale.after()` → `_speak_after()` →
  `narrated.emit(WAIT …)` → `_record` → `line_queue.append`. When the ending
  clip ends, `caption_hold_needed()` sees `story_ending_active == false` but
  `_hold_clip_allowed()` refuses `line-e236523d`, so it returns false and
  `_finish_recording` pops `invite` at once. The key line before it
  (`event-key-turn`) is refused too, and nothing waits behind it.
- **`_begin_ending`** (`meadow.gd:4975`): `_record(story-tree-finale)` →
  `queued_recording = thanks`; both refused the same way.
- **Seven-lantern story ending** (`_begin_story_ending`, `meadow.gd:5217`):
  `story_ending_active = true` is the first statement after the guard, then
  `story_ending_plays += 1`, marks, `progress.story["story-ending"] = true`,
  `progress.write()`, `print`, and `_run_story_ending.call_deferred()`. The
  ending's own lines (`moss-ending`, `boat-ending-one/two`) are recorded only
  inside `_run_story_ending`, afterwards. The last lantern line
  (`moss-light-hollow`) **is** an allowed clip, so the only thing that stops a
  hold at its finish is `story_ending_active` — and that is set on the same
  call stack: `ZoneLantern._pay()` (`zone_lantern.gd:336-337`) does
  `lit.emit(zone, line)` → island_runtime lambda → `narrated.emit(line)` →
  `_on_island_narrated` (synchronous, `meadow.gd:1994`) → `_record` → `_speak`
  (voice starts), then `relit_beat.emit` → island_runtime lambda →
  `_on_relit_beat` (`meadow.gd:5195`) → `_begin_story_ending("relit")` →
  `story_ending_active = true`. No frame passes between the two emits, so
  `voice.finished` for the lantern line always arrives after the flag is true.
  The ending from a save (`_process`, `meadow.gd:2390`) sets the flag before
  `_run_story_ending` as well.
- **Re-entry**: `_wake_star_tree` returns if `progress.ended`; `_begin_story_ending`
  returns if `story_ending_active or progress.story_ending_done()`;
  `_return_to_title_from_ending` clears both hold flags and
  `story_ending_active`.

## 2. An owed hold: can it stay owed forever, or drop the queued line?

`caption_hold_owed` is set only in `_caption_hold_process` when a pending hold
meets `blocked` (explorer inactive, or `hud.modal_open()`). Paths:

| path | effect on an owed hold |
|---|---|
| stays blocked (pause, Codex, book, settings) | owed stays true; `_process` returns early; state frozen, nothing dropped. Not lost, only frozen while the child is in the menu. |
| resume, card back, caption still long, clip allowed | `caption_hold_needed()` sets pending = true, owed = false (re-armed), then releases at the tail |
| resume, captions off | owed = false, `_finish_recording(true)` → queued line pops and speaks (voice only, no caption) |
| resume, caption at or below its tail | owed = false, `_finish_recording(true)` → pops in order |
| resume, card not yet visible | returns for a frame; the HUD draws the card on its first resumed frame (seen in 661 probe D: `card=true` after resume) |
| ending start | pending is released on the next `_process` by the `story_ending_active` clause with `_finish_recording(true)`. Owed cannot be true while the child is active; if a pending/owed state met the `_process` ending start, `_cancel_narration` in the ending's travel clears it |
| `_speak` / `_cancel_narration` / `_return_to_title_from_ending` | both flags cleared |

The release call `_finish_recording(true)` never drops a queued line: it
replays `cut_line` if it belongs to the holder, else pops `queued_recording`,
else pops `line_queue` front. The only early `return` without a pop is the 382
opening-arc rule (`_opening_arc() and not progress.opening_ready()` with an
opening voice clip): the queue waits for the next opening cue. That rule is old
and unchanged by 661.

## 3. `_finish_chirp()` now calls `_finish_recording(true)`

No chirp's queued line is dropped. `skip_hold` skips only the
`caption_hold_needed()` check; the rest of `_finish_recording` (cut-line replay,
`queued_recording`, `line_queue`, the 382 rule) is the same code. The one
difference is that a chirp timer firing in a stalled frame no longer arms the
659 hold (whose ended clip can still be an older `opening-*` stream), so a line
waiting behind a chirp plays at the chirp timer instead of waiting for the
caption tail. That equals 11.117, where no hold existed.

## 4. Does the 659 opening behaviour still hold?

- Words arrival clip `opening-lantern-words` is allowed (`opening-*`), so the
  caption still holds to its 0.35 s tail and the guide plays once after it. In
  the 661 record's runs: busy2 (hold 5.67→0.35, guide at 6.433), busy3 (5.67→0.33,
  guide 6.318), busy4 (5.68→0.34, guide 6.708); busy1 failed for the
  pre-existing `_story_intro()` direct-speak path (long travel frame ends the
  clip before `_story_intro` runs), which 661 does not touch. The 659 hold probe
  read 24 checks / 0 faults after 661 (`HOLD659 done fails=0`, 661 record).
- The guide clip `chapter93-story-guide` is itself refused by 661. In the 659
  record the guide is the line after the held caption, so this fits its scope;
  the only difference from 659 is that a stall at the end of the guide with a
  line waiting behind it would no longer hold the guide's caption by its tail
  (the waiting line plays at once). Not seen in idle or busy logs; I did not
  re-run an idle opening loop in this audit.

## 5. Storysong scene under a forced stall — measured

Temporary probe (headless, Dummy audio, 5000 ms busy wait), on the clean
`aff1bea` tree: travel to Grove, call the real character beat
`island.character_beat.zap()` → clip `story-grove-bramble-nap` (caption "I was
not asleep. I was inspecting the inside of my eyelids. Very thorough."),
immediately record a WAIT line behind it (`chapter93-story-guide`), stall
inside the beat line, watch 10 s.

Result (10 checks / 2 failures, both in the separate E test below; F passed
all 6):
- `F_zap hold=false owed=false … clip=story-grove-bramble-nap queued=[] line=[]`;
  `F_queued … line=["chapter93-story-guide"]`;
  `F_stall_f1` and `F_stall_f2`: `hold=false owed=false … ct=5.58 … line=["chapter93-story-guide"]`;
- `F stall_done=true saw_hold=false`;
- `F played=["story-grove-bramble-nap.ogg", "chapter93-story-guide.ogg"]`,
  `F counts beat=1 wait=1 idx beat=0 wait=1`;
- captured captions: the beat caption, then the waiting caption.

So the hold never armed during a Storysong scene line under a stall, and the
waiting line played once, after it. Other Storysong scenes (oddities, keepsake,
quest, fun pass) were not driven; they share `_record` → `_speak` and the same
refusal, but stay unmeasured.

## 6. Paths found where a line can still be dropped (pre-existing; not introduced by 661)

1. **A cut line while an ending line plays drops `invite` / `thanks`.**
   `_speak` (`meadow.gd:1428`) clears `queued_recording` for every non-forced,
   non-owed-prompt line. The 408 guard `_parked_story_waits()` only protects a
   parked line whose clip `_is_story_clip()` accepts; `chapter94-invite`,
   `line-08178097` and Honey's after line are not in that set, and the ending
   clip `line-e236523d` is not either. Measured (probe E, same temp run, no
   stall): right after `_wake_star_tree()`, while `line-e236523d` played
   (`queued=[chapter94-invite] line=[honey-…]`), record a real cut line
   (`call-site-73fe2768`):
   `E_zap … queued=[] … cut=[line-e236523d]`; `E counts ending=2 invite=0`;
   `E played=[line-e236523d, call-site-73fe2768, line-e236523d, honey-…]`.
   Invite is lost and the ending line is cut and replayed once. The same shape
   applies to `_begin_ending` / `thanks`. This path exists in 11.117 too (that
   clear predates 659). The 661 probe A/B did not catch it because it injects
   the zap only when the hold has parked the line, not while the ending line is
   still playing. Fix direction for a later piece: let `_parked_story_waits()`
   / the clear in `_speak` protect a line parked while `progress.ended` or
   `story_ending_active` is true.
2. **Ending travel cancel** (`meadow.gd:5324-5330`): if the ending starts on
   another island, `_run_story_ending` waits for the last lantern line up to
   4.5 s (`_story_ending_wait_voice`), then `_travel("meadow", true)` →
   `_cancel_narration` clears `queued_recording`, `line_queue`, `cut_line` and
   stops the voice. A line queued behind the last lantern line can therefore be
   played during the wait and cancelled if it runs past 4.5 s (read from code,
   not measured; nothing normally waits behind that line).
3. Opening arc rule 382: a queue front waits for the next opening cue when an
   opening voice clip ends before `opening_ready()` (by design, unchanged).

## 7. Rule: GO or NO-GO for 661 in 11.118

**GO.** 661 does what it claims: the 659 hold can no longer arm on an ending
line, a re-entry, the Star Tree wake, a chirp or any non-arrival line, and an
owed hold releases instead of sticking. The ending stall probe reads 23/0 and
the 659 rule probe 24/0; the busy opening runs keep the Words hold. The drop
paths in §6 are older than 659 and 661 does not widen them.

What the child hears differently from 11.117:

- Normal play (no stall, no zap): nothing. Ending, invite, thanks and Honey's
  after line play in the same order as 11.117. The only 11.118 change over
  11.117 on the golden path is the 659 arrival-caption hold (the caption stays
  for its display time), which 661 leaves as it was.
- Stalled frame at the end of an ending line: 11.118 plays the queued invite /
  thanks at once, the same as 11.117. (659 alone would have delayed it by up to
  the caption timer, about 5 s, and a zap in that gap would have dropped it.)
- Storysong scene lines and other non-arrival lines: never held, so never
  delayed behind a caption.
- If a cut line lands during the ending line, the child still loses the invite
  and hears the ending line twice, exactly as in 11.117 (§6.1).

## 8. What stays unproven

- Real audio output and a real GPU hitch; Dummy audio and a forced 5000 ms busy
  wait were used.
- Path 2 in §6 (ending-travel cancel) was read from code, not driven.
- Storysong scenes other than the Grove character beat were not measured.
- Honey quips and lesson/zap cut lines during the ending line were driven only
  by injecting the real `call-site-73fe2768` line through `_record`, not by a
  real controller zap.
- No idle opening loop, smoke set or full suite was re-run for this audit; the
  661 record's runs are the reference.
