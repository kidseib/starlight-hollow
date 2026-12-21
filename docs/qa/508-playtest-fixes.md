# 508 — five fixes for the 507 live-playtest defects, and a by-hand check of each

Date: 21 December 2026. Branch `godot-development`. Start HEAD `84970d6` (`507` record).
Kind: game code + record. No art, no new system, no perf budget moved, nothing
touched in the WindPerch rebuild, the row-5 puzzle rows or the three stale comments.
Backdrop: `docs/qa/507-playtest.md`.

Commits on top of `84970d6`:

- `e103b16` 508: fix the five 507 playtest defects (6 files, +144/−5)
- `ea44d4e` 508: keep camera-only occluders off layer 1 when the Meadow is set active (1 file)

## 1. What changed, by defect

### 1. First action hint ("Q Hold: vines")

- **Rule chosen:** Q brings out the Leafwhisk. While the Leafwhisk is out, standing
  near a vine tangle tickles it free. No click is needed.
- `godot/world/adventure/opening_quest.gd`: the tickle condition is now
  `player.using_whisk` alone inside the 5.8 m reach (the `player.zap_held()` half
  was dropped). The prompt text is now
  `WASD Move • Mouse Look • Q: Leafwhisk tickles vines`.
- While the Leafwhisk is out and tangles remain, a translucent green ground ring
  of radius 5.7 m is drawn around the child's feet, so the reach is visible.

### 2. The forward snag at the pond rim and bridge edge

- **Cause:** the invisible pond rim posts (`PondRim*`) were skipped for the whole
  bridge corridor (6.5 m along × 3.0 m across). That left the pond open beside both
  ramp ends; a child stepped in there, then the rim posts inside the pond stopped
  forward while strafe could still slide.
- `godot/world/meadow_world.gd` `_build_pond_bridge`: new `PondEdgeGuard` body
  (layer 1) with three seal boxes beside the ramp ends and two rail boxes along
  the deck, so the water edge and the parapets stop the child softly.

### 3. The camera inside the planks and behind the lotus-leaf clumps

- `godot/player/explorer.gd`: new `CAMERA_OCCLUDER_LAYER := 128` (layer 8). The
  chase sphere cast now uses mask `1 | 128`; the child's own mask stays layer 1.
- `godot/world/meadow_world.gd`: `ReedCameraOccluder` (one camera-only cylinder
  per reed clump, radius 0.85 × reed scale, height 3.0 m) and
  `PondBridgeCameraOccluder` (parapet and underbody boxes, layer 128). The chase
  camera pulls in against them, and the child walks through them.
- `set_active()` now keeps layer 128 for bodies marked `camera_occluder` (commit
  `ea44d4e`). Before that fix it reset every `StaticBody3D` to layer 1 or 2, which
  put the camera occluders on the child's layer and broke three suite checks (see
  section 4).

### 4. The pond rule

- **Rule written down:** *Open water is not walkable; the bank edge stops the child
  softly.* The same rule is applied at the Cove: `godot/world/adventure/island_runtime.gd`
  adds a `CoveSeaEdgeGuard` ring at `_cove_edge_radius - 0.6` with a gap at the
  jetty (±0.06 rad). The 507 hand run saw walkable water only at the Meadow pond
  and the Cove shallows. Grove, Falls, Words, Peaks and Hollow were not walked in
  507, so "no open walkable water there" is not proven; the rule is recorded here
  so the next live playtest can check each land against it.
- Not hand-tested: the Cove guard (see section 5).

### 5. HUD pickup count vs save count

- **Where the mismatch came from:** the HUD `✦ N` counter counts the FunPass
  sparkle orbs taken in this visit (`taken_count`, which was never saved). The save
  JSON key `collected` holds only Prism sparkles (`meadow:7`, `meadow:1`,
  `meadow:9`). So the HUD counted unsaved orbs, and nothing in the save recorded
  them.
- `godot/world/adventure/adventure_save.gd`: new `orbs` dictionary in the save,
  keys `"zone:index"` (meadow, grove, words × 40), sanitised by a whitelist on
  load, written as `"orbs": [...]`. `collected` is unchanged.
- `godot/world/fun_pass.gd`: each pickup has a key `"%s:%d" % [zone_id, index]`.
  Saved-taken pickups are hidden on load and counted in `taken_count`. `_take_pickup`
  writes `save.orbs[key] = true; save.write()` at once, so an abrupt exit keeps it.

## 2. By-hand check, real windowed D3D12 game, real input

Method: fresh local windowed run of the non-console Godot 4.7.2 executable
(project `godot/`, at commit `e103b16`), real OS key holds/taps and clicks through
Win32 `SendInput` (`build/qa/508/work/input.ps1`), desktop captures for stills.
No headless run counts here. Profile in use: developer save (`dev`), because the
developer flag was already on in that profile.

