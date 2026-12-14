# 278 — the ring gate measured, two gates tried, both reverted

**What this piece set out to do:** stop guessing at the ring trigger, print what is
true at 39.5 s, key the beat on that. **What it found:** the state 277 gated on is
never true on the arrival, and the two gates that are true there both cost the
route its timing. Both were reverted. **The ring beat still fires late.**

## 1. Job 1: the probe, and what is actually true at 39.5 s

`_reveal_holds()` now prints, when `STARLIGHT_QA_RING_PROBE=1`, on every physics
step within the ring's neighbourhood: the child's distance, `lesson.solved`, the
lesson id, how many lessons the zone has, how many are solved, and whether the
hold has fired. The switch prints `HOLD277 probe=on` once, so the run proves it.

Probe run, walking into the ring at 3.8 m:

```
HOLD277 probe dist=12.9 solved=false id=meadow-color lessons=1 solved_count=0 fired=false
HOLD277 probe dist=9.7  solved=false id=meadow-color lessons=1 solved_count=0 fired=false
HOLD277 probe dist=6.8  solved=false id=meadow-color lessons=1 solved_count=0 fired=false
HOLD277 probe dist=4.7  solved=false id=meadow-color lessons=1 solved_count=0 fired=false
HOLD277 probe dist=3.8  solved=false id=meadow-color lessons=1 solved_count=0 fired=false
```

**`lesson.solved` is false on every step of the replay's approach, and
`solved_count` is 0 for the whole walk.** The board is marked solved only after
the round the player is walking into. That is why 277's `solved` gate fired at
68.7 s instead of 39.5 s: **the gate is not distance and it is not radius — it is
a flag that is simply not set yet.** 277 was right to stop widening; there was
nothing there to widen.

## 2. The two gates that are true there, and why neither shipped

**Gate A — every approach (4.5 m, re-armed past 6.5 m).** The beat fires on the
ring, but it also fires inside the *first* lesson, freezing the child mid-round:

| reading | 277's last run | Gate A run |
|---|---|---|
| control | 5,751 ms | **8,092 ms** |
| veil | 1,981 ms | **4,304 ms** (over the 2,500 ceiling) |
| route | pass 47 / fail 0 | **pass 46 / fail 1** |
| ring holds | one, late | four, each cancelled by input in ~0.4 s |

**Gate B — the second visit to the board** (per-lesson visit counter, so the
replay is the trigger). This one does not touch the first lesson, but it moved the
whole run:

| reading | 277's last run | Gate B run |
|---|---|---|
| bud hold | opens 33.63 s | opens **44.74 s** |
| bud stall | 35.52 s, inside the hold | **36.21 s, outside it** |
| veil | 1,981 ms | **2,686 ms** (over the ceiling) |
| route | pass 47 / fail 0 | **pass 46 / fail 1** |

**Both gates were reverted.** The tree now carries 277's gate exactly, plus the
probe, which is off unless asked for.

## 3. What this means for the bud beat, honestly

**The bud covering is timing-dependent, and this piece saw it miss.** 277 covered
its stall three runs out of three; in Gate A's run the bud hold opened at 60.97 s
against a stall at 38.75 s, and in Gate B's run at 44.74 s against a stall at
36.21 s. A hold that is opened by a distance while a QA script drives the walk at
its own pace will not always arrive 0.4–0.5 s before the heavy frame. **Covered in
277's three runs; not covered in this piece's two disturbed runs.**

## 4. Numbers from this piece's runs (all reverted trees, said plainly)

| run | bud frame | ring frame | worst first 60 s | veil | route |
|---|---|---|---|---|---|
| probe | — | 39.49 s, 971.0 ms | — | 1,981 | pass 47 / fail 0 |
| Gate A | 38.75 s, 1,021.9 ms | 42.76 s, 1,013.2 ms | 1,021.9 ms | **4,304** | pass 46 / fail 1 |
| Gate B | 36.21 s, 1,003.2 ms | 40.21 s, 989.4 ms | 1,003.2 ms | **2,686** | pass 46 / fail 1 |

`physical_carry` stays under 100 ms, `beat_gate_pass` stays 22.2 ms / 1 bar and is
untouched. **Targets are not met and were not raised: bud ~1,000 ms, ring ~990 ms**
against a 100 ms goal. **Covered is not fixed** — and in this piece even the
covering is not proven, because the two trees that tried a new ring gate moved the
bud hold away from its stall.

## 5. The suite

`build/qa/278-suite` was started on the reverted tree (277's gate + the probe).
Its position at the stop is recorded in `MISSION_STATE.md` and in the commit
message; it is not claimed as green unless `suite-summary.txt` says so.

## 6. Stills: not taken

The piece spent its time on the ring gate and its two reverts and on the suite.
The nine stills from 274 and 276 stand (meadow start, reveal stand, market, six
group pairs). **The two hold stills do not exist**, and the three standard stills
were not re-taken on this tree.

## 7. The exact next step

The ring beat cannot be opened by `solved` (never set in time) and must not be
opened by the first approach (it breaks the lesson). The thing that is both true
at the replay and absent on the first visit is **the replay ring itself becoming
visible** — `lesson.practice_ring` is created when the board is solved, so the beat
should key on `lesson.practice_ring.is_visible_in_tree()` **and** on a distance
that is measured to the ring, not to the board. Measure the ring's own
`global_position` against the child on the replay walk with the probe first, then
gate on it — that is one probe run, not a guess.
