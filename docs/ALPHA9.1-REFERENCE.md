# Starlight Hollow — Alpha 9.1: The Sleeping Star Tree

> Readable transcription of the owner-supplied brief
> `docs/reference/Starlight_Hollow_Alpha_9_1_Agent_Reference.docx`
> (received 3 December 2026). The `.docx` is the authoritative artefact; this
> Markdown exists so an agent can recover the creative direction without
> parsing Word. The three images embedded in the document are extracted beside
> it as `docs/reference/alpha91-ref-1.jpg` … `-3.jpg`; all three are historical
> Alpha 6 screenshots used as problem evidence, not as targets.

**ALPHA 9.1 | First playable adventure and production benchmark.**
An agent-ready creative, gameplay and implementation directive for the existing
Starlight Hollow game. Continue the complete AA-quality adventure; do not create
a separate prototype.

| Audience | Scope | Pacing target |
| --- | --- | --- |
| Children ages 5–7 | Sunbeam Meadow → Letterleaf Grove → Meadow | 20–30 minutes; no forced timer |

## Authority and baseline

Repository `kidseib/starlight-hollow`, branch `godot-development`. Published
baseline in the brief: `godot-alpha.8.4` (`e9bf56d`); last verified branch
`f52525f`. Fetch the latest branch before changing anything. Read `AGENTS.md`,
`ALPHA9_PROGRESS.md` (or `ALPHA8_PROGRESS.md` if not yet migrated),
`QA_REPORT.md`, `qa-defects.json`, and the committed Master Agent Pack under
`agent_pack/starlight_agent_pack/`.

## Experience promise

The child meets memorable friends, discovers why the world needs help, learns
controls through meaningful actions, rescues creatures, finds secrets and
visibly restores the Star Tree. Education is a consequence of the adventure, not
a shooting gallery.

## Chapter flow

| Beat | Target | Player outcome |
| --- | --- | --- |
| Opening cinematic | 2 min | Understand why the Star Tree matters |
| Meet Honey | 4 min | Learn movement and interaction |
| Rescue Mossy | 5 min | Help a friend and discover a secret |
| Restore first branch | 4 min | See the hub change; unlock Grove |
| The Lost Letters | 10 min | Rescue Letterlings, form SUN, find Star Seed |
| Return of the light | 5 min | Restore tree; celebrate; reveal Falls |

Times are illustrative design targets (about 30 minutes total), not observed
child-playtest results. The player can explore at their own pace.

## 01 · Opening and Sunbeam Meadow

### Opening cinematic — approximately 2 minutes

Introduce a magical world sustained by the Star Tree. Its light has faded,
leaving islands in need of help. Honey discovers the player and asks for
assistance. Build curiosity and emotional purpose rather than immediately
listing educational objectives. Improve the existing cinematic staging, voice,
music and character presentation; keep it concise and skippable.

### Meet Honey — approximately 4 minutes

Follow Honey through a welcoming part of Sunbeam Meadow. Teach walking, jumping
and contextual interaction through a friendly demonstration: traverse a small
obstacle, greet a character and activate a useful object. Avoid tutorial panels
and reading requirements. The first meaningful interaction should be
understandable within 60 seconds of gaining control.

### Rescue Mossy Puff — approximately 5 minutes

Discover a timid creature trapped behind tangled plants. Honey introduces the
Leafwhisk to clear the obstruction. Mossy reacts before, during and after
rescue, celebrates and returns to the meadow as a recognizable resident. Reward
a sunbeam. Hide an optional collectible or secret off the obvious route, with a
fair visual clue.

> **Historical Alpha 6 meadow screenshot — problem evidence, not the current
> build or a target.** Replace scattered station composition with a welcoming
> village, deliberate paths and playable destinations.
> (`docs/reference/alpha91-ref-1.jpg`)

**Design instruction.** Make the Star Tree the principal landmark. Place
characters and meaningful activities along a coherent route; preserve open
exploration. Ground-snap props, ensure visible collision matches geometry and
keep the first arrival view clear.

## 02 · Grove and return of the light

### Awaken the first branch — approximately 4 minutes

Restore the remaining sunbeams through different environmental activities
(e.g., helping a character, carrying or placing a useful object, activating a
mechanism). Avoid turning every objective into shooting or collecting three
objects. The Star Tree responds visibly, characters celebrate and the Grove
gateway opens.

### The Lost Letters — approximately 10 minutes

