# 303 — the test gate that was owed: the full suite, to the end

14 December 2026, `godot-development`, start HEAD `dff6413`, end HEAD `5953f2a`.
One job: a real, complete suite result. Nothing else was changed — no build, no
seal, no renderer setting, no material, no environment.

Command, both runs, from the repository root, on a clean tree:

```bash
powershell -NoProfile -ExecutionPolicy Bypass \
  -File godot/tools/qa/windows/qa.ps1 -Out build/qa/<fresh-dir>
```

## The total, to 72 of 72

| Run | Tree of run start | Logs | PASS lines | FAIL lines | Exit | Verdict | Logs at |
|---|---|---|---|---|---|---|---|
| 303-a, `build/qa/303-suite` | `dff6413`, clean | 72 | 3,276 | 1 | 1 | SUITE FAILED | 19:56:34 UTC |
| 303-b, `build/qa/303b-suite` | `5953f2a`, clean | 72 | 3,277 | 0 | 0 | SUITE PASSED | 20:16:12 UTC |

Both summaries are the runner's own `suite-summary.txt`, written by the suite,
not typed by me:

```
# 303-a
commit=dff6413  tree=clean  entries=72  pass-lines=3276  fail-lines=1  exit=1
# 303-b
commit=5953f2a  tree=clean  entries=72  pass-lines=3277  fail-lines=0  exit=0
```

My own recount over the 72 log files agrees: `grep -h '^PASS'` = 3,277 and
`grep -h '^FAIL'` = 0 for 303-b. The one failure of 303-a is the next section.

## The one failure, and its verdict

**`island_hours` — line 642: "The Cove stage batches exactly 449 authored source
meshes (got 495)". Verdict: the check is wrong (a stale pin), explained and
fixed. Nothing in the game was wrong.**

What the check does: after the Cove island builds, it adds up the
`static_batch_sources` meta on every batch root and pins the sum at 449. Every
guard beside it still passed in the failing run: the stage art is merged to
**39 draws** (ceiling 60), **573** authored stage meshes remain, every source is
alive, every merged surface uses a source material, and opening and closing a
merged mechanism still toggles.

Why the count moved — measured, not inferred. Piece 299 baked non-uniform
scales into the batch (`world/static_geometry_batch.gd`, vertices by the
transform, normals and tangents by its inverse-transpose) and piece 301 kept
that bake, removing only 299's flat merge. With the bake on, 46 more authored
props merge. A/B on one tree, one script:

```bash
# bake refused (pre-299 behaviour)
STARLIGHT_QA_NO_BAKE_SCALE=1 <godot> --headless --audio-driver Dummy \
  --path godot --script res://tests/island_hours_smoke.gd
# PASS: The Cove stage batches exactly 449 authored source meshes (got 449)
# 39 draws, 0 failure(s)

# shipped path
<godot> --headless --audio-driver Dummy --path godot \
  --script res://tests/island_hours_smoke.gd
# PASS: The Cove stage batches exactly 495 authored source meshes (got 495)
# 0 failure(s)
```

So the number is 449 without the bake and 495 with it, and the difference is
inside the mechanism 299 changed on purpose. The suite never reached this check
after 299: piece 301 stopped at 23 of 72 logs (in `crown_density`, which it
then fixed) and 302 stopped at 4 of 72, so the pin sat stale for four pieces.

The fix, in `godot/tests/island_hours_smoke.gd`: the pin now reads **495**, with
a six-line comment naming 299, 301, the A/B and the reason the number moved.
The check was not deleted, not skipped, and its exactness was not loosened — it
still names one count. It is not a ceiling, and no distance, size, time or
budget anywhere was touched. `island_hours` re-ran alone at **288 PASS / 0
failures** before the commit, and the full 303-b run above then reached 72 logs
with 0 failures.

Nothing else failed, so there is no unknown left failing.

## Known and allowed — named, not chased

- **The two ~1,000 ms stalls at about 35 s and 40 s.** A closed known limit with
  its own record (`docs/qa/280-hitches.md`). The suite grades pass lines, not
  frame times, so it neither hides nor fixes them.
- **The windowed slice smoke** and **`qa_first_five`**: neither is in
  `tools/qa/run_suite.sh`, so neither was part of this run. `slice_smoke` runs
  headless here and passed; the two windowed suite entries (`pad_bed`, `finds`)
  passed with 0 failures.

## What this proves, and what it does not

Proved: the tree at `5953f2a` runs the whole suite — 72 logs, 3,277 PASS lines,
0 FAIL lines, exit 0, clean tree — and the single failure before that was a
stale expectation in a check, corrected with an A/B behind it.

Not proved, and not claimed: that a child can play it, that the game holds a
frame rate on hardware, that the two stalls are gone, or anything a person sees.
No playtest, controller, touch or audio check was made. This is a test gate, not
a build.
