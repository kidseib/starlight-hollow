# 279 — the hold owns the reveal: mechanism added, the covering still does not hold

**Verdict in one line: the route is back to pass 47 / fail 0 and the veil is 2,445 ms,
but in the clean run the two stalls landed OUTSIDE the two holds (36.31 s against a
hold at 44.03 s; 40.34 s against a hold at 80.05 s). The fix is not delivered.**

## 1. What was built

The hold now owns a release point. `explorer.gd`:

- `signal hold_release(beat)` and `hold_released`, fired once per hold when
  `1.2 − hold_time >= 0.45 × 1.2`, i.e. **0.45 s after the hold opens**.
- It prints `HOLD279 release beat=<beat> at=<s>` so the log proves the moment.
- `begin_hold()` resets `hold_released`, so each hold releases exactly once.

`meadow.gd`:

- `_release_reveal(beat)` is connected to `explorer.hold_release`. It prints
  `HOLD279 reveal beat=<beat> at_ms=<ms>` and, for `practice-ring`, makes that
  lesson's `practice_ring` visible.
- **For the bud there is no separate visibility to release.** The bud is part of
  the built world and its light belongs to the opening quest; nothing hides it
  before the beat. So for the bud the release is the shot itself and nothing else.
  That is said plainly here rather than claimed as a fix.

## 2. What was tried and reverted inside the piece

**The ungated ring loop.** The brief asked to drop the `solved` gate. Dropping it
also dropped the `hold_ring_done` guard in the same edit, so the hold reopened on
every step it could: **hundreds of `HOLD277 begin beat=practice-ring` lines**, each
cancelled by input in ~0.4 s, the route stretched past 128 s, and the bud hold
moved from ~34 s to **57.58 s**. Reverted to 277's gate.

**The 6.6 m bud trigger** (opened earlier so the release would land inside the
shot) was reverted with it, back to 5.2 m.

## 3. The five-run proof: not delivered

The five runs were started (r1 immediate, r2 after 20 s, r3 after 45 s, r4 and r5
immediate). **They were invalidated by my own error:** r1 ran with the ungated ring
loop, producing hundreds of holds, and the remaining runs were still running when
the revert run started, so the desktop was under two QA processes at once — the
revert run read veil 5,241 ms, control 9,031 ms and frames of 3,099 and 3,880 ms.
I stopped the job and killed the leftover QA processes, then took one clean run.

**So there is no five-run set with offsets. There is one clean run, and its numbers
say the covering fails.**

## 4. The one clean run (`build/qa/279/final`, `-Extra "--qa-trace"`, no env switch)

| reading | value |
|---|---|
| route | **pass 47 / fail 0** (rule 3 restored) |
| veil | **2,445 ms** (under 2,500) |
| control | 6,228 ms |
| holds | **2** (bud, ring) — no repeats |
| bud hold | opens **44.03 s**, release 46.59, ends 47.24 (`reason=time`) |
| bud stall | **36.31 s, 1,059.0 ms** — outside the hold |
| ring hold | opens **80.05 s**, release 80.56, ends 81.21 (`reason=time`) |
| ring stall | **40.34 s, 1,017.0 ms** — outside the hold |

**Both holds opened 7–40 s after their stall.** The holds are well behaved (one
each, 1.2 s, self-ending, no repeats). They are simply in the wrong place in this
run: the walk reached 5.2 m of the bud at 44 s when in 277 it reached it at 33.6 s.

## 5. Targets, unchanged and not raised

Bud **1,059.0 ms**, ring **1,017.0 ms**, reveal frame ~1,017 ms; worst first-60-s
frame **1,059.0 ms** against a 100 ms goal. `physical_carry` under 100 ms.
`beat_gate_pass` 22.2 ms / 1 bar untouched.

**Covered is not fixed.** And this piece did not even cover: stall 36.31 s, hold
44.03 s; stall 40.34 s, hold 80.05 s.

## 6. Stills and suite

**Not taken, not run.** The piece spent its time on the ungated-loop regression and
its revert. The nine stills from 274/276 stand; the two hold stills do not exist.
There is still no suite result after 278 stopped at 15 of 71 logs.

## 7. What the next piece must do first

The holds are in the wrong place by 7–40 s, and the difference between 277's run
and this one is the **walk time to 5.2 m**. The trigger reads the distance, so the
only reasons for a 10 s shift are the walk pace or a delay before the walk starts.
**Measure that first**: print the child's distance to the bud every 0.5 s from
`explorer.active` (the probe in this file already prints the ring distance) and
compare the two runs line by line. Do not move the radius again until the distance
curve is on the page.
