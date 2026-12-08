# 11.22 — chapter 2 measured, and the veil's variant count

Date: 8 December 2026
Version: `godot-alpha.11.22` (what the build reports)
Branch: `godot-development`

## Part A — chapter 2 is now measured, from the Meadow spawn

The old probe died walking back across the whole Words island. Rather than tune a
90-metre trek that has nothing to do with chapter 2, the chapter-2 route got its
own harness: `godot/tools/qa/qa_chapter_two.gd`. It boots the packaged build,
presses Play, and writes the same story flags a returning child has
(`star-lantern-lit`, `star-wick`), then walks to the little lantern and measures
on one clock. Nothing in the shipped game changed for it.

**Numbers (cold boot of the packaged EXE, one run, exit 0, 22 checks, 0 failures):**

| | Chapter 1 (sky lantern) | Chapter 2 (little lantern) |
| --- | --- | --- |
| Cold boot → ask | 86.5 s to payoff (whole route) | **7.1 s** (spawn → walk in → ask) |
| Ask → hint | next-want line at payoff +5 s | **8.7 s** (it escalates at 11 s in place) |
| Hint → payoff | — | **1.2 s** |
| Cold boot → payoff | 86.5 s | **17.0 s** |
| Interactions | 13 | 4 |
| Interactions per minute | 9.0 | **14.1** |
| Payoff frame | 14.22 ms, 0 over | **19.50 ms, 0 over** (150 paid frames) |

The wide look at the sleeper afterwards costs 19.85 ms worst frame, 0 over — it
is reported separately so a walk's first draws are never quoted as the payoff.

**What the harness proved, not asserted:**

- **The gate holds.** Standing *at* the lantern with chapter 1 undone produces
  no ask and no zap target (`Before chapter 1 the lantern does not ask, even
  standing at it`, `no live zap target`).
- **The ask is visible in words** (`The ask is visible in words`, caption text
  printed in the log) and the still `11.28-chapter2-ask.png` shows it.
- **The hint escalates rather than repeats**: it names the button (`press E`)
  and explicitly does *not* contain the ask's phrase.
- **The payoff is visible twice**: the post paper and ember are recoloured, and
  the first sleeping return lantern in the sky gets `awake`, a halo ring and an
  omni spill. `11.28-chapter2-payoff.png` holds both (projection asserted);
  `11.28-chapter2-payoff-sky.png` looks at the sleeper from the open path with a
  clear ray (`The first sleeper is not hidden behind scenery`).
- **Save/reload**: the flag reaches disk, a fresh `AdventureSave` reads it back,
  and a **freshly built lantern node** arrives `paid`, does not ask, and has no
  zap target.

The 90 m sleeper is a small object even with its halo; the still shows it, the
log proves its position and clear line of sight, and the next pass can add a beam
if a child does not read it.

## Part B — the veil's variant count

`--qa-variants` counts **distinct material keys** submitted by the warm frame:
shader program + feature defines (shading mode, transparency, cull, depth,
emission, textures, vertex colour, billboard, rim, clearcoat, anisotropy,
backlight) + surface format. That is the in-game stand-in for "shader variants
built during the veil"; there is no pipeline counter exposed to GDScript.

**Result: 22 keys for 1,018 mesh instances** in the warm camera frustum. One
bucket alone is 260 instances; the top six buckets cover 937 of the 1,018.

What that means: the veil is not paying for thousands of variants. Twenty-two
variants and 1,018 submissions is a small, ordinary scene. Since the cached run
still takes 5.2 s and a cold one 10–12 s, the cost is dominated by *building
those 22 pipelines plus driver work and texture upload on first use*, not by
variant sprawl. **No safe variant cut falls out of the count**, so none was
attempted, which is what the brief asked for. Four of the 22 keys report
`fmt<null>` because some meshes expose no surface format through this path, so
22 is a close upper bound rather than an exact pipeline count.

## Part C — two utility installs (outside the repo)

See the final message; the repository was not touched by them.

## Gate

Unchanged and red: `WARMUP_BUDGET_MS = 2500`, `CONTROL_BUDGET_MS = 22000`.

## Not proven

- No human, child, controller or touch review of chapter 2.
- The 11 s hint delay and 7.5 m ask radius are design guesses, not child data.
- The variant count is a material-key proxy, not a driver pipeline count.
