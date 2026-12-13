# 229 — one small thing a child can only take by holding

A red cloth bundle lies on the grass a few steps from the Meadow spawn, beside a
bench, with what fell out of it shining on the grass. A tap on the interact
button does nothing. A hand that stays down for 0.9 s lifts it, and it answers
with the same spark, the same short tone and the same small camera kick every
other pickup in the Meadow gives.

It is the first thing in the game that cannot be taken on the walk-by. Everything
else in the fun layer is touched by walking into it, so this is the one place the
child has to do something second.

## Why it is a hold and not a crouch

The brief asked for a crouch. **This tree has no crouch state to hang a pickup
on**, and that was measured before any code was written:

- `godot/project.godot` `[input]` holds ten actions — left, right, forward, back,
  jump, zap, tool, view, replay, codex, pause, start. There is no `crouch`.
- `godot/player/explorer.gd` has no crouch flag: `_drive_body` can only choose
  `idle`, `run`, `jump_up`, `fall`, `land`, `glide`, `grab`, `pull_up`,
  `interact`.
- `godot/assets/models/player.glb` holds those nine clips plus nine hold twins
  and no crouch (`docs/qa/150-player-anim.md`).
- A repo-wide search of `.gd`/`.tscn`/`.tres` for crouch/squat/duck returns six
  hits, every one a comment or an unrelated word, and `git log -S crouch` returns
  two commits — piece 120, which lowered one *pickup* 0.45 m, and the animation
  piece that mentions a crouch inside the jump clip. Nobody has ever crouched.

So the second movement used here is the one the Meadow already teaches in its
opening: **hold**. `MeadowReturnLantern` asks the child to hold the interact
button on the dark lantern for 1.1 s, so the verb, the charge and the visible
climb already exist, and this bundle is the same verb in a second place. Nothing
new is taught, no control is added, no pose is invented.

The bundle is therefore refused while the opening arc still owns the hand: a
child who has not lit the sky lantern yet gets no prompt and no lift. That is
deliberate. The opening is the quiet stretch that must not carry a HUD line, and
the moment the lantern is lit is exactly when "hold" has just been learned.

## What a child sees and does

1. Walking south from the spawn, a warm glow on the grass to the right, at the end
   of a bench, with a red bag and pale cloth under it.
2. Walking close (2.4 m), one line: `✦  Hold to lift the bundle` — seven words,
   and on a pad the HUD writes its own button (`X`).
3. Pressing and letting go: nothing. Two taps: nothing, the charge falls to 0.00.
4. Holding: the glow climbs from warm to white-hot and the ring widens.
5. At 0.9 s the bundle lifts, pops and is gone; the fun layer plays its pickup
   answer. The ground is empty from then on, in this save, over reloads.

## The stills

`docs/qa/229-crouch-pickup/` — **1920×1050**, the child's own third-person chase
camera. The HUD is laid out at 1184×648 and the saved frame is the larger
window, upscaled; both numbers are printed in the log rather than assumed.
(`229-thing-2m-prompt.png` was retaken by piece 232, because the first version
showed no prompt; the still at that stand now has it up.)

| file | what it is |
| --- | --- |
| `229-thing-8m.png` | the child standing 8.00 m from it, looking at it. The bundle spans **26.0 px** of the 648-px frame height |
| `229-thing-2m-prompt.png` | 2.00 m away, the prompt line up, the ring on the grass |
| `229-holding.png` | the same stand mid-hold, charge 0.52 — the glow is white-hot and the ring is wider |
| `229-gone.png` | the same stand just after the lift: empty grass |
| `229-return.png` | back in the Meadow after a trip to the Grove, same save: still empty |
| `229-resumed.png` | a separate process on the same save file: empty, no prompt |

At 8 m the honest reading is "a warm point with a red shape under it, at the foot
of a bench" — it is findable and it is in the frame, but it is not a billboard.
The number is 26 px of 648. The 8 m still is the evidence; the note does not
claim more than it shows.

## Exactly what code was added

**`godot/world/adventure/meadow_bundle.gd`** (new, 231 lines) — the prop and its
one rule. `AT = Vector2(-6.60, 26.40)`, `REACH = 2.4`, `HOLD_TIME = 0.9`,
`FLAG = "meadow-bundle-open"`, `PROMPT = "✦  Hold to lift the bundle"`. It builds:

- a cream cloth spread on the grass (a squashed orb), the red sack belly and neck
  (two orbs), a cream tie ring and its short tag, three warm round things spilled
  out in front of the open mouth, one warm ring on the grass, one warm spark over
  it, one warm `OmniLight3D`;