Create a purposeful forest adventure with branching paths, a recognizable
magical arch, authored structures and a worried Grove Guardian (reuse an
appropriate existing character if possible). Give the Letterlings meaningful
rescue encounters rather than identical pickups in an open field. Use
exploration, environmental interactions and forgiving puzzles. Retain the
ordered S-U-N arch, socket progress, visible refusal and completion feedback.
Completing the word opens a previously inaccessible area with a Star Seed or
equivalent story reward.

> **Historical Alpha 6 Grove screenshot — problem evidence.** The target is a
> readable forest adventure with authored rescue spaces, architectural
> landmarks, branching paths and a destination revealed by the restored arch.
> (`docs/reference/alpha91-ref-2.jpg`)

### Return of the light — approximately 5 minutes

Return to Sunbeam Meadow. Plant the Star Seed or use the equivalent reward to
restore the Star Tree. Show tangible changes: unfolding foliage, character
celebration and newly available hub activities. Reveal Tallybrook Falls with a
story reason to continue. Preserve save compatibility and later chapters.

## 03 · Characters, mechanics and quality

| Character | Production requirement |
| --- | --- |
| Honey | Curious, cheerful, occasionally mischievous. Demonstrates tools, guides without blocking the camera, reacts to discoveries. Upgrade flight, wing animation, expressions and interactions beyond emotes. |
| Mossy Puff | Timid but playful. Expressive rescue, recovery and celebration. Remains a recognizable meadow resident with meaningful behavior. |
| Grove Guardian | Worried about the arch; introduces the Lost Letters, gives useful guidance and celebrates restoration. Reuse an existing character if suitable. |

### Teach through play

| Mechanic | First meaningful use |
| --- | --- |
| Movement and jumping | Follow Honey; cross a small environmental obstacle. |
| Contextual interaction | Greet characters; activate a useful object. |
| Leafwhisk | Clear tangled plants and rescue Mossy. |
| Carry and place | Restore sunbeams or magical objects. |
| Exploration | Find hidden routes and at least two optional discoveries. |
| Letters and words | Rescue Letterlings, recognize letters, form SUN. |
| Progression | Restore the Star Tree and open new routes. |

### Production quality — not prototype behavior

Handcrafted locations rather than scattered targets; purposeful help rather than
shooting; context-specific dialogue instead of generic praise; expressive
animation instead of static characters; discoveries with rewards; visible world
changes rather than numbers alone; natural educational activities rather than
identical quiz stations; story beats and celebrations rather than instant task
switching.

Preserve keyboard/mouse, controller and existing touch compatibility, reduced
motion, offline operation, curriculum, captions, forgiving retries and
accessible speech/pictures/demonstrations. No new paid services.

## 04 · Visual reference board

The brief links images rather than embedding them because its download
environment could not retrieve them. They are representative sources for the
same visual topics, not guaranteed to be the exact thumbnails shown in the
original chat. Open the links and inspect before authoring assets. Do not copy
proprietary game assets.

| Reference | Topic | What to study |
| --- | --- | --- |
| Slime Rancher 2 — exploration | Rounded creatures, pastel terrain, a readable first-person tool | Layered terrain, satisfying noncombat interaction |
| Kena: Bridge of Spirits — character personality | Rot concept art: rounded silhouette, oversized expressive eyes, moss detail | Apply the design principles to an original Mossy; do not reproduce the character |
| Spyro Reignited Trilogy — world composition | Artisans: curved paths, distinct architecture, statue as destination | Make Meadow and Grove equally readable at player eye height |
| Astro Bot — game feel and animated world | Enchanted tree, playful flowers, animated reactions | Cause-and-effect feedback, rescue sequences, clear celebration |
| Garden Witch Life — village composition (supplemental) | Rounded architecture, winding paths, bridge, river, coherent foliage | Welcoming Meadow; not a new mandatory influence |

**The other four approved influences.** Animal Crossing: New Horizons (cohesive
props, community, gentle interactions); Lil Gator Game (whimsical exploration,
nonviolent play); A Short Hike (intentional geography, secrets, approachable
goals); Alba: A Wildlife Adventure (helping characters through meaningful
activities).

## 05 · Scene and character reference searches

These image-search topics reproduce the creative reference topics from the
preceding design discussion. They are research starting points, not approved
assets. Open relevant results, record sources, and use only visual principles
unless the asset licence expressly allows reuse.

- Meadow / meet Honey — welcoming village, rounded architecture, legible route,
  inviting scale.
- Letterleaf Grove — layered canopy, branching paths, bridges, a memorable
  magical structure.
- Return of the light — visible tree restoration, friends celebrating,
  meaningful composition. Avoid expensive lighting at this stage.
