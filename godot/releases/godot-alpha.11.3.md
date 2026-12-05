# Starlight Hollow — Alpha 11.3: The Storybook Wakes

**Tag:** `godot-alpha.11.3`

The Grove's storybook is no longer a stack of flat boxes. It is a hand-authored
Blender landmark — beveled leather boards, a rounded spine with raised gold
bands, a fanned page block, corner caps, a ribbon — and its loose leaves breathe
in the wind. At night a **Moonribbon** keeps the page with the silliest word in
the book, ready for whoever notices.

## New in this build

- **Grove Storybook**, a new authored landmark at the heart of Letterleaf Grove.
  The plinth and collision keep their exact old footprint, and the five motes
  still float in front of the pages, so the existing wonder line and zap target
  still work.
- **Moonribbon** — Letterleaf Grove, night only. It was saving the page with the
  silliest word in the whole book. Walking into it speaks Honey's line, removes
  it from the world, moves the treasure ledger and survives a reload.

## Also in this build

- One new spoken line and caption; the voice set is 166 clips.
- The book's loose leaves are stilled by reduced-motion instead of stopping the
  whole landmark.

## Verified

- Full headless suite and the complete native campaign on the tagged tree.
- `island_hours_smoke` covers the authored-model check, the night window, the
  walk-in discovery, the ledger increment and the reload.
- A native capture frames the new book through the player camera at night,
  walks into the Moonribbon through the ordinary proximity path, checks its
  caption, opens the Codex and reloads the save.

## Not verified

No human listening or loudness pass, no child-paced session, no physical
controller or touch pass, and no human visual review. The captures are
automated native evidence, not a playtest. The tagged package numbers, if any,
belong to the separately exported build; this tag records the measured
automated gate only.
