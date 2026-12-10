# 153 — falls ground layers, the three find lines, and a find that always speaks

## 1. The falls ground

The falls read weakest of the five zones at play distance: structure **0.101**,
72 colours, from the chase camera at the arrival stand aimed at the opening lamp.
The cause was the terrain surface itself: one flat, evenly lit green.

`Scenery.pastel_imported_art` now has optional ground layers. Every strength
defaults to 0, so no other zone changed:

| layer | what it draws | how |
|---|---|---|
| scree | pale baked slabs read as stone with chips | `smoothstep(0.60, 0.80, field)` × a fine detail sample |
| run-off | damp dark streaks down the fall line | noise-warped sine across the fall direction, gated by the coarse detail |
| foam | pale band above a `waterLine` height | two smoothsteps on `world.y - waterLine` (kept in the shader, **off**) |

The falls asks in data (`content.json` palette): `scree` 0.44, `runoff` 0.34,
`foam` 0.0, `runoffX/Z` 0.45/0.89. `island_runtime` passes the keys through. No
new material, no new draw call, no collider, nothing a save depends on.

### Before and after

| measure | before | after |
|---|---|---|
| structure | **0.101** | **0.105** |
| colours | 72 | **77** |
| mean brightness | 0.425 | 0.423 |
| rank among the five zones | weakest | weakest (peaks 0.115) |

**My honest read:** the run-off streaks are the one layer the eye catches: soft
dark diagonals down the field, and the pale mill stone takes a little grain. The
gain is real but small (+0.004). A first version also lit a foam band at
`waterLine 0.15`, and it measured 0.113 — but a pixel diff showed it lifted
**every grass cell in every row (+0.05 to +0.09, path unchanged)**, which is a
wash over a dry plateau, not a shoreline. The audit named it, and it was removed.
The number it bought was not earned by the feature the pass was asked for, so the
smaller honest number stands.

Stills, committed in `docs/qa/153-falls-look/`:

| file | SHA-256 |
|---|---|
| `falls-chase.png` (arrival, chase camera) | `e39011918b52a6b14dc3cb9934c6114db7ab20407b5f293a1e4f12e10ba5990e` |
| `falls-ground-close.png` (2.6 m ahead, the layers close) | `b23bb67f466dcb1394d601c23c607438c809d6a3dce3145f390d42e021e19850` |

## 2. The three find lines are baked

`godot/tools/voice/extra_lines.json` gained three entries in a `second-run`
pool, with the ids the content already uses:

| id | voice | speed | length | size | loudness |
|---|---|---|---|---|---|
| `secret-grove-tin-kettle` | af_sky | 1.05 | 4.4 s | 33,255 B | **-20.6 LUFS** |
| `secret-words-paper-boat` | af_sky | 1.05 | 4.45 s | 33,600 B | **-20.4 LUFS** |
| `secret-cove-brass-button` | af_sky | 1.05 | 4.8 s | 36,507 B | **-20.6 LUFS** |

Baked by `scripts/bake-godot-voice.mjs --only=second-run` under Bun (no Node on
this machine), then levelled with `ffmpeg loudnorm I=-20.5:TP=-1.5:LRA=11` into
the library's Vorbis 48 kHz mono, because the raw bake sat at -24.0/-24.3 and the
rest of the find lines read -20.3 to -20.8. The manifest carries the new sizes;
`--check` reads **228 of 228 lines available**.

**Export proof:** `godot --headless --export-pack "Windows Desktop"` writes an
89,065,948-byte pack, and the pack contains `secret-grove-tin-kettle.ogg`,
`secret-words-paper-boat.ogg` and `secret-cove-brass-button.ogg` (the preset uses
`all_resources`).

## 3. A find's line always plays

Cutting in was chosen over queueing. The find's line is the whole reward of the
object the child just touched, and a queue can be emptied by travel or by the
next line; a find is touched at most once, so it cannot pile up.

- `_speak(clip, caption, force)` — a forced line takes the channel even when it
  has no clip, and is captioned instead of waiting.
- `_discover()` sends the find's line as `_record(spec.found + ["must"])`, so the
  rule is explicit in the line, not inferred from an id prefix.
- The bake is the other half of the fix: before it, a find with no clip fell into
  the caption queue and was lost.

`godot/tools/qa/qa_find_line.gd`: **22 checks, 0 failures, 95 s**
(`godot/build/qa/153-find-line6`). For each of the three finds a real line is
playing (proved from the stream path), the child walks in, and the find's own
clip then owns the channel with its caption on the HUD:

- grove: busy `return-grove-7e2b4c11.ogg` → `secret-grove-tin-kettle.ogg`
- words: busy `return-words-5a9f2d33.ogg` → `secret-words-paper-boat.ogg`
- cove: busy `landmark-cove.ogg` → `secret-cove-brass-button.ogg`
- forced caption: a busy channel, then a caption-only line takes it.

## 4. The audit

One independent audit read the tree at `6bf5344`. It confirmed the voice work
(228/228, import regenerated after the re-encode, -20.6 LUFS measured
independently, the three `.ogg` names in the exported pack) and the 22/0 probe.
Its three real gaps:

1. **The foam was a whole-field wash** — fixed: removed from the data, the
   number falls back to 0.105 and is reported as such.
2. **The force rule lived in a string prefix** — fixed: an explicit `"must"` flag.
3. **Perf was not reported** — the change is fragment-only and adds no draw call;
   no frame figure was taken for it, and none is claimed.
4. Still open: `qa_find_line` copies helpers that belong in `qa_base`, and the
   ground shader now owns five looks fed by nine palette keys.

## 5. Gates on this tree

- Full suite: **SUITE PASSED — 59 of 59 scripts, 0 failures, exit 0**
  (`godot/build/qa/153-suite-final`).
- Pad probe: **30 checks, 0 failures** (`godot/build/qa/153-pad`).
- Find-line probe: **22 checks, 0 failures** (`godot/build/qa/153-find-line6`).
- Look probe: 7 checks, 0 failures (`godot/build/qa/153-falls-3`).
- The pack used for the export proof was written to the temp folder and deleted;
  the 11.37 build folder and the Ally zip were not touched.

## 6. Not proven

- The falls judgement is my eye on a chase still, not a child's.
- No frame-time measurement for the added fragment layers.
- No human, child or controller review. The 11.37 zip and its folder were not
  touched.
