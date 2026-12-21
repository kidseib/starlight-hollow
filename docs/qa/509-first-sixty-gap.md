# 509 — the `first_sixty` 5.7 s gap, one green suite, and the Mossy zap

Start HEAD `882992f` (= origin), branch `godot-development`, 21 December 2026.

## 1. Run 2 from 508 (`build/qa/508-full2`, started 08:15 UTC on `ea44d4e`)

Process 9184 finished at 08:48:30 UTC. Its summary (`build/qa/508-full2/suite-summary.txt`):

```
entries=98
pass-lines=4622
fail-lines=0
exit=1
verdict=SUITE FAILED: 1 script(s)
```

The one failed script was `first_sixty` (`max_gap=5.7`). `bridge_cross` and
`hub_clarity` passed in it (logs agree with the focused runs). The summary line
reads `commit=882992f tree=dirty` because the 508 record commit was made while
run 2 was still going; the run itself started on the clean tree at `ea44d4e`.
So run 2 is the suite result for `ea44d4e`: 97 of 98 scripts pass, `first_sixty`
fails on the 5.7 s gap.

## 2. The cause of the 5.7 s gap

Measured, not guessed. A copy of `tests/first_sixty_smoke.gd` logged every frame
of route index 11–13 (`build/qa/509/ff_probe.log`). Around the gap:

- Every frame is 12–20 ms (`ms=12..20`). The child moves 0.113 m/frame at
  6.80 m/s the whole way (`speed=6.80 floor=true moved=0.113`). **There is no
  stall and no slow frame.**
- The gap is a long walk leg: from the interaction at (-6.66, 19.19) the driver
  walks east to pickup 11 at (16.7, 21.1) (index advances there at frame 1052
  without an interaction, because that orb was already taken), then 15.3 m back
  southwest to pickup 12 at (3.29, 12.03). That is about 38 m at 6.8 m/s, so
  5.7 s.
- Why the route changed: in 508 the orb `meadow:0` is saved the moment it is
  taken. The test's own direct verb check ("Walking through a pickup counts and
  answers") stands on `pickups[0]`, so that probe now leaves `meadow:0` in the
  save. The rebuild (`fun.queue_free(); _add_fun_pass()`) then restores that orb
  as taken, the route shrinks from 40 to 39 pickups, and every pickup shifts one
  index earlier. The pads/puffs along the way now land at different places, the
  last interaction before pickup 11 happens 6 m further west, and that walk leg
  reaches 5.7 s instead of the 504 baseline 4.6 s. With 40 fresh pickups the gap
  is 4.6 s again.

**Fix (`9082df3`)** in `godot/tests/first_sixty_smoke.gd`, before the rebuild:

```gdscript
fun.save.orbs.erase(pickup.key)
fun.save.write()
```

The test comment above the rebuild already says the direct verb checks must
not create artificial empty stretches in the timed route. The 5.0 s limit, the
60 s window and the 40-pickup sample are unchanged.

Real-clock headless runs of the edited test (`build/qa/509/first_sixty_fix1.log`,
`first_sixty_fix2.log`), no `--fixed-fps`:

```
SLOW_GAP: 4.6 s at route index 13 ((3.291229, 0.028588, 12.03022) after (-0.619605, -0.954642, 19.82739))
FIRST_SIXTY: seconds=59.99 frames=3600 reached=38/40 interactions=30 per_minute=30.0 max_gap=4.6
First sixty density smoke: 0 failure(s)
```

## 3. The green suite on the committed tree (`build/qa/509-full`)

Clean tree at `9082df3`, full `qa.ps1` run, started 08:49 UTC, finished 09:21 UTC:

