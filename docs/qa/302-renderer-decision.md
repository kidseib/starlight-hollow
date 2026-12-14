# 302 — the renderer decision: D3D12 refused, because the night is worse and will not match

**Decision: the switch is REFUSED. `project.godot` is unchanged.** I opened all nine
stills on both backends, chased the two faults to the settings that cause them, and
they are not recoverable by a setting that keeps the shipped look. The 27 s earlier
start is real and measured; the picture it buys is worse at dusk and at night, and
you said the night does not go backwards. Nothing in the game, its materials or its
environment was changed to chase the switch.

**Suite: still not finished, so there is no 72-log total and no exit code.** It was
started first, on `b3c83d5`, and it did not run while anything was opened or
measured. How far it got is in §1 and in `MISSION_STATE.md`.

## 1. The suite gate

```text
powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1 -Out build/qa/302-suite
tree b3c83d5 (flat merge already removed)
```

Progress at the last reading: **6 of 72 logs, 179 `PASS`, 0 `FAIL`** (it was still
running when this note was committed, so even that is a reading, not a final
count). The earlier
`crown_density` failure is gone, which is the one thing this run had to show, but
**the gate is still owed**: this machine needs over an hour for the full list and
the box ended. No total, no exit code, no claim.

## 2. All nine zones, both backends — the verdicts I owed

Nine stills per backend at 1920x1050 from the shipped `--qa-build-170` run, same
cameras as the sealed stills, 960 px copies in `godot/build/qa/301/small/`
(`gl-…` and `d3d-…`). **I opened all nine on both backends this time.** Order in
each pair: shipped `gl_compatibility` first, `d3d12` second.

| # | zone (still) | verdict | what I saw |
|---|---|---|---|
| 1 | **Pads sign** `170-01` | **holds with a fault** | same meadow, sign, pads, child, market edge. The "Sunbeam Meadow" label is **smaller and fainter in D3D12**, and a few grass/spray bits float where GL shows none. |
| 2 | **Sun wheel** `170-02` | **holds** | mill wheel, cards "2" and "3", the child in the air, lamps, water basin all match. D3D12 greens are darker and more contrasty. |
| 3 | **Falls wide** `170-03` | **holds** | pads, number cards, basin, mill wheel, rocks all present; same composition; D3D12 slightly darker. |
| 4 | **Words at dusk** `170-04` | **does not hold** | the foreground plants and reeds read **cold blue-green in D3D12** where GL shows them warm rust-brown in the dusk light. The lane, stones, frogs and arch match. |
| 5 | **Words at night** `170-05` | **does not hold** | the **lamp glow gains a green halo** in D3D12, and the **light shaft and hill fog are thinner**. Ground plants sit darker. This is the frame you refused. |
| 6 | **Meadow arrival** `170-06` | **holds** | tree, path, stalls, lanterns, sky all match; D3D12 brighter and more saturated on the grass. |
| 7 | **Market path** `170-07` | **holds** | stalls, red awning, the fox, the path, the shaft top-right all match; D3D12 lights the foreground grass more. |
| 8 | **Market close** `170-08` | **holds with a fault** | the **hanging sign blooms to white** in D3D12 where GL shows the painted board, and one bench's pale blue bands read **lavender-grey**. |
| 9 | **Bridge, lantern lit** `170-09` | **holds with a fault** | deck, posts, child whole, flower, water all match; the two big lamp globes read **warm yellow with a green rim** in D3D12 where GL has them white-green. |

**Tally: 4 hold, 3 hold with a fault, 2 do not hold** (dusk and night), and the
last of those — night — is the one that decides. The faults cluster in exactly two places:
**the lamp/halo look** and **the dusk-and-night ambient and fog**.

## 3. The two faults, chased to a cause

I read the scene rather than guessing, because a fix has to be safe for both
backends:

`world/meadow.tscn`, the one `WorldEnvironment` the whole game uses:

