# 191 — two places worth walking to: the market and the bridge

## What the stills said before anything changed

- **Market, from the path at 12 m**: the square was behind the Star Tree's trunk:
  two awning tops and a handful of small orange shapes. No movement, no colour
  pool, nothing that said "things happen here".
- **Near end of the pond bridge**: the bridge and the pond were visible, the far
  bank was a dark hedge, and a crowd of pale pickup halos sat in the foreground.
  Nothing on the far side pulled the eye across.

## What was added

All of it is in `godot/world/meadow_world.gd`, in one new function
`_build_places_pass()`, built once with the rest of the Meadow. No new system, no
new input, no save key, no change to any probe or metric that existed.

**The market**
- A rope between two posts across the square's open side, with **six cloth
  pennants** in the awnings' own colours plus cream and green: `#a8322a`,
  `#e7b94f`, `#3a3f8f`, `#f1e6c8`, `#1f6f6a`, `#c9683a`. One `MultiMesh`, one draw.
- **The pennants move**: a new `_process` on the Meadow world tilts each flag
  about 0.22 rad with a per-flag phase, so the line ripples in the same slow air
  the halos drift in. No sway system, no tween per flag: six instance transforms
  rewritten each frame, on one batch.
- **Three hanging yellow lanterns** over the three stalls, emissive at 1.5, and
  **one warm `OmniLight3D`** (`#ffcf8a`, energy 1.15, range 10.5) at the square's
  middle. That is the warm pool the eye lands on from the path.

**The bridge**
- A **tall post with a lit head** on the far bank at `(-17.6, 2.8)`, 3.1 m of post
  and an emissive orb with a brass ring. From the near end it is the lit thing
  against the far hedge. It carries **no light of its own**: a second omni cost
  about a millisecond a frame on this renderer and measured no better than the
  emissive head, so it was removed on the evidence.

## What was not delivered, and why

- **The market voice.** The brief asked for a bell, a clinking loop or a short
  call. Every clip in `godot/assets/adventure_voice/` is a **spoken line** (the
  coin clips say "Here is your change"), so using one as a bell would put speech
  in the air at random. A bell has to be **baked** as a new clip at −16 LUFS on
  the game's own bus; that is 20-30 minutes of audio work and did not fit the
  wrap. The code that played the coin clip was written, heard as wrong, and
  removed; a comment marks the spot.
- **A collectable reward on the far bank.** The Meadow hub has no fun-pass
  pickups and no relightable lantern of its own: those two types live on the
  islands (`island_runtime`), and the one Meadow lantern that can be lit
  (`MeadowReturnLantern`) is chapter 2 of the opening arc and writes a story flag.
  Reusing either means a save change, which this piece forbids. So the far bank
  got the lit landmark and not a collectable. **Cost to add one honestly:** about
  an hour — one new story flag with a sanitised default, and a small lantern node
  that pays a chime and a sparkle burst on a hold, or a Meadow-scoped copy of the
  fun-pass pickup.

## Frame cost, paired, 300 frames each

The probe stands at the same two places for the stills and the sample:
`-2, 13` on the path facing the market, `-7, 15` at the near end of the bridge,
and `-14, 6` on the deck facing the far bank. The "before" run was taken on the
same machine minutes apart, with the change stashed and no other job running, so
the pair is like for like.

| Stand | Before mean / worst (ms) | After mean / worst (ms) | Delta mean |
|---|---|---|---|
| market | 12.20 / 19.1 | 12.61 / 19.3 | **+0.41** |
| bridge near end | 12.38 / 18.6 | 12.51 / 19.3 | **+0.13** |
| bridge deck (far) | 13.86 / 20.3 | 13.74 / 20.2 | **-0.12** |

**0 frames over 22.2 ms in either run, at any stand.** The market delta is the
pennant batch and the one pool light; the bridge delta is inside the noise.

An earlier pair could not be used: this machine drifted from about 7.5 ms to
12-13 ms mean across four consecutive runs of the same build, so the first two
pairs compared machine state, not the change. Only the last, back-to-back pair is
reported.

## Not proven

- Nobody has walked to either place with hands. The judgement is mine, on stills.
- The pennants' swing is a still in the probe: their motion was never watched in
  motion, only built and compiled.
- The market still reads as **stalls behind a tree** at 12 m; the pennants are
  thin at that distance and the goods on the counters are small. The square is
  brighter and has movement, but the strongest lever there is probably moving the
  sightline or the stalls, not adding more props.
- The bridge's far side now has a lit post; whether a child wants to cross to it
  is a playtest question.
