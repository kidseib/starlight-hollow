# 321 — crouched pickup, typed speech policy, credits beside the EXE, two record slips

Date: 15 December 2026. Branch `godot-development`. Start HEAD **`e6161e5`**,
tree clean. Code commits **`ff582d5`** (pickup), **`f9ce760`** (speech policy),
**`e5a856d`** (build script). Gate run on **`e5a856d`**, clean tree. This record
and the two corrections are the one commit after it; HEAD differs from the gate
commit in documents only. No version bump (`godot-alpha.11.61`), no release
export, no seal, no publish.

Runs: `godot/build/qa/321-suite/` (the gate), `godot/build/qa/321/crouch-before/`,
`crouch-after/`, `speech-before*/`, `speech-after*/`, `policy-edge/`,
`speech-policy-230/`, `export-proof/`. All under `godot/build/`, which is
gitignored, so every log and still below can be re-run.

## 1. What crouch really did

**There is no crouch for the child in this tree.** Read from the running game by
`qa_321_crouch.gd` (`CROUCH321_TREE`):

- `InputMap`: **13** actions — `back, codex, forward, jump, left, pause, puff,
  replay, right, start, tool, view, zap`. No crouch action.
- `Explorer`: no crouch script variable or state.
- `player.glb`: **18** clips (`fall, fall_hold, glide, glide_hold, grab,
  grab_hold, idle, idle_hold, interact, interact_hold, jump_hold, jump_up, land,
  land_hold, pull_up, pull_up_hold, run, run_hold`). No crouch clip.

**The one thing that crouches is a pickup.** `fun_pass.gd` `_build_pickups()`
has piece 120's `crouches` flag: `point.y -= 0.45`. Of the **40** fun-layer
pickups: **1 crouched** (lowered), **31 standing**, **8 elevated** (1.60 m),
0 other. The crouched one is `FunPickup30` at base `(-9, -1, 14)`, **0.430 m**
above the ground there; the standing one used by the probe is `FunPickup28` at
`(15, 0, 14)`, **0.880 m** above its ground.

**The find itself (the hand, the reach, the lift, the reward) was never broken
by height.** `FoundSecret.flat_gap()` is horizontal and `holding()` is
input-based. In the probe, a standing child and a child held 0.45 m lower at the
same x/z, 2.00 m from the Meadow rock (`flag=find-meadow-rock`, centre
`(15, -1, -17)`), get the same answer before and after the fix:

```text
CROUCH321_FIND child=stand  gap=2.000 below_ground=-0.020 prompt='✦  Hold to look' hud='✦  Hold to look' held=true hold_mid=0.52 spark_mid=2.177 ring_mid=1.204 lamp_mid=1.847 taken=true lift_frames=24 flag=true pop_rise=0.363 gone=true
CROUCH321_FIND child=crouch gap=2.000 below_ground=0.430  prompt='✦  Hold to look' hud='✦  Hold to look' held=true hold_mid=0.50 spark_mid=2.025 ring_mid=1.201 lamp_mid=1.733 taken=true lift_frames=24 flag=true pop_rise=0.382 gone=true
```

**What height did change is the fun-layer walk-in pickup.** `fun_pass.gd:128`
tested `player.global_position.distance_to(node.global_position) < 1.45` — a
**3D** distance to the bobbing orb. So the horizontal circle was
`sqrt(1.45² − dy²)`, smaller the further the orb sat from the child's feet:

| orb | standing child | child held 0.45 m lower |
|---|---|---|
| lowered pickup, base 0.43 m above ground | 1.385 m | 1.153 m |
| standing pickup, base 0.88 m above ground | 1.153 m | 0.575 m |

Measured, before the fix (`crouch-before`, the old code): at **1.25 m**
horizontal, the lowered pickup was taken by the standing child (`gap_3d=1.317`,
`taken=true`) but **not** by the lowered child (`gap_3d=1.519`,
`taken=false`), and the standing pickup was taken by **neither**
(`gap_3d=1.517` standing, `1.810` lowered). The zap hand at 2.00 m was not
height-dependent: all four item × child combinations aimed, took the pickup and
raised it 0.900 m.

## 2. The fix and the probe's before and after

`godot/world/fun_pass.gd`, `_process`:

```gdscript
var flat_gap := 1.0e9
if is_instance_valid(player):
    flat_gap = Vector2(player.global_position.x - node.global_position.x,
        player.global_position.z - node.global_position.z).length()
if flat_gap < 1.45:
    _take_pickup(i)
```

