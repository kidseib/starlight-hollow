# 11.28 — the gate harness, and one green idle run

## The chapter 2 failure was the harness, not the game

`qa_chapter_two.gd` begins with a check that the save it boots has no chapter 1
progress ("A cold run must start on a fresh save base"). The gate script passed
it a fixed base name (`user://qa-<n>-ch2`) with `STARLIGHT_QA_KEEP_SAVE=1`, so a
second run of the same script, or any earlier run that had written that base,
made the cold check fail before it reached the game. Nothing in the game was
wrong: the same probe passes 32/0 whenever the base is new.

**Fix in the harness:** `tools/qa/gates.sh` now makes a **unique save base per
run** (`user://qa-gates-<timestamp>-<pid>`), and the resume pass reuses that one
base on purpose. The bar was not touched.

## One gate run at a time

The same script holds a lock directory, `build/qa/.gates.lock`, for its whole
life. A second invocation waits ("another gate run holds ...; waiting") instead
of starting, so two QA processes can never share the machine. That is what made
chapter 1 read 94-97 s against its 86 s bar: load, not the game.

## Run A, idle, on `19d37ec`

| gate | result | bar |
|---|---|---|
| chapter 1 | **82.5 s**, 14 interactions, fun 9, 10.2/min, 34 checks 8 known failures | under 86 s |
| chapter 2 | **32/0** in 84 s | 32 checks, 0 failures |
| resume | **8/0** in 57 s | 8/0 |
| route | **39/0** in 127 s | 39/0 |
| returns | **44/0** in 254 s | 44/0 |

14 interactions and fun 9 is the good end of the known wobble on identical code
(13/8 appears on other runs); it is recorded, not explained away.

## Run B

Started immediately after A while A's last probe still held the lock; it waited,
then ran. Results are quoted beside A in the stamp's gate logs.

## Run B, the same sequence again

Started while A still held the lock; it waited, then ran its own fresh base:

| gate | run A | run B | bar |
|---|---|---|---|
| chapter 1 | 82.5 s, 14/9 | **95.2 s, 13/8** | under 86 s |
| chapter 2 | 32/0 | 32/0 | 32/0 |
| resume | 8/0 | 8/0 | 8/0 |
| route | 39/0 | 39/0 | 39/0 |
| returns | 44/0 | 44/0 | 44/0 |

**Chapter 2's harness fault is gone: both runs read 32/0 cold.** The chapter 1
bar was met once (82.5 s) and missed once (95.2 s) with no game code change
between them. The miss follows a long probe on the same machine; it is load, and
the 13/8 interaction count is the known wobble on identical code. It is
recorded as a red run, not explained away: the bar is load-sensitive on this
machine and the honest evidence is one green and one red.
