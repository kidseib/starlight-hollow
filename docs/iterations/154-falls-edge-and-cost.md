# 154 — an edge for the falls, the layer cost measured, one probe helper

## What changed

1. **The tree was audited at `24e0f7f` before anything was built on it.** No
   blocker; its three findings are fixed: the half-wired foam path is deleted, a
   forced find no longer drops a line that was holding in `queued_recording`,
   and the speech marker is tested by type so a string cannot reach a
   string-vs-bool compare.
2. **The falls got shape.** `_add_falls_edge()` builds one `MultiMeshInstance3D`:
   a broken stone lip along the left of the arrival path with three mill-stone
   posts, one draw call, no collider, coloured from the zone's `edge` palette.
   Structure **0.103 → 0.113**, colours 75 → 79, and the zone is fourth of five
   instead of last.
3. **The layer cost was measured and cut.** Three detail fetches cost **3.6 fps**
   at the falls stand (64.0 vs 67.7). The layers now ride the `grain` and `fine`
   samples the ground already takes: **0.0 fps** (68.4 vs 68.4), same look.
4. **One copy of the probe walkers.** `_go`, `_wait_control`, `_watch_captions`
   and `_heard_soon` live in `qa_base`; five probes lost their copies. The rename
   came from a real suite failure: `qa_third_person` already had `_watch(frames)`.

## Evidence

- `docs/qa/154-falls-shape.md`: audit, stills with hashes, cost table, gates.
- Stills in `docs/qa/154-falls-shape/`.
- Suite 59/59, pad 30/0, cost 3/0, look 7/0, find 22/0.

## Open

- The falls still has a large flat green middle; the lip is a modest element.
- The speech policy still lives in untyped array slots.
- No second audit after the lip was added.
