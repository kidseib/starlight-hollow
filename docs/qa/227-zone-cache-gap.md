# 227 — the two zones that were left out, and the field that freed every zone

Piece 227, 12 December 2026. Branch `godot-development`, start
`0655edaf81d9688ccab00aece1d00fc5904d6c3d` (HEAD = origin, tree clean). Piece 221
built the zone cache and proved four zones; this piece finishes the two it held
back and names the save field that was turning the first return of every zone
into a rebuild.

## The result in one paragraph

**All six zones are cached.** The Grove was **never different**: 221's probe
hashed raw node names, and Godot names nodes per process, so a rebuild looked
like a change even when nothing had changed. Compared line by line, the cached
Grove is the same **2,648 nodes** a rebuild makes, with the same visibility, on
every visit of four runs. The Cove differed **only by its tide prop**, which is
minted at a random spot in a random shape every visit — a rebuild and a rebuild
differ by the same four node lines — so the Cove now **re-mints its tide on the
return**, which is what a rebuild's first second looks like. Both are on
`ZONE_CACHE_SAFE`. The stale field is named: **`story`**, and the only key that
moved was **`story-<zone>-arrive`**, the note a zone writes on the visit that
builds it; it is no longer counted, so the **second** return is a hit too. A
return now costs **29.2–62.8 ms to the first frame, a worst frame of 20.6–52.2 ms
and a longest gap of 1.8–13.2 ms**, against **2,027–2,893 ms** for the same
visits with the cache off. The first entry is not improved and not claimed.

## 1. What differed, and why

221 freed the Grove and the Cove because the equality probe "caught one or two
ambient oddity meshes whose visibility a rebuild and a cache hit do not agree
on". That verdict does not survive a line-by-line comparison.

**The probe's hash could not see this.** `qa_219_entry.gd` writes
`tree=<n> hash=<json of every node>`; the node list holds Godot's generated
names (`@MeshInstance3D@5309`), which carry a per-process counter. 221's note says
the names are normalised before hashing — **they are not**, in 221's own file at
`1b54574` or in today's. So two rebuilds in one process never hash the same, and
no hash comparison between a cached visit and a rebuild can mean anything.

**The probe now writes the list itself.** `nodes-<tag>-r<N>.txt` holds every
`path|class|visible` line, and a diff normalises `@Class@<n>` to `@N` first. That
is the measurement behind every "identical" below.

| zone | comparison | differing lines |
| --- | --- | --- |
| grove | cached 2nd visit vs rebuild 2nd visit | **0** (2,648 nodes each) |
| grove | cached 2nd vs cached 3rd | **0** |
| grove | rebuild 2nd vs rebuild 3rd | **0** |
| cove | cached 2nd vs cached 3rd | **4**, all `Oddities/@N/@N\|MeshInstance3D` |
| cove | cached 2nd vs rebuild 2nd | **4**, the same four |
| cove | rebuild 2nd vs rebuild 3rd | **4**, the same four |

So the Grove is identical, and the Cove's four lines are **not** a stale-state
difference: two rebuilds differ by exactly the same four lines. Those four lines
are one tide prop — `_spawn_tide()` picks `randf() * TAU` for the angle,
`randf_range(7, 10)` for the radius and `randi() % 3` for the kind, and a kind-0
prop is a `Node3D` with three meshes. The node counts show it plainly: the Cove
holds 6 oddity lines after a visit with a kind-1 prop and 10 after a kind-0 one,
whether the zone was rebuilt (**6 then 10**) or cached (**10 then 6**). 221's own
saved dumps say the same thing: `state-fin-cove-r1.txt` vs `r2.txt` differ by
exactly one extra visible `MeshInstance3D` under `Oddities`.

**221's own Grove dumps contain no mesh difference at all**
(`godot/build/221-final/state-fin-grove-r1..r3.txt`: 2,648 node lines each, and
the only differing line between any two of them is the un-normalised `hash=`).

## 2. The field that freed every zone: `story`

The 221 fingerprint hashes a dictionary of save fields, and when it did not match
it printed `CACHE221 stale zone=<id>` and nothing else. It now also prints the
field and the value on both sides of the change:

```
CACHE227 stale zone=cove differing=story
CACHE227 field zone=cove key=story before={"opening-lantern-ask":true,"story-open-told":true} after={"opening-lantern-ask":true,"story-cove-arrive":true,"story-open-told":true}
```

That is the whole of the Falls' and the Peaks' first rebuild (their own logs carry
the identical single line with `story-falls-arrive` / `story-peaks-arrive`), and
it is the Cove's. The Meadow's is the same field with its own opening keys:
`before={}` → `after={"opening-lantern-ask":true,"story-open-told":true}`, which is
correct — the opening quest really does change what the Meadow builds.

It is a **real save change**: a zone's arrival line is told once per save, and the
note that it was told is written on the very visit that built the zone. So a zone
was freed the first time a child came back, and only the second return hit.