| # | What was done by hand | UTC time (21 Dec 2026) | Result seen on screen |
|---|---|---|---|
| 1 | Hub arrival | 07:05:27 | Prompt: `WASD Move • Mouse Look • Q: Leafwhisk tickles vines` (still `01-hub-arrival-prompt.png`) |
| 1 | Pressed Q | 07:05:52 | Leafwhisk out; green reach ring radius 5.7 m around the child's feet (still `02-leafwhisk-reach-ring.png`) |
| 1 | Walked near the bench tangles with the Leafwhisk out, no clicks | 07:14:58 (repeated 07:32:25) | All 3 tangles cleared free; card changed to `Zap Mossy Puff to wake the sunbeam / ☀ 0 of 3 sunbeams lit`; prompt `WASD Move • Mouse Look • Click: zap Mossy` (still `03-vines-tickled-prompt-zap-mossy.png`) |
| 1 | Q toggle | 07:33 | Q toggles Leafwhisk ↔ Starbolt; with the Leafwhisk out a click does not zap (confirmed) |
| 2 | A 900 ms from the bridge ramp | 07:30:53 | Child landed on the bank beside the bridge, not in water |
| 2, 4 | W 1000 ms from the pond rim beside the reeds | 07:31:18 | Child stopped at the pond rim; water beyond; no snag (still `07-pond-edge-forward-held.png`) |
| 2 | S 700 ms | 07:31:49 | Child moved back freely |
| 3 | Stood on the deck, camera behind | 07:30:27 | Child fully visible, camera behind, pond and reeds clear, no planks in view (still `06-bridge-child-visible.png`) |
| 5 | Took orbs during play | 07:13:15, 07:25:49 | HUD `✦ 1`, then `✦ 2`; JSON written at once with `orbs` 1, then 2 entries (rev 296, 299) |
| 5 | Normal exit: Esc pause card, then Alt+F4 | 07:26:45 | Process gone; JSON same 2 orbs as the HUD `✦ 2`; `collected` 3 Prism sparkles. Backup in `build/qa/508/work/after-normal-exit-dev1.json` |
| 5 | Relaunch | 07:28 | HUD showed `✦ 2` on arrival (matches saved orbs) |
| 5 | Walked more orbs | 07:29:18 → 07:30 | HUD `✦ 6` with JSON rev 306 = 6 orbs; then HUD `✦ 7` with JSON rev 307 = 7 orbs (`meadow:10,9,11,5,1,13,3`) |
| 5 | Abrupt exit: `Stop-Process -Force` on pid 18816 with HUD `✦ 7` on screen | 08:00:32 | Process gone with no exit path; JSON rev 307 still holds 7 orbs (still `08-hud-orbs-before-abrupt-exit.png` shows HUD `✦ 7`) |

Stills are in `build/qa/508/stills/`: `01-hub-arrival-prompt.png`,
`02-leafwhisk-reach-ring.png`, `03-vines-tickled-prompt-zap-mossy.png`,
`06-bridge-child-visible.png`, `07-pond-edge-forward-held.png`,
`08-hud-orbs-before-abrupt-exit.png`.

### What was NOT reached by hand

- **Opening 0 → 3 sunbeams was NOT completed by hand.** Only step 1 (3 tangles
  cleared by the Leafwhisk rule) was proven by hand. After a restart the tangles are
  rebuilt unless `meadow-sunbeam-mossy` is collected, and Mossy Puff runs to its
  home at `(4.6, 0, 9.4)` after the rescue. Puff was seen there (orange, white
  selection ring) at 07:33–07:34, but clicks at 07:34:15 and 07:35:05 did not save
  `meadow-sunbeam-mossy` (save revision stayed 307). The trail sunbeam and the
  golden bud were not reached. The exact prompt text after the vine task is shown
  above (`03-…png`).
- Strafing into the water from the deck was not tested.
- The 507 reed-clump camera spot was not visited again by hand; the bridge still
  (`06-…png`) and the code path are the only evidence.
- The Cove sea guard was not visited.
- No frame-rate, audio, pad or child test.
- The pause card itself does not write the save; the orbs were already saved at the
  moment each orb was taken, so a pause-card exit cannot lose one.

## 3. Where the run stopped

Target 95 min, hard stop 110 min from ~06:48 UTC. The suite run and the hand run
shared the desktop, so both ran slowly. Stopped at ~08:38 UTC by the time limit.

## 4. Suite

### 4.1 Run 1 on the committed fix `e103b16` (complete)

`build/qa/508-full`, clean tree at `e103b16`, suite summary:
`entries=98`, `pass-lines=4621`, `fail-lines=0`, `exit=1`,
`verdict=SUITE FAILED: 3 script(s)`.