- **3 materials for the whole prop**, minted once (`#a8322a` cloth, `#f1e6c8`
  cream, `#ffcf8a` warm with emission) — no new art, texture, mesh or shader, all
  of it `Scenery` primitives and `Scenery.material`;
- **no collider**; it is a thing to look at and to hold, not a wall.

The rule is one function, `holding()`, which reads `explorer.zap_held()` — the
one flag that knows the touch button and the pad as well as the keyboard — and
refuses while the gather whisk is in hand, exactly as a whisk cannot pay a
lantern. `_process` only counts `hold` while the child is inside `REACH` and the
hand is down; `hold` is what drives the glow, the ring and the spark.

`_lift()` writes `progress.story[FLAG] = true` and `progress.write()`, plays
`_pop()` (skipped motion under reduced motion) and asks the fun layer for its
answer.

**`godot/world/fun_pass.gd`** — one new function, `pickup_answer(at, big)`, which
is the exact three lines `_take_pickup` already ran (tone, gold burst,
`player.fun_feedback`, `feedback_count += 1`). `_take_pickup` now calls it, so a
walk-in pickup and a held pickup cannot drift apart.

**`godot/world/meadow.gd`** — one `var bundle: Node3D`, three lines in `_ready`
that build the prop under `world` (the Meadow's own ground, not the island, so a
zone rebuild can never bring back what the save already took), and one prompt
branch at the top of `_update_prompt()` that returns early only while the child is
beside it.

**`godot/world/adventure/adventure_save.gd`** — **one key added to the story
allowlist**: `"meadow-bundle-open": true`. The loader keeps only known story keys
(`_known_ids` against `story_ids`), so without this the flag lived in memory and
died on reload. The first resume run proved that: 4 of 5 checks failed and the
bundle was back. No save key changed name or meaning; one new key is now known.

**`godot/tools/qa/qa_229_bundle.gd`** (new) — the probe below. Not in the suite
list; it is run by hand and its logs are kept.

No material count, shader, renderer, bar, version, `windows-11.52-turn/` or 11.52
zip was touched. No story line was added, no speech clip, no sound, no panel, no
currency, no quest and no counter.

## The probe

`qa_229_bundle.gd` boots the real Meadow scene into an isolated save, drives the
real `Input` path (`Input.parse_input_event` on `KEY_E`), and reads the real HUD
(`hud.prompt_text`) and the real save file. Final run:
`godot/build/qa/229-final/run.log` — **21 checks, 0 failures, 49 s**.

| what | log line |
| --- | --- |
| one bundle in the Meadow | `P229_PLACE at=(-7.0, -1.0, 26.0)`, group size 1 |
| opening arc: no prompt, no lift | `P229_GATE opening=true prompt='' taken=false` |
| 8.00 m, in frame, 26.0 px tall | `P229_READ where=8m gap=8.00 px_height=26.0 on_screen=true` |
| 2.00 m: the hold line | `P229_STAND gap=2.00 prompt='✦  Hold to lift the bundle'` (7 words) |
| two taps: nothing | hold fell to 0.00, not taken |
| half a hold: nothing | `P229_CHARGE mid=0.52 after_release=0.00` |
| a full hold: lifted | taken; fun layer answered (feedback count +1) |
| prompt gone, prop gone | `''`, `bundle.visible == false` |
| save in memory and on disk | `P229_SAVE memory=true disk=true` |
| second visit, same save | `P229_RETURN visible=false prompt='' zone=meadow` |

The probe leaves the Meadow for the Grove and comes back through the game's own
travel call for the "second visit" check, so that is a cached return too.

## Save and reload

The picked-up state **does survive a save and reload**, and it is proven by a
second process, not by a rebuilt node in the same one:

1. `STARLIGHT_QA_KEEP_SAVE=1` run: `godot/build/qa/229-resume/keep2.log` — 21
   checks, 0 failures, `P229_SAVE base=user://qa-1797123791-48415`.
2. `STARLIGHT_QA_SAVE_BASE=user://qa-1797123791-48415 STARLIGHT_QA_RESUME=1` run:
   `godot/build/qa/229-resume/resume2.log` — **5 checks, 0 failures**,
   `P229_RESUME taken=true visible=false prompt=''`.

The first attempt at this pair failed (4 of 5), which is what found the save
allowlist gap; the note keeps it because the run that passes is only meaningful
beside the run that failed.

## Performance

**Route** (`qa_215_words_route.gd`, 1920×1080, `QA_QUALITY=low`), three runs,
`godot/build/qa/229/route/r1–r3.log`:

