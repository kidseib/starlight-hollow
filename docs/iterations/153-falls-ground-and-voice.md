# 153 — the falls ground earns a small gain, the finds get voices

## What changed

1. **Ground layers in the terrain shader.** `Scenery.pastel_imported_art` gained
   scree, run-off and foam layers, all off by default and driven by palette keys.
   The falls name scree 0.44 and run-off 0.34; foam stays available but off.
   Structure 0.101 → **0.105**, colours 72 → 77 at the play stand.
2. **A foam band was tried and withdrawn.** It measured 0.113 but lifted every
   grass cell of the frame (+0.05 to +0.09), so it was a wash over dry ground,
   not a shoreline. An audit named it; the data no longer asks for it.
3. **Three find lines baked.** `secret-grove-tin-kettle`,
   `secret-words-paper-boat`, `secret-cove-brass-button` — af_sky, 1.05 speed,
   4.4–4.8 s, -20.4 to -20.6 LUFS, in `extra_lines.json` and the manifest, and
   present in an exported pack.
4. **A find always speaks.** `_speak(clip, caption, force)` and an explicit
   `"must"` marker on a find's line; a find cuts in rather than queueing, because
   the line is the whole reward and a queue can be emptied. `qa_find_line.gd`
   proves it on all three finds with a real line playing: **22 checks, 0
   failures**.

## Evidence

- `docs/qa/153-falls-look-and-voice.md` holds the numbers, the still hashes, the
  loudness table and the audit findings.
- Stills in `docs/qa/153-falls-look/`.
- Suite and pad lines: see the checkpoint in `MISSION_STATE.md`.

## Open

- The falls still ranks last; the lever left is a real water-aware band or a
  silhouette on the field, not another tone wash.
- `qa_find_line` duplicates helpers that belong in `qa_base`.
- No frame measurement for the fragment layers, and no human review.
