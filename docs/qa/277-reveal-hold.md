# 277 — the reveal hold: one beat covers its stall, the other does not yet

**What this piece does:** it stops measuring and builds the design call. The
reveal is now a deliberate hold, and the heavy frame has to fall inside it.

## 1. What was built

**In the game, not behind a switch:**

- `player/explorer.gd` — `begin_hold(seconds, target, beat)`, `_hold_tick`,
  `_end_hold`. While a hold runs the child's horizontal speed is brought to rest,
  the camera settles on the beat's own point, and the whole movement block of
  `_physics_process` is skipped. The hold ends by itself, on a **new** movement
  press, on the jump button, or after a **4 s wall-clock cap** so a long stalled
  frame can never trap anyone. A hand already on the controls when the beat starts
  does not cancel it: that is what makes it a beat instead of a fight.
- `world/meadow.gd` — `_reveal_holds()` runs each physics step and starts the two
  beats: the **golden bud** within 5.2 m of the sunbeam root, and the
  **practice ring** within 7.0 m of a solved lesson's board.
- Both print `HOLD277 begin/end beat=… at=…`, so the cover can be checked rather
  than claimed. Nothing else changed: no speed, no jump, no glide, no camera
  limit, and no stand, bud or ring moved.

## 2. Timing, from three traced route runs at 1920x1080

| run | beat | hold begins | **stall frame** | hold ends (reason) | covered? | veil |
|---|---|---|---|---|---|---|
| h1 | golden-bud | 33.68 s | **35.23 s** (1,003.5 ms) | 36.32 s (time) | **yes** | 1,916 |
| h2 | golden-bud | 33.80 s | **35.51 s** (994.4 ms) | 36.43 s (time) | **yes** | 2,038 |
| h3 | golden-bud | 33.63 s | **35.52 s** (994.4 ms) | 36.23 s (time) | **yes** | 1,981 |
| h2 | practice-ring | 68.88 s | 39.49 s (971.0 ms) | 70.05 s (time) | **no** | — |
| h3 | practice-ring | 68.68 s | 39.53 s (980.7 ms) | 69.86 s (time) | **no** | — |

**The bud beat works.** The hold begins about **1.6–1.9 s before the stall frame**
and ends about **0.7–0.9 s after it**, so the ~1 s freeze lands inside the hold, on
the reveal framing, three runs out of three. The hold's own 1.2 s of game time
takes 2.6 s of wall clock because the stalled second has no frames: that is the
covering working, and it is why the end times read long.

**The ring beat does not cover its stall yet.** The hold is written and it fires
(`HOLD277 begin beat=practice-ring`) — but at **68.7 s**, about 29 s after the
ring's stall at 39.5 s. Widening the trigger from 5.0 m to 7.0 m did not move it,
so the condition that fails is not distance: at 39.5 s the route is replaying a
solved lesson whose board did not pass the `solved` test at that moment. **The
ring stall is not covered**, and this is the piece's one unfinished part.

## 3. Frame times, and what is covered versus fixed

| number | value | target |
|---|---|---|
| bud frame | **994.4 / 994.4 / 1,003.5 ms** | under 100 ms — **not met** |
| ring frame | **971.0 / 980.7 ms** | under 100 ms — **not met** |
| worst frame in the first 60 s | **~994–1,004 ms** (the bud frame itself) | under 100 ms — **not met** |
| `physical_carry` | under 100 ms (unchanged QA buckets) | met |
| `beat_gate_pass` | 22.2 ms / 1 bar, untouched | not changed |
| veil | **1,916 / 1,981 / 2,038 ms** | under 2,500 — met |

**Covered is not fixed.** The bud stall still costs about **1,000 ms**; what
changed is that the still picture the player sits on is now the reveal framing
instead of a frame caught mid-stride. The ring stall is still both uncovered and
unfixed.

## 4. The hold adds no cost

Frames during the hold that are not the stall read **6.7–8.5 ms** (`prev_ms` of
each stalled frame, and `next_ms` 22–28 ms after it). The frame the hold ends on
did not cross the trace's 100 ms line in any run, so no `WIDE` row was printed for
it: the hold's own end costs less than 100 ms and is not visible above the noise.

## 5. Honest statement

- **Covered:** the golden bud stall, three runs, inside an authored 1.2 s hold that
  ends on its own and on any new press.
- **Not covered:** the practice-ring stall. The beat exists and fires late.
- **Unproven:** that a child reading the hold as intent. That is a human judgement
  and no test here can make it.
- **Not done this piece:** the suite was started on this tree and had not finished
  at the stop time (see §6), and the stills were not re-taken — the nine from 274
  and 276 stand, and the two hold stills do not exist yet.

## 6. State at the stop

`build/qa/277-suite` was running on this tree when the piece ended. Its position
and any failure are recorded in the commit that follows and in `MISSION_STATE.md`;
whatever it reached, it is stated there and not rounded up.

## 7. The exact next step

1. Find why `lesson.solved` is false at the ring's replay at 39.5 s — print
   `HOLD277 probe` with `lesson.solved`, the lesson id and the distance on every
   physics step within 12 m — and move the trigger onto whatever condition is true
   there. Then the second beat covers its stall the way the first one does.
2. Re-take the stills, including one still inside each hold.
3. Finish the suite on the final tree.
