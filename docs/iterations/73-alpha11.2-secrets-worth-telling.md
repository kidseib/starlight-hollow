# Iteration 73 — Alpha 11.2: hour-window secrets

**Date:** 5 December 2026
**Milestone:** 11.2 Secrets Worth Telling — second playable slice
**Code checkpoint:** `d42baf7` (Sun Teacup, Between Bell, shared hour windows, corrected Codex ledger)
**Version:** post-tag tree; `godot-alpha.11.1` remains the released version at `f7dbaf1`
**Records:** `7682273`, audit fix-forward `bb0e302`, reconciliation `76c3904`; each is named by a docs-only pointer commit and was not regated.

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
| `island_hours_smoke` on the post-tag tree | **110 checks, 0 failures** |
| Full headless suite after the audit fix (`godot/build/qa/alpha11.2-audit/`) | **32 scripts, 0 failures**, `island_hours` 110/110 |
| Native `qa_kettle_capture` (`godot/build/qa/kettle-1122b/`) | **20 checks, 0 failures, 27 s** |
| Voice bake | **165/165 lines available**; 2 new clips |

The native scenario boots one world, turns it to night, walks into the kettle,
lets its caption finish, turns to dawn, walks into the teacup, and checks that
each piece is captioned, removed from the world and camera, and kept after a
reload. Captures `meadow-moon-kettle.png`, `meadow-sun-teacup.png` and
`meadow-sun-teacup-found.png` were inspected; the found still shows the Sun
Teacup's own line with the cup gone. The pre-discovery stills still carry a
queued tutorial/opening caption, so they prove the props and their hour, not the
finds' dialogue; the found still and the checks carry that proof. This is
automated native evidence, not a human visual review or a child playtest.

## Honest limits

- `a69fc3a` and `d42baf7` are **post-tag**. They are not in the immutable
  `godot-alpha.11.1` tag or its 192,954,392-byte package.
- The post-tag gate (`build/qa/alpha11.1-posttag-gate2/`) is **32/0 suite and
  103/0 campaign in 381 s** with 504 turn / 49 pitch injections.
- Human listening, child-paced play, controller, touch and a human visual pass
  remain unproven.
