# 503 — last Falls scene-layer clip rows

Start HEAD `e7e8c63`, branch `godot-development`, clean tree. Small job, stopped at
the time stop. No full suite. No build or export.

## Commit

| Commit | Asset | Files |
| --- | --- | --- |
| `a66b036` | Falls LedgeShelf and WindColumn (scene code) | `godot/world/ledge_shelf.gd`, `godot/world/wind_column.gd` |
| (this record) | Record | `docs/qa/503-clip-rows.md` |

## Scan totals, falls zone

`godot/tools/roof_scan_496.mjs <dump> <out> 15 falls`. Before = `scan_w5.txt`
(dump_w5), after = `scan_503d.txt` (dump_503d). Two extra dumps were scanned
between (`dump_503a`, `dump_503b`, `dump_503c`); no new row appeared in any of
them and the last diff of node labels before/after `dump_503d` is empty.

- coplanar pairs 132 → 128 (rows: 3 LedgeShelf + 1 WindColumn coplanar gone)
- roof crossing node pairs 43 → 34 (rows: 4 LedgeShelf + 5 WindPerch|WindColumn gone)
- the falls-count and falls-more 12.50 mm rows are unchanged

## LedgeShelf (`ledge_shelf.gd`, a66b036)

Node ids from `dump_w5/falls.json`: 4539 block, 4540 upright 0, 4542 upright 2,
4544 chunk 0, 4547 warm lip, 4548 pale band, 4549 moss back, 4550 top moss patch.

Changes:
- Block: height `height` → `height - 0.35`, centre `(height - 0.35) * 0.5 - 0.02`
  (spans −0.02..height−0.37; top 2.53, 20 mm into the ground so it does not
  share the upright 0 bottom plane at 0.00 mm).
- Pale band: centre `height - 0.24` → `height - 0.325` (spans
  height−0.35..height−0.30, 20 mm under the lip bottom at height−0.28 and 20 mm
  over the block top).
- Upright 2: (0.58, 2.633, 0.10) at y 1.3085 → (0.58, 2.538, 0.10) at y 1.261
  (top 2.53, 90 mm below the lip bottom 2.62).
- Chunk 0: (0.62, 0.476, 0.5) at x −0.62 → (0.56, 0.476, 0.5) at x −0.55.
- Top moss patch (spot 0): y `height - 0.34` → `height - 0.46`.

Rows gone (before, `scan_w5`):
- 4539 block || 4547 lip: coplanar 5.00 mm, 32300 cm²; 8 crossings 7.17 m.
- 4539 block || 4548 band: 8 crossings 7.17 m.
- 4547 lip || 4548 band: 4 crossings 7.87 m.
- 4542 upright 2 || 4547 lip: 2 crossings 1.16 m.
- 4539 block || 4549 moss: coplanar 4.00 mm, 860 cm².
- 4540 upright 0 || 4544 chunk 0: coplanar 10.00 mm, 699 cm².

Rows after: 0 LedgeShelf internal rows. A 2-crossing 0.45 m band||moss-patch row
appeared in `scan_503a` after moving the band and was closed in the same commit
(patch moved). The 458 guard first failed on block bottom vs upright 0 bottom
0.00 mm 0.50 cm²; fixed by the 20 mm foot shift above.

Remaining on LedgeShelf (not fixed, see below): 3 crossings with the IslandHour
fog card 4676 (lip 2/2.18 m, band 2/2.24 m, moss 2/1.59 m).

## WindColumn (`wind_column.gd`, a66b036)

- Air body: radius `RADIUS * 0.94` (1.457) → 0.97, bottom 0.004 → 0.104
  (height `height - 0.104`, 24 mm over the foot column top 0.08), top unchanged.
- Gameplay `RADIUS` 1.55 is unchanged; the rings and foot are unchanged.

Rows gone (before, `scan_w5`):
- 4600 body || 4605 foot column: coplanar 4.00 mm, 69879 cm².
- 4596 cornice || 4600 body: 8 crossings 2.48 m.
- 4597 pale || 4600 body: 8 crossings 2.39 m.
- 4595 band 2 || 4600 body: 6 crossings 2.03 m.
- 4594 band 1 || 4600 body: 3 crossings 1.65 m.
- 4598 moss || 4600 body: 4 crossings 1.06 m.

Rows after: 0 WindColumn rows. (Radius 1.0 still had one 0.32 m row on the
cornice; 0.97 cleared it.)

## Not fixed — left with numbers

- WindPerch internal rows, 19 in `scan_w5`, 19 in `scan_503d`: body || columns
  coplanar 5.00 mm 1908 cm² ×4; body || band 1 and band 2 8 crossings 14.40 m
  each; body || cornice 4 crossings 13.89 m; capitals || cornice 8 crossings
  2.80 m ×4; columns || pale slab 8 crossings 1.60 m ×4; body || capitals
  3–4 crossings 0.96–1.10 m ×4. These are the 441 dressed-tower stacked boxes:
  closing them needs the body split and the bands and cornice rebuilt as 4-strip
  rings with gaps, which was past the time stop.
- IslandHour fog cards (`island_hour.gd` `_build_fog_cards`, hidden 13 × 3.8 m
  alpha quads): card 4676 crosses LedgeShelf lip/band/moss (3 rows above); card
  4677 crosses WindPerch band 1 and 2 (2 rows, 3.84 m each). Fog cards are
  hidden in clear weather and are meant to span the scene; not moved.
- Row 5 puzzle-stage rows: not started in 503 (words hollow tree and story-tree,
  hollow gate stones, falls cairn stacked discs, grove sockets and shelf accent,
  peaks lift shelf, cove shell-gate stones).
- Storysong curtain fold `velvet || velvet_shadow` 0.68 m: older than this work,
  left alone.

## Guards (from the logs)

Logs are in `godot/build/qa/501-work/guards/` (`flicker_503b.log`,
`look_503b.log`, `flow_503.log`):
- `qa_458_flicker`: `QA qa_458_flicker: 63 check(s), 0 failure(s), 52 s`, includes
  `PASS: zone falls LedgeShelf faces clear of each other`,
  `PASS: zone falls WindColumn faces clear of each other`,
  `PASS: zone falls WindPerch faces clear of each other`.
- `qa_489_look_flicker`: `QA qa_489_look_flicker: 15 check(s), 0 failure(s), 45 s`.
- `qa_493_zone_flow`: `Zone flow guard: 7 check(s), 0 failure(s)`.
- hub_clarity: not run (nothing near the hub changed).

## Not proven

- No full suite verdict; guards only, headless.
- No fps measurement or claim; no human look at any changed code; no pad or
  touch test; no build or export.
- The LedgeShelf 20 mm stack gaps and the thinner WindColumn air body (0.97 m)
  were measured by scan only, not viewed.
