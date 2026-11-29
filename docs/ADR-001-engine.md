# ADR-001 — Keep Three.js, Electron and Capacitor

- **Status:** accepted, 29 November 2026
- **Deciders:** project owner, agent review
- **Supersedes:** none

## Context

The game is 42+ modules of vanilla JavaScript on Three.js, bundled by Vite,
packaged for Windows with Electron and for Android with Capacitor 7. It ships
4.4 MB of APK and 223 MB of Windows package, with 115 tests and a full
progression system already working.

The question: migrate to Godot 4 or Unity for native rendering, or keep the web
stack?

## Evidence

| Signal | Value |
|---|---|
| Rendering demand | Low-poly, flat-shaded, no skeletal animation, no physics engine, no shadow cascades |
| Opening view | 59 draw calls, 109,990 triangles (measured) |
| Busiest known view | 699 draw calls (release notes, beta.1) |
| Existing optimisation | static mesh merging, far-island detachment, adaptive resolution, MSAA off on touch |
| Existing platform work | custom Electron protocol with network blocking, Android TTS plugin, immersive activity, release workflow |
| Test suite | 115 tests over pure modules that would all need rewriting |
| Community evidence | WebView 3D is viable for optimised low-poly and hostile to heavy scenes; Unity WebGL on mobile is a documented burden |

## Options

1. **Keep the stack (chosen).** Zero rewrite. Iteration stays instant (Vite HMR),
   one codebase for web, Windows and Android.
2. **Godot 4 native.** Strong mobile tooling and a real renderer, but 6–9 months
   of solo work to reach parity: every module, the procedural art, the WebAudio
   synthesis, input, saves, and both release channels.
3. **Unity.** Same rewrite cost, larger baseline app, licensing and store
   overhead, and the weakest story for a browser build.
4. **Hybrid later.** Keep web as primary, add a native renderer only if a
   measurement demands it. Duplication cost, contingency only.

## Decision

Stay. The renderer is not the bottleneck and the rewrite buys headroom the game
does not need for its current content and art direction.

## Tripwires (when to revisit)

Reopen this ADR only when **all** of the following are true:

1. p95 frame time > 33 ms at the shipped pixel ratio on the reference mid-range
   Android device, after the optimisation budget in `docs/PERFORMANCE.md` is spent.
2. Crash-free sessions < 99% on hardware, with renderer-level evidence.
3. A required mechanic cannot fit the budget (for example dense crowds or large
   interiors) and has been prototyped to prove it.

Even then, the first answer is a second renderer or reduced content, not a
rewrite of the game logic.

## Consequences

- Effort goes into content, voice and usability instead of a port.
- Android performance must be managed deliberately: draw-call budget, device
  tiers, MSAA policy.
- The web build stays a free, instant preview and a store-independent channel.