Nothing else in `fun_pass.gd` moved: the bob (`±0.11`), the spin, `_take_pickup`,
`_tween_pop` (+0.9 m rise and hide), the answer and the pads/pots/puffs are
untouched. `FoundSecret` was not touched at all: `REACH` **2.2 m**, `TOUCH`
**2.6 m**, `NOTICE` **2.9 m**, `HOLD_TIME` **0.8 s**, the reward flag and
`_lift`/`_pop` are as 318 left them. No movement, jump, regrade, fog, exposure,
renderer or pin changed.

Probe: `godot/tools/qa/qa_321_crouch.gd`, run with
`qa.ps1 -Out build/qa/321/<dir> -Scenario tools/qa/qa_321_crouch.gd` from the
repo root. A "crouched child" is the same child held 0.45 m lower at the same
x/z (the same drop piece 120 gives the lowered pickup), by a physics tick
appended **after** hers (`CrouchHold`), so her own aim/zap loop keeps running.
The probe pauses `FunPass._process` while it places and resets the child, then
starts it again at the asked distance.

Before (`crouch-before`): **41 checks, 3 failures**. After (`crouch-after`):
**41 checks, 0 failures**, exit 0.

```text
CROUCH321_PICKUP item=crouched child=stand  route=walk distance=1.25 gap_flat=1.250 gap_3d=1.317 taken=true  rise=0.971 hidden=true
CROUCH321_PICKUP item=crouched child=crouch route=walk distance=1.25 gap_flat=1.250 gap_3d=1.519 taken=true  rise=0.820 hidden=true
CROUCH321_PICKUP item=standing child=stand  route=walk distance=1.25 gap_flat=1.250 gap_3d=1.517 taken=true  rise=0.891 hidden=true
CROUCH321_PICKUP item=standing child=crouch route=walk distance=1.25 gap_flat=1.250 gap_3d=1.810 taken=true  rise=0.790 hidden=true
CROUCH321_PICKUP ... route=walk distance=1.50 (all four) gap_flat=1.500 taken=false hidden=false
CROUCH321_PICKUP ... route=zap  distance=2.00 (all four) aimed=true interact=0.45 taken=true rise=0.900 hidden=true
```

| item | child | route, gap | before (old code) | after |
|---|---|---|---|---|
| lowered (`FunPickup30`) | standing | walk 1.25 m | taken, rise 0.974 m | taken, rise 0.971 m |
| lowered | lowered 0.45 m | walk 1.25 m | **not taken** (3D 1.519) | taken, rise 0.820 m |
| standing (`FunPickup28`) | standing | walk 1.25 m | **not taken** (3D 1.517) | taken, rise 0.891 m |
| standing | lowered 0.45 m | walk 1.25 m | **not taken** (3D 1.810) | taken, rise 0.790 m |
| both | both | walk 1.50 m | not taken | not taken |
| both | both | zap 2.00 m | aimed, taken, rise 0.900 m | aimed, taken, rise 0.900 m |

- **Same pickup as a standing child:** all four walk-in cases now take at
  1.25 m and none at 1.50 m; the crouched and standing pickups, and the standing
  and lowered child, get the same radius (1.45 m horizontal). The zap hand
  already worked for every case and still does (`interact` 0.45 s).
- **Hand and item move together:** the find's ring scale is 1.200 vs 1.201 and
  the lift lands after 24 vs 24 frames (`hold` 0.52 vs 0.50 at 0.40 s, spark
  2.177 vs 2.025 inside the ±0.11 breathing, lamp 1.847 vs 1.733). No find
  animation was changed.
- **Item still lifts clear:** the find pop rises 0.363 / 0.382 m; the pickup pop
  rises 0.790–0.971 m at the 1.25 m walk-in (bob phase) and 0.900 m at the zap,
  then hides (`hidden=true`). Checks require find rise ≥ 0.30 m, zap rise
  ≥ 0.55 m, and hidden for both.
