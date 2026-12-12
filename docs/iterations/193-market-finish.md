# 193 — the bell, one lantern, and the last sightline fault

## 1. The bell is real and it measures

The clip arrived base64 and decoded to **124,844 B** with SHA-256
`86f79dec675ea651837cef81b8c0d9f1a210ab6735574e7cd0f68a72b4a1edaf` — the byte
count and the hash both match the brief, so the shipped WAV is the measured one.
48 kHz mono 16-bit PCM, 1.30 s, **-16.00 LUFS** integrated (BS.1770) and
**-1.96 dBFS** peak. The maker, `godot/tools/audio/make_bell.py`, is committed with
its own hash. Details and the decode command are in `docs/VOICE.md`.

**Behaviour: one bell on arrival, not a loop.** The child hears a single warm bell
the first time they walk into the square (inside 7.8 m of `(8.0, 5.6)`). It does
not ring again while they stand there, and it re-arms only after they walk 13.5 m
clear, with a 24 s floor between rings. A slow clink every 6-9 s was the other
allowed option, and I rejected it: a repeating sound in the one place a child
stands still to shop competes with the voice and turns a place into a timer.

**Level.** The clip plays at **0 dB** on the existing `effects` player, through the
same `AdventureSound.effect()` path as every synthesised tone; the bus, its unity
level and its 10 dB speech duck are unchanged. **The in-engine level was not
measured** — there is no meter in the build — so the honest statement is: the clip
is -16 LUFS by measurement, the player is at unity, and nobody has yet listened to
it at 2 m beside a voice line.

## 2. The two audit notes from 192 are closed

- **One lantern implementation.** New `godot/world/adventure/paper_lantern.gd`
  holds the post, the paper globe, the brass cage and the warm material. Both
  `meadow_lantern.gd` (the return lantern) and the far-bank lantern in `meadow.gd`
  now build from it. Sizes are parameters; the geometry, the look and the save
  flags are unchanged.
- **The warm material is built with the lantern.** `paper_lantern.warm_paper()` is
  called in `_build_bridge_lantern`, and the pay frame now only swaps the material
  reference, so the zap frame allocates nothing.

## 3. The last sightline fault

The blue stall's counter was behind the ochre awning at 12 m. Both were moved onto
an arc about 9.5 m from the path stand, so each counter has its own slice of the
frame:

| Stall | 192 | 193 |
|---|---|---|
| red | `(5.60, 3.40)` | `(5.60, 3.40)` |
| ochre | `(6.60, 6.00)` | `(7.00, 4.60)` |
| blue (special) | `(8.40, 0.60)` | `(10.30, 7.60)` |
| pool light | `(6.9, 4.4)` | `(7.4, 5.2)` |

Bearings from `(1.2, 12)`: red 27°, ochre 39°, blue 58°. In
`docs/qa/193-market-finish/193-path-12m.png` the three counters now read left,
centre, right, each with goods on it, and the Star Tree frames the left edge.

**The trail still pays.** One position I tried (blue at `(9.4, 6.8)`) put a counter
across the offer and the walker's slowest gap went 4.6 → 6.3 s, which fails the
5 s gate; moving the blue stall 1 m further out fixed it. Final measurement:
**37/40 waypoints, 31 touches a minute, slowest gap 4.6 s**, identical to the
baseline.

## Stills

`docs/qa/193-market-finish/`

| File | What it shows |
|---|---|
| `193-path-12m.png` | from the path: tree at the left edge, red, ochre and blue awnings and their three counters across the middle, pennant line, warm pool |
| `193-square-5m.png` | at 5 m: the counters fill the frame, the flags read as separate colours, lanterns and jars at eye height |
| `193-bridge-lantern-lit.png` | the far bank: the paper lantern lit, amber globe in its brass cage on the post, with the deck and the pond below |

## Not proven

- Nobody listened to the bell. -16 LUFS is measured on the file, not at the ear.
- The arrival trigger was never walked by a hand: the radius and the re-arm were
  reasoned from the square's geometry, not felt.
- The pennants were not watched swinging; only built and sampled.
- The direct stand in front of the lantern is at the water's edge, so a child
  reaching it walks a slightly different line than the camera does.
