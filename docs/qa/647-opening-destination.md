# 647 - the opening's sky-lantern destination off screen at the Grove/Words arrivals, and the Honey next-want caption late at the hand-off

- Repo `C:/Users/error/freebuff/projects/StarlightHollow`, branch `godot-development`.
- HEAD before this piece: `bf82444` (646 audit docs on `57858d8`). Fix commit: `a9e35ca` (pushed 13:28:47 UTC).
- No VERSION bump, no export, no build this turn. Every probe number below comes from the dev tree (`--path godot`) at `a9e35ca`; the 11.114 numbers come from the sealed EXE logs in `docs/qa/646/logs/`.
- No probe check, pass/fail bar, timing, movement, save or ending line was changed. `godot/tools/qa/qa_opening_loop.gd` is unchanged.

## 1. What the probe measures, and the cause in plain words

`qa_opening_loop.gd` samples one fixed world point, `DESTINATION := Vector3(-38.0, 34.0, -38.0)`, which is the star lantern in the sky (`StarlightLantern.SKY` in `godot/world/adventure/starlight_lantern.gd`). The sample is `explorer.camera.unproject_position(DESTINATION)`: the lantern has no HUD marker of its own; its screen position is where the player's camera projects it. `visible` is true only when the point is not behind the camera, projects inside the viewport, is in the frustum, `star_lantern.sky.visible` is true, and no scenery ray hits before it.

- At spawn the camera looks slightly down (measured: `look_pitch=0.000`, camera forward about 7.3 degrees down), the lantern is 21.06 degrees above the horizon at 87.7 m, and it reads `screen=(336,76)` at 1200x690 (`(341,75)` at 1280x720): whole on screen.
- On the way to Grove and Words the probe aims the camera up at the Meadow's golden bud (`_pitch_to(bud_point)`, 1.19 rad at the stand). The probe then only turns the yaw (`_turn_to`) on the walks and through the arches, so `look_pitch` stayed at 1.132 rad (measured at both arrivals: `look_pitch=1.132`).
- `meadow.gd` `_enter_island()` reset the arrival yaw (`explorer.rotation.y = yaw`) and wrote `explorer.camera.rotation.x = -0.02`, but the game runs the third-person chase camera, which builds its orientation from `explorer.look_pitch` every frame (`explorer.gd` `_update_chase_camera`), not from the camera node. `look_pitch` was never reset, so the pitch from the island just left went through the arch: the arrival view looked at the sky (the 11.114 stills show sky only) and the lantern, 22.37 degrees (Grove) / 22.24 degrees (Words) above the horizon at 88.7 / 88.6 m, landed 35.07 degrees below the camera axis - 1 to 3 px under the bottom edge.
- This is not a window-size rule: the viewport aspect only scaled the same miss (1200x690: view 1152x662, y=663 and 665; 1280x720: view 1152x648, y=649 and 651; the ratio is 1.003 of the half height in both). The 11.112 seal passed only because its probe log starts `START_WINDOW before=1280x720 ask=(1920, 1044) got=1920x1044 ok=true screen=(1920, 1080)`.

Fix (`godot/world/meadow.gd`, `_enter_island()`): reset `explorer.look_pitch = 0.0` on arrival, next to the `camera.rotation.x = -0.02` line. That is the spawn look (measured at spawn: `look_pitch=0.000`), so the arrival view is level in both views and the lantern sits where it sits at spawn. No clamp and no resolution case: with the look reset the lantern is inside the viewport at any size because the camera is level.

The HUD guide arrow is a different thing (it points to the next letter/page/arch, `hud.gd` `_guide_projection` / `guide_layout`): its 34x34 arrow already stays 17 px inside the edge along the target bearing, and its direction when the target is behind uses the camera-local vector. It was not touched. `hud.gd` was not touched in this piece.

## 2. Marker numbers now (measured)

Two sources: the official probe (`DESTINATION_*` lines: visibility and the projected centre) and a diagnostic copy of the same probe with two extra print statements only (same checks; `docs/qa/647/scripts/make_diag.sh` builds it from the unchanged probe, `logs/diag/diag-r1200.log` and `diag-r1280.log`). The extent is the projection of `SKY + (0, 7.7, 0)` (top of the spire) and `SKY - (0, 5.9, 0)` (bottom ring) through the same camera.

### 1200x690, viewport 1152x662 (`logs/qa_opening_loop-1200x690.log`, `logs/diag/diag-r1200.log`)
| sample | look_pitch | elevation | centre (probe) | lantern top .. bottom (diag) | visible / rect / frustum |
|---|---|---|---|---|---|
| spawn | 0.000 | 21.06 deg | (336, 76) | 21.9 .. 117.4 | true / true / true |
| one-third Grove | 0.000 | 20.26 deg | (343, 87) | 34.0 .. 126.6 | true / true / true |
| two-thirds Words | 0.000 | 20.12 deg | (344, 88) | 35.4 .. 128.0 | true / true / true |

