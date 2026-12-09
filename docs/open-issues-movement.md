# Open issues — movement numbers that disagree

Found by the newly installed level-design skill against the Meadow. None of
these is changed in this pass. Each needs its own measured pass: decide whether
the script, the note or the probe is wrong, then make the game and the documents
say the same number.

| # | Where the numbers disagree | Values | What to settle |
| --- | --- | --- | --- |
| 1 | Jump height: note 112 vs `explorer.gd` vs the probe | **2.31 m** (note 112) / **1.66 m** (script constant) / **2.08–2.11 m** (probe peak) | One jump-arc measurement on flat ground, from the same code path the child uses, and one number in the note. |
| 2 | Glide speed: docs vs code | **7.62 m/s** (note) / **7.8 m/s** (`GLIDE_CARRY`) | A timed glide over a marked 20 m line; publish the measured speed. |
| 3 | Ledge collider vs the stone it must grab | collider **2.05 m** wide and 1.85 m deep against a stone **1.90 m** wide and 1.7 m deep (`ledge_shelf.gd`) | The collider stands about **7.5 cm proud on each side** of the stone it wraps, so the child can stop up to 7.5 cm from the face he must grab. |
| 4 | Grab reach: note vs code | **0.45 m** (note) / `GRAB_OUT_MIN` **0.05** | State the real reach window and test it from the ledge. |

**Which one hurts the game most: #3, the ledge collider.** A child who stops
7.5 cm short of the face he must grab cannot finish the ledge beat. The other
three are numbers that mislead the next agent; this one is a verb that can fail.
It is still left alone this turn, as instructed.