```
suite run 2026-12-21 09:21:11 UTC
commit=9082df3fcd8709b9133923e4913ba257cfe13a0e
tree=clean
entries=98
pass-lines=4623
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`guard_fixture` is the one expected loud crash and counts as `ok`. `first_sixty`
in this run: `max_gap=4.6`, 30 interactions, 38/40, 0 failures.

## 4. The Mossy zap that did not save `meadow-sunbeam-mossy`

**Cause: the Leafwhisk was still in hand.** After the last vine tangle clears,
the card changes to "Zap Mossy Puff to wake the sunbeam" and the prompt to
"Click: zap Mossy", but the tool in hand was still the Leafwhisk the child used
for the vines. A click with the Leafwhisk out only swings it
(`explorer.gd`: `pending_zap` with `using_whisk` skips `current_target.zap()`),
so nothing landed. The 508 hand run had pressed Q for the vines and never
pressed it again. `qa_first_five.gd` knew this: it taps Q once more after the
rescue to get the Starbolt back; the game itself did not.

The save on disk confirms it: story has `mossy-home` (the rescue wrote it),
discoveries has no `meadow-sunbeam-mossy`.

**Fix (`fd520ce`):** `meadow.gd` `_on_rescue_cleared()` now puts the Leafwhisk
away if it is out (`explorer._switch_tool()`), so the hand holds the Starbolt
the card names. `qa_first_five.gd` checks the Leafwhisk is stowed and only taps
Q if it is still out. `opening_smoke.gd` has a new check "The Leafwhisk goes
back to the Starbolt after the rescue".

Focused checks after the fix:
- `tests/opening_smoke.gd`: 49 PASS, 0 failures (includes the new stow check and
  "Waking Mossy Puff earns the first sunbeam" through the real `puff_target.zap()`).
- `tools/qa/qa_453_mossy_puff.gd`: 46 checks, 0 failures.

**This commit is not covered by the full suite.** It came after the green run on
`9082df3`. The next piece should re-run the full suite before calling the tree
green.

### What I saw by hand on `fd520ce` (windowed D3D12, real keys and mouse, dev save)

- 09:23 UTC: launch, Play, arrival card "SUNBEAM MEADOW / Free Mossy Puff from the
  sleepy vines / ☀ 0 of 3 sunbeams lit". The saved `mossy-home` puts Mossy Puff at
  home; the three tangles rebuild at the sunbeam.
- Q, then walk by the tangles: all three clear with no click. The HUD Leafwhisk
  chip disappears by itself (the new stow), the card changes to "Zap Mossy Puff
  to wake the sunbeam / ☀ 0 of 3 sunbeams lit" while it still reads 0 of 3.
  Still: `build/qa/509/stills/01-vines-cleared-whisk-stowed-zap-mossy.png`.
- **Not reached by hand:** the click on Mossy Puff that saves
  `meadow-sunbeam-mossy`, and so 1 of 3, 2 of 3 and 3 of 3. I could not put the
  real mouse reticle on Mossy Puff at home with the input helper: the relative
  mouse steps turned the view in large, uneven jumps, and the developer console
  (`F10`) does not take typed text from the helper. Save after the run: rev 311,
  story still has `mossy-home`, discoveries still has no `meadow-sunbeam-mossy`.
  The zap chain after the rescue is proven headless (`opening_smoke`,
  `qa_453_mossy_puff`) but not by hand.

## 5. Proven and not proven

Proven:
- The 5.7 s gap is a 38 m walk leg, not a stall (frame log above).
- It came from the saved probe orb being restored as taken by the test rebuild;
  clearing that orb gives 4.6 s in two real-clock runs.
- One green full-suite verdict on the clean committed tree `9082df3`
  (98 entries, 4,623 pass lines, 0 fail lines, exit 0).
- Run 2 on `ea44d4e`: 97/98, only `first_sixty` failing.
- By hand on `fd520ce`: 0 of 3 arrival, three tangles cleared free with the
  Leafwhisk, Leafwhisk stowed by itself at the rescue, card then says zap Mossy.
- Headless on `fd520ce`: `opening_smoke` 49/0, `qa_453_mossy_puff` 46/0.

Not proven:
- The full suite on `fd520ce` (HEAD).
- By hand: zapping Mossy Puff at home, the trail sunbeam, the golden bud, 3 of 3.
- The trail/golden-bud steps were not done by hand in 508 either.

## 6. Next piece

1. Run the full suite once on `fd520ce` (HEAD) to confirm green.
2. The live play test of the next build from Sunbeam Meadow through Letterleaf
   Grove, Tallybrook Falls, Storysong Glade, Pattern Peaks, Lantern Hollow and
   Pebblecount Cove, with the water rule ("Open water is not walkable; the bank
   edge stops the child softly.") checked in each land, and the Meadow opening
   finished by hand from 0 of 3 to 3 of 3.