- Honey — readable wings and face, appealing silhouette, expressive poses;
  preserve original Honey identity.
- Mossy Puff — soft rounded form, foliage detail, emotive face.
- Grove Guardian — readable silhouette, personality, visible motivation.

> Historical Alpha 6 ending-tree screenshot. Use as a comparison for restoration
> staging: the Alpha 9.1 payoff should be visibly meaningful and emotionally
> coherent, not just a new colour or score.
> (`docs/reference/alpha91-ref-3.jpg`)

## 06 · Free production resources

Use the existing Master Agent Pack resource guide. Select assets and tools that
improve the actual chapter; do not install everything. Verify exact licences and
Godot compatibility before integrating, and record source, attribution, version
and modifications.

- **Quaternius** — CC0 stylized nature, environments and animated character
  candidates. Pick cohesive kits.
- **Kenney** — CC0 modular environments, UI and sounds; choose consistent props.
- **KayKit** — free stylized assets; verify the licence of the exact pack.
- **Godot demo projects** — study compatible 3D movement, animation, navigation
  and UI examples; adapt small reusable pieces.
- **Godot Asset Library** — find compatible tools only where the project lacks a
  capability.
- **Blender** — model, rig and animate; bounded effort to fix the prior headless
  crash, then use authored GLBs or alternate tooling.
- **Poly Haven / ambientCG** — CC0 material candidates; restrained detail and a
  cohesive cartoon palette.
- **OpenGameArt** — mixed licences; verify every sound, music and asset.
- **Freesound** — prefer CC0 sounds; verify attribution and commercial
  permission.
- **Audacity** — edit speech, music and sound levels.
- **FFmpeg** — convert audio, analyse levels, capture gameplay evidence.
- **Godot AnimationTree** — reusable character animation states and blending.
- **Godot 3D import docs** — GLB import, transforms, animation, scale checks.

**Art gate.** Simple matte materials, harmonious palettes, coherent scale,
intentional composition and clean silhouettes. No harsh real-time directional
shadows, fog, bloom or unnecessary post-processing. Use actual authored art
rather than adding more procedural clutter. Test models at player-eye height
with neutral lighting.

## 07 · Acceptance and agent execution

Complete the first adventure as a production benchmark; no new permanent
prototype. Treat the following as acceptance requirements, not claims that these
have already passed.

- Opening establishes understandable story and motivation; first meaningful
  interaction understandable within 60 seconds of gaining control.
- At least five distinct purposeful interactions, three recognizable expressive
  characters, and two optional secrets or discoveries.
- Intentional Meadow and Grove layouts, recognizable landmarks, natural
  educational activities and visible world transformation.
- Appropriate continuous music, narration and interaction sound; forgiving
  retries and no progression loss.
- Complete ordinary-input progression from a fresh save to the next chapter,
  without `unlockall`, teleport shortcuts or direct state mutation.
- Reliable portable saves, reloads, collision and developer tools; no known
  reproducible crashes, data loss or progression blockers.
- Fresh screenshots and short gameplay recordings where practical; compare
  matched views and demonstrate actual mechanics.

### QA and release discipline

Use the existing `godot/tools/qa/` graphical harness, focused regression tests,
and full suites at milestone boundaries. Preserve `CAPTURE.txt` linking fresh
release screenshots to the candidate commit. Distinguish Linux graphical tests,
exported pack verification, real Windows testing and human playtesting. The
owner is unavailable for routine testing; continue autonomously. No claims of AA
quality, child enjoyment or human listening without evidence.

## Continue the entire campaign

| Checkpoint | Production scope |
| --- | --- |
| 9.1 | The Sleeping Star Tree — Meadow and Grove |
| 9.2 | The River of Numbers — Falls and Peaks |
| 9.3 | Stories and Secrets — Storysong and Cove |
| 9.4 | The Wishing Lights — Hollow, finale and postgame |
| 9.5 | Connected campaign validation, refinement and balancing |

Build reusable character, dialogue, quest staging, environmental transformation,
cinematic and reward systems. Carry forward QA-008, QA-020 and remaining defects
without letting minor terrain refinements dominate the session. Maintain
Windows-first releases; keep other platforms optional. Update
`ALPHA9_PROGRESS.md`, the campaign completion matrix, the QA tracker and
`AGENTS.md`. Commit and push validated work, no force-push or merge into `main`.
Continue automatically through checkpoints. Do not repeat capability evaluations
or wait for owner feedback. Begin implementation immediately.