**What was done about it.** The fingerprint now leaves out **one key**: the
`story-<zone>-arrive` note of the zone being asked for (`_story_without_arrival`).
The argument for that is narrow and written in the code:

- a rebuild does not draw anything from that key with its own zone's name in it —
  it decides whether the arrival line is told, and a rebuilt zone replays it while
  a cached one keeps its own record (221's deliberate behaviour);
- every other story key still frees the zone: `star-shard` (which hides the Grove
  star, `grove_story.gd:605`), `star-planted`, `wick-honey` (which arms Wick's
  argument), `mossy-home`, `star-lantern-lit` and the rest.

**Two bugs found while naming it, both in the new diagnostic code, both fixed
before any number below was taken:** the first version stored the live save
dictionaries in the snapshot instead of copies, so the "before" side changed with
the save and every stale print said `differing=none`; and the tree hash was
compared without normalising names. The fingerprint itself was always a string
built at build time, so the cache's own decision was never wrong — only the
evidence about it.

## 3. What changed

| file | change |
| --- | --- |
| `godot/world/meadow.gd` | `grove` and `cove` added to `ZONE_CACHE_SAFE`; fingerprint split into `_zone_fingerprint_fields(id)` so a stale hit can name the field; `_story_without_arrival`; `CACHE227` stale-field print; `cache_fields` meta kept beside `cache_print`; `_refresh_cached_island` calls `oddities.refresh_visit()` |
| `godot/world/adventure/island_oddities.gd` | `refresh_visit()`: on a cache hit the Cove frees its tide props and sets `tide_cool = 0.4`, which is what `_build_tide()` starts from |
| `godot/world/qa_219_entry.gd` | `_dump_state` also writes `nodes-<tag>-r<N>.txt`, the same list that goes into the hash, so two runs can be diffed line by line |

No material count, no shader, no renderer setting, no entry beat and no lantern
veil was touched. The cache, its cap of two and its build-time fingerprint are
221's.

## 4. Before and after, on the exported EXE

Same rig as 221: `godot/build/227/StarlightHollow.exe` (208,466,040 B, built from
this tree, `godot-alpha.11.52`), 1920×1050, `--audio-driver Dummy`,
`--qa-no-focus-pause`, `--qa-via=direct`, a fresh `--data-root` per run, three
visits per run, two runs per zone per cache state, `STARLIGHT_QA_ENTRY_LOG=1`.
"First frame" is the probe's own `first_frame_ms`; "worst" is its largest frame
delta; "gap" is the largest wall-clock gap between two frames with that frame's
own delta subtracted.

| zone | visit | before: cache off | before: worst | before: gap | **after: first frame** | after: worst | after: gap |
| --- | --- | --- | --- | --- | --- | --- | --- |
| grove | 2nd | 2,129.9 / 2,121.9 | 134.9 / 134.9 | 2,980.7 / 2,956.6 | **62.4 / 62.8** | 37.7 / 46.9 | 2.2 / 2.9 |
| grove | 3rd | 2,100.8 / 2,092.6 | 135.9 / 137.3 | 2,928.7 / 2,961.5 | **61.3 / 61.3** | 42.3 / 43.4 | 2.7 / 1.8 |
| cove | 2nd | 2,783.6 / 2,739.2 | 134.6 / 138.8 | 2,165.0 / 2,159.4 | **43.9 / 39.8** | 31.4 / 30.1 | 2.5 / 3.1 |
| cove | 3rd | 2,893.8 / 2,798.4 | 135.7 / 140.4 | 2,252.7 / 2,178.7 | **40.5 / 40.5** | 27.6 / 28.8 | 3.7 / 2.7 |
| falls | 2nd | 2,288.0 / 2,152.4 | 137.4 / 136.6 | 2,202.3 / 2,160.2 | **45.4 / 47.1** | 41.5 / 51.2 | 2.1 / 2.3 |
| falls | 3rd | 2,183.1 / 2,164.2 | 133.1 / 136.3 | 2,142.1 / 2,164.8 | **49.1 / 43.8** | 52.2 / 34.6 | 5.7 / 2.4 |
| peaks | 2nd | 2,072.9 / 2,062.4 | 147.8 / 136.8 | 2,125.2 / 2,157.8 | **43.7 / 46.9** | 30.5 / 30.9 | 2.1 / 2.3 |
| peaks | 3rd | 2,068.5 / 2,027.6 | 133.5 / 146.7 | 2,174.5 / 2,144.3 | **29.2 / 41.1** | 20.6 / 28.0 | 13.2 / 2.6 |

**Every cached return is 29.2–62.8 ms to its first frame and no cached visit has
a frame over 100 ms** (all 16 of them: 0 frames over 100 ms, against 2–3 per
visit on every rebuild). The worst cached frame is **52.2 ms** and the longest
gap is **13.2 ms**.

Two honest notes on the table:

- **The Grove sits at ~61 ms, outside the "about 30–50 ms" of the brief**, on both
  visits of both runs. It is the same cache hit as the others — 61 ms, not a
  rebuild — and it is 39 ms inside the 100 ms ceiling. Why it costs 20 ms more
  than the Cove's 40 is not measured; the Grove is the largest zone (2,648 node
  lines against the Cove's 2,120).
- **The 2nd and 3rd visits are now alike.** Before the `story` change they were
  not: in a first matrix taken on the EXE built before that change, the 2nd visit
  to the **cove rebuilt at 2,269.1 / 2,312.0**, to the **falls at 1,991.5 /
  1,846.3** and to the **peaks at 1,821.8 / 1,777.8**, and only the 3rd hit. That
  run's own logs carry the `CACHE227 field … key=story` line as the cause.

**The first entry is unchanged by this piece** and is not claimed: 4,092–5,579 ms
to the first frame with a 2,135–2,999 ms gap, which is 219–226's stop, not a
return.

## 5. Route

`qa_215_words_route.gd`, 1920×1080, vsync off, `QA_QUALITY=low`, three runs on
the committed tree:

| run | fps mean | p99 | ms_max | below 45 | **slow seconds** | moved |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 74.7 | 20.6 ms | 142.8 ms | 19 | **0 of 60** | 355.9 m |
| 2 | 69.9 | 22.5 ms | 145.0 ms | 49 | **0 of 60** | 356.2 m |
| 3 | 70.2 | 21.9 ms | 142.0 ms | 35 | **0 of 60** | 355.4 m |

No slow second in any run and no frame above 145.0 ms, well under the ~250 ms
watch line.

## 6. Start

`qa_180_fill`, windowed 1280×720, `PERF control total`. **Idle bar 8,000 ms; loaded
bar 10,000 ms.** Eight loops are eight PowerShell `while($true){}` processes.

| condition | run 1 | run 2 | bar | held? |
| --- | --- | --- | --- | --- |
| idle, desktop quiet (259 processes) | **7,792** | **7,792** | 8,000 | **yes, both** |
| idle, first pair, desktop busy | 9,500 | 9,706 | 8,000 | **no, both** |
| 8 loops | 9,226 | 10,065 | 10,000 | run 1 yes, **run 2 +65** |
| 8 loops | 9,141 | 10,146 | 10,000 | run 1 yes, **run 2 +146** |
| 8 loops | 9,257 | 9,847 | 10,000 | **yes, both** |

The loaded bar was **crossed twice, by 65 and by 146 ms**, and the same tree
without this piece's change read **9,247 / 9,868** on the same script minutes
earlier. This change adds one deep copy of a small dictionary to the Meadow's
build and one to each fingerprint comparison; that is not 65–146 ms. The spread of
this measurement is ±0.35–0.5 s (210 and 226), and 210 recorded one run exactly on
the bar, so the crossing is inside the measure's own noise — **and it is still a
crossing, so it is recorded here rather than smoothed away.** The idle pair that
read 9,500 / 9,706 was taken while this agent was working on the desktop; the
quiet pair immediately after read 7,792 / 7,792.

## 7. Suite

`build/qa/227-suite`, the full Windows runner (`qa.ps1`), 68 entries:

```
suite run 2026-12-12 21:41:18 UTC
commit=c82056ab6ec6f617ee0cb9ae0990d4730cd8d314
tree=dirty
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`tree=dirty` is this note: it was written but not committed when the run started
(the runner reads `git status`, and an untracked file counts). The run is a pass on
the code, and it is not quoted as a clean-tree pass.

**7b — the clean-tree run.** The note and the checkpoint files were committed, and
the whole runner was run again in a fresh folder:

```
suite run 2026-12-12 21:57:44 UTC
commit=8ed170f62324b93377a5939b269d5cdf898e65cf
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

That is the number quoted everywhere else. The file you are reading is a later
commit that no test loads. Both runs include `zone_lift_smoke` and `quest_smoke`,
the two entries that caught 221's departure-time fingerprint, and both pass — a
cached Grove or Cove does not hide a keepsake or repeat a reward.

## 8. What is still not proven

- **One machine, one adapter, one window size, one cache state per run.** Every
  return is a standing probe calling `_travel`, not a walking child.
- **Nobody has played it.** The cache is measured; a child has not felt it.
- **The Grove's 61 ms is unexplained in detail.** It is under the ceiling and it
  is the same hit; why it costs 20 ms more than the Cove's 40 is not measured.
- **The Cove's tide on a return is a new prop, not the old one.** That is the
  choice made here (it is what a rebuild does); whether a child who leaves and
  comes back expects the same bottle to still be there is a play question.
- **The Meadow still rebuilds once per save** (its `story` gains its opening keys),
  and that rebuild is 1.9 s. It is not in this piece's scope, and the meadow only
  rebuilds on the first return of a session.
- **The loaded start crossed its bar in 2 of 6 runs**, for the reasons in §6; this
  piece does not claim the bar is held.
- **The probe still crashes on exit** (`exit=139`, and `127` once), after printing
  `ENTRY219 ok=true` — 226's note records the same crash on a build without any
  226 code. It is the probe, not the game.