| run | fps mean | p99 | ms_max | slow seconds |
| --- | --- | --- | --- | --- |
| 1 | 95.4 | 16.3 ms | **134.0 ms** | **0 of 60** |
| 2 | 105.4 | 16.1 ms | **141.6 ms** | **0 of 60** |
| 3 | 105.8 | 15.3 ms | **137.4 ms** | **0 of 60** |

No frame near the ~250 ms watch line. This route walks the Words island and does
not pass the bundle; the Meadow's own cost is in the cached-return column below,
whose Meadow rounds are the same frames with the bundle in them.

**Cached returns** (`qa_219_entry.gd`, `--qa-zone`, 3 rounds, 2 runs per zone,
1920×1050, `godot/build/qa/229/entry/`), to the first frame, rounds 2 and 3:

| zone | run 1 | run 2 | worst frame | frames over 100 ms |
| --- | --- | --- | --- | --- |
| meadow | 28.6 / 29.6 | 30.1 / 29.9 | 23.9 | 0 |
| grove | 62.4 / 40.4 | 60.4 / 61.0 | 33.7 | 0 |
| falls | 47.1 / 47.1 | 94.7 / 48.5 | 83.1 | 0 |
| peaks | 66.1 / 41.3 | 42.9 / 28.6 | 54.7 | 0 |
| words | 40.7 / 37.5 | 46.3 / 42.7 | 46.6 | 0 |
| cove | 45.5 / 39.2 | 37.3 / 40.3 | 31.4 | 0 |

All six zones still hit their cache, and **no cached visit has a frame over
100 ms** (24 visits). 22 of the 24 are inside 30–50 ms; the Grove (40.4–62.4) and
the Falls (up to 94.7) are outside it, as they were in 227 (Grove 61–63), and that
is reported rather than tuned.

**Start** (`qa_180_fill.gd`, 1280×720), against the 8,000 ms bar for idle and the
10,000 ms bar for eight busy PowerShell loops:

| sample | total | bar |
| --- | --- | --- |
| idle, in a batch of runs | **8,935** | 8,000 — **935 ms over**, desktop busy |
| idle, quiet desktop | **6,423** | under by 1,577 |
| idle, quiet desktop | **6,510** | under by 1,490 |
| 8 loops, in a batch | **8,697** | under by 1,303 |
| 8 loops, quiet desktop | **8,129** | under by 1,871 |
| 8 loops, quiet desktop | **9,745** | under by 255 |

The idle spread here (6,423 → 8,935) is the desktop's own load, the same effect
210 recorded (6,881–7,907 idle quiet against 7,316–7,907 busy). For scale: 227
read 7,792 / 7,792 idle on the previous tree, so this tree is not slower to boot
than the one before it, and nothing here claims the bar holds on a busy desktop.
The eight-loop bar held in all three samples.

The route, start and cached-return samples were taken with the code as committed
except the one-line story allowlist in `adventure_save.gd`, which runs once when a
save is loaded.

## Suite

`godot/tools/qa/windows/qa.ps1 -Out build/qa/229-suite2` on `2761e70`, tree clean:

```
commit=2761e7042b29d86c56ea69cf99c889ec7c2b39c7
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**The first suite run (`build/qa/229-suite`) passed too** — 68 entries, 3,094
pass-lines, 0 fail-lines, exit 0 — but its summary says `tree=dirty`, because
Godot wrote the two new scripts' `.uid` sidecars during the run. They are
committed (`2761e70`) and the suite was run again in a fresh folder; the block
above is the clean one.

## What is not proven

- **The child-facing claim.** Nobody played this. The probe drives the same input
  path a keyboard uses and the game's own hold code, but no 7-year-old has walked
  past it, and the 8 m read (26 px) is a number, not a verdict.
- **Touch.** `zap_held()` covers the touch button, and the probe exercised the
  keyboard action only; no Android or Ally run was taken.
- **Pad.** The prompt's pad word (`X`) comes from `hud._device_words`, which was
  not exercised on a pad in this piece.
- **The route does not walk past the bundle.** The Meadow's own frames are
  covered by the entry probe, not by a walk.
- **The save flag frees cached zones once.** `meadow-bundle-open` is a story key,
  so the first return to a cached zone after it changes rebuilds that zone, the
  same rule every other story key follows (227). The cached-return table above was
  measured on a save where the flag does not change between build and return.
- **The bundle is behind the opening.** A child who never lights the lantern sees
  a warm glow on the grass that does nothing when held. That is a design choice,
  not a measurement, and it is the piece's least certain decision.
- **Reduced motion** hides the pop instead of playing it; that path was not
  exercised.