### 1280x720, viewport 1152x648 (`logs/qa_opening_loop-1280x720.log`, `logs/diag/diag-r1280.log`)
| sample | look_pitch | elevation | centre (probe) | lantern top .. bottom (diag) | visible / rect / frustum |
|---|---|---|---|---|---|
| spawn | 0.000 | 21.06 deg | (341, 75) | 21.4 .. 114.9 | true / true / true |
| one-third Grove | 0.000 | 20.26 deg | (348, 85) | 33.3 .. 123.9 | true / true / true |
| two-thirds Words | 0.000 | 20.12 deg | (348, 86) | 34.7 .. 125.3 | true / true / true |

Before (11.114, `docs/qa/646/logs/`): 1200x690 Grove `screen=(333,663) rect=false frustum=false behind=false occluded=false`, Words `(333,665)`; 1280x720 Grove `(338,649)`, Words `(338,651)`; the diag copy on the old code read `look_pitch=1.132`, elevation 22.37 / 22.24 deg, the lantern spanning y 607.9 .. 713.2 (view 662).

Margins at the arrival now: the lantern's top sits 34.0 px (1200x690) and 33.3 px (1280x720) below the top edge for Grove, 35.4 px and 34.7 px for Words; spawn 21.9 px and 21.4 px, as in 11.114.

## 3. The Honey next-want caption at the hand-off (`At payoff +5 s Honey names the next want in words`)

- Failure line in 11.114 (both sizes): `HANDOFF caption='The Starlight Lantern is awake! Its light can reach all the way home.' voice=opening-lantern-lit.ogg playing=true queue=1`.
- Cause: `starlight_lantern.gd` `_light_lantern()` recorded the payoff line `game._record(["opening-lantern-lit", ...])` while Honey's near line `opening-lantern-near` ("There it is, under the dark lantern. Carry the star wick to its heart.", 4.687 s, logged `SPEECH388 park clip=opening-lantern-lit playing=opening-lantern-near`) was still playing. The speech park rule holds a story line behind the playing clip, so the payoff line only started when the near line ended, and the next-want line (`SpeechPolicy.waiting(["opening-lantern-next", ...])`, 4.360 s) waited in `line_queue` behind it. Measured in 11.114: probe detection to hand-off 5.1 s wall (`OPENING_LOOP_SIM wall=74.5`, `DIAG_HANDOFF wall_ms=79632` in the diag log), about 6.6 s after the true lit frame; the payoff line still had most of its 4.713 s to run. 11.112 passed only because its near line had almost finished when the wick landed.
- Fix: a small helper `_cut_line_for(line)` in `meadow.gd` (stops the playing line with `suppress_finish`, clears `cut_line`, then `_record(line)`) and `_light_lantern()` calls it for the payoff line. Honey's near line has done its job when the wick lands, so it is stopped and dropped, not replayed; the next-want line is still recorded right after with `SpeechPolicy.waiting` and queues behind the payoff line, so the chapter close still plays whole before the next chapter opens. Clip lengths measured by loading the `.ogg` streams: `opening-lantern-lit` 4.713 s, `opening-lantern-next` 4.360 s, `opening-lantern-near` 4.687 s.
- Result (both sizes): `HANDOFF caption='I wonder who lit the other return lanterns. Let's go find them.' voice=opening-lantern-next.ogg playing=true queue=0`; the three payoff hand-off checks pass (names the next want, caption on screen, 2/2 next-want points on camera). Diag: `DIAG_HANDOFF wall_ms=79632 voice_len=4.360 voice_pos=1.952` (1200x690), `wall_ms=79746 voice_len=4.360 voice_pos=1.952` (1280x720).

## 4. Probe runs at both sizes (`docs/qa/647/scripts/probe-647.sh`, dev tree at `a9e35ca`, console engine, Dummy audio, windowed D3D12, fresh data root, `STARLIGHT_QA_GRABBER=0`, the unchanged probe)

| run | window | exit | checks | failures | destinations | Honey | payoff frame |
|---|---|---|---|---|---|---|---|
| 1200x690 | `START_WINDOW skipped=qa window=1200x690 vsync=1` | 1 | 37 | 1 | visible=true (343,87) / (344,88) | pass | `PAYOFF_FRAME max=147.07 over_budget=2 over=[147.1, 23.6] samples=622` |
| 1280x720 | `START_WINDOW skipped=qa window=1280x720 vsync=1` | 1 | 37 | 1 | visible=true (348,85) / (348,86) | pass | `PAYOFF_FRAME max=24.66 over_budget=2 over=[24.7, 22.7] samples=632` |