- **Consequence to know (corrected by 323):** the 8 elevated pickups (base 1.60 m
  above ground) had an orb-to-child-node 3D vertical gap of 1.50 m ± 0.11 m bob
  = **1.39–1.61 m** before, so the old 3D rule `< 1.45 m` could fire when the orb
  was at the bottom of its bob (`bob < −0.05 m`) and the child stood within about
  **0.41 m** horizontally — directly underneath, not from the side. It was not
  "never fired before": with 321's horizontal rule alone the 8 elevated pickups
  would have had the same 1.45 m walk-in circle as the other 32, and **piece
  323 excludes them**: it keeps walk-in for the 32 hand-reachable pickups only
  and leaves the 8 elevated on the aimed zap (see `docs/qa/323-fixes.md`).
  [Corrected by 324: the live clause "with the horizontal rule they now have the
  same 1.45 m walk-in circle as the other 32" was false after 323 — the 8
  elevated pickups have no walk-in circle now; the old 321 sentence is kept in
  the 323 marker below.] [Corrected by 323: the old sentence read "had a 3D
  gap of at least 1.50 m before, so the walk-in never fired for them; with the
  horizontal rule they now have the same 1.45 m walk-in circle as the other
  32."]

Stills, 1280×720, from a standing child 2.00 m from the item, in
`godot/build/qa/321/crouch-after/`:

- `321-crouched-pickup.png` — the lowered `FunPickup30` at the pond bridge (the
  glowing orb on its low stand), child at `(-10, -1, 16)` facing it.
- `321-standing-pickup.png` — the standing `FunPickup28` near the market (orb at
  standing height with its ring), child at `(15, -1, 16)` facing it.

Opened: both show the child in the world facing the named pickup. Both stills
are of a **standing** child; the lowered child is measured in the numeric
trials, not in a still. (A downscaled preview was viewed; the files are
849 KB / 963 KB on disk, 1280×720 as logged.)

## 3. The speech policy in code

`godot/world/adventure/speech_policy.gd` and `godot/world/meadow.gd` `_record`.

**Before** — `_record` asked for an `int` and the policy lived in slot three of
the data array, read at the boundary (`SpeechPolicy.of(line)` did
`var marker: Variant = line[2]`):

```gdscript
var policy: int = SpeechPolicy.of(line)
if policy == SpeechPolicy.Mode.WAIT and voice.playing:
    line_queue.append([str(line[0]), str(line[1])])
    return
NarrationLog.add("queued", str(line[0]), ...)
if is_instance_valid(island):
    island.note_line(str(line[0]))
_speak(catalog.clip(str(line[0])) ..., str(line[1]), policy == SpeechPolicy.Mode.FORCE)
```

**After** — a typed parsed line, one named case per policy:

```gdscript
enum Mode { CUT, WAIT, FORCE }

class Line:
    extends RefCounted
    var clip: String = ""
    var caption: String = ""
    var policy: Mode = Mode.CUT

static func parse(line: Array) -> Line:
    if line.size() < 2:
        return null
    var out := Line.new()
    out.clip = str(line[0])
    out.caption = str(line[1])
    if line.size() > 2:
        out.policy = _policy_of_slot(line)
    return out

static func _policy_of_slot(line: Array) -> Mode:
    var marker: Variant = line[2]
    if marker is bool:
        return Mode.WAIT if bool(marker) else Mode.CUT
    if marker is String and String(marker) == MUST:
        return Mode.FORCE
    _report(marker)
    return Mode.CUT
```

and `meadow.gd`:

```gdscript
var parsed := SpeechPolicy.parse(line)
if parsed == null:
    return
if parsed.policy == SpeechPolicy.Mode.WAIT and voice.playing:
    line_queue.append([parsed.clip, parsed.caption])
    return
NarrationLog.add("queued", parsed.clip, ...)
if is_instance_valid(island):
    island.note_line(parsed.clip)
_speak(catalog.clip(parsed.clip) if not parsed.clip.is_empty() else null,
    parsed.caption, parsed.policy == SpeechPolicy.Mode.FORCE)
```

- **A wrong policy is reported with `push_error` at parse time; the line falls
  back to CUT, not a hard failure.** `_report(marker)` calls `push_error`
  (`ERROR: SPEECH321 bad speech policy 'wait' (typeof 4): a line's third slot
  must be absent (CUT), true (WAIT) or "must" (FORCE); the line runs as CUT`),
  once per distinct value. The game keeps running and the line still runs as CUT
  as before; it is not a failed load.
- **The slot stays in the data.** Lines live in the content catalog, the zone
  definitions and the story records; converting them at load would copy every
  line and touch every reader for no gain. `parse()` is the one boundary that
  reads slot three; `SpeechPolicy.of()` and `waiting()`/`forced()` stay for
  probes written against 230, and `waiting()` builds `[clip, caption, true]`
  exactly as before.
- **Probe:** `godot/tools/qa/qa_321_speech.gd`, one zone (Meadow), five steps:
  a plain CUT line (`meadow-arch`), a WAIT line while the voice channel is busy
  (`call-site-33a3f8f5`, must queue and leave the caption alone), the queued
  WAIT line once the channel frees, a FORCE line (`pattern-again`), and a plain
  CUT line (`praise-47aa2927`). Runs: `speech-before` (old code, `e6161e5`) and
  `speech-after` (new code, `f9ce760`), plus the same pair with
  `STARLIGHT_QA_CAPTION_TEXT_ONLY=1` and `STARLIGHT_QA_NO_VOICE=1`.
  `speech-before`/`speech-after`: 17 checks, 0 failures each; text-only 17/0
  each; no-voice 13/0 each.

Identical on one zone, before vs after (`SPEECH321_STATE`/`QUEUE`, `at_ms` and
the draining `caption_time` omitted; every other field equal):

| step | policy | clip | caption | want_hold | clip_len | queue |
|---|---|---|---|---|---|---|
| 1 | CUT | `meadow-arch` | Choose a glowing arch. Each one leads somewhere new. | 3.809 | 3.459 | 0 |
| 2 | WAIT | `call-site-33a3f8f5` | (caption stays "Choose a glowing arch…", playing `meadow-arch.ogg`) | — | — | 1 |
| 3 | WAIT | `call-site-33a3f8f5` | Explore this island. Find a glowing sign, listen to Honey, and zap your answer. | 5.874 | 5.524 | 0 |
| 4 | FORCE | `pattern-again` | Now you! Same order! | 2.421 | 2.071 | 0 |
| 5 | CUT | `praise-47aa2927` | You did it! | 2.000 | 1.519 | 0 |

`want_hold = max(2.0, clip_len + 0.35)`. Caption text, clip id, policy and hold
are byte-identical between the two logs; the only differences are the millisecond
sampling jitter in `at_ms` and the draining `caption_time` (e.g. 3.708/3.708,
5.723/5.723, 2.320/2.320, 1.900/1.900; queue 1 at step 2 in both).

- **`STARLIGHT_QA_CAPTION_TEXT_ONLY=1`:** before and after cut the card to the
  first 8 characters — `'Choose a'`, `'Explore '`, `'Now you!'`, `'You did '` —
  with the same hold (3.809 / 5.874 / 2.421 / 2.000); the voice still plays.
- **`STARLIGHT_QA_NO_VOICE=1`:** before and after four steps (13 checks),
  `voice_playing=false`, full captions, same holds; the WAIT line plays at once
  because the channel is not busy (WAIT queue behaviour is covered by step 2 of
  the normal run).
- **Edge run** (`policy-edge`, `STARLIGHT_QA_POLICY_EDGE=1`): 8 checks, 0
  failures — plain → CUT with clip/caption, one-slot → null, WAIT → WAIT,
  FORCE → FORCE, `false` → CUT, a fourth slot ignored (third `true` → WAIT), and
  `"wait"` → CUT with `logged=1` and the engine `ERROR:` line quoted above.
- **230's probe still passes its logic checks** (`speech-policy-230`: 19 checks,
  2 failures). The 2 failures are its source scan: `qa_231_audit.gd:145` already
  reads `line[2]` (3 hits, 1 stray), which audit 231 recorded; `speech_policy.gd`
  remains one of the two allowed hits. The sweep (1,692 arrays, 0 mismatch),
  edges (10, 0 mismatch), unknown logged once, and end-to-end all pass.
