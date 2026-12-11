# 179 — the start holds its speed when the machine is busy

The 178 finding was that control arrived in 7.6 s idle and 11.0-11.1 s with 8 of
12 cores busy. This piece found where the loaded time lives, took the sweep off
the blocking path, and measured the result six times.

**Where the time is.** Every stage roughly doubles under load — audio 597 -> 1,351,
ring 1,815 -> 4,041, labels 196 -> 313, hud 175 -> 294, previews 543 -> 1,119,
sweep 3,356 -> 7,155 — so it is the same work at half speed, not one slow stage.

**What did not work, measured.** A 2,600 ms ring cap, dropping the ring, cutting
preview frames from 24 to 6, warming only the first frame's glyphs, and a
1,500 ms budget on the warm frames each moved 4.1-5.0 s of cost from one stage to
the next. The cost is the first draw after the HUD text changes, and it lands on
whichever frame comes next.

**The fix.** Every warm frame goes through `_warm_frame()`, which stops awaiting
past a 0 ms budget, so the sweep asks for no frames at all and control is handed
over first. The draw then lands on a frame the child already has: 9.2 ms for the
first frame after control, 20.4 ms worst of the next eight.

**Result.** Idle 6,962 / 6,856 / 6,838 ms; loaded 9,769 / 9,847 / 9,810 ms. All
six pass the 10 s check with 20 checks and 0 failures. The relight is unchanged
(spread worst 8.47 / 10.15 / 11.33 ms, 0 frames over 22.2 ms), and the full suite
is green: `build/qa/179-suite1`, 64 entries, 3,020 PASS, `SUITE PASSED`.

**Not proven.** 8 busy loops are a proxy, not a busy desktop. No Ally run. The
warm work that moved after control was not hunted frame by frame for a new hitch.