- The only failure at both sizes is `The lit payoff has no frame over budget`.
- 1200x690: this run started while the suite was starting (`gate-647.sh` began 13:30:31 UTC, the probe finished 13:32:43 UTC) and the first lit frame read 147.1 ms. This is the known host-load item at 1200x690 (11.114: 38.80 ms, 18 over), recorded and accepted, not fixed here.
- 1280x720: red on the dev tree, and red with the old code on the same dev tree too. Same probe, same tree, old code (`logs/before-1280/qa_opening_loop-1280x720-before.log`): 37 checks, 4 failures - Honey, both destinations (338,649) / (338,651), `PAYOFF_FRAME max=25.40 over_budget=1 over=[25.4]`. The 11.114 sealed EXE read `max=21.94 over_budget=0` at 1280x720. The dev tree reads about 3 ms heavier on the payoff frame than the pack; the fix also puts the payoff line's speech start on the payoff frame (the probe's own `SPEAK_COST` at 1200x690 dev tree: `voice=0.84 hud=0.70 ms`). Whether 1280x720 stays green on a packed build is not proven here (no build this turn); if it reads over, the payoff line's start can be moved to a later frame (the probe's lit window spans about 2.4 s from the true lit frame to its read, and the measured next line started 1.95 s before the hand-off; not changed in this piece).
- Everything else in the probe that was green in 11.114 is still green at both sizes: 36 of 37 checks at 1200x690, 36 of 37 at 1280x720.

## 5. Stills (`docs/qa/647/stills-1200/` and `docs/qa/647/stills-1280/`, nine each, written by the probe)

`11.20-opening-spawn`, `11.20-opening-grove-arrival`, `11.20-opening-words-arrival`, `11.20-opening-wick`, `11.21-opening-payoff`, `11.21-opening-handoff`, `11.26-return-ask`, `11.26-return-hint`, `11.26-return-payoff`.
Seen on screen (both sizes): the Grove arrival still shows the dark sky lantern on its shaft at the upper-left-centre with the level Grove view behind it; the Words arrival still shows the grey sky lantern on the shaft at the upper-left against the pink sky. The HUD guide card, caption band, controls band and the Guide chip with its edge arrow are on screen as before (`hud.gd` unchanged).

## 6. Full suite run (`docs/qa/647/scripts/gate-647.sh`, main tree at `a9e35ca`, no `-Fast`, `qa.ps1 -Out build/qa/647-gate`)

Started 2026-12-28 13:30:31 UTC. Result: see section 6 result below and `docs/qa/647/logs/gate-summary.txt`.

- `suite-summary.txt` (`docs/qa/647/logs/gate-summary.txt`, 14:17:03 UTC): `commit=f49403256c236657ebf23b0683b43fb2a62168d1`, `tree=dirty` (the runner's own `--import` rewrote 6 `.import` files in the main tree; restored with `git checkout` after the run), `entries=125`, `pass-lines=5156`, `fail-lines=0`, `exit=1`, `verdict=SUITE FAILED: 1 script(s)`.
- The one red entry: `third_person` 54 checks, 2 failures (`godot/build/qa/647-gate/third_person.log`, copied to `docs/qa/647/logs/gate-third_person.log`): `third person helps a near miss (0.04 m band)` and `both views help to the same offset (0.04 vs 0.96 m)`. The 646 gate at `432ceb2` read `ASSIST band third=0.92 first=0.96`; this run reads `third=0.04 first=0.96`, with the same `clear`/`eye` values and `view_pitch=1.1666` (646: `1.1786`) at the `AIM283` mark after `game._travel("grove")` and the steep-down look.
- Cause not found within the time cap. A lead: this piece changed the arrival look pitch (`_enter_island` sets `explorer.look_pitch = 0.0`), and `qa_third_person` travels to Grove and then does a steep-down look and measures the third-person aim-assist band; the next step is to run `qa_third_person` alone at `a9e35ca` and at `bf82444` to see whether the arrival reset moves that band or whether the run is a flake. The destination probe checks themselves did not touch this path, and the 1280x720/1200x690 `qa_opening_loop` runs above were taken before the suite started or in its first minutes.

## 7. Not proven / still red

- No packed build this turn: the destination and Honey numbers come from the dev tree at `a9e35ca`, not from an exported EXE.
- `qa_opening_loop` payoff frame: 1200x690 red (accepted host-load item; 147.1 ms in this run, which overlapped the suite start). 1280x720 red on the dev tree (24.66 ms, 2 over); red on the dev tree with the old code as well (25.40 ms, 1 over); green on the 11.114 sealed EXE (21.94 ms, 0 over). Needs a packed build to confirm.
- No human play, no pad or touch on a device, no handheld frame rate.
- The other open reds of 11.114 (`qa_356_cove_check` 90/1, `qa_331_stills` 24/1, `qa_331_perf` 7/1) are not touched.
