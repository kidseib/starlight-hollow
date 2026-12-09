# 11.22 — the five gates re-run on the stamped code

**Why**

BUILD.txt for `builds/2026-12-09_0050_11.24-ledge3-dev` said honestly that
chapter 1, chapter 2, resume, the route probe and the returns walk were measured
on `891200b`, before the press-catch change. The stamp's code is `4ada09a`. This
pass re-ran all five on `4ada09a` so the stamp's numbers belong to its own tree.
No source file changed, so the EXE and its SHA-256 are the same file.

**Measured on `4ada09a`**

| Gate | Result | Bar |
| --- | --- | --- |
| Chapter 1 `qa_opening_loop.gd` | **85.5 s**, 13 interactions, 9.1/min, payoff **17.19 ms**, **0 over of 1,465** samples; 34 checks, 8 failures — the seven known chapter-2 tail checks and the route max-step check (25.02 m at the teleport) | under 86 s |
| Chapter 2 `qa_chapter_two.gd` | **32/0**, 60 s | 32/0 |
| Resume, same save | **8/0**, 33 s | 8/0 |
| Route `qa_meadow_route.gd` | **39/0**, 95 s | 39/0 |
| Returns walk `qa_returns_walk.gd` | **44/0**, 188 s, reload `paid=3 discoveries=3` | 44/0 |

Suite on the same tree: **SUITE PASSED, 49 scripts, 2,593 PASS, 0 FAIL**
(`build/qa/24.suite`), `ledge_grip` 15/0. Budgets 2,500 / 22,000 untouched and
still red; note 108 untouched.

The chapter-1 payoff figure moved from 15.70 ms to 17.19 ms between runs, and the
sample count from 1,423 to 1,465. Both are under the 22.2 ms budget; neither is a
fixed constant.

**Part B did not ship**

No W-09 placeholder was replaced, so landmarks stay **6/10**. Two reasons, both
recorded rather than hidden:

- There is no Blender on this machine and no bundled copy, so an authored GLB
  would need a Blender install first. The project's Blender scripts
  (`tools/blender/build_w09_setpieces.py`) are the production path, not a
  fallback authoring route.
- The four remaining targets are counted in every status file but **not
  enumerated anywhere**. `docs/BACKLOG.md` says "four recorded targets remain"
  and the notes list only what was replaced. Before art starts, one pass must
  list the four by name and file, or a pass cannot know what it is replacing —
  and a new prop beside a placeholder is not a replacement.

**Open**

- Part B, with the four named first.
- No human visual, listening, controller, touch or child review of the ledge.
- The chapter-1 run's 8 failures are unchanged and known; they are not new.