```text
ambient_light_source = 2            (sky)
ambient_light_color = (0.78, 0.86, 0.92), energy 0.52, sky_contribution 0.55
reflected_light_source = 2          (sky)
tonemap_mode = 3, tonemap_exposure = 0.88
adjustment: brightness 1.015, contrast 1.03, saturation 0.84
fog_enabled = true, fog_light_color (0.86, 0.84, 0.78), density 0.0024, sky_affect 0.08
```

**There is no `glow_*` setting at all — post-process glow is off.** So the halos
around the lamps are **hand-made geometry** (emissive mesh plus a transparent card),
not bloom, and what changes between the backends is how that additive card is
blended and lit. The night and dusk differences come from the other half: **ambient
light taken from the sky and a height-less fog**. Both renderers read a different
sky radiance for ambient and apply fog with a different falloff — GL compatibility
gives a flat, warm result that this art was authored against; Forward+ gives a
cooler, stronger-lit result with thinner air.

**Why I did not change a setting to hide it:** every knob that would pull D3D12 back
(`ambient_light_sky_contribution`, `fog_density`, `tonemap_exposure`, the additive
cards' colour) is **shared by both backends**. Turning one is not "making D3D12
match GL" — it is **re-grading the shipped look**, and it would move the renderer
that already passes. That is exactly the silent downgrade you ruled out, pointed the
other way.

**What would actually fix it, and what it costs:** author the two backends
separately — a per-renderer environment (ambient energy and sky contribution, fog
density and colour) applied at boot from `RenderingServer.get_current_rendering_method()`,
plus one colour pass on the lamp halo cards. That is an art-and-lighting piece with
its own still pass over nine zones at three times of day, not a setting. I did not
start it inside this box, and I would not ship it without you watching the night.

## 4. What a new player actually waits — the two hurt spots

The "~6.5 s" figure is a **warm** figure and I said so, but the comparison people
will quote needs the cold first launch in the same sentence:

| launch | shipped `gl_compatibility` | `d3d12` |
|---|---|---|
| **very first launch on a clean machine** | **29.8–34.4 s** (measured six times; GL never warms, so this is every launch) | **26.6 s**, and it writes **103** new program-cache directories |
| second and later launches | **29.8–34.4 s** — the same, because this renderer stores nothing | **6.5–8.7 s** |

- **Spot 1 — the first launch gains almost nothing.** A brand-new player on a clean
  machine would wait **26.6 s** on D3D12 against **29.8–34.4 s** on the shipped
  backend: a gain of **3–8 s**, not 27. The big gain is real from the **second**
  launch onward. The 103 cache directories the first run writes are what later
  launches read.
- **Spot 2 — the cache is per machine and per user.** Nothing in the project warms
  it, ships it, or checks it. A player who clears their data, or a machine where the
  cache directory is not writable, is back to the cold number every time. That is a
  real risk for the "27 s faster" claim and it is not measured here.

## 5. What I need from you

1. **The night.** If a separate night grade for the new renderer is acceptable — the
   lamps re-coloured, fog thicker, ambient warmer, matched to GL by eye over the
   nine zones and three times of day — then the switch can be made in its own piece
   with that still pass. If the night must be identical without re-authoring, the
   answer is **no switch**, and it is measured: the faults are ambient and fog, not
   one broken setting.
2. **Whether the first-launch number changes your mind.** The honest headline for a
   new player is **26.6 s once, then 6.5 s**, against **30 s every time** today.

## 6. What was changed this piece

**Nothing in the game.** No material, no environment, no `project.godot`, no
ceiling, no seal, no build cut. This piece opened stills, read settings, and took
one decision: **the shipped `gl_compatibility` renderer stays.** D3D12 and Vulkan
remain documented fallbacks with their numbers in
`docs/qa/301-renderer-choice.md` and in §4 above.

**Nothing was changed to make any of this true**, and no number above was written
without a run behind it.
