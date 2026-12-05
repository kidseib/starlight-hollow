# Iteration 73 — Alpha 11.2: hour-window secrets

**Date:** 5 December 2026
**Milestone:** 11.2 Secrets Worth Telling — **released**
**Code checkpoint:** `fea35f6` (release; `d42baf7` is the slice and `5c9faa3` the audit fixes)
**Version:** `godot-alpha.11.2`, annotated tag object `c0bb6c7` → `fea35f6`
**Records:** `7682273`, `bb0e302`, `76c3904` and the release-records commit named in the delivery message.

## What is playable

The Meadow's night-only **Moon Kettle** now has a daytime counterpart three
metres away: the **Sun Teacup**, a small amber cup with a loop handle and one
steam curl. It appears only at `dawn` and `green-noon`, when the kettle is
asleep. The baked line is:

> A Sun Teacup! It only comes out while the Moon Kettle sleeps. They take turns
> being warm.

Letterleaf Grove adds the **Between Bell** at `(14.0, -0.15, 23.0)`. It is
visible only at `dawn` and `dusk` and says:

> A Between Bell! It only rings at dawn and dusk, when the day is changing its
> mind.

Both use the existing proximity discovery path: walk into them, the treasure
hides before its deferred free, the line is captioned and voiced, the discovery
is saved, and the piece is gone after a reload.

## The rule

`HourRules` previously validated a single authored `hour` string. It now owns
the whole window rule:

```text
window(spec)          one `hour`, a `hours` array, or both, de-duplicated
visible_at(spec, h)   true when there is no window, else h is in the window
window_is_valid(spec) every named key is in the seven-hour ring
```

`IslandRuntime` asks `HourRules.visible_at()` each frame instead of comparing
one string. The authoring guard in `island_hours_smoke` uses the same function,
so a multi-hour secret cannot pass authoring validation while failing in the
world. Secrets with no window stay always visible; duplicates in `hours` are
harmless.

## The collection ledger

The Codex treasures page used to divide found secret discoveries by the size of
`hub.keepsakes` (13) even though the world authored 16 secrets. The Moon Kettle
and the two Hollow secrets were not on that shelf, so the page could read
"16 / 13". `AdventureSave.treasure_totals()` is now the one owner:

- **Treasures** counts every authored secret; there are 18 after this slice.
- **Shelf keepsakes** counts the thirteen that unlock the Moonwell.
- When anything is still hidden the page says so and hints that some treasures
  only appear at a certain hour.

## Evidence

| Check | Result |
|---|---|
| Full release gate on `fea35f6` (`godot/build/qa/alpha11.2-release-final/`) | **32/0 suite + 103/0 campaign in 449 s**, 502 turn / 49 pitch injections |
| Native three-find capture on `fea35f6` (`godot/build/qa/alpha11.2-secrets-capture2/`) | **34 checks, 0 failures, 46 s** |
| `island_hours_smoke` on the release tree | **110 checks, 0 failures** |
| Voice bake | **165/165 lines available** |

The native scenario boots one world, turns it to night, walks into the kettle,
lets its caption finish, turns to dawn, walks into the teacup, reloads both,
then travels to Letterleaf Grove. It proves the Bell hidden at green noon and
visible at dusk, walks into it, and checks its caption, removal and reload.
Every find is collected by walking through the ordinary proximity path — no
discovery signal and no save write in the scenario. Captures
`meadow-moon-kettle.png`, `meadow-sun-teacup.png`, `meadow-sun-teacup-found.png`,
`grove-between-bell.png` and `grove-between-bell-found.png` were inspected. The
Bell first read as a painted post, so it was given a flared brass body, crown
loop and clapper before the release gate. Pre-discovery stills still carry a
queued tutorial/opening caption, so they prove the props and their hour; the
found stills and the checks carry the dialogue proof. This is automated native
evidence, not a human visual review or a child playtest.

## Cycle and limits

- This release cycle ran **25 min 33 s** (09:05:04 start through the 09:30:37
  release-records commit), well inside the 120-minute cap and before the
  85-minute checkpoint. No multi-agent audit ran; the gate was re-run on the
  final tree.
- The campaign does **not** enter any hour-gated window at those spots, so the
  full playthrough proves the new content does not disturb it; the capture is
  the playthrough proof for the three finds.
- Human listening, child-paced play, controller, touch and a human visual pass
  remain unproven. No Windows package was exported for this tag.
