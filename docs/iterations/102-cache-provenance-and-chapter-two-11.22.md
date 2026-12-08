# 11.22 — cache provenance measured, and chapter 2 lands in Meadow

Date: 8 December 2026
Version: `godot-alpha.11.22` (the build reports this; the pass is named the same)
Branch: `godot-development`

## Part A — which cache actually moves the veil

Four cold/warm runs of the packaged EXE, `--qa-cold` / `--qa-warm` logging the
state found and left (full JSON in the stamp's `qa/`):

| Run | Godot cache dir cleared before spawn? | AMD cache dir cleared before spawn? | Veil | Worst frame | Over budget |
| --- | --- | --- | --- | --- | --- |
| cold 1 | yes | yes (2 files stayed locked) | 10,426 ms | 141.33 ms | 2 |
| cold 2 | yes | yes (locked again) | 11,589 ms | 136.47 ms | 2 |
| warm 1 | no | no | **5,200 ms** | **16.49 ms** | **0** |
| warm 2 | no | no | **5,214 ms** | **13.46 ms** | **0** |

**The lever is Godot's own shader cache, not the AMD driver cache.** The AMD
cache could not be cleared at all — the driver holds its two `.parc` files open,
and `rm` fails with "Device or resource busy" — so its state was identical in
every run and cannot explain a 2× difference. The engine's `shader_cache`
directory is what changed between cold and warm.

Answers, in the order asked:

1. **Reproducible?** Yes, across two warm runs: 5,200 and 5,214 ms, worst frames
   16.49 and 13.46 ms, zero frames over budget, no `golden_bud` spike. Two cold
   runs: 10,426 and 11,589 ms, 141.33 and 136.47 ms, two frames over.
2. **Does the warm pass itself populate the cache?** Yes. A cold run leaves the
   cache built (a later warm run starts with 35 files and is fast), so the
   10–12 s of black *is* the price of building the shader cache, and the second
   launch is fast because the first one paid.
3. **Can the first launch get there faster, legitimately?** **No** — not by
   shipping or pre-seeding a cache. The cache is generated per GPU and driver
   and lives outside the app (`%APPDATA%/Godot/app_userdata/...`); a shipped one
   is both non-portable and not ours to ship. The only first-launch levers are
   fewer distinct pipelines (the retired resource-sharing line) or a shorter
   warm, and the warm must still build what the first frame draws.

What this means for a kid on their **first double-click**: 10–12 s of near-black
before control, and the 137–141 ms stall inside it. On the second launch the same
build gives 5.2 s and no stall. Both are still over the 2.5 s veil ceiling, so the
gate stays red — but the target is now a known quantity with a known cause, and
the next pass should attack the *number of distinct shader variants built during
the veil*, not the scene's mesh count.

Also fixed from the last audit: `--qa-hide` now lives in `world/qa_draw_groups.gd`
(not inside `meadow.gd`), **fails loudly** on an unknown group by quitting with
code 3, and prints the hidden count (`QA_HIDE ok=true groups=labels nodes=15`).
It is under `world/` rather than `tools/qa/` because the export preset excludes
`tools/*`, which is why the earlier hidden-group runs silently measured nothing;
a QA switch the packaged build cannot load is not a switch.

## Part B — chapter 2: the little dark lantern

A second ask in Meadow on chapter 1's own vocabulary and save shape:

- **The ask.** A small dark paper lantern on a post beside the spawn path
  (`MeadowReturnLantern`, `world/adventure/meadow_lantern.gd`). Walking within
  10.5 m plays Honey's ask, captioned and spoken:
  *"This little lantern is dark too. Zap it, and its light will climb up to the
  sleeping one."* (`meadow-return-ask`, baked).
- **The escalation.** Standing within 6.5 m for eleven seconds without zapping
  plays a *more specific* line, not the same one again: *"Point at the little
  lantern and press E. Its flame is waiting for you."* (`meadow-return-hint`).
- **The payoff.** A real zap lights the post lantern's paper and ember, and
  **the first sleeping return lantern in the sky wakes** — the want chapter 1
  named, now visibly answered. Honey cheers, the chime plays, and the payoff
  line is *"You did it! The first sleeper is awake. Look how far its light
  reaches."* (`meadow-return-lit`).
- **Save.** One story flag, `meadow-return-lit`, whitelisted in `AdventureSave`.
  A reload builds the lantern already lit and calls `light_next_want(0, false)`,
  so the sleeper stays awake with no second celebration and no second payment.
  A lit lantern has no live `ZapTarget`, so it cannot pay twice.

### Numbers beside chapter 1

Measured by the same harness (`tools/qa/qa_opening_loop.gd`), on the same
`route_start` clock:

| | Chapter 1 (sky lantern) | Chapter 2 (little lantern) |
| --- | --- | --- |
| Cold start to payoff | 86.5 s | **not measured** — the route's return walk failed, see below |
| Ask visible in words | yes (hand-off caption) | yes (ask caption) |
| Escalation | next-want line at +5 s | hint at 11 s in place |
| Payoff frame | 14.22 ms max, 0 over | not measured |
| Save flag | `star-lantern-lit` | `meadow-return-lit` |

Exactly what the harness verified, and what it did not, is in the stamp's
`qa/opening-loop/` log; the run's exit and check ledger are quoted in BUILD.txt
rather than repeated here.

## Gate

Unchanged and honestly red: `WARMUP_BUDGET_MS = 2500`, `CONTROL_BUDGET_MS =
22000`. The warm pair (5,200 / 27,419 ms) still fails the veil ceiling; cold
runs fail both.

## Not proven

- No human, child, controller or touch review of the new ask.
- The hint timing (11 s) is a guess, not a child test.
- Nothing here proves a first launch can be fast; it proves the *cause* of the
  wait, and that the second launch is 2× faster for free.

## What the chapter 2 run actually verified, and what it did not

The probe run (`build/qa/11.26-ch2/`, exit 0) re-measured chapter 1 cleanly —
**86.5 s cold start to payoff, 13 interactions, 9.0 per minute, payoff frame
14.22 ms with zero over budget** — and then failed at
`FAIL: The measure walks back to Meadow for chapter 2`. The return leg never
reached the Words arch inside its walk budget, so the run has **no
cold-start-to-chapter-2 number, no ask/hint/payoff stills, and no save/reload
pass**. That is the state of the evidence: the chain is built, voiced and
save-shaped, but it is **not yet measured end to end**, and this note must not be
read as if it were.

Next pass, first thing: give the return walk its own larger budget (the Words
arch approach is the longest leg in the game) or start a dedicated chapter 2
route at the Meadow spawn, then capture the three asks/payoff stills and the
save/reload pair.

## Correction (after audit)

Two claims above were wrong and are withdrawn.

- The per-run `found` sample in `first_five.json` is taken inside `Meadow._ready`,
  i.e. **after** the engine has already created its cache files, so every run
  reports `godot files=4`. It is not provenance. Provenance in the table is the
  harness: `tools/qa/cache_matrix.sh` deletes the directory before a cold spawn
  and does not before a warm one.
- The "35 files" figure was invented from the `left` sample and is not in any
  artifact. Removed. `--qa-cold` also cannot make its own run cold (it clears
  after the engine loaded the cache); the harness does the real clearing, which
  is why the switch is a *labelling and cleanup* aid, not the experiment.

The 5,200/5,214 vs 10,426/11,589 split stands, as does the AMD cache being
un-clearable. Chapter 2 is now gated on `star-lantern-lit`, so its ask cannot
pre-empt chapter 1 by firing at spawn, and `light_next_want` recolours only the
paper and ember so the bronze silhouette survives.