- **Gate entries that exercise speech** (`voice_channel`, `narration`,
  `narration_lifecycle`, `voice_library`, `voice_preload`) all pass with 0
  failures in the gate (§6).

## 4. Credits and licence texts beside the EXE

The build script in this tree is **`godot/tools/qa/windows/build.ps1`** (there is
no `godot/build.ps1` at `e6161e5`). After the export and `BUILD.txt`, it now
copies, verbatim, into the output folder:

| file in the export folder | source | sha256 (source = exported) |
|---|---|---|
| `ASSET_CREDITS.md` | `docs/ASSET_CREDITS.md` | `5cd873a6…ffab35` (13,315 bytes) |
| `RUNTIME_CREDITS.md` | `godot/ASSET_CREDITS.md` | `2d6cb47c…020f3e` (18,771 bytes) |
| `licenses\Apache-2.0.txt` | `godot/licenses/Apache-2.0.txt` | `cfc7749b…523d30` (11,358 bytes) |

then writes `SHA256SUMS` over every file in the folder except itself, sorted,
LF line endings, `<lowercase sha256> *<relative/posix/path>`, and reads every
hash back to verify it. `RUNTIME_CREDITS.md` is an addition: `docs/ASSET_CREDITS.md`
says at its top "Runtime asset credits remain in `godot/ASSET_CREDITS.md`", and
11.61 shipped that runtime file alone as `ASSET_CREDITS.md` (its hash `2d6cb47c…`
equals 11.61's `ASSET_CREDITS.md`); now both are readable beside the EXE so the
pointer in the text is satisfied on disk. No credits text was edited: the three
exported hashes equal the three source hashes.

Throwaway export, from the gate commit `e5a856d` with `-Gate build/qa/321-suite`:

```text
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/build.ps1 -Gate build/qa/321-suite -Out build/qa/321-export
GATE OK  commit=e5a856de134183ab3b9e992aa6907da006d255fd entries=73 pass-lines=3288 fail-lines=0 exit=0 tree=clean
Built ...\build\qa\321-export\StarlightHollow.exe (211,079,080 bytes) godot-alpha.11.61
Credits: ASSET_CREDITS.md (13,315 bytes), RUNTIME_CREDITS.md (18,771 bytes), licenses/ (1 file(s))
SHA256SUMS 5 line(s), all verified: ASSET_CREDITS.md, BUILD.txt, licenses/Apache-2.0.txt, RUNTIME_CREDITS.md, StarlightHollow.exe
```

Folder contents and `SHA256SUMS` (quoted; copies kept in
`godot/build/qa/321/export-proof/`):

```text
ASSET_CREDITS.md  BUILD.txt  RUNTIME_CREDITS.md  SHA256SUMS  StarlightHollow.exe  licenses/Apache-2.0.txt

5cd873a6c9d6e57a63136f4fca70fd7753311949c3cd4b79c29632cb32ffab35 *ASSET_CREDITS.md
dedc0b70335a872a83271c7bf7e0c686d4603462fefca66580b39e94c2255ded *BUILD.txt
cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30 *licenses/Apache-2.0.txt
2d6cb47c587bf211f63657abaa779ef0236e33de097b927a07735265c2020f3e *RUNTIME_CREDITS.md
0125b2e197c4d0d85beef769ab0d72d269044601e410ec2acecc78b1e23eecee *StarlightHollow.exe
```

`sha256sum -c SHA256SUMS` in that folder: `ASSET_CREDITS.md: OK`, `BUILD.txt: OK`,
`licenses/Apache-2.0.txt: OK`, `RUNTIME_CREDITS.md: OK`, `StarlightHollow.exe: OK`.
The throwaway folder was then **deleted** (`godot/build/qa/321-export` no longer
exists). `godot/build/qa/321-suite` and the `export-proof` copies remain. No
release build was cut, nothing was sealed or published, and `godot/VERSION`
stays `godot-alpha.11.61`. (Godot prints its usual warning about the
non-numeric version string; same as 11.61.)

## 5. The two record slips corrected

Both files keep the wrong text visible with a `[Corrected by 321: …]` marker
bracketed right after it, and a correction block at the top.

- `docs/qa/318-puff-and-sign.md` — two sentences said the 4 m allowed angle was
  "31.5–33.7°":
  - §1, "Does a careless look still miss?", bullet 1 (line 102): "targets
    (allowed there is 31.5–33.7°)" — corrected: at 4 m the allowed angle is
    **32.0–33.7°** (32.0° pinwheel, 33.7° log, 32.9° bird); **31.5°** is the
    6 m value (and the value from 3.7 m out).
  - §1, paragraph after the table (line 111): "and **31.5–33.7°** from 4 m out"
    — corrected: **32.0–33.7°** at 4 m and **31.5°** from 6 m out. The reason is
    the ceiling: `max(0.55, 0.88 − 0.15·(d − 1.5))` gives 0.505 rad at 4 m
    (0.88 rad at 2 m, 0.55 rad from 3.7 m), and `min(ceiling, 0.55 + asin(r/d))`
    gives 32.0 (r 0.80), 33.7 (r 1.15), 32.9 (r 0.55) at 4 m, and exactly 31.5
    at 6 m.
- `docs/qa/317-audit-316.md` — the 318 correction block in the header (line 8)
  said "31.5–33.7° allowed at 4 m, 31.5° at 6 m, 47.8–50.4° at 2 m" — corrected
  in place: **4 m allowed is 32.0–33.7°** (32.0 pinwheel, 33.7 log, 32.9 bird);
  31.5° is the 6 m value.
- **"0.0–26.9°":** the brief also names the old rule's turn as "0.0–26.9°". That
  text is **not in either file** at `e6161e5` — 320 already corrected it in the
  316 note and the two ledgers (`docs/qa/320-arch-name.md` §6); neither 318 nor
  317 contains a 26.9 turn figure. The old-rule turn is restated here as
  **0.0–50.4°** (bird 50.4° at 2 m, 41.5° at 4 m, 0.0° at 6 m).

## 6. Verification

Exact command, from a clean tree at `e5a856d`, started 04:44 UTC (finished
05:01:25 UTC); nothing was written into the repository until the suite ended:

```text
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/321-suite
```

`godot/build/qa/321-suite/suite-summary.txt`, quoted whole:

```text
suite run 2026-12-15 05:01:19 UTC
commit=e5a856de134183ab3b9e992aa6907da006d255fd
tree=clean
entries=73
pass-lines=3288
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Runner exit **0**. Recounted from the folder: **73** `*.log`, **3,288** `^PASS`,
  **0** `^FAIL`, no log with a failing line.
- `art_style.log`: **44 `PASS`, 0 `FAIL`**, `Art style smoke: 0 failure(s)`.
- `version_stamp.log`: **9 `PASS`, 0 `FAIL`**, version `godot-alpha.11.61` on all
  three roads.
- `git status --porcelain` was empty before and after; the gate commit is `e5a856d`.
  The two new probes (`qa_321_crouch.gd`, `qa_321_speech.gd`) are not entries in
  `run_suite.sh`, so the count stays the 11.61 baseline (73 / 3,288 / 0); no
  suite check was added, removed, weakened or edited.
- The commit after the gate is documents only (this note, 318, 317,
  `MISSION_STATE.md`, `HANDOFF.md`); `git diff --stat e5a856d..HEAD` lists those
  five paths and nothing under `godot/`.

Re-run commands for the audit (from the repo root):

```text
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/321/crouch-after -Scenario tools/qa/qa_321_crouch.gd
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/321/speech-after -Scenario tools/qa/qa_321_speech.gd
... -Env STARLIGHT_QA_CAPTION_TEXT_ONLY=1
... -Env STARLIGHT_QA_NO_VOICE=1
... -Env STARLIGHT_QA_POLICY_EDGE=1
```

## 7. What is not proven

- **No child crouch exists, so none was tested.** The "crouched child" is the
  explorer held 0.45 m lower with her loop running; there is no crouch input,
  state, clip or animation to test. If a real crouch is added later, the pickup
  rule is now height-independent, but a crouch clip's hand/item animation was
  not looked at (none exists).
- **No playtest and no child.** Every number is from the game's own code through
  the probes; no human walked in, held a hand or zapped.
- **One find and two pickups.** The Meadow rock (`find-meadow-rock`) and one
  lowered plus one standing pickup were walked. The other 38 pickups, the other
  five finds, and the 8 elevated pickups were not individually walked; the
  elevated ones are now outside the walk-in entirely (piece 323; their old 3-D
  gap of 1.39–1.61 m could fire only within about 0.41 m directly underneath at
  the bob bottom, not "never"), and this is stated, not measured per item.
- **The stills are a standing child at 2.0 m** from each named pickup. There is
  no still of the lowered child and no still of the pop/lift mid-animation; the
  lift is in the logs (`rise`, `pop_rise`, `lift_frames`) and in `hidden`.
  Both stills were viewed only as downscaled previews (960×540) here; the files
  are the probe's 1280×720 captures.
- **The crouched-child simulation holds x, z and y each physics tick** (after
  the explorer's tick), which is not how a future crouch would push her; the
  numbers are for the lowered height, not for crouch physics.
- **Speech: one zone (Meadow), five lines.** The gate's voice/narration entries
  all pass, but the before/after caption comparison is Meadow only. The
  no-voice run has 4 steps rather than 5, so the WAIT-while-busy queue is not
  re-shown under `STARLIGHT_QA_NO_VOICE=1` (it is in the normal run and in
  230's probe). Timing values are identical to the millisecond of sampling
  except `at_ms` and the draining `caption_time`; no audio waveform was compared.
- **Credits: verified on disk only.** The throwaway EXE was not launched (it was
  deleted after the file list and sums were checked); no one opened the files
  from a built folder in Explorer or a zip; a real release export, seal and
  publish were not done, by order. `godot/build.ps1` named in the brief does not
  exist; the change is in `godot/tools/qa/windows/build.ps1`.
- **The throwaway export was made from this machine's export templates** (Godot
  4.7.2); the EXE was not run and nothing inside the packed build was exercised.