The three failed scripts:

| Script | Failure seen in its log | Cause | State after `ea44d4e` |
|---|---|---|---|
| `first_sixty` | `No interaction gap exceeds five seconds (5.7)`; `FIRST_SIXTY: reached=37/39 interactions=29 per_minute=29.0 max_gap=5.7`; `SLOW_GAP: 5.7 s at route index 12` | Not found. The 504 baseline was `max_gap=4.6` twice. | **Still fails in the real runner** (5.7 s in run 2, see 4.2). A focused run with `--fixed-fps 60` passed (max_gap 0.8) but that fake clock is not the suite. |
| `bridge_cross` | `FAIL: The camera does not jump over the crown (0.47 m)`; `cam_jump=0.47` (baseline 0.04) | `set_active()` reset `PondBridgeCameraOccluder` from layer 128 to layer 1, so the camera hull blocked the child and the cast popped at the crown. | Fixed in `ea44d4e` (meta `camera_occluder` keeps layer 128). Focused run: `cam_jump=0.04`, 8 checks, 0 failures. Run 2 log: same. |
| `hub_clarity` | `HUBGUARD FAIL Letterleaf Grove sightline ... ray=HIT 31.7 m at .../ReedCameraOccluder`; `Pebblecount Cove ... HIT 21.4 m at .../ReedCameraOccluder` | Same `set_active()` reset put `ReedCameraOccluder` on layer 1, so the mask-1 sightline ray hit it. | Fixed in `ea44d4e`. Focused run: 33 checks, 0 failures. |

Focused logs kept in `build/qa/508-fix/`: `hub_clarity.log` (33/0),
`bridge_cross.log` (8/0), `first_sixty.log` (0 failures under `--fixed-fps 60`),
`movement.log` (17 PASS, 0 FAIL).

### 4.2 Run 2 on `ea44d4e` (started 08:15 UTC, clean tree)

Command: `qa.ps1 -Godot <4.7.2 console EXE> -Out build/qa/508-full2`.
The run was **still going at the hard stop**. It was not finished, so it has no
verdict. State at the stop: see section 6.

- `first_sixty` in this run: `FIRST_SIXTY: reached=37/39 interactions=29
  per_minute=29.0 max_gap=5.7`, `SLOW_GAP: 5.7 s at route index 12` — the same
  failure as run 1.
- `bridge_cross` in this run: `CROSS ... cam_jump=0.04`, `8 check(s), 0 failure(s)`.

## 5. What is not proven

- Opening 0 → 3 sunbeams by hand (only step 1, the vine task to 0 of 3 lit, was
  done by hand).
- The Cove sea guard by hand; strafing into the pond from the deck; the 507
  reed-clump camera spot by hand.
- The 3 tangles cleared free after a save that already holds `meadow-sunbeam-mossy`.
- Run 2 of the suite did not finish; there is no green full-suite verdict on the
  final commit. `first_sixty` still fails in the real suite runner (5.7 s gap
  against a 5.0 s limit) and its cause is not found.
- The Cove, Grove, Falls, Words, Peaks and Hollow water edges by hand.
- Frame rate, audio, gamepad, touch, child playtest.

## 6. Suite state at the hard stop and next piece

- Committed tree: `ea44d4e` (clean at the suite start; this record is the only
  later change).
- Suite run `build/qa/508-full2` at `ea44d4e` started 08:15 UTC. At the hard stop
  the run was **not finished** (at 08:34 UTC it had 41 of 98 entries, 40 logs).
  The qa.ps1 console had 0 FAIL lines and 0 ok lines at that moment (its output
  is buffered); of the 40 finished logs only `first_sixty` reports a failure
  (`First sixty density smoke: 1 failure(s)`, the 5.7 s gap written above). The
  other 39 finished logs show no failure. The run was left running at the stop;
  it needs about 25 more minutes to reach a verdict.
- **Next piece:** the live playtest of the 11.81 build (or a fresh local windowed
  run), continuing from Sunbeam Meadow through Letterleaf Grove, Tallybrook Falls,
  Storysong Glade (Words), Pattern Peaks, Lantern Hollow and Pebblecount Cove.
  Check each land against the written water rule, and finish the Meadow opening
  to 3 of 3 sunbeams by hand. Before that, the next code piece should find the
  `first_sixty` 5.7 s gap and re-run the full suite to a green verdict.

**Update (509):** run 2 finished at 08:48:30 UTC: `entries=98`, `pass-lines=4622`,
`fail-lines=0`, `exit=1`, `SUITE FAILED: 1 script(s)` — only `first_sixty`
(5.7 s gap). See `docs/qa/509-first-sixty-gap.md` for the cause, the fix in
`9082df3` and the green suite on that commit.
