extends Node3D

const IslandKeepsakeArt := preload("res://world/adventure/island_keepsake.gd")
const CharacterBeatArt := preload("res://world/adventure/character_beat.gd")
const LandmarkArtBuilder := preload("res://world/adventure/landmark_art.gd")
const StarlightLanternQuest := preload("res://world/adventure/starlight_lantern.gd")
## Measurement-only switches (`--qa-hide`, `--qa-cold`, `--qa-warm`). The file
## lives under `tools/qa/` and is included in the export only for these probes.
const QaDrawGroups := preload("res://world/qa_draw_groups.gd")
const MeadowReturnLanternQuest := preload("res://world/adventure/meadow_lantern.gd")
const MOSSY_FACT := preload("res://assets/adventure_voice/creature-intro-44a7651a.ogg")
const MOSSY_CAPTION := "This is a Mossy Puff. A Mossy Puff eats sunbeams for breakfast. Munch munch!"
## Alpha 11.4's first character page. Honey's nest is a discovery, not a
## quest step: the prompt is the ordinary zap ray, and the page is earned once.
const HONEY_NEST_LINE := ["story-honey-nest", "That's my nest. I built it out of warm things. Do not make it weird."]

@onready var explorer: Explorer = $Explorer
@onready var station: ShapeStation = $ShapeStation
@onready var hud = $Screen/HUD
@onready var voice: AudioStreamPlayer = $Explorer/Voice
@onready var pip: Node3D = $Pip
@onready var left_wing: Node3D = $Pip/Pip/LeftWing
@onready var right_wing: Node3D = $Pip/Pip/RightWing
var mossy: Node3D
@onready var spawn: Transform3D = explorer.global_transform

var save_base := ""
var profile := "normal"
var hub_layers := {}
var hub_area_state := {}
var hub_active := true
var developer_console: DeveloperConsole
var catalog: AdventureContent
var progress: AdventureSave
var island: IslandRuntime
## 287: the puff's authored uses, one per zone, and the loose props around them.
var wind_uses: WindUses
var meadow_extras: Array[Node3D] = []
var sun_clock: SunClock
var garden: MeadowGarden
var market: MoonMarket
## 193: one warm bell as the child first walks into the square, then quiet until
## they leave and come back. The other allowed option was a slow clink every 6-9 s
## while they stand there; a single arrival sound marks the place and never becomes
## a background tick that competes with the voice.
const SQUARE_AT := Vector2(8.0, 5.6)
const SQUARE_RING := 7.8
const SQUARE_REARM := 13.5
const SQUARE_GAP := 24.0
var square_armed := true
var square_bell_cd := 0.0
var workshop: TreeWorkshop
var sound: AdventureSound
## 605: set on the way out so a second close request cannot start a second wait.
var closing := false
var opening: OpeningQuest
var star_lantern: StarlightLantern
var meadow_return_lantern: MeadowReturnLantern
## Piece 229: the dropped bundle beside the first stretch of path.
var bundle: Node3D
## Piece 238: the two finds in the Meadow's own world — a stone behind a rock on
## the way to the east arch, and a honey drop behind a crate at the market's end.
## The first spot tried stood in the pond: the still showed a pale block in blue
## water, so the stand moved to the open grass on the east side.
var find_stone: Node3D
var find_market: Node3D
var opening_step := -1
var opening_origin := Vector3.ZERO
var opening_yaw := 0.0
var idle_guide := 0.0
var sky_writer: SkyWriter
var world: MeadowWorld
var cinematic: IntroCinematic
## Child-facing handoff costs, read by the first-five probe and gated there.
var qa_hide := ""
var qa_cache_mode := ""
var qa_cache := {}
var qa_variants := false
var play_started_ms := 0
var time_to_control_ms := 0
## -1 means the warm never ran. A zero here would let a skipped warm pass the
## handoff gate as an instant one.
var warmup_ms := -1
var cold_open: ColdOpen
var sockets: Node3D
var tree_light: OmniLight3D
var tree_crown: Node3D
var tree_branches: Array[MeshInstance3D] = []
var tree_top_star: MeshInstance3D
var grove_trail: Node3D
var moon_trail: Node3D
var puff_target: ZapTarget
var honey_intro := 0.0
var honey_sneeze := 0.0
var navigation := Vector3.INF
var guide_time := 0.0
## 593 (item 7): the last guide line that Listen (R) spoke and when; R again
## inside REPLAY_GUIDE_HOLD_MS keeps the guide on screen instead of restarting
## the same voice clip.
const REPLAY_GUIDE_HOLD_MS := 8000
var _replay_guide_text := ""
var _replay_guide_msec := 0
## 495: first-puzzle guide state. The HUD card starts on the load-in frame;
## the one-time controls hint waits until the lantern/Moss speech is quiet.
var first_guide_hint_pending := false
var first_guide_lands_time := 0.0
var plant_whisk_note := 0.0
var plant_whisk_swing := 0.0
var first_guide_lands_hint_pending := false
var guide_target: Node3D
var travel_queued := false
var queued_recording: Array = []
## 568 (O3) / 571 (L3): whatever was on the one speech channel when a later
## line took it, kept so it is not lost: the voice clip or Honey chirp caption
## that was cut (`cut_line = [clip id or "", caption]`), the id of the line
## that cut it (`cut_clip`, or CUT_CHIRP for a chirp with no clip), and the
## position a paused clip was at (`cut_resume`, -1 when it was not paused).
## `_finish_recording` replays or resumes the cut line when the cutting line
## ends. `_voice_caption` is the caption of whatever is on the channel now.
const CUT_CHIRP := "chirp"
var cut_line: Array = []
var cut_clip := ""
var cut_resume := -1.0
var _voice_caption := ""
var _chirp_until_msec := 0
## 576 (B3): a chirp's hold timer fires only if its own chirp is still the
## newest line on the channel. An older chirp's timer left over from a chirp it
## replaced must not end the newer quip or replay a cut clip early.
var _chirp_seq := 0
var line_queue: Array = []
## Set after the lantern payoff so an ambient Honey observation cannot cut the
## one line that names the next want. Honey still speaks story lines; only her
## idle quips are held.
var handoff_quiet := 0.0
## Set while a voice clip is being stopped on purpose, so its `finished` signal
## does not advance the queue over the caption that replaces it.
var suppress_finish := false
## 659: the caption tail a voice clip leaves at its natural end, and the margin
## above it that separates a caption that had its stay (normal finish, ~0.35 s)
## from one that still has most of its stay to show (stalled finish, ~5.5 s).
const CAPTION_TAIL := 0.35
const CAPTION_HOLD_MARGIN := 0.15
## 659: true while a line ended before the caption on the card had its own
## display time. The queued line waits in `_process` until the caption reaches
## its 0.35 s tail, so the child never sees it replaced after one drawn frame.
var caption_hold_pending := false
## 659: true while a hold was cleared because the explorer was inactive or a
## menu/Codex was open. It re-arms on resume once the card is back and the
## caption still has more than its tail to show.
var caption_hold_owed := false
## Session-only record of which mystery beats have played, so a long visit does
## not repeat the confession every time a secret is found.
var mystery_beats := {}
var festival_lights: Node3D
var ending_bloom: Node3D
var ending_light: OmniLight3D
var ending_stars: Array[MeshInstance3D] = []
var ending_time := 0.0
## 643: the story's ending. Triggered when the last zone lantern is lit (or on a
## meadow frame with every lantern already lit, so an old save still gets it),
## it sends the child to the Star Tree, lights the tree's star, stops the
## Eater's hum, pulls the night back further than any relight, and ends on the
## closing card and the title. `story_ending_plays` counts starts for the proof.
const STORY_TREE_STAND := Vector3(MeadowWorld.STAR_TREE_X, 0.0, MeadowWorld.STAR_TREE_Z + 7.0)
var story_ending_active := false
var story_ending_plays := 0
var story_ending_closed := false
var story_ending_started_ms := 0
var story_ending_last_ms := 0
var story_star_lit := false
## 644: the rebuilt Meadow of a finished save already shows the ending's star,
## tree light and night from its own load (under the travel veil), so the star
## shot does not repeat that work on its frame.
var story_star_warm := false
## 671: the ending owner. Empty in normal play; "tree_beat" (Star Tree wake),
## "finale" (`_begin_ending`) or "story" (seven-lantern ending). While set, only
## the ending writes the speech channel, caption, queue and cut slot. Its own
## lines play from `ending_script` in order, once each; every other line is put
## in `ending_pending` (story or WAIT/FORCE) or dropped by rule. Nothing is
## replayed while it owns the channel.
var ending_owner := ""
var ending_script: Array = []
var ending_step := 0
var ending_pending: Array = []
var story_ending_pending := false
var story_ending_source := "relit"
## 671: true while the ending itself calls `_speak` for its own script line.
var _ending_writing := false
## 671: true once the story ending's closing card is open: no line is queued
## behind the card.
var ending_queue_closed := false
## 671: set by `_finish_recording` when the owned story line ends, so the
## ending's script steps follow the clip's real finish and not a poll.
var _ending_line_done := false
signal ending_line_finished
var entered := false
var warmup_done := false
var warmup_running := false
var keepsake_previews_built := 0
## How many of the authored warm points earn a blocking close-up. Six is the
## measured cut: fourteen poses of the nearest bowl, 1.5-1.9 s, instead of the
## whole island's ninety poses at 12.1 s (176).
const WARM_RING_POINTS := 2
## Only hidden props this close to the spawn are unhidden and drawn behind the
## veil. Every other one is drawn for the first time when the child walks to it;
## the compile of the whole hidden set measured 10.7 s, and this radius is the
## measured cut that keeps the first frame off that bill (176).
const WARM_UNHIDE_RADIUS := 8.0
## 264: preloaded, not taken from the global class list, so a fresh checkout runs
## the same code without an editor scan first.
const FIRST_DRAW_WARM := preload("res://world/first_draw_warm.gd")
var character_beat_previews_built := 0
var clock := 0.0
var cheer := 0.0
var puff_hop := 0.0
var mossy_base_y := -0.79
var mossy_creature: StorybookCreature
var mossy_home := Vector3.ZERO
var mossy_at_home := false
var mossy_greet_cd := 0.0
var star_finale: StarFinale
var star_reward: Node3D
var star_target: ZapTarget
var honey_nest: Node3D
var honey_nest_target: ZapTarget
var honey_nest_glow: MeshInstance3D
var honey_nest_halo: MeshInstance3D
var honey_nest_page: MeshInstance3D
var honey_nest_light: OmniLight3D
var honey_nest_motes: CPUParticles3D
var celebration: CPUParticles3D
var gate_bloom: CPUParticles3D
var honey_nest_page_ready := false
var honey_nest_hold_target := Vector3.INF
var star_planted := false
var tree_unfold := 0.0
var restore_canopy: Node3D
var restore_shaft: MeshInstance3D
var bough_mats: Array[StandardMaterial3D] = []
var bough_colors: Array[Color] = []
var star_flying := false


func _ready() -> void:
	# 605: the game closes its own way (stop the audio beds, let one audio mix
	# step pass, then quit); see `_close_game_after_audio()`.
	get_tree().auto_accept_quit = false
	# 453: the old hidden mossy_alpha8.glb scene node is retired; a tiny marker
	# keeps the authoring spot and the hidden blob-shadow carrier the creature
	# used to hook to, while StorybookCreature draws the visible Mossy Puff.
	mossy = Node3D.new()
	mossy.name = "MossySpot"
	mossy.position = Vector3(-22, -0.79, 8)
	add_child(mossy)
	catalog = AdventureContent.new()
	# A QA run can point the game at a throwaway data folder so a packaged build
	# is exercised without ever touching a player's real saves.
	var launched_args: Array = OS.get_cmdline_args()
	launched_args.append_array(OS.get_cmdline_user_args())
	for arg in launched_args:
		if arg.begins_with("--data-root="):
			StoragePaths.configure_test_root(arg.get_slice("=", 1))
		elif arg.begins_with("--qa-hide="):
			qa_hide = arg.get_slice("=", 1)
		elif arg == "--qa-variants":
			qa_variants = true
		elif arg == "--qa-cold" or arg == "--qa-warm":
			qa_cache_mode = arg.trim_prefix("--qa-")
	if not qa_cache_mode.is_empty():
		# The shader and driver caches are the two states a cold-start claim has
		# to name, because a warm pipeline cache is a second-launch result, not a
		# first-launch one. `cold` clears both for the next launch and records
		# what this process actually found; the current process cannot unload a
		# cache it already read, so the harness clears before it spawns too.
		qa_cache = {"mode": qa_cache_mode, "found": QaDrawGroups.cache_state()}
		if qa_cache_mode == "cold":
			QaDrawGroups.clear_caches()
		print("QA_CACHE mode=%s godot_found=%s files=%d amd_found=%s files=%d" % [qa_cache_mode, str(qa_cache.found.godot.exists), int(qa_cache.found.godot.files), str(qa_cache.found.amd.exists), int(qa_cache.found.amd.files)])
	profile = StoragePaths.profile_for_run()
	if save_base.is_empty():
		save_base = StoragePaths.save_base(profile)
	var storage_error := StoragePaths.prepare(profile)
	progress = AdventureSave.new(catalog, save_base)
	progress.profile = profile
	if storage_error != OK:
		push_error("Storage unavailable (%d): %s" % [storage_error, save_base])
		hud.show_storage_error("Progress cannot be saved in this folder. Move the game to a writable folder or ask a grown-up.")
	$Meadow.visible = false
	var old_ground := $Meadow.find_child("Walkable_col", true, false)
	if old_ground:
		old_ground.collision_layer = 0
	world = MeadowWorld.new()
	world.setup(catalog, progress)
	add_child(world)
	meadow_extras.append(world)
	_build_celebration()
	# The gate bloom is a first-use particle burst. Building it on opening
	# completion put its mesh/material/pipeline setup on the golden-bud frame;
	# build it at boot so the covered warmup owns that first draw instead.
	_build_gate_bloom()
	if is_instance_valid(mossy):
		mossy.scale = Vector3(1.65, 1.65, 1.65)
		mossy.position.y = world.height_at(mossy.position.x, mossy.position.z) + 0.86
	pip.visible = false
	guide_target = Node3D.new()
	add_child(guide_target)
	hud.explorer = explorer
	# 281: a clock probe, off unless `STARLIGHT_QA_CLOCK=1`, that prints every
	# one-shot event of the first 45 s with its wall time. See `qa_clock.gd`.
	# 281: the clock probe is NOT wired here. It is written and kept in
	# `qa_clock.gd`, but the run that had it attached came back pass=0, veil=-1, so
	# it is not shipped switched on. Wire it in a piece that can prove it first.
	hud.entered.connect(_enter)
	hud.legacy_imported.connect(_import_legacy)
	hud.bind_settings(explorer, progress, voice)
	sound = AdventureSound.new()
	add_child(sound)
	sound.bus_volume = hud.effects_volume
	hud.effects_changed = func(volume: float) -> void: sound.bus_volume = volume
	hud.ending_card_closed.connect(func() -> void: story_ending_closed = true)
	if progress.story_ending_done():
		sound.stop_eater()
	explorer.zap_fired.connect(func() -> void:
		sound.effect("zap")
		if is_instance_valid(explorer.current_target) or explorer.zap_grace_fired:
			sound.effect("zap_hit")
		hud.hit_flash = 1.0
	)
	explorer.jumped.connect(func() -> void: sound.effect("jump"))
	# A leaf pad and the wind each answer once, so a child hears which toy moved
	# her. The pad also kicks the same dust the landing does.
	explorer.bounced.connect(func(_pad_name: String) -> void:
		sound.effect("boing")
		_landing_dust()
	)
	explorer.wind_caught.connect(func() -> void: sound.effect("wind"))
	# The sail: one soft loop that starts with the glide and stops with it, so the
	# sound can never outlive the move. It is the same noise the world already
	# makes, held lower than the voice.
	explorer.glide_started.connect(func() -> void:
		hud.clear_hint()
		sound.glide_wind(true)
	)
	explorer.glide_ended.connect(func() -> void: sound.glide_wind(false))
	# The first glide is taught once, in the HUD's own badge, on the first fall
	# that has room for it. Seven words a seven-year-old already reads.
	explorer.glide_hint.connect(func() -> void: hud.show_hint("↑  Hold jump to glide on a leaf"))
	# 689a: hands full (a carried lesson stone, the carried lantern or a beat): one
	# short line that says why the leaf stays shut; the glide hint is not spent.
	explorer.glide_blocked_hint.connect(func() -> void: hud.show_hint("Hands full — put it down to glide"))
	explorer.landed.connect(func() -> void:
		sound.effect("land")
		_landing_dust()
	)
	# 287: the puff. A gust answers the button, and a lift answers one beat later,
	# so the child hears the push and then hears herself rise.
	# 316: a puff that moved nothing plays the softer `wind` instead of the gust,
	# so a miss is heard as a miss and not as the same gust that hit the bird.
	explorer.puffed.connect(func(lifted: bool, found: int) -> void:
		if is_instance_valid(sound):
			sound.effect("gust" if found > 0 else "wind")
		if lifted:
			get_tree().create_timer(0.09).timeout.connect(func() -> void:
				if is_instance_valid(sound):
					sound.effect("lift")
			)
	)
	explorer.pause_requested.connect(_pause)
	explorer.narration_requested.connect(_replay)
	explorer.codex_requested.connect(func() -> void: hud.toggle_codex())
	explorer.advance_requested.connect(hud.advance_caption)
	explorer.tool_changed.connect(func(whisk: bool) -> void:
		sound.effect("tool")
		# 380: during the opening arc the tutorial line was cutting the rescue
		# and sunbeam payoff lines the child had just earned. The HUD badge
		# already names the held tool; the opening keeps its own voice.
		if not _opening_arc():
			_record(catalog.lines.whisk if whisk else catalog.lines.bolt)
		_refresh_status()
	)
	explorer.target_changed.connect(func(target: ZapTarget) -> void: hud.aiming = target != null)
	station.narrated.connect(_speak)
	station.completed.connect(_complete)
	station.restore_solved(progress.solved.has("meadow-shape"))
	voice.finished.connect(_finish_recording)
	var first_beam: Dictionary = catalog.zones["meadow"].opening.sunbeams[0]
	var first_at := AdventureContent.vec(first_beam.at)
	# Mossy's resting spot sat on path 4 at (-8, 15): the creature body blocked
	# the view of the pond bridge and the walking line to it. The opening beat is
	# unchanged; the creature waits two steps off the path instead.
	first_at.z += 2.8
	mossy.global_position = Vector3(first_at.x, _ground_at(first_at.x, first_at.z) + 0.04, first_at.z)
	RenderStyle.blob_shadow(mossy, 0.78, 0.24)
	mossy_base_y = mossy.position.y
	mossy.scale = Vector3.ONE * 1.05
	puff_target = ZapTarget.new(Vector3(2, 1.65, 2))
	mossy.visible = false
	mossy_creature = StorybookCreature.new()
	add_child(mossy_creature)
	mossy_creature.setup("mossy")
	mossy_home = Vector3(4.6, 0, 9.4)
	mossy_home.y = _ground_at(mossy_home.x, mossy_home.z)
	mossy_creature.place(mossy.global_position)
	mossy_creature.rotation.y = PI
	mossy_creature.look_at_node(explorer)
	if progress.story.get("mossy-home", false):
		mossy_creature.place(mossy_home)
		mossy_at_home = true
		mossy_creature.set_mood(StorybookCreature.Mood.HAPPY)
	else:
		mossy_creature.set_mood(StorybookCreature.Mood.SCARED)
	mossy_creature.add_child(puff_target)
	puff_target.position.y = 0.68
	puff_target.collision_layer = 0
	puff_target.zapped.connect(func() -> void:
		puff_hop = 1.6
		honey_sneeze = 0.8
		if is_instance_valid(sound):
			sound.effect("sneeze")
		# 380: the 14-word species card cut the opening's first sunbeam payoff.
		if not _opening_arc():
			_speak(MOSSY_FACT, MOSSY_CAPTION)
		if is_instance_valid(opening):
			opening.collect("meadow-sunbeam-mossy")
	)
	pip.position = Vector3(-2.8, 1.0, 26)
	_add_tree_sockets()
	_add_honey_nest()
	_add_festival_lights()
	_add_ending_bloom()
	_add_star_finale()
	_add_moon_trail()
	for exit: Dictionary in catalog.zones["meadow"].portals:
		if exit.to == "grove":
			_add_grove_trail(AdventureContent.vec(exit.at))
			_add_route_lure(AdventureContent.vec(exit.at), float(exit.get("yaw", 0.0)))
			break
	market = MoonMarket.new()
	market.setup(catalog, progress)
	market.narrated.connect(_record)
	market.chimed.connect(func() -> void: sound.effect("coin"))
	market.purchased.connect(func(confirmation: Array) -> void:
		_set_pending_line(confirmation)
		_refresh_status()
	)
	add_child(market)
	workshop = TreeWorkshop.new()
	workshop.setup(catalog, progress)
	workshop.narrated.connect(_record)
	workshop.changed.connect(_refresh_status)
	add_child(workshop)
	meadow_extras.append_array([market, workshop])
	garden = MeadowGarden.new()
	garden.setup(catalog, progress)
	garden.narrated.connect(_record)
	garden.changed.connect(_refresh_status)
	garden.wish_made.connect(func() -> void:
		island.unlock_hollow()
		_set_pending_line(catalog.lines.awake)
	)
	add_child(garden)
	meadow_extras.append(garden)
	sun_clock = SunClock.new()
	sun_clock.setup(catalog, explorer, progress)
	sun_clock.narrated.connect(_record)
	sun_clock.solved.connect(func() -> void:
		progress.solved[catalog.sun_clock.id] = true
		progress.write()
		_celebrate(sun_clock)
		_refresh_status()
	)
	sun_clock.discovery.connect(func() -> void:
		progress.discoveries["meadow-sunstone"] = true
		progress.write()
	)
	add_child(sun_clock)
	meadow_extras.append(sun_clock)
	_load_island(progress.zone)
	opening = OpeningQuest.new()
	opening.setup(catalog, progress, explorer, sound)
	# 512: once the vines are free the first step is Mossy Puff himself at home,
	# so the marker and edge arrow follow him instead of the empty rise point.
	opening.guide_live_target = Callable(self, "_guide_live_point")
	opening.found.connect(_opening_found)
	opening.completed.connect(_opening_complete)
	opening.starling_found.connect(_opening_starling)
	opening.rescue_hint.connect(_on_rescue_hint)
	opening.rescue_cleared.connect(_on_rescue_cleared)
	opening.spark_hint.connect(_on_spark_hint)
	add_child(opening)
	meadow_extras.append(opening)
	star_lantern = StarlightLanternQuest.new()
	star_lantern.name = "StarlightLantern"
	add_child(star_lantern)
	star_lantern.setup(self)
	# Chapter 2: the first sleeper becomes a thing the child can act on, at the
	# same physical vocabulary and on the same story flag shape as chapter 1.
	meadow_return_lantern = MeadowReturnLanternQuest.new()
	meadow_return_lantern.name = "MeadowReturnLantern"
	# setup before add_child: `_ready` reads the save to decide whether the
	# lantern is already paid, and it cannot read `game` before this call.
	meadow_return_lantern.setup(self, explorer, star_lantern)
	add_child(meadow_return_lantern)
	# Piece 229: one small thing a child can only lift by holding the interact
	# button on it. It lives on the Meadow's own ground under `world`, not on the
	# island, so a zone rebuild can never bring back what the save already took.
	bundle = preload("res://world/adventure/meadow_bundle.gd").new()
	bundle.name = "MeadowDroppedBundle"
	bundle.setup(self, explorer)
	if is_instance_valid(world):
		world.add_child(bundle)
	else:
		add_child(bundle)
	_add_finds()
	cold_open = ColdOpen.new()
	cold_open.setup(catalog.zones["meadow"].opening.get("cold_open", {}))
	if DisplayServer.get_name() != "headless":
		cinematic = IntroCinematic.new()
		add_child(cinematic)
		cinematic.setup(catalog, world, explorer, hud, voice, island.honey, sound, cold_open)
		cinematic.finished.connect(_begin_play)
	_refresh_status()
	if profile == "dev":
		developer_console = DeveloperConsole.new()
		add_child(developer_console)
		developer_console.setup(self)
	if "--qa-benchmark" in OS.get_cmdline_args() or "--qa-cove-batch" in OS.get_cmdline_args():
		var benchmark := QaBenchmark.new()
		benchmark.name = "QaBenchmark"
		benchmark.game = self
		add_child(benchmark)
	if "--qa-first-five" in launched_args:
		# The packaged route lives under world/ because export presets exclude
		# tools/* and tests/*. It drives the real title and play loop.
		var first_five := QaFirstFive.new()
		first_five.name = "QaFirstFive"
		add_child(first_five)
	if "--qa-new-beats" in launched_args:
		# A second packaged route so the exported binary visits the Grove and
		# Peaks character beats, not only the Meadow first five.
		var new_beats = preload("res://world/qa_new_beats.gd").new()
		new_beats.name = "QaNewBeats"
		add_child(new_beats)
	if "--qa-hollow-finale" in launched_args:
		# A third packaged route so the exported binary proves the finished
		# Hollow chapter, not only its construction in a headless test.
		var hollow = preload("res://world/qa_hollow_finale.gd").new()
		hollow.name = "QaHollowFinale"
		add_child(hollow)
	if "--qa-full-campaign" in launched_args:
		# One fresh-save run across every zone, stop, resident, secret and both
		# authored story choices, all the way through the Hollow wish.
		var campaign = preload("res://world/qa_full_campaign.gd").new()
		campaign.name = "QaFullCampaign"
		add_child(campaign)
	if "--qa-move-toys" in launched_args:
		# The exported-build proof for the two new ways to move (164): travels to
		# the Falls in the shipped pack, prints the live input map the binary
		# binds, measures one pad launch and one wind climb, and saves a still of
		# each from the exported run.
		var move_toys = preload("res://world/qa_move_toys.gd").new()
		move_toys.name = "QaMoveToys"
		move_toys.game = self
		add_child(move_toys)
	if "--qa-219-entry" in launched_args:
		# 219: one Words entry, logged frame by frame, to price what a child
		# actually waits through on the way in (`STARLIGHT_QA_ENTRY_LOG=1`).
		var entry219 = preload("res://world/qa_219_entry.gd").new()
		entry219.name = "QaEntry219"
		add_child(entry219)
	if "--qa-start294" in launched_args:
		# 294: launch-to-first-frame, launch-to-control and per-frame luminance on
		# a windowed run. Print-only; never in play.
		var start294 = preload("res://world/qa_294_start.gd").new()
		start294.name = "QaStart294"
		start294.game = self
		add_child(start294)
	if "--qa-build-170" in launched_args:
		# The exported-build proof for 11.42 (170): both shelf pads at their
		# merged spots, a no-input landing on the shelf from each, the wind, the
		# three dress passes, and four stills from the shipped pack.
		var build170 = preload("res://world/qa_170_build.gd").new()
		build170.name = "QaBuild170"
		build170.game = self
		add_child(build170)
	_apply_qa_hide()


## `--qa-hide=primitives,props,labels,emitters,sprites,hud` hides a draw group
## before the warm, so one group's cost can be measured by comparing cold runs
## with and without it. It is a measurement switch only: nothing in play sets it.
## An unknown group quits the run, so a typo can never be quoted as evidence.
func _apply_qa_hide() -> void:
	if qa_hide.is_empty():
		return
	var hidden := QaDrawGroups.apply(self, qa_hide, hud if is_instance_valid(hud) else null)
	if hidden < 0:
		print("QA_HIDE ok=false groups=%s" % qa_hide)
		get_tree().quit(3)
		return
	print("QA_HIDE ok=true groups=%s nodes=%d" % [qa_hide, hidden])


func _unhandled_input(event: InputEvent) -> void:
	if hud.celebration_book_open() and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		hud.close_celebration_book()
		get_viewport().set_input_as_handled()
		return
	if hud.codex_open() and (event.is_action_pressed("pause") or event.is_action_pressed("codex") or event.is_action_pressed("ui_cancel")):
		hud.toggle_codex()
		get_viewport().set_input_as_handled()
		return
	# The pad's A is bound to "start" as well as "jump". Before the first entry
	# that is a shortcut into the game; after it, A belongs to the pause card's
	# buttons, or no menu on the card can ever be pressed with the pad.
	var cancel_press: bool = event.is_action_pressed("ui_cancel") \
		or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B)
	if not explorer.active and not hud.modal_open() and ((not entered and event.is_action_pressed("start")) or (entered and (event.is_action_pressed("pause") or cancel_press))):
		_enter()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	# 234: the window is closing, so the cached zones go now, while the audio and
	# rendering servers are still up and can take them back.
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		# 693: a seat's delayed save (AdventureSave.write_delayed, 1.5 s) must
		# land before the window goes.
		_flush_pending_save()
		_drop_island_cache()
		# 605: the closed window is the ordinary way out, so the audio beds are
		# stopped and one mix step is allowed to pass before the process quits.
		_close_game_after_audio()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and explorer.active:
		# An automated run must not stop when the console or the capture tool takes
		# focus: a paused game looks exactly like a route that cannot be walked, and
		# a green suite then depends on which window happened to be in front.
		if "--qa-no-focus-pause" in OS.get_cmdline_args():
			print("QA focus-out ignored (--qa-no-focus-pause)")
			return
		# A modal already holds the moment still, and losing focus mid-read must
		# not dismiss the credits the child is reading (or the screenshot
		# grabber's own window taking focus would close them).
		if hud.celebration_book_open() or hud.modal_open():
			return
		_pause()


func _enter() -> void:
	# 545: the Play press leaves the title at once, on every path (cold open,
	# returning save, resume). `_begin_play()` used to hide the card only after
	# its hidden warm-up (0.66-0.82 s here, longer under load), so a pressed Play
	# could sit on the title card and read as a dropped press.
	if is_instance_valid(hud):
		hud.hide_menu()
	# Time-to-control is the child-facing cost of the whole handoff (cinematic
	# plus veil), and until 11.22b nothing measured it: the veil gated no run.
	if play_started_ms == 0:
		play_started_ms = Time.get_ticks_msec()
	if is_instance_valid(cinematic) and cinematic.playing:
		cinematic.finish()
		return
	if is_instance_valid(cinematic) and not cinematic.finished_once and not entered and not progress.opening_ready():
		if cinematic.play():
			return
	if not is_instance_valid(cinematic):
		# The headless opening has no display cinematic, but it still owns the
		# pre-control beat so a test can prove the same content fired.
		_play_cold_open_headless()
	_begin_play()


## Captures the frame the child is looking at, for the evidence folder. Only
## runs when QA_SHOT_DIR is set; never in a player's game.
func _qa_shot(name: String) -> void:
	var dir := OS.get_environment("QA_SHOT_DIR")
	if dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image != null:
		image.save_png(dir.path_join(name))


## Section stopwatch. Until 11.22b the whole warmup was one opaque 14-16 s
## number; now every section that decides where the time goes reports itself, so
## the split between "behind the veil" and "after control" is measured rather
## than guessed.
func _perf_mark(label: String, since: int) -> int:
	var now := Time.get_ticks_msec()
	print("PERF warm %s=%d" % [label, now - since])
	return now


## 179: on a busy machine every warm pose costs about twice as much (ring 1,815 ->
## 4,041 ms with 8 of 12 cores busy), and control went with it (7,594 -> 11,105 ms).
## The ring is the one stage that can be cut without touching the first drawn
## frame: it warms views the child reaches by walking. So the sweep may spend this
## much on the ring and no more, and whatever it does not reach warms lazily on
## the approach that first draws it. Idle, the whole ring finishes inside it.
## 179 measured this three times: the sweep's loaded cost is not the stages, it is
## the first draw after the HUD text changes (4.1-5.0 s with 8 of 12 cores busy),
## and it lands on whichever frame comes next. Reordering stages moved it and
## never removed it. So the sweep asks for no frames at all: control comes first
## and that draw is paid by the first frame the child already has.
const WARM_SWEEP_BUDGET_MS := 0


## 182: the sprite stage may spend this much of the sweep and no more. A fast
## machine reaches it with ~2.8 s spent and the stage costs 976 ms; a busy one
## reaches it with ~5.2 s spent, skips the stage, and keeps its control time.
const SPRITE_WARM_BUDGET_MS := 4000


## 179: a warm step only costs anything on the frame that draws it. Under load
## the HUD's first draw alone took 4.1-5.0 s, so past the budget the sweep stops
## asking for frames and hands control instead; the step it did not reach warms
## on the first frame that draws it, which is a frame the child already has.
func _warm_frame(budget_start: int) -> void:
	if Time.get_ticks_msec() - budget_start <= WARM_SWEEP_BUDGET_MS:
		await get_tree().process_frame
## One pose pair is the spawn view, which the first controllable frame draws
## anyway. The other three (the Star Tree and the two nearest authored points)
## are views the child walks to, and under load they cost 2,100 ms of a 5 s
## budget for no first-frame gain. 179 measured both ways before choosing one.
## 179 measured the ring under load at 3,605-3,991 ms for two poses and 4,041 ms
## for four: the first wide pose carries the compile, so cutting poses bought
## almost nothing. The ring is off, and its views warm on the walk that draws
## them. `WARM_RING_POSES = 1` puts the spawn view back if a hitch is measured.
const WARM_RING_POSES := 0


func _warm_hidden_views() -> void:
	# 282: the handover veil and its sweep, switched off by their own QA switch so the
	# two stalls can be put beside it. Off in play; `STARLIGHT_QA_NO_HANDOVER_VEIL=1`
	# skips the veil and the sweep it hides, which is the whole stage.
	if OS.get_environment("STARLIGHT_QA_NO_HANDOVER_VEIL") == "1":
		print("VEIL282 off stage=handover")
		return
	print("VEIL282 on stage=handover")
	if not is_instance_valid(explorer) or not is_instance_valid(hud):
		return
	var mark_from := Time.get_ticks_msec()
	var sweep_budget_start := mark_from
	# Each warm pose waits a rendered frame, and the app runs vsynced at 60. That
	# is 16.7 ms of pure waiting per pose on top of the compile work: at ~400
	# poses it was most of the veil. The veil hides the flip, so warm uncapped and
	# put the cap back before control.
	var previous_max_fps := Engine.max_fps
	var previous_vsync := DisplayServer.window_get_vsync_mode()
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	# 517: a save whose opening is already done skips the cold open, so the title
	# camera from intro_cinematic.title_shot() is still current when the warm-up
	# starts. The warm-up hands `previous_camera` back at the end, and that was
	# the title camera: the chase camera never became current, so the picture
	# stayed on the wide title shot while the child walked and the look input
	# turned an unseen camera (514 D1). Put the title camera down and make the
	# child's camera current before it is saved here.
	if is_instance_valid(cinematic) and not cinematic.playing:
		cinematic.release_title_camera()
	if is_instance_valid(explorer) and is_instance_valid(explorer.camera):
		explorer.camera.current = true
	var previous_camera := get_viewport().get_camera_3d()
	var veil := ColorRect.new()
	veil.name = "FirstViewWarmupVeil"
	veil.color = Color("#111321")
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.z_index = 1000
	hud.add_child(veil)
	# 494: the veil is the loading splash, not a flat rectangle. `ui/loading_splash`
	# draws the night sky, the Star Tree and its glow, drifting motes, the title,
	# the lead line, the hint and a tip with `draw_*` calls only: no 3D scene, no
	# shader, no texture, no layout engine. The engine's own boot picture
	# (`assets/loading_splash_sky.png`) is the same sky without the foreground, so
	# the window already looks like the splash before the first script frame and
	# the foreground fades in over it. The veil stays underneath and is faded out
	# together with the splash at the end of the sweep, so control is handed over
	# on a fade into the first game frame, not a cut. The sweep and its timing are
	# unchanged (no stage waits for the splash).
	# `STARLIGHT_QA_NO_START_PICTURE=1` keeps the old flat veil, so the splash's
	# cost and its frames can be measured against the same build without it.
	var picture: Control = null
	if OS.get_environment("STARLIGHT_QA_NO_START_PICTURE") == "1":
		print("START294 off stage=handover")
	else:
		picture = LOADING_SPLASH.new()
		picture.name = "LoadingSplash"
		veil.add_child(picture)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		print("START294 on stage=handover")
		print("SPLASH494 on stage=handover")
	# Measured 11.22b: warming into a second, 160x90 SubViewport that shares the
	# world is *slower* than the main viewport (14.6 s -> 22.4 s) because the
	# extra pass re-renders the whole scene each frame and particle pipeline
	# work doubled. The main viewport with the veil stays.
	var warm_camera := Camera3D.new()
	warm_camera.name = "FirstViewWarmupCamera"
	warm_camera.fov = 70.0
	warm_camera.near = explorer.camera.near
	warm_camera.far = explorer.camera.far
	add_child(warm_camera)
	# Let the veil paint before anything slow runs. The next `await` was after the
	# synthesis below, so the warmup held the cinematic's last frame on screen for
	# its whole duration: the exact freeze the veil exists to prevent.
	await get_tree().process_frame
	_qa_shot("veil.png")

	# `wishing-lights` is the zone the reveal switches to: a 19.2 s procedural
	# theme and a 7 s ambience, both synthesized sample by sample on first use
	# (measured 583.8 ms + 87.3 ms on the reveal frame). Building them here costs
	# ~0.7 s behind the veil. Every other zone still synthesizes on the travel
	# that reaches it, as it did before 11.22; prewarming all three cost ~2 s of
	# hidden handoff for stalls no probe had measured.
	# 180: this synthesis measured 597 ms idle and 1,351 ms with 8 of 12 cores busy,
	# and it is for a zone the child reaches minutes later. It now synthesizes on
	# the travel that reaches it, the same way every other zone theme does; that
	# travel pays about 0.6 s when it happens. Control is what this piece buys.
	mark_from = _perf_mark("audio", mark_from)
	# Make the authored but still-hidden props render once. Record the exact
	# owner visibility before touching it so the cold-open state is restored
	# byte-for-byte; the veil means this is never a visible flash.
	# 176: unhiding and drawing the whole hidden set cost 10,719 ms of a 13,251 ms
	# sweep, so only the props within `WARM_UNHIDE_RADIUS` of the spawn are drawn
	# behind the veil. The rest keep their own visibility rules and are drawn for
	# the first time when the child walks to them.
	var hidden: Array[Dictionary] = []
	var warm_origin := explorer.global_position
	var hidden_total := 0
	for node: Node in find_children("*", "Node3D", true, false):
		var spatial := node as Node3D
		if spatial == null or spatial == warm_camera or spatial.is_visible_in_tree():
			continue
		hidden_total += 1
		if spatial.global_position.distance_to(warm_origin) > WARM_UNHIDE_RADIUS:
			continue
		hidden.append({"node": spatial, "visible": spatial.visible})
		spatial.visible = true
	print("PERF warm unhidden=%d of %d radius=%.0f" % [hidden.size(), hidden_total, WARM_UNHIDE_RADIUS])
	mark_from = _perf_mark("unhide", mark_from)
	_splash_stage(picture)
	# 180: the first turn after control measured 540.9 / 543.9 / 545.7 ms in three
	# runs of three, on the frame the child first looks sideways. The turned view
	# compiles geometry the opening shot never drew, so two frames at plus and
	# minus 35 degrees of yaw pay it here. These two frames are always spent.
	# 181: the warm must use the child's own camera object, because anything else
	# is overwritten by the explorer before the frame is drawn. Four quarter turns
	# cover the whole surroundings the first look can reveal.
	# 181: turning `camera.rotation.y` does nothing, because the explorer writes it
	# back every frame; the warm has to turn the BODY, which is what `_look` does.
	# Four quarter turns draw the whole surroundings from the child's own eye.
	# 181: this said `rotate_y(...)` inside the meadow script, which turned the
	# whole island and left the camera where it was — the warm drew nothing new.
	# It has to turn the child's body, which is exactly what `_look` turns.
	# 181 tried four ways to warm the turned view here and none removed the
	# first-turn frame: a separate camera at ±35 deg (11.46, kept), quarter turns
	# of the body, quarter turns with the child's camera current, and a direct
	# `_look` before sampling. The measured numbers are in
	# `docs/qa/181-first-turn.md`; the two frames below are the 11.46 warm, which
	# cut the frame from 541-546 ms to 447-470 ms and no further.
	warm_camera.fov = explorer.camera.fov
	# 208: this stage measured 2,251-2,650 ms idle and 4,798-5,566 ms with 8 of 12
	# cores busy, the largest block of the sweep, so it was measured two other ways.
	# Removing it moved the whole cost to the next frame the sweep draws (the HUD
	# stage rose from 148-216 ms to 2,533-2,565 ms and control did not change), and
	# the second pose costs 4 ms because the first already compiled the view. It is
	# one frame of real first-draw work, and the veil is the right place for it.
	# 257: a measurement switch, so this one stage can be cut and the result seen
	# in the sweep and in the walk. It never ships on in play.
	var skip_turn_warm := OS.get_environment("STARLIGHT_QA_NO_TURN_WARM") == "1"
	for turn in [-0.61, 0.61]:
		if skip_turn_warm:
			break
		var eye: Vector3 = explorer.camera.global_position
		warm_camera.global_position = eye
		warm_camera.look_at(eye + Vector3(sin(turn), 0.0, cos(turn)), Vector3.UP)
		warm_camera.current = true
		var pose_started := Time.get_ticks_usec()
		await get_tree().process_frame
		# 257: what the frame actually drew. Until now `turn` was one opaque
		# number, so "the turned view is expensive" could not be split into
		# draws, primitives and distinct material variants. Print-only.
		var facing := QaDrawGroups.variant_report(self, warm_camera)
		print("PERF warm turn_pose yaw=%.2f ms=%.1f draws=%d prims=%d variants=%d meshes_facing=%d keys=%s" % [
			turn, float(Time.get_ticks_usec() - pose_started) / 1000.0,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
			int(facing.keys), int(facing.meshes), str(facing.ranked.slice(0, 4))])
	mark_from = _perf_mark("turn", mark_from)
	_splash_stage(picture)
	# 176: this ring used to warm every authored point on the island, twice
	# over, and measured 12,118 ms of a 14,620 ms sweep. Only the points the
	# first controllable frame can see earn a blocking pose now; everything
	# farther warms on the approach that first draws it.
	var all_points := _warmup_points()
	var origin := explorer.global_position
	all_points.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return a.distance_squared_to(origin) < b.distance_squared_to(origin)
	)
	var near_count := mini(WARM_RING_POINTS, all_points.size())
	# The spawn's own view and the Star Tree are the two the cinematic does not
	# already draw from the same place. 176: with them plus the two nearest
	# authored points, this stage is 2.1 s instead of 12.1 s.
	var targets: Array[Vector3] = [explorer.global_position + Vector3(0, 1.4, 0), Vector3(MeadowWorld.STAR_TREE_X, 3.0, MeadowWorld.STAR_TREE_Z - 2.4)]
	for index in near_count:
		targets.append(all_points[index])
	targets = targets.slice(0, WARM_RING_POSES)
	print("PERF warm ring_points=%d of %d poses=%d" % [near_count, all_points.size(), targets.size() * 2])
	# No particle-burst warm here: two systems at ~2 s each, for effects the
	# opening reaches minutes after control. They warm on first use instead.
	# Not yet measured at a star; see 99-veil-and-handoff-gate-11.22b.md.
	var ring_started := Time.get_ticks_msec()
	var ring_skipped := 0
	for target: Vector3 in targets:
		if Time.get_ticks_msec() - sweep_budget_start > WARM_SWEEP_BUDGET_MS:
			ring_skipped += 1
			continue
		# Two sides, not four: the extra pair measured 129 ms a frame and no
		# stall it was meant to prevent came back when it was cut.
		for angle in [0.0, PI]:
			var eye := target + Vector3(sin(angle) * 5.2, 2.4, cos(angle) * 5.2)
			warm_camera.global_position = eye
			warm_camera.look_at(target + Vector3.UP * 1.0, Vector3.UP)
			warm_camera.current = true
			await get_tree().process_frame
	# Every Label3D gets its own close view. A 52 px sign or portal title is a
	# different font-atlas entry from the 16-26 px HUD text, and the cold run
	# still stalled 123 ms on the first frame that included an arch title (42
	# draws) even though the arch itself had been drawn from a distance.
	print("PERF warm ring_budget_ms=%d ring_skipped=%d" % [Time.get_ticks_msec() - ring_started, ring_skipped])
	mark_from = _perf_mark("ring", mark_from)
	_splash_stage(picture)
	var label_atlas := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,!?'\"-:;()… •✓✦↻♪▤✧↑←↓→↔“”’‘–—♥♡☀◎Ⅱ "
	# 257: the label warm is one frame per node, so its cost is a count times a
	# size. Print both, and how many distinct font sizes it really touches.
	var labels_warmed := 0
	var labels_seen := 0
	var label_sizes := {}
	# 257: measurement switch for the label stage, same rule as the turn and
	# sprite switches above and below: default off, never on in play.
	var skip_label_warm := OS.get_environment("STARLIGHT_QA_NO_LABEL_WARM") == "1"
	for node: Node in find_children("*", "Label3D", true, false):
		if skip_label_warm:
			break
		var label := node as Label3D
		# 596: a travel or a scene rebuild during the sweep detaches the old
		# island, so a label in this snapshot can be gone or out of the tree by
		# the time the loop reaches it (`qa_571_l1_words_pills` waited on the
		# warmup while it travelled to Storysong Glade and logged four
		# `!is_inside_tree()` errors here). Skip it instead of touching it.
		if label == null or not is_instance_valid(label) or not label.is_inside_tree() or label.text.is_empty():
			continue
		labels_seen += 1
		labels_warmed += 1
		label_sizes[label.font_size] = int(label_sizes.get(label.font_size, 0)) + 1
		# A sign's text changes with the story (and a 64 px atlas is separate
		# from the 16-26 px HUD one), so rasterize the whole authored alphabet at
		# this label's own size, not just whichever line is visible at boot.
		var text_was := label.text
		label.text = label_atlas
		var at := label.global_position
		warm_camera.global_position = at + Vector3(0, -0.35, 3.2)
		warm_camera.look_at(at, Vector3.UP)
		warm_camera.current = true
		await get_tree().process_frame
		if is_instance_valid(label) and label.is_inside_tree():
			label.text = text_was
	# The four story beats are seen from close up and at angles the wide ring
	# does not cover: under the golden bud looking up, in front of the Grove
	# arch and the lesson board. Render those exact close views while the veil
	# is still up, so the beat itself only has to draw an already-warm frame.
	# Lessons also get focused first: their answer tiles and board labels only
	# appear once focus is enabled at the opening, so a pre-focus view warms
	# neither their textures nor their layouts.
	print("PERF warm labels_detail warmed=%d of %d sizes=%s" % [labels_warmed, labels_seen, str(label_sizes)])
	mark_from = _perf_mark("labels", mark_from)
	_splash_stage(picture)
	# 182: the first turned view stalled 446-546 ms inside draw submission and the
	# resource is the billboard sprite program. Hiding the twenty Sprite3D nodes
	# removed the stall (worst 539 -> 12.6 ms, 0 frames over 22.2 ms); hiding the
	# MultiMeshInstance3D (537 ms), the Label3D (530 ms) or the CPUParticles3D
	# (537 ms) left it in place. The geometry warm already draws every turned
	# view, so this is not a view the cover misses: it is the sprite program and
	# its texture, built on the first sprite the turned view happens to draw. Each
	# authored sprite is redrawn once, in front of the warm camera, as a copy that
	# carries the same settings; the real nodes are never moved or shown.
	var sprites_warmed := 0
	var copies: Array[Sprite3D] = []
	# A QA switch, so the cost this stage pays can be measured against a run that
	# skips it; it never ships on in play.
	# 182: this stage was worth 976 ms idle and about 2.2 s with 8 of 12 cores busy,
	# and under load the first turn never stalled (worst 35 ms, not at the turn), so
	# a busy machine paid nothing for it and the warm stayed a fast-machine cost.
	# Measured: idle reaches this stage with ~2.8 s of sweep spent, loaded ~5.2 s.
	# 257: it is off by default. On this tree the copies do not warm the billboard
	# the authored sprites use: the first turn stalls about 0.5 s with them and
	# 15 ms without, three runs each. See the note at the switch above.
	# 257: the copies are gone from the shipped sweep. Measured on this tree, they
	# cost 1,026-1,142 ms of the veil and they did not stop the stall they were
	# built for: with them the child's first look after control stalled
	# 500.9 / 560.5 / 512.4 ms, and with them skipped it stalled 15.2 / 15.6 /
	# 15.5 ms (three runs each, `qa_180_firsts`, 1920x1080). So they bought
	# nothing and paid a second time. `STARLIGHT_QA_SPRITE_WARM=1` draws them
	# again for a re-measure; nothing in play sets it. The old switch
	# (`STARLIGHT_QA_NO_SPRITE_WARM=1`) still skips, and is kept so the runs that
	# quoted it can be repeated.
	var skip_sprite_warm := OS.get_environment("STARLIGHT_QA_SPRITE_WARM") != "1" \
		or OS.get_environment("STARLIGHT_QA_NO_SPRITE_WARM") == "1" \
		or Time.get_ticks_msec() - sweep_budget_start > SPRITE_WARM_BUDGET_MS
	# 208: this stage measured 820-1,161 ms of the sweep, from twenty copies drawn
	# in one frame. Drawing four instead saved 484 ms of the start and kept the
	# first turn clean, but the route sample then stalled 562-614 ms walking the
	# meadow, once in each of three runs, where twenty copies never did. That is the
	# cost moved, not removed, so all twenty stay.
	for node: Node in find_children("*", "Sprite3D", true, false):
		if skip_sprite_warm:
			break
		var source := node as Sprite3D
		if source == null or source.texture == null:
			continue
		var copy := Sprite3D.new()
		copy.texture = source.texture
		copy.shaded = source.shaded
		copy.billboard = source.billboard
		copy.alpha_cut = source.alpha_cut
		copy.transparent = source.transparent
		copy.no_depth_test = source.no_depth_test
		copy.double_sided = source.double_sided
		copy.texture_filter = source.texture_filter
		copy.render_priority = source.render_priority
		copy.modulate = source.modulate
		copy.pixel_size = source.pixel_size
		copy.hframes = source.hframes
		copy.vframes = source.vframes
		copy.frame = source.frame
		add_child(copy)
		copies.append(copy)
		sprites_warmed += 1
	# One frame draws all of them: twenty frames cost 1,261 ms of control, one
	# frame draws the same program and textures for a fraction of that. The warm
	# camera keeps the pose the stage above left it in: moving it to a new place
	# drew a view the cover had never drawn and cost 1,028 ms for the pose alone.
	var sprite_pixels := 0
	var sprite_nodes := 0
	var sprite_started := Time.get_ticks_usec()
	for index in copies.size():
		var column := float(index % 5) - 2.0
		var row := float(index / 5)
		copies[index].global_position = warm_camera.global_position - warm_camera.global_basis.z * 2.4 \
			+ warm_camera.global_basis.x * column * 0.35 + warm_camera.global_basis.y * (row * 0.22 - 0.2)
		if copies[index].texture != null:
			sprite_pixels += copies[index].texture.get_width() * copies[index].texture.get_height()
	for node: Node in find_children("*", "Sprite3D", true, false):
		sprite_nodes += 1
	await get_tree().process_frame
	print("PERF warm sprites_detail copies=%d of %d tex_px=%d draws=%d ms=%.1f" % [
		copies.size(), sprite_nodes, sprite_pixels,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		float(Time.get_ticks_usec() - sprite_started) / 1000.0])
	for copy: Sprite3D in copies:
		copy.queue_free()
	print("PERF warm sprites=%d" % sprites_warmed)
	mark_from = _perf_mark("sprites", mark_from)
	# 176 removed two whole stages from this sweep, by measurement: the lesson
	# board / portal close-ups (167 ms) and the twelve-pose walk-in sweep
	# (170 ms). Neither is in the first controllable frame, and both are drawn
	# by the walking child long before anything they warm is needed.
	# The first solve also draws the celebration mesh and the first zap draws
	# the bolt; the opening can finish before either has ever been on screen.
	# Point the warm camera at the explorer first; a hidden mesh only compiles
	# its pipeline when it is actually drawn.
	warm_camera.global_position = explorer.global_position + Vector3(0, 2.4, 6.0)
	warm_camera.look_at(explorer.global_position + Vector3.UP * 1.2, Vector3.UP)
	warm_camera.current = true
	await get_tree().process_frame
	await warm_effects(explorer)
	if is_instance_valid(explorer):
		explorer.spawn_hit_burst(explorer.global_position + Vector3.UP * 1.2)
		await get_tree().physics_frame
		if is_instance_valid(explorer.hit_burst):
			explorer.hit_burst.emitting = false
			explorer.hit_burst.visible = false
	await get_tree().physics_frame
	if is_instance_valid(celebration):
		celebration.emitting = false
		celebration.visible = false
	# Warm both caption font sizes with punctuation the route has not reached.
	var caption_was: bool = hud.caption_card.visible
	var caption_label_was: bool = hud.caption.visible
	var caption_text: String = hud.caption.text
	var caption_time_was: float = hud.caption_time
	var warm_text := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,!?'\"-:;()… •✓✦↻♪▤✧↑←↓→↔“”’‘–—♥♡☀◎Ⅱ "
	hud.say(warm_text.repeat(2), 1.0)
	# Also draw the exact beat strings: the first in-game caption and the first
	# contextual prompt are laid out at full width, not as a repeated sample.
	var prompt_was: String = hud.prompt_text
	hud.set_prompt("Look up • zap the golden bud")
	hud.say("One sunbeam! Mossy Puff sneezed it out. Two more to find!", 2.0)
	# 343: the pickup star, tally and "N in a row!" text changes font size each
	# frame. A new size rasterised in the HUD draw cost 1.5-3.3 ms on that frame;
	# draw the whole pickup glyph set once here, under the veil, in the frame
	# this warm already renders.
	hud.warm_pickup_glyphs()
	hud.queue_redraw()
	await get_tree().process_frame
	hud.clear_warm_pickup_glyphs()
	hud.set_prompt(prompt_was)
	# The task card, goal and prompt are drawn with draw_string at sizes 16, 17,
	# 19 and 20, not with the 22/26 caption labels. A new glyph there (the `•`
	# in "Look up • zap the golden bud", the `✓` solve badge) rasterized its
	# first atlas entry on the beat and stalled the packaged frame. Draw every
	# authored character at those sizes now, under the veil.
	# 179: the whole authored alphabet at five sizes cost 2.1 s idle and 4.5-5.0 s
	# with 8 of 12 cores busy, and it is the largest single block of the sweep. The
	# first frame only needs the glyphs it draws, so warm those strings and let any
	# other character raster on the frame that first shows it.
	var first_frame_text := "%s %s %s %s" % [
		hud.adventure_title, hud.adventure_goal,
		"Look up • zap the golden bud",
		"One sunbeam! Mossy Puff sneezed it out. Two more to find!",
	]
	hud.warm_glyphs(first_frame_text)
	for glyph_pass in 1:
		await _warm_frame(sweep_budget_start)
	hud.warm_glyphs("")
	for size in [22, 26]:
		hud.caption.add_theme_font_size_override("font_size", size)
		hud.caption_card.visible = true
		hud.caption.visible = true
		await _warm_frame(sweep_budget_start)
	hud.caption.text = caption_text
	hud.caption_time = caption_time_was
	hud.caption_card.visible = caption_was
	hud.caption.visible = caption_label_was
	if not caption_was:
		hud.caption_card.hide()
	mark_from = _perf_mark("hud", mark_from)
	_splash_stage(picture)
	# The two post-star props are not in the Meadow scene. Draw them once here,
	# far below the island, so a starred return cannot compile 24 or 35 meshes
	# on the frame the child first sees the new prop.
	if is_instance_valid(island) and not is_instance_valid(island.keepsake):
		var preview := IslandKeepsakeArt.warm_preview(self)
		keepsake_previews_built += 1
		for angle in [0.0, PI * 0.5]:
			var at := preview.global_position + Vector3.UP * 1.6
			warm_camera.global_position = at + Vector3(sin(angle) * 5.4, 1.0, cos(angle) * 5.4)
			warm_camera.look_at(at, Vector3.UP)
			warm_camera.current = true
			for held in 1:
				await _warm_frame(sweep_budget_start)
		preview.queue_free()
		await get_tree().process_frame
	# Bramble Puff's dell and Snow Puff's warm spot are island props too. Warm
	# both on every boot, including saves that start in another island, and
	# decode both baked lines while the veil still covers the screen.
	var beat_preview := CharacterBeatArt.warm_preview(self, catalog)
	var beat_at := beat_preview.global_position + Vector3.UP * 1.5
	for angle in [0.0, PI * 0.5]:
		warm_camera.global_position = beat_at + Vector3(sin(angle) * 5.0, 0.9, cos(angle) * 5.0)
		warm_camera.look_at(beat_at, Vector3.UP)
		warm_camera.current = true
		for held in 1:
			await _warm_frame(sweep_budget_start)
	character_beat_previews_built += 1
	beat_preview.queue_free()
	await get_tree().process_frame
	# The moon observatory is not part of the Meadow. Warm its authored
	# materials on every boot, not only when the keepsake preview is absent:
	# a save loaded in Falls/Cove has a keepsake and can still travel to Hollow.
	var landmark_preview := LandmarkArtBuilder.warm_preview(self)
	var landmark_at := landmark_preview.global_position + Vector3.UP * 1.8
	for angle in [0.0, PI * 0.5]:
		warm_camera.global_position = landmark_at + Vector3(sin(angle) * 5.8, 1.2, cos(angle) * 5.8)
		warm_camera.look_at(landmark_at, Vector3.UP)
		warm_camera.current = true
		for held in 1:
			await _warm_frame(sweep_budget_start)
	landmark_preview.queue_free()
	await get_tree().process_frame
	await get_tree().physics_frame
	_perf_mark("previews", mark_from)
	_splash_stage(picture)
	warm_camera.current = false
	warm_camera.queue_free()
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(previous_vsync)
	Engine.max_fps = previous_max_fps
	# 494: fade the splash and the veil together into the first game frame. The
	# splash frees the veil when the fade ends; the handover does not wait for it.
	if is_instance_valid(picture):
		picture.call("start_fade_out", 0.6)
	elif veil.is_inside_tree():
		veil.queue_free()
	for row: Dictionary in hidden:
		# A hidden child can be freed by a scene rebuild during the sweep; never
		# bind it to a typed local before the validity check.
		var spatial = row.get("node")
		if is_instance_valid(spatial):
			(spatial as Node3D).visible = bool(row.visible)
	# Restore the real player camera and exact pose after rendering the warmup.
	if previous_camera != null and is_instance_valid(previous_camera):
		previous_camera.current = true
	else:
		explorer.camera.current = true
	await get_tree().process_frame


func _warmup_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	if is_instance_valid(opening):
		if is_instance_valid(opening.spark_sapling):
			points.append(opening.spark_sapling.global_position)
		if is_instance_valid(opening.marker):
			points.append(opening.marker.global_position)
		for tangle: Node3D in opening.tangles:
			points.append(tangle.global_position)
		for beam: Node3D in opening.beams.values():
			points.append(beam.global_position)
	if is_instance_valid(honey_nest):
		points.append(honey_nest.global_position)
	if is_instance_valid(station):
		points.append(station.global_position)
	if is_instance_valid(grove_trail):
		for trail_piece: Node in grove_trail.get_children():
			var trail_node := trail_piece as Node3D
			if trail_node != null:
				points.append(trail_node.global_position)
	if is_instance_valid(island):
		if is_instance_valid(island.landmark):
			points.append(island.landmark.global_position)
		for lesson: LessonStation in island.lessons:
			points.append(lesson.global_position)
		for portal: Node3D in island.portals:
			points.append(portal.global_position)
		if is_instance_valid(island.honey):
			points.append(island.honey.global_position)
	# 11.21's payoff probe measured four new meshes and three new materials on
	# the lit frame, including `StarlightLanternPlinth` and its ring. These are
	# the exact payoff objects: the Words plinth, the sky ring and the two
	# sleeping return lanterns. They must be in a covered camera before the lit
	# frame, not first drawn when the child sees the reveal.
	if is_instance_valid(star_lantern):
		points.append(star_lantern.destination_ground())
		points.append(star_lantern.destination_world_position())
		for next_lantern: Vector3 in star_lantern.next_want_points():
			points.append(next_lantern)
	if is_instance_valid(gate_bloom):
		points.append(gate_bloom.global_position)
	if is_instance_valid(sun_clock):
		points.append(sun_clock.global_position)
	if is_instance_valid(mossy_creature):
		points.append(mossy_creature.global_position)
	return points


func _play_cold_open_headless() -> void:
	if not is_instance_valid(cold_open) or cold_open.fired or not cold_open.has_content():
		return
	if progress.opening_ready():
		return
	cold_open.start()
	cold_open.complete()


func _begin_play() -> void:
	# Warm the props that are still hidden behind the opening (the arch, stones,
	# lessons and return reasons) after the cold open and before control. A real
	# first visit otherwise compiles those first view pipelines mid-walk, which
	# is the 130-150 ms hitch the packaged route caught. The black veil covers
	# the one-frame sweep, and the cold-open timeline has already finished.
	# A second start request while the covered warmup is still running must not
	# activate the explorer or mark the game entered; the first request owns the
	# handoff and will finish it.
	if warmup_running:
		return
	if not entered and not warmup_done and DisplayServer.get_name() != "headless" and "--qa-no-warmup" not in OS.get_cmdline_args():
		warmup_running = true
		# Hidden work still costs the child time. Print it so a future pass cannot
		# quietly move a stall behind the veil and call it fixed.
		var warm_started := Time.get_ticks_msec()
		await _warm_hidden_views()
		warmup_ms = Time.get_ticks_msec() - warm_started
		print("PERF warmup total=%d" % warmup_ms)
		warmup_done = true
		warmup_running = false
	if "--qa-hide-hud" in OS.get_cmdline_args():
		hud.visible = false
	explorer.set_active(true)
	# 264: the walk first draws props it has not drawn yet (the fun pass, the
	# curios, the return props) and pays a first-use cost for each one on the frame
	# that draws it. This node pays that cost earlier, in batches on frames of
	# their own, out of the child's view. See `first_draw_warm.gd`.
	# 264 measured that warm and it made the stall worse, so it stays a probe
	# that only runs when asked for by name. `docs/qa/264-station-warm.md`.
	if OS.get_environment("STARLIGHT_QA_FIRST_DRAW_WARM") == "1" and is_instance_valid(explorer) and is_instance_valid(explorer.camera):
		var first_draw: Node = FIRST_DRAW_WARM.new()
		first_draw.name = "FirstDrawWarm"
		add_child(first_draw)
		first_draw.call("begin", explorer.camera)
	_qa_shot("control.png")
	if play_started_ms > 0:
		time_to_control_ms = Time.get_ticks_msec() - play_started_ms
	print("PERF control total=%d veil=%d started=%d" % [time_to_control_ms, warmup_ms, play_started_ms])
	if not qa_cache_mode.is_empty():
		qa_cache["left"] = QaDrawGroups.cache_state()
		print("QA_CACHE_LEFT godot_files=%d amd_files=%d" % [int(qa_cache.left.godot.files), int(qa_cache.left.amd.files)])
	if qa_variants and is_instance_valid(explorer):
		var report := QaDrawGroups.variant_report(self, explorer.camera)
		print("QA_VARIANTS keys=%d meshes=%d" % [int(report.keys), int(report.meshes)])
		for row: Array in report.ranked.slice(0, 12):
			print("QA_VARIANT n=%d %s" % [int(row[0]), str(row[1])])
	hud.hide_menu()
	voice.stream_paused = false
	if entered:
		return
	entered = true
	_migrate_opening_ask()
	if is_instance_valid(island.honey):
		island.honey.cheer(0.6)
	if island.id != "meadow":
		# 526: in the Glade during the opening arc the arrival line is the entry
		# narration; an automatic guide line here would park over it (434 rule)
		# and replace the very line the child should hear. R still speaks it.
		if not _story_intro() and not (island.id == "words" and _opening_arc()):
			_guide()
	elif not progress.opening_ready():
		opening_step = -1
		hud.practice_step = -1
		honey_intro = 2.8
		if is_instance_valid(opening):
			navigation = opening.current_position()
			guide_time = 7.0
			progress.story["opening-lantern-ask"] = true
			progress.write()
			_frame_opening_destination()
			first_guide_hint_pending = not bool(progress.story.get("first-guide-intro", false))
			_refresh_first_guide()
			# Moss finishes the job in the child's ear while the child already
			# has the controls: three short lines, no box to dismiss.
			if not progress.story.get("story-open-told", false):
				progress.story["story-open-told"] = true
				progress.write()
				_record(["story-open-three", "The way north is shut. The first lantern is past the market."])
				line_queue.append(["story-open-four", "Light it and the path opens. That is all."])
				line_queue.append(["story-open-five", "Take what the light leaves. You will need it."])
				line_queue.append(opening.intro_line())
			else:
				_record(opening.intro_line())
	elif _opening_arc():
		# Honey's lantern ask is the only opening line. The old onboarding
		# caption was a worksheet instruction and must not return after the
		# first sunbeam.
		pass
	elif progress.solved.is_empty():
		opening_step = 0
		opening_origin = explorer.position
		opening_yaw = explorer.rotation.y
		_record(catalog.hub.onboarding[0])
		hud.practice_step = 0
	else:
		_guide()


func _pause() -> void:
	# The explorer consumes the pause action before _unhandled_input sees it, so
	# an open book or codex has to be dismissed here. Without this, Escape on
	# the credits opened the pause menu behind the book and the child was stuck
	# with a book that would not close.
	if hud.celebration_book_open():
		hud.close_celebration_book()
		return
	if hud.ending_card_open():
		hud.close_ending_card()
		return
	if hud.codex_open():
		hud.toggle_codex()
		return
	explorer.set_active(false)
	voice.stream_paused = true
	hud.show_menu(true)


func _replay() -> void:
	# 523: R beside a sleeping Letterling serves the rescue. It pulses that
	# spot's cue and gives a plain hint naming the letter and the action, and
	# it never replays a nearby lesson while a Letterling is in reach.
	if island.id == "grove" and is_instance_valid(island.grove_story) and island.grove_story.listen(explorer.position):
		return
	var target := explorer.current_target
	if is_instance_valid(target):
		for lesson in island.lessons:
			if lesson.is_ancestor_of(target):
				lesson.replay()
				return
		if island.id == "meadow" and station.is_ancestor_of(target):
			station.replay()
			return
		if island.id == "meadow" and sun_clock.is_ancestor_of(target):
			sun_clock.replay_hint()
			return
		if is_instance_valid(sky_writer) and sky_writer.is_ancestor_of(target):
			sky_writer.replay()
			return
	# Close, deliberate visits to bonus activities still have a replay
	# shortcut. From the path, Listen points to the adventure.
	if island.id == "meadow" and explorer.position.distance_to(sun_clock.position) < 3.0:
		sun_clock.replay_hint()
		return
	if is_instance_valid(sky_writer) and explorer.position.distance_to(sky_writer.position) < 3.0:
		sky_writer.replay()
		return
	var close_lesson := island.nearest_lesson(explorer.position)
	if is_instance_valid(close_lesson) and close_lesson.position.distance_to(explorer.position) < 3.5:
		close_lesson.replay()
		return
	_guide(true, true)


func _speak(clip: AudioStream, caption: String, force := false) -> void:
	# 261: a wall-clock mark on the narrator's own path, so a stall frame at a
	# line can be attributed from inside the call instead of guessed at.
	var mark_started := Time.get_ticks_usec()
	# 671: backstop for direct callers (station lines, Mossy's fact, berry, and
	# chirps). While an ending owns the channel nothing else writes it; only the
	# ending's own script line passes, through `_ending_writing`.
	if not ending_owner.is_empty() and not _ending_writing:
		_note_speech_drop(clip.resource_path.get_file().get_basename() if clip != null else "chirp", "ending_owns_channel")
		return
	# 404/406: a non-story line never cuts a playing story line anywhere in
	# play. Most callers pass through _record, which drops it before _speak;
	# this guards the direct _speak callers (station lesson lines and Mossy's
	# fact) and returns before the pending clear below, so a parked story line
	# stays. The pre-Play and direct-_begin_play harness carve-out stays through
	# _opening_speech_protected(). A later non-story line also never cuts a
	# playing clip while a story line is parked behind it (406 Leafwhisk, 408
	# any clip), and never clears that parked story line.
	if not force and clip != null and voice.playing:
		var incoming := clip.resource_path.get_file().get_basename()
		if not _is_story_clip(incoming) and not _is_owed_prompt_clip(incoming) and _prompt_on_channel():
			_note_speech_drop(incoming, "owed_prompt")
			return
		if not _is_story_clip(incoming):
			# 637: an owed action prompt is never dropped for a parked story line;
			# it takes the channel and the story plays after it (queued_recording
			# is kept below for it).
			if not _is_owed_prompt_clip(incoming) and _parked_story_waits():
				_note_speech_drop(incoming, _parked_story_waits_reason())
				return
			if (_opening_speech_protected() or not _opening_arc()) \
					and _is_story_clip(_voice_stream_id()):
				_note_speech_drop(incoming, "non_story_cuts_story")
				return
	# A find cuts in, but it must not swallow a story line that was holding for
	# its turn: a forced line leaves `queued_recording` for its finish handler.
	# 637: an owed action prompt leaves it too, so the parked story is not lost.
	var incoming_clip_id := clip.resource_path.get_file().get_basename() if clip != null else ""
	if not force and not _is_owed_prompt_clip(incoming_clip_id):
		queued_recording = []
	if clip == null:
		# Commentary must never cut a spoken objective: if the narrator is
		# talking, the caption waits its turn in the same queue as story lines.
		# A find is not commentary. It is the whole reward of the object the child
		# just touched, so it takes the channel (force) instead of waiting in a
		# queue that travel or the next line can empty.
		if voice.playing and not force:
			line_queue.append(["", caption])
			return
		# Honey's commentary is a chirp with a caption and has no baked clip.
		# Without this branch every quip would dereference a null stream.
		# 571 (L3): a forced chirp that takes the channel keeps what it cut.
		caption_hold_pending = false
		caption_hold_owed = false
		_capture_cut("")
		if voice.playing:
			# stop() emits finished, which would immediately pop the queue over
			# this caption, so the handler is held off while it happens.
			suppress_finish = true
			voice.stop()
			suppress_finish = false
		var hold := maxf(2.2, 0.058 * float(caption.length()))
		_voice_caption = caption
		_chirp_until_msec = Time.get_ticks_msec() + int(round(hold * 1000.0))
		_chirp_seq += 1
		var chirp_seq := _chirp_seq
		NarrationLog.add("playing", "chirp", island.id if is_instance_valid(island) else "boot", "captioned", caption.left(56))
		hud.say(caption, hold)
		QaFirstFive.mark("speak.chirp", mark_started)
		if not line_queue.is_empty() or not queued_recording.is_empty() or not cut_line.is_empty():
			get_tree().create_timer(hold).timeout.connect(_finish_chirp.bind(chirp_seq))
		return
	# 269: two measurement switches, both off in play, so the frame a line lands on
	# can be split into its parts. `NO_VOICE` keeps the caption and skips the voice
	# stream; `CAPTION_TEXT_ONLY` keeps the voice and lays out eight characters
	# instead of the whole line. Neither changes what a child hears or reads.
	var skip_voice := OS.get_environment("STARLIGHT_QA_NO_VOICE") == "1"
	var short_caption := OS.get_environment("STARLIGHT_QA_CAPTION_TEXT_ONLY") == "1"
	# 568 (O3) / 571 (L3): keep whatever is on the channel before this clip takes
	# it (a playing clip, a paused clip, or a Honey chirp caption), and remember
	# the caption of the clip now on the channel.
	_capture_cut(clip.resource_path.get_file().get_basename())
	_voice_caption = caption
	_chirp_until_msec = 0
	# 576 (B3): a voice clip on the channel is never ended by an older chirp's
	# hold timer.
	_chirp_seq += 1
	caption_hold_pending = false
	caption_hold_owed = false
	var cost_len_start := Time.get_ticks_usec()
	var clip_length := clip.get_length()
	var cost_voice_start := Time.get_ticks_usec()
	if not skip_voice:
		voice.stream = clip
		voice.play()
	var cost_hud_start := Time.get_ticks_usec()
	NarrationLog.add("playing", clip.resource_path.get_file(), island.id if is_instance_valid(island) else "boot", "voice", caption.left(56))
	hud.say(caption.left(8) if short_caption else caption, clip_length)
	var cost_done := Time.get_ticks_usec()
	if clip.resource_path.get_file().get_basename() == "opening-lantern-lit":
		print("SPEAK_COST len=%.2f voice=%.2f hud=%.2f ms" % [
			float(cost_voice_start - cost_len_start) / 1000.0,
			float(cost_hud_start - cost_voice_start) / 1000.0,
			float(cost_done - cost_hud_start) / 1000.0,
		])
	QaFirstFive.mark("speak.voice", mark_started)


func _record(line: Array) -> void:
	# 321: a line is parsed once into a typed SpeechPolicy.Line. Its policy is
	# the named case CUT, WAIT or FORCE on `parsed.policy`, never a slot this
	# code indexes. CUT speaks now and ends what is playing, because a
	# deliberate zap should answer at once; WAIT waits its turn, for a
	# conversation; FORCE takes the channel now, because the line is the reward
	# of the touch that asked for it. An array with fewer than two slots parses
	# to null, which is the old early return.
	var parse_started := Time.get_ticks_usec()
	var parsed := SpeechPolicy.parse(line)
	last_record_parse_ms = float(Time.get_ticks_usec() - parse_started) / 1000.0
	if parsed == null:
		return
	# 671: an ending owns the channel. Nothing reaches `_speak` or the shared
	# queues from outside the ending: a story or WAIT/FORCE line waits in the
	# ending's own ordered list, anything else is dropped by rule.
	if not ending_owner.is_empty() and not _ending_writing:
		_ending_queue_line(line)
		return
	# 637: the owed prompt rules (same as _queue_or_record): a prompt takes the
	# channel over a scenery line and waits only behind a story line; scenery is
	# dropped while a prompt is on the channel or owed.
	if _is_owed_prompt_clip(parsed.clip):
		if voice.playing and _is_story_clip(_voice_stream_id()) and parsed.policy != SpeechPolicy.Mode.FORCE:
			line_queue.append([parsed.clip, parsed.caption])
			return
	elif not _is_story_clip(parsed.clip) and parsed.policy == SpeechPolicy.Mode.CUT and _prompt_on_channel():
		_note_speech_drop(parsed.clip, "owed_prompt")
		return
	# WAIT is an explicit conversation line: it waits in line_queue (it never
	# cuts) and speaks after the story line ends (qa_voice_channel, 392).
	if parsed.policy == SpeechPolicy.Mode.WAIT and voice.playing:
		line_queue.append([parsed.clip, parsed.caption])
		return
	# 392: in the opening arc no cut-style non-story line cuts a story line that
	# is playing. Hints, quips, chatter, secrets, hour, lesson, quest, market,
	# workshop, garden, sun-clock lines and any new name are dropped rather than
	# queued into a backlog behind the story. Story lines are recognised by what
	# marks them as story, not by a list of cue names (see _is_story_clip).
	# 396: a later story line never cuts a story line that is playing either. It
	# parks in the one pending slot (queued_recording) and plays when the
	# playing story line ends; a newer pending story line replaces an older one
	# (388 rule, logged by _park_story_line).
	# 402: the story-vs-story park rule applies anywhere in play.
	# 404: Leafwhisk plays whole and then the story line.
	# 434: any story line that arrives while any clip plays parks behind it in
	# the one pending slot, so the playing clip plays whole and then the story
	# line. This replaces the Leafwhisk-only name check; the 406/408 drop guard
	# below still protects the parked story line.
	var story_playing := voice.playing and _is_story_clip(_voice_stream_id())
	if voice.playing and _is_story_clip(parsed.clip):
		_park_story_line(line, "story_waits")
		return
	# 406/408: while a clip plays with a story line parked behind it, a later
	# non-story line must not cut the clip or clear the parked story line. It is
	# dropped with its own reason; a newer story line still parks above (the
	# story-vs-story single-slot rule).
	if not _is_story_clip(parsed.clip) and not _is_owed_prompt_clip(parsed.clip) and _parked_story_waits():
		_note_speech_drop(parsed.clip, _parked_story_waits_reason())
		return
	# 404: a non-story line never cuts a playing story line anywhere in play and
	# never clears a parked story line (this returns before _speak). The 392 arc
	# gate stays, so a direct-_begin_play harness keeps its old policy. WAIT
	# lines still queue above.
	if story_playing and (_opening_speech_protected() or not _opening_arc()):
		_note_speech_drop(parsed.clip, "non_story_cuts_story")
		return
	NarrationLog.add("queued", parsed.clip, island.id if is_instance_valid(island) else "boot", "signal", parsed.caption.left(56))
	# Speaking now interrupts anything on the channel. The Falls argument uses
	# this to tell a cut final line from one the child actually heard.
	if is_instance_valid(island):
		island.note_line(parsed.clip)
	_speak(catalog.clip(parsed.clip) if not parsed.clip.is_empty() else null, parsed.caption, parsed.policy == SpeechPolicy.Mode.FORCE)


func _cancel_narration(reason: String) -> void:
	caption_hold_pending = false
	caption_hold_owed = false
	_chirp_until_msec = 0
	_chirp_seq += 1
	# 671: while an ending owns the channel its script and pending list are its
	# own. The only caller during ownership is the ending's own travel after the
	# pre-ending clip has ended, so nothing of the ending is cleared here.
	if not ending_owner.is_empty():
		NarrationLog.cancel_zone(island.id if is_instance_valid(island) else "boot", reason)
		return
	if voice.playing:
		voice.stop()
	queued_recording = []
	line_queue.clear()
	# 568 (O3) / 571 (L3): a cut line is not replayed across a cancel (travel, ending).
	cut_line = []
	cut_clip = ""
	cut_resume = -1.0
	NarrationLog.cancel_zone(island.id if is_instance_valid(island) else "boot", reason)


## 571 (L3): remember what is on the channel right now before `next_id` (a clip
## id, or "" for a chirp) takes it. Nothing is kept when the channel is quiet or
## already holds the same clip.
func _capture_cut(next_id: String) -> void:
	# 671: the 571 cut/replay rule is suspended while an ending owns the channel.
	# Nothing cut before or during the ending is kept or replayed.
	if not ending_owner.is_empty():
		cut_line = []
		cut_clip = ""
		cut_resume = -1.0
		return
	# 637: an owed prompt that takes the channel from a scenery line drops the
	# scenery instead of replaying it after the prompt (scenery can wait).
	if _is_owed_prompt_clip(next_id):
		if (voice.playing or voice.stream_paused) and not _is_story_clip(_voice_stream_id()):
			cut_line = []
			cut_clip = ""
			cut_resume = -1.0
			return
		if not (voice.playing or voice.stream_paused) and not _voice_caption.is_empty() and Time.get_ticks_msec() < _chirp_until_msec:
			cut_line = []
			cut_clip = ""
			cut_resume = -1.0
			return
	var by := next_id if not next_id.is_empty() else CUT_CHIRP
	# 576 (B3): a chirp that replaces a chirp keeps the voice clip the older
	# chirp had cut. The player lost that clip and the newer quip does not
	# replace it; the newest chirp's hold end replays the clip
	# (_finish_recording with ended_id == CUT_CHIRP == cut_clip).
	if by == CUT_CHIRP and cut_clip == CUT_CHIRP and not cut_line.is_empty():
		return
	cut_line = []
	cut_clip = ""
	cut_resume = -1.0
	# A paused clip reports `playing == false` (Godot 4 `stream_paused`), so the
	# paused state is checked too: a paused clip is kept with its position and
	# resumed from there later.
	if voice.playing or voice.stream_paused:
		var was_id := _voice_stream_id()
		if not was_id.is_empty() and was_id != next_id:
			cut_line = [was_id, _voice_caption]
			cut_clip = by
			if voice.stream_paused:
				cut_resume = voice.get_playback_position()
	elif not _voice_caption.is_empty() and Time.get_ticks_msec() < _chirp_until_msec:
		# A Honey chirp caption is on the channel with no clip.
		# 574 (A3): a chirp that replaces a chirp does not bring the older one
		# back afterwards: the newest quip is the one that stays, and a stale
		# line is not replayed over it. A voice line that cuts a chirp still
		# keeps it
		if by == CUT_CHIRP:
			return
		cut_line = ["", _voice_caption]
		cut_clip = by


## 576 (B3): a chirp's hold timer answers only its own chirp; a timer from a
## chirp that a newer line replaced is ignored.
func _finish_chirp(seq: int) -> void:
	if seq != _chirp_seq:
		return
	# 671: a chirp timer can never advance an ending or replay a clip. The gate
	# already invalidated any chirp timer that was armed before it.
	if not ending_owner.is_empty():
		return
	# 661: a chirp's caption is never held: its stream may still be an earlier
	# arrival clip, and quips/hints are not arrival lines.
	_finish_recording(true)


## 647: take the speech channel now for a reward line that must be heard on the
## frame its act lands (the star lantern's payoff). A line that is playing is
## stopped and dropped, not kept for replay: Honey's near line ("Carry the star
## wick to its heart") has done its job once the wick is home. Parked behind it,
## the payoff line started up to 4.7 s late and the next-want line fell outside
## the five-second hand-off (qa_opening_loop). The next want is still recorded
## right after with SpeechPolicy.waiting, so the chapter close plays whole
## before the next chapter opens.
func _cut_line_for(line: Array) -> void:
	# 671: while an ending owns the channel the line is dropped before the voice
	# is touched, so it cannot stop the ending's clip or strand its script.
	if not ending_owner.is_empty():
		_note_speech_drop(str(line[0]) if not line.is_empty() else "", "ending_owns_channel")
		return
	if voice.playing:
		suppress_finish = true
		voice.stop()
		suppress_finish = false
	cut_line = []
	cut_clip = ""
	cut_resume = -1.0
	_record(line)


func _finish_recording(skip_hold := false) -> void:
	if suppress_finish:
		return
	# The line that was on the channel has ended (a clip, or a chirp's hold).
	_chirp_until_msec = 0
	# 671: while an ending owns the channel this is the end of its current line,
	# never the shared drain. It never replays `cut_line` and never reads the
	# shared queues; it never early-returns before advancing the ending.
	if not ending_owner.is_empty():
		if ending_owner == "story":
			_ending_line_done = true
			ending_line_finished.emit()
		else:
			_ending_advance()
		return
	# 659: a clip whose caption has not had its own display time keeps the card:
	# what queued behind it waits for that time instead of replacing it. The
	# hold release passes `skip_hold` so the release call cannot re-arm itself.
	if not skip_hold and caption_hold_needed():
		return
	# 568 (O3) / 571 (L3): the line that took the channel ended; replay the line
	# it cut (or resume it from where it was paused), whole, before anything
	# parked behind it.
	var ended_id := CUT_CHIRP if cut_clip == CUT_CHIRP else _voice_stream_id()
	if not cut_line.is_empty() and ended_id == cut_clip:
		var again := cut_line
		var resume_at := cut_resume
		cut_line = []
		cut_clip = ""
		cut_resume = -1.0
		if resume_at >= 0.0:
			_resume_recording(again, resume_at)
		else:
			_record(again)
		return
	if not queued_recording.is_empty():
		var next := queued_recording
		queued_recording = []
		_record(next)
	elif not line_queue.is_empty():
		# 382: an opening line finishing must not pull a stale cold-open story
		# line onto the channel in the short gap before the next opening beat.
		if _opening_arc() and not progress.opening_ready() and _is_opening_voice_clip(_voice_stream_id()):
			return
		_record(line_queue.pop_front())


## 661: true when the line that just ended may keep the caption card for its
## display time: a zone arrival caption (an opening-* line, a zone lantern owner
## line, or the zone's story intro). The ending lines and the Storysong scene
## lines advance on their own timers and events; a parked line behind them can
## be cleared by the next line or a travel, so they are never held. With no
## voice stream (the 659 rule probe) the clip is unknown and the rule is allowed.
func _hold_clip_allowed() -> bool:
	var ended := _voice_stream_id()
	if ended.is_empty():
		return true
	return ended.begins_with("opening-") or _is_zone_lantern_clip(ended) or _is_zone_intro_clip(ended)


## 662: true when the clip that was on the channel has ended (voice idle, no
## chirp caption) but its caption card is still showing with display time left,
## and that caption may keep the card (an arrival caption, 661). Same threshold
## as caption_hold_needed(). Used by `_story_intro()` so the intro cannot jump
## the arrival caption when a slow travel frame ended its clip early.
func _arrival_caption_owed() -> bool:
	if voice.playing or voice.stream_paused:
		return false
	if Time.get_ticks_msec() < _chirp_until_msec:
		return false
	if story_ending_active or not is_instance_valid(hud) or not hud.captions_enabled or not hud.caption_card.visible:
		return false
	if hud.caption_time <= CAPTION_TAIL + CAPTION_HOLD_MARGIN:
		return false
	return _hold_clip_allowed()


## 659/661: true when the line that just ended still owns the caption card and
## the caption has not had its own display time yet: the card is visible and
## `caption_time` is still above its 0.35 s tail plus a small margin (a normal
## finish sits at ~0.35; a stalled finish sits near 5.5, whether the caption was
## never drawn or was drawn once before the clip ended). Returns true and arms
## the hold when a line is queued behind it; `_process` releases the hold once
## the caption reaches the tail, or after resume when a pause or modal cleared it.
## 661: the ending (story_ending_active) and every non-arrival line never hold.
func caption_hold_needed() -> bool:
	if not is_instance_valid(hud) or not hud.captions_enabled or not hud.caption_card.visible:
		return false
	if hud.caption_time <= CAPTION_TAIL + CAPTION_HOLD_MARGIN:
		return false
	if cut_line.is_empty() and (not (queued_recording is Array) or queued_recording.is_empty()) and line_queue.is_empty():
		return false
	if story_ending_active or not ending_owner.is_empty() or not _hold_clip_allowed():
		return false
	caption_hold_pending = true
	caption_hold_owed = false
	return true


## 659/661: one frame of the caption hold. While armed, release once the caption
## reaches its 0.35 s tail (or the card is gone / captions are off / the line is
## not one the hold may keep, or the ending started), calling
## `_finish_recording(true)` so the release cannot re-arm in the same call. While
## the explorer is inactive or a menu/Codex is open, clear the hold and mark it
## owed; on resume it re-arms once the card is back and the caption still has
## more than its tail to show, else it releases after resume.
func _caption_hold_process() -> void:
	var blocked: bool = not is_instance_valid(explorer) or not explorer.active \
		or (is_instance_valid(hud) and hud.modal_open())
	if caption_hold_pending:
		if blocked:
			caption_hold_pending = false
			caption_hold_owed = true
		elif story_ending_active or not ending_owner.is_empty() or not is_instance_valid(hud) or not hud.captions_enabled \
				or not hud.caption_card.visible or hud.caption_time <= CAPTION_TAIL or not _hold_clip_allowed():
			caption_hold_pending = false
			_finish_recording(true)
		return
	if blocked:
		return
	if not is_instance_valid(hud) or not hud.captions_enabled:
		caption_hold_owed = false
		_finish_recording(true)
		return
	if not hud.caption_card.visible:
		# The HUD shows the card again on its first resumed frame; wait for it.
		return
	if hud.caption_time > CAPTION_TAIL + CAPTION_HOLD_MARGIN and caption_hold_needed():
		return
	# Nothing is waiting behind the caption any more, or this line may not be
	# held (661): release after resume.
	caption_hold_owed = false
	_finish_recording(true)


## 571 (L3): a clip that was paused when another line took the channel is
## resumed where it stopped (not restarted), with its caption back.
func _resume_recording(line: Array, at: float) -> void:
	var clip_id := str(line[0])
	var clip: AudioStream = catalog.clip(clip_id) if not clip_id.is_empty() else null
	if clip == null:
		_record(line)
		return
	var cap := str(line[1])
	var pos := clampf(at, 0.0, maxf(0.0, clip.get_length() - 0.05))
	_voice_caption = cap
	voice.stream = clip
	voice.play(pos)
	NarrationLog.add("playing", clip.resource_path.get_file(), island.id if is_instance_valid(island) else "boot", "resumed", cap.left(56))
	hud.say(cap, maxf(0.4, clip.get_length() - pos))


func _complete() -> void:
	progress.record_learning("patterns", station.misses)
	progress.solved["meadow-shape"] = true
	progress.write()
	_refresh_status()
	_celebrate(station)
	_first_done()
	if progress.solved.has("meadow-color"):
		_set_pending_line(catalog.lines.arches)


## 382: the clip id on the one voice channel, read even after it stops so the
## finish handler can tell which line just ended. Empty when there is no clip.
func _voice_stream_id() -> String:
	if voice == null or voice.stream == null:
		return ""
	return voice.stream.resource_path.get_file().get_basename()


## 382: true while the clip is a zone lantern owner line (Meadow, Grove,
## Falls, Peaks, Words, Cove or Hollow).
func _is_zone_lantern_clip(clip_id: String) -> bool:
	if clip_id.is_empty():
		return false
	for zone in IslandRuntime.ZONE_LANTERNS:
		var light: Array = IslandRuntime.ZONE_LANTERNS[zone].get("light", [])
		if light.size() > 0 and str(light[0]) == clip_id:
			return true
	return false


## 382: the lines the opening arc owns: earned reward lines, the Leafwhisk
## hint, and the zone lantern owner line.
func _is_opening_voice_clip(clip_id: String) -> bool:
	if clip_id.is_empty():
		return false
	return clip_id.begins_with("opening-") or clip_id == str(catalog.lines.whisk[0]) or _is_zone_lantern_clip(clip_id)


## 382: opening lines that the next opening cue must let finish instead of
## cutting: the zone lantern owner line (a), the Leafwhisk hint (c) and the
## third-sunbeam line (b).
func _is_protected_opening_clip(clip_id: String) -> bool:
	if clip_id.is_empty():
		return false
	if _is_zone_lantern_clip(clip_id) or clip_id == str(catalog.lines.whisk[0]):
		return true
	return clip_id.begins_with("opening-three")


## 404: the non-story Leafwhisk hint clip (call-site-648cb2db). It plays in the
## opening arc (rescue hint) and outside it (the Q tool switch). 434 parks any
## story line behind any playing clip; this helper still names the Leafwhisk
## clip for the legacy `leafwhisk_story_waits` drop reason.
func _is_leafwhisk_clip(clip_id: String) -> bool:
	if clip_id.is_empty():
		return false
	return clip_id == str(catalog.lines.whisk[0])


## 408: true while any non-story clip plays and a story line is parked behind
## it in the one pending slot. A later non-story line must not cut that playing
## clip or clear the parked story line; it is dropped instead. A playing story
## line is excluded because the 404/396 rule already covers it.
func _parked_story_waits() -> bool:
	if not voice.playing or _is_story_clip(_voice_stream_id()):
		return false
	if not (queued_recording is Array) or queued_recording.is_empty():
		return false
	return _is_story_clip(str(queued_recording[0]))


## 408: the drop reason for a non-story line that meets a clip with a parked
## story line. The Leafwhisk clip keeps its 406 reason; every other clip uses
## the general one.
func _parked_story_waits_reason() -> String:
	return "leafwhisk_story_waits" if _is_leafwhisk_clip(_voice_stream_id()) else "parked_story_waits"


## 382: park one opening line to play as soon as the speaking line finishes.
## One slot only, because queued_recording already drains before line_queue; a
## second line falls back to speaking now rather than being lost.
func _defer_opening_line(line: Array) -> bool:
	if not ending_owner.is_empty():
		_ending_queue_line(line)
		return true
	if not queued_recording.is_empty():
		return false
	queued_recording = line
	return true


## 392: true when the opening arc is live in a real player session. `_enter`
## (the title Play/Enter step) sets `play_started_ms`; a headless harness that
## calls `_begin_play()` directly has no Play start, so the widened 392 drop
## rule stays off there. narration_lifecycle_smoke is such a harness: it records
## a bare praise line over the opening story line and expects it to play. Real
## play, the flow probes and the smokes started through `_enter` all arm it.
func _opening_speech_protected() -> bool:
	return _opening_arc() and play_started_ms > 0


## 637: the chapter 2 action prompts (the ask and the hold hint). They are the
## lines that tell the child what to do at the little lantern, so an owed prompt
## outranks scenery: scenery lines are dropped while one plays or waits, and a
## prompt cuts a scenery line instead of queueing behind it.
const OWED_PROMPT_CLIPS := ["meadow-return-ask", "meadow-return-hint"]

func _is_owed_prompt_clip(clip_id: String) -> bool:
	return not clip_id.is_empty() and clip_id in OWED_PROMPT_CLIPS


## True while an owed prompt is playing, is waiting in the queue, or was cut and
## is owed a replay.
func _prompt_on_channel() -> bool:
	if voice.playing and _is_owed_prompt_clip(_voice_stream_id()):
		return true
	if not cut_line.is_empty() and _is_owed_prompt_clip(str(cut_line[0])):
		return true
	if queued_recording is Array and not queued_recording.is_empty() and _is_owed_prompt_clip(str(queued_recording[0])):
		return true
	for queued in line_queue:
		if queued is Array and not queued.is_empty() and _is_owed_prompt_clip(str(queued[0])):
			return true
	return false


## 392: hints and directions inside opening-* are not story lines. The Grove
## storybook look-ahead hint (opening-lantern-grove) is dropped at arrival so
## the guardian's story line (story-grove-arrive) is heard whole; the Words
## look-ahead hints (opening-lantern-near, opening-lantern-dark) and the wick
## near hint are dropped the same way. The Words guide (opening-lantern-words)
## has no such story line and stays a story.
func _is_opening_hint_clip(clip_id: String) -> bool:
	return clip_id == "opening-spark-hint" \
		or clip_id == "opening-lantern-wick-near" \
		or clip_id == "opening-lantern-grove" \
		or clip_id == "opening-lantern-near" \
		or clip_id == "opening-lantern-dark"


## 392: a story line is a line the opening arc hears whole. It is recognised by
## what marks it as story, not by a list of cue names:
##   - the zone lantern owner lines (light and leave, ZONE_LANTERNS);
##   - chapter story lines (story-*);
##   - opening arc story lines (opening-*) except the opening hints above.
## Every other clip id is non-story, so a new hint, quip, chatter, secret,
## hour, lesson, quest, market, workshop, garden or sun-clock line can never
## slip past the rule and cut a story line.
func _is_story_clip(clip_id: String) -> bool:
	if clip_id.is_empty():
		return false
	if _is_zone_lantern_clip(clip_id) or _is_zone_leave_clip(clip_id):
		return true
	if clip_id.begins_with("story-"):
		return true
	if clip_id.begins_with("opening-"):
		return not _is_opening_hint_clip(clip_id)
	return false


## 392: the zone lantern leaving line for any zone (moss-leave-meadow, ...).
func _is_zone_leave_clip(clip_id: String) -> bool:
	if clip_id.is_empty():
		return false
	for zone in IslandRuntime.ZONE_LANTERNS:
		var leave: Array = IslandRuntime.ZONE_LANTERNS[zone].get("leave", [])
		if leave.size() > 0 and str(leave[0]) == clip_id:
			return true
	return false


## 388: the zone's own story intro line (story-grove-arrive and its kin), the
## narrated line that is the chapter's story and outranks hints and quips.
func _is_zone_intro_clip(clip_id: String) -> bool:
	if clip_id.is_empty() or not is_instance_valid(island):
		return false
	var story: Dictionary = island.definition.get("story", {}) if island.definition is Dictionary else {}
	var intro: Array = story.get("intro", [])
	return intro.size() > 0 and str(intro[0]) == clip_id


## 388: one pending line only. A newer story beat replaces an older pending line
## whose moment has passed; the older line is dropped, not played late.
## 637: cost marks for the payoff frame's `line` stretch (read by
## starlight_lantern.gd's PERF line; diagnostics only, no behaviour change).
var last_record_parse_ms := 0.0
var last_park_total_ms := 0.0


func _park_story_line(line: Array, why: String) -> void:
	if not ending_owner.is_empty():
		_ending_queue_line(line)
		return
	var park_started := Time.get_ticks_usec()
	if not queued_recording.is_empty() and queued_recording is Array and queued_recording.size() > 0:
		_note_speech_drop(str(queued_recording[0]), why)
	queued_recording = line
	# 637: the payoff frame parks `opening-lantern-lit` here, and the console
	# print was 0.84 ms of that frame's script (the largest single piece of the
	# `line` stretch). Keep the same log line, written on the next idle instead.
	_print_park_line.call_deferred(str(line[0]), _voice_stream_id())
	last_park_total_ms = float(Time.get_ticks_usec() - park_started) / 1000.0


func _print_park_line(clip_id: String, playing: String) -> void:
	print("SPEECH388 park clip=%s playing=%s" % [clip_id, playing])


## 388/392: one line in the log for every dropped line or superseded pending
## line, so a probe and a later reader can see why it was not heard.
func _note_speech_drop(clip_id: String, why: String) -> void:
	print("SPEECH388 drop clip=%s playing=%s why=%s" % [clip_id, _voice_stream_id(), why])


func _on_island_narrated(line: Array) -> void:
	if not ending_owner.is_empty():
		_ending_queue_line(line)
		return
	# 382: inside the opening arc the zone lantern line waits its turn instead of
	# cutting an opening line that is speaking. Honey's quip lines stay off the
	# speech channel so they cannot start and be cut by the next reward line
	# (her quip signal and face still work; the channel just does not take it).
	# 552 (D8): the Grove Letterling Listen lines (R) carry no baked clip, so
	# their clip id is empty. They are answers the child asked for, not Honey's
	# quips, so they caption in the opening arc like any other line; the 382
	# empty-clip drop stays for every other zone.
	var parsed := SpeechPolicy.parse(line)
	var grove_listen := parsed != null and parsed.clip.is_empty() and is_instance_valid(island) and island.id == "grove"
	if parsed != null and _opening_arc() and (parsed.clip.begins_with("honey-") or (parsed.clip.is_empty() and not grove_listen)):
		return
	if parsed != null and _opening_arc() and _is_zone_lantern_clip(parsed.clip) and voice.playing:
		if _defer_opening_line(line):
			return
		# 392: the one pending slot is full. A zone lantern owner line is a
		# story line itself, but it must not cut another story line that is
		# playing; with no room to wait, it is dropped like the other lines
		# that meet one.
		if _opening_speech_protected() and _is_story_clip(_voice_stream_id()):
			_note_speech_drop(parsed.clip, "owner_slot_full_story")
			return
	# 388: the zone's own story intro line waits in the one pending slot behind a
	# story line that is playing instead of cutting it. A newer story beat
	# replaces an older pending line whose moment has passed. Other narrated
	# lines keep their policy; a non-story narrated line that meets a story line
	# is dropped by _record above.
	if parsed != null and _opening_arc() and voice.playing and _is_zone_intro_clip(parsed.clip) and _is_story_clip(_voice_stream_id()):
		_park_story_line(line, "story_waits")
		return
	_record(line)


func _on_rescue_hint() -> void:
	# 382: the Leafwhisk hint waits behind an opening line instead of cutting the
	# First Spark line after 3.5 s.
	var line: Array = catalog.lines.whisk
	if _opening_arc() and voice.playing and _is_opening_voice_clip(_voice_stream_id()):
		if _defer_opening_line(line):
			return
	_record(line)


## 392: the sapling spark hint is earned once while the cold-open story queue is
## speaking. opening_smoke requires it to stay queued in line_queue (queued or
## spoken, not dropped), so it is the one non-story line held instead of
## dropped when it meets a playing story line. It never cuts the story.
func _on_spark_hint() -> void:
	var line: Array = catalog.zones["meadow"].opening.spark.get("hint", [])
	if line.is_empty():
		return
	if _opening_speech_protected() and voice.playing and _is_story_clip(_voice_stream_id()):
		_queue_line(line)
		return
	_queue_or_record(line)


func _opening_found(_id: String, line: Array) -> void:
	var perf := Time.get_ticks_usec()
	_update_tree()
	var perf_tree := Time.get_ticks_usec()
	if is_instance_valid(opening):
		navigation = opening.current_position()
		guide_time = 7.0
	var perf_nav := Time.get_ticks_usec()
	# 380: a freed spark or woken sunbeam is the reward of the touch that
	# asked for it; its line answers at once rather than arriving 20 s late
	# behind the opening story queue (or being dropped when the gate opens).
	var reward := SpeechPolicy.forced(line)
	if not (_opening_arc() and voice.playing and _is_protected_opening_clip(_voice_stream_id()) and _defer_opening_line(reward)):
		_record(reward)
	var perf_line := Time.get_ticks_usec()
	_refresh_status()
	var perf_done := Time.get_ticks_usec()
	print("PERF opening_found total=%.1f tree=%.1f nav=%.1f line=%.1f status=%.1f" % [
		float(perf_done - perf) / 1000.0, float(perf_tree - perf) / 1000.0, float(perf_nav - perf_tree) / 1000.0,
		float(perf_line - perf_nav) / 1000.0, float(perf_done - perf_line) / 1000.0,
	])


func _opening_complete() -> void:
	# One honest cost line for the frame the opening resolves on. 11.22 spent two
	# passes guessing which step owned this stall; the breakdown is cheaper than
	# another wrong attribution.
	var perf := Time.get_ticks_usec()
	# 495: three sunbeams done. The guide card switches to the open-lands line
	# and points at the first land arch (Letterleaf Grove); the arches open
	# exactly as before through refresh_portals() below.
	first_guide_lands_time = 30.0
	first_guide_lands_hint_pending = true
	hud.clear_hint()
	_update_tree()
	var perf_tree := Time.get_ticks_usec()
	if is_instance_valid(grove_trail):
		grove_trail.visible = true
	_refresh_status()
	_celebrate(sockets)
	var perf_cheer := Time.get_ticks_usec()
	if is_instance_valid(opening):
		# The route can run faster than the speech queue: a queued “one/two
		# sunbeams” line must not answer the open gate. Keep only the spark
		# payoff; the spark hint is stale once the gate is open, and non-opening
		# lines such as a friend's quip are not ours to drop.
		_drop_stale_opening_lines()
		var guide: Array = opening.guide_line()
		if _opening_arc() and voice.playing and _is_protected_opening_clip(_voice_stream_id()):
			if not _defer_opening_line(guide):
				line_queue.push_front(guide)
		else:
			_record(guide)
	var perf_line := Time.get_ticks_usec()
	_set_opening_visibility()
	if is_instance_valid(island):
		island.refresh_portals()
		if is_instance_valid(island.honey):
			island.honey.cheer(1.8)
	var perf_portals := Time.get_ticks_usec()
	if not is_instance_valid(gate_bloom):
		_build_gate_bloom()
	gate_bloom.visible = true
	gate_bloom.global_position = Vector3(MeadowWorld.STAR_TREE_X, 5.5, MeadowWorld.STAR_TREE_Z - 1.4)
	gate_bloom.restart()
	gate_bloom.emitting = true
	var perf_done := Time.get_ticks_usec()
	print("PERF opening_complete total=%.1f tree=%.1f cheer=%.1f line=%.1f visibility=%.1f bloom=%.1f" % [
		float(perf_done - perf) / 1000.0, float(perf_tree - perf) / 1000.0, float(perf_cheer - perf_tree) / 1000.0,
		float(perf_line - perf_cheer) / 1000.0, float(perf_portals - perf_line) / 1000.0, float(perf_done - perf_portals) / 1000.0,
	])


func _opening_starling() -> void:
	if is_instance_valid(island) and is_instance_valid(island.honey):
		island.honey.cheer(1.8)
	_record(catalog.zones["meadow"].opening.starling.found)


func _quest_completed(quest: IslandQuest) -> void:
	if not progress.quests.has(quest.quest_id):
		progress.quests[quest.quest_id] = true
		progress.write()
	if is_instance_valid(quest.target_node):
		_celebrate(quest.target_node, quest.kind != "pattern")
	else:
		_celebrate(quest)
	_refresh_status()


## 636: true when the child is at the sleepy vines (within 6.2 m of a tangle).
func _at_vines(opening_node: Node3D) -> bool:
	if not is_instance_valid(explorer) or not is_instance_valid(opening_node):
		return false
	for tangle: Node3D in opening_node.tangles:
		if is_instance_valid(tangle) and tangle.global_position.distance_to(explorer.global_position) <= 6.2:
			return true
	return false


## 636: one clear "you did it" on the first sign completed in this save. It
## plays the 634 milestone clip and shows the HUD banner once, then never again.
func _first_done() -> void:
	if bool(progress.story.get("first-sign-done", false)):
		return
	progress.story["first-sign-done"] = true
	progress.write()
	if is_instance_valid(sound):
		sound.effect("milestone")
	if is_instance_valid(hud):
		hud.first_done("You did it!", "First sign solved")


func _complete_lesson(lesson: LessonStation) -> void:
	progress.record_learning(lesson.definition.get("study", ""), lesson.total_misses)
	progress.solved[lesson.definition.id] = true
	progress.write()
	_celebrate(lesson)
	_first_done()
	if island.update_berry():
		_set_pending_line(catalog.lines.collect)
	elif island.id == "meadow" and progress.solved.has("meadow-color") and station.solved:
		_set_pending_line(catalog.lines.arches)
	_refresh_status()


## A short puff at the feet gives a jump weight without a visible body. Calm
## mode skips it entirely; the landing dip and the sound still carry the beat.
func _landing_dust() -> void:
	if explorer.reduced_motion or not explorer.is_on_floor():
		return
	var puff := CPUParticles3D.new()
	puff.name = "LandingDust"
	puff.amount = 9
	puff.lifetime = 0.5
	puff.one_shot = true
	puff.explosiveness = 0.9
	puff.local_coords = false
	puff.direction = Vector3.UP
	puff.spread = 72.0
	puff.initial_velocity_min = 0.35
	puff.initial_velocity_max = 1.05
	puff.gravity = Vector3(0, -2.4, 0)
	puff.scale_amount_min = 0.35
	puff.scale_amount_max = 0.75
	var mote := SphereMesh.new()
	mote.radius = 0.035
	mote.height = 0.07
	mote.radial_segments = 5
	mote.rings = 3
	mote.material = Scenery.material(Color("#d9c9a3"), 0.0)
	puff.mesh = mote
	add_child(puff)
	puff.global_position = explorer.global_position + Vector3.UP * 0.06
	puff.emitting = true
	puff.finished.connect(puff.queue_free)


func _celebrate(at: Node3D, play_win := true) -> void:
	cheer = 1.65
	if play_win:
		sound.effect("win")
	if is_instance_valid(island) and is_instance_valid(island.honey):
		island.honey.cheer(1.5)
	# One persistent CPU emitter replaces a fresh GPUParticles3D per solve.
	# The GPU particle pipeline compiled on the first celebration and landed as
	# a 130-150 ms stall exactly when the child solved something.
	if not is_instance_valid(celebration):
		_build_celebration()
	if not is_instance_valid(celebration):
		return
	celebration.global_position = at.global_position + Vector3.UP * 2.2
	celebration.visible = true
	celebration.restart()
	celebration.emitting = true


func warm_effects(at: Node3D) -> void:
	# Render the reusable celebration and the zap bolt without awarding a
	# celebration or making Honey cheer. First-view warmup must not change what
	# the child sees when control is handed over.
	if not is_instance_valid(at):
		return

	if not is_instance_valid(celebration):
		_build_celebration()
	if is_instance_valid(celebration):
		celebration.global_position = at.global_position + Vector3.UP * 2.2
		celebration.visible = true
		celebration.restart()
		celebration.emitting = true
	# Every one-shot effect the story beats use is reused rather than allocated
	# on the beat: the opening's sunbeam burst, the gate bloom and the lesson's
	# answer sparkle. Draw each once here, under the warmup veil, so its mesh,
	# material and first emission pipeline are already compiled.
	if is_instance_valid(opening):
		opening.warm_visuals(at.global_position + Vector3.UP * 1.4)
	if is_instance_valid(island):
		for lesson: LessonStation in island.lessons:
			lesson.warm_visuals(at.global_position + Vector3.UP * 0.9)
	if not is_instance_valid(gate_bloom):
		_build_gate_bloom()
	gate_bloom.global_position = at.global_position + Vector3.UP * 1.1
	gate_bloom.restart()
	gate_bloom.emitting = true
	for i in 2:
		if is_instance_valid(explorer):
			explorer._zap_flash()
		await get_tree().process_frame
	if is_instance_valid(gate_bloom):
		gate_bloom.emitting = false
		gate_bloom.visible = false
	if is_instance_valid(opening):
		opening.warm_stop()
	if is_instance_valid(island):
		for lesson: LessonStation in island.lessons:
			lesson.warm_stop()


func _build_gate_bloom() -> void:
	gate_bloom = CPUParticles3D.new()
	gate_bloom.name = "GateBloom"
	gate_bloom.amount = 42
	gate_bloom.lifetime = 2.6
	gate_bloom.one_shot = true
	gate_bloom.explosiveness = 0.72
	gate_bloom.local_coords = false
	gate_bloom.direction = Vector3.UP
	gate_bloom.spread = 80.0
	gate_bloom.initial_velocity_min = 1.4
	gate_bloom.initial_velocity_max = 3.8
	gate_bloom.gravity = Vector3(0, -1.2, 0)
	gate_bloom.scale_amount_min = 0.3
	gate_bloom.scale_amount_max = 0.8
	gate_bloom.color = Color("#ffd884")
	var spark := SphereMesh.new()
	spark.radius = 0.055
	spark.height = 0.11
	# 481: 40-triangle mote; the default sphere is 4,224 triangles per particle.
	spark.radial_segments = 5
	spark.rings = 3
	spark.material = Scenery.material(Color("#fff0b4"), 1.7)
	gate_bloom.mesh = spark
	add_child(gate_bloom)
	gate_bloom.visible = false
	gate_bloom.emitting = false


func _build_celebration() -> void:
	celebration = CPUParticles3D.new()
	celebration.name = "Celebration"
	celebration.amount = 28
	celebration.lifetime = 1.2
	celebration.one_shot = true
	celebration.explosiveness = 1.0
	celebration.local_coords = false
	celebration.direction = Vector3.UP
	celebration.spread = 52.0
	celebration.initial_velocity_min = 2.0
	celebration.initial_velocity_max = 4.3
	celebration.gravity = Vector3(0, -4, 0)
	celebration.scale_amount_min = 0.8
	celebration.scale_amount_max = 1.2
	var sparkle := PrismMesh.new()
	sparkle.size = Vector3(0.11, 0.18, 0.08)
	sparkle.material = Scenery.material(Color("#ffe18d"), 0.8)
	celebration.mesh = sparkle
	add_child(celebration)
	celebration.visible = false
	celebration.emitting = false

## 274: the only GDScript physics step in the world. Its cost is printed when a
## run asks for it, so a 240-286 ms physics phase can be attributed to this node
## or ruled out of it. Off in play: the flag is read once, at construction.
var qa_phys_watch := OS.get_environment("STARLIGHT_QA_PHYS_WATCH") == "1"
## The switch prints itself once, so a run can prove it arrived instead of
## assuming it: no `PHYS274 watch=on` in the log means the run is void.
var qa_phys_announced := false


func _physics_process(delta: float) -> void:
	var qa_phys_t0 := 0
	if qa_phys_watch:
		qa_phys_t0 = Time.get_ticks_usec()
	if not explorer.active:
		return
	if explorer.position.y < -18 or Vector2(explorer.position.x, explorer.position.z).length() > float(island.definition.radius) * 0.982:
		explorer.global_transform = spawn
		explorer.camera.rotation.x = -0.02
		explorer.velocity = Vector3.ZERO
	_reveal_holds()
	island.tick(delta, explorer)
	if island.id == "meadow" and is_instance_valid(opening):
		opening.tick(delta)
	sound.tick(delta, voice.playing and not voice.stream_paused, explorer.velocity.length() > 2 and explorer.is_on_floor(), explorer.velocity.length())
	_update_opening()
	_tick_plant_whisk(delta)
	if explorer.velocity.length() > 1.2 or voice.playing:
		idle_guide = 0
	else:
		idle_guide += delta
		var wait := 11.0 if progress.upgrades.has("bell") else 24.0
		if idle_guide >= wait:
			idle_guide = 0
			# 526: the idle timer still refreshes the guide marker, but it never
			# speaks the goal line again. A line is spoken on entry, when the step
			# changes, or when the child asks with R.
			if not _opening_arc() or island.id == "words":
				_guide(false)
	if travel_queued:
		return
	if is_instance_valid(sky_writer):
		sky_writer.tick(delta)
		if explorer.position.distance_to(sky_writer.position) < 7.5:
			sky_writer.approach()
	var nearby := island.nearest_lesson(explorer.position)
	var shopping := island.id == "meadow" and market.quote >= 0
	var regional_audio := is_instance_valid(island.regional_ending) and island.regional_ending.focuses_audio(explorer.position)
	var festival_audio := island.id == "hollow" and progress.ended and explorer.position.z > 4.0 and absf(explorer.position.x) < 10.0
	var duet_audio := is_instance_valid(island.oddities) and island.oddities.performing()
	if nearby and not shopping and not regional_audio and not festival_audio and not duet_audio and nearby.is_visible_in_tree():
		nearby.help_after = progress.help_after(nearby.definition.get("study", ""))
		nearby.approach()
	if island.id == "meadow":
		sun_clock.tick(delta)
		if explorer.position.distance_to(sun_clock.position) < 7.5 and sun_clock.is_visible_in_tree():
			sun_clock.approach()
		if progress.opening_ready() and explorer.position.distance_to(station.position) < 7.2:
			opening_step = -1
			hud.practice_step = -1
			station.approach()
		# 643: an old save (or an ending that was cut off) that already has every
		# zone lantern lit still gets the ending the next time the meadow is under
		# the child. The save flag stops a second start. This comes before the
		# star finale so the ending owns the tree while it runs: a save with the
		# five-Starberry key scene already armed must not start Honey's confession
		# on top of the ending's lines. After the ending (and the title) Play
		# resumes with the key scene still free to start as it always could.
		if not story_ending_active and not progress.story_ending_done() and _story_lanterns_all_lit():
			_begin_story_ending("meadow")
		# The tree's last scene belongs to Honey and the key, not to walking into
		# a trigger. The fallback keeps an old save (or a beat that failed to
		# build) from ever stranding a child at the finish.
		if island.id == "meadow" and not story_ending_active and FinaleRules.armed(progress.stars, catalog.star_order, progress.ended):
			if is_instance_valid(star_finale):
				star_finale.honey = island.honey if is_instance_valid(island) else null
				star_finale.player = explorer
				star_finale.approach(explorer.global_position, explorer.reduced_motion)
			elif explorer.position.distance_to(Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z)) < 8.0:
				_wake_star_tree()


	_qa_phys_report(qa_phys_t0)


## 277: two authored holds on the first-five route — the golden bud and, four
## seconds later, the practice ring. Each takes the hands, settles the camera on
## the beat and lets the heavy frame land inside the still picture. `explorer`
## owns the hold itself and ends it on time or on a new press.
var hold_bud_done := false
var hold_ring_done := false
var ring_probe_msec := 0
var ring_probe_spoken := false


func _reveal_holds() -> void:
	if not explorer.active or not is_instance_valid(island):
		return
	# 283: the bud hold is gone from the code, not parked behind a false branch. The
	# hold was withdrawn in 281 (the stall is clock-driven, so a distance gate opens
	# at the wrong moment on a slow walk); `begin_hold` and its signal are deleted
	# from `explorer.gd` with it. The ring hold went in 280.
	# 278: what is actually true while the child walks to the ring. 277 guessed at
	# distance and was wrong twice, so the probe prints the state instead.
	if OS.get_environment("STARLIGHT_QA_RING_PROBE") == "1" and Time.get_ticks_msec() - ring_probe_msec > 500:
		var nearest := INF
		var near_id := "-"
		var near_solved := false
		var solved_count := 0
		for lesson: LessonStation in island.lessons:
			if not is_instance_valid(lesson):
				continue
			if lesson.solved:
				solved_count += 1
			var d := explorer.global_position.distance_to(lesson.global_position)
			if d < nearest:
				nearest = d
				near_id = str(lesson.definition.id)
				near_solved = lesson.solved
		ring_probe_msec = Time.get_ticks_msec()
		if not ring_probe_spoken:
			ring_probe_spoken = true
			print("HOLD277 probe=on")
		print("HOLD277 probe dist=%.1f solved=%s id=%s lessons=%d solved_count=%d fired=%s" % [
			nearest if nearest != INF else -1.0, str(near_solved), near_id,
			island.lessons.size(), solved_count, str(hold_ring_done)])
	# 280: the ring hold is gone. It fired at 80 s for a stall at 40.34 s, it made
	# the run longer, and it cost the route a check twice. `hold_ring_done` stays only
	# because the probe prints it; nothing sets it and nothing opens a hold on it.
	# The ring's hitch is a written-down known limit: `docs/qa/280-hitches.md`.


func _qa_phys_report(qa_phys_t0: int) -> void:
	if not qa_phys_watch or qa_phys_t0 == 0:
		return
	if not qa_phys_announced:
		qa_phys_announced = true
		print("PHYS274 watch=on")
	var ms := float(Time.get_ticks_usec() - qa_phys_t0) / 1000.0
	if ms > 5.0:
		print("PHYS274 node=meadow ms=%.1f objects=%d pairs=%d zone=%s" % [
			ms,
			int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)),
			int(Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS)),
			island.id if is_instance_valid(island) else "-"])


func _process(delta: float) -> void:
	clock += delta
	handoff_quiet = maxf(0.0, handoff_quiet - delta)
	# 659: release a held queue once the caption has had its display time, never
	# while the explorer is inactive or a menu/Codex is open (the release would
	# pop the queued line under the menu, and `voice.play()` clears
	# `stream_paused`). Clear the hold there and re-arm it on resume.
	if caption_hold_pending or caption_hold_owed:
		_caption_hold_process()
	# The one trusted modal flag in the game: the celebration book, settings and
	# the parent gate all count, so Honey stays quiet while any of them is open.
	if is_instance_valid(island) and is_instance_valid(island.honey):
		# A beat owns the channel while it plays. Her ambient observations used to
		# be able to cut the Falls argument's last line, which then (correctly)
		# never counted as heard.
		var beat := is_instance_valid(island.oddities) and island.oddities.performing()
		island.honey.quip_enabled = not hud.modal_open() and not beat and handoff_quiet <= 0.0
	if progress.ended:
		_animate_ending(delta)
	if not explorer.active:
		sound.tick(delta, voice.playing and not voice.stream_paused, false)
	_market_arrival(delta)
	cheer = maxf(0.0, cheer - delta)
	puff_hop = maxf(0.0, puff_hop - delta * 1.5)
	if explorer.active:
		var offset := explorer.basis * Vector3(-1.55, 1.48 + sin(clock * 4) * 0.13, -3.55)
		var destination := explorer.position + offset
		if explorer.reduced_motion:
			destination = explorer.position + explorer.basis * Vector3(-1.18, 1.65, -2.9)
		guide_time = maxf(0.0, guide_time - delta)
		if is_instance_valid(island.honey):
			island.honey.target = explorer
			island.honey.guide_point = navigation if guide_time > 0.0 else Vector3.INF
			var demonstrating := island.id == "meadow" and is_instance_valid(opening) and not progress.opening_ready()
			island.honey.demonstrate_jump = demonstrating and progress.sunbeam_count() == 1
			if demonstrating:
				island.honey.guide_point = opening.current_position()
		if opening_step == 1 and not explorer.reduced_motion:
			destination += explorer.basis.x * sin(clock * 2.7) * 0.62
		elif opening_step == 2 and not explorer.reduced_motion:
			destination += explorer.basis.x * sin(clock * 2.4) * 0.95
		if honey_intro > 0.0 and not explorer.reduced_motion:
			destination = explorer.position + explorer.basis * Vector3(-1.05, 1.65 + sin(clock * 5.5) * 0.16, -2.55)
			destination += explorer.basis.x * sin(clock * 3.4) * 0.55
		elif guide_time > 0.0:
			var point := navigation - explorer.position
			var direction := Vector3(point.x, 0, point.z).normalized()
			destination = explorer.position + direction * 3.1 + Vector3.UP * 2.15
		pip.position = pip.position.lerp(destination + Vector3.UP * sin(cheer * 3.8) * 0.22, 1.0 - exp(-delta * 5.0))
	pip.look_at(explorer.camera.global_position + Vector3.UP * 0.04)
	left_wing.rotation.z = sin(clock * 24) * 0.62
	right_wing.rotation.z = -left_wing.rotation.z
	if is_instance_valid(mossy_creature):
		mossy_creature.look_at_node(explorer)
	honey_intro = maxf(0.0, honey_intro - delta)
	honey_sneeze = maxf(0.0, honey_sneeze - delta)
	if honey_intro > 0.0 and not explorer.reduced_motion:
		pip.scale = Vector3.ONE * (0.70 + sin(clock * 13.0) * 0.035)
	else:
		pip.scale = Vector3.ONE * 0.70
	_update_prompt()
	_tick_first_guide(delta)
	_update_star_reward()
	if is_instance_valid(star_finale):
		star_finale.tick(delta)
	_animate_restoration(delta)
	_mossy_tick(delta)
	_honey_nest_tick(delta)


func _animate_restoration(delta: float) -> void:
	if not is_instance_valid(restore_canopy) or not restore_canopy.visible:
		return
	if tree_unfold >= 1.0:
		return
	tree_unfold = minf(1.0, tree_unfold + delta * 0.7)
	var eased := ease(clampf(tree_unfold, 0.0, 1.0), 0.4)
	restore_canopy.scale = Vector3.ONE * maxf(0.01, eased)
	restore_canopy.rotation.y = (1.0 - eased) * 0.5


func _fly_star_home() -> void:
	if not is_instance_valid(star_reward) or star_flying:
		return
	star_flying = true
	if is_instance_valid(star_target):
		star_target.collision_layer = 0
		star_target.collision_mask = 0
	var flight := create_tween()
	flight.set_parallel(true)
	flight.tween_property(star_reward, "position", Vector3(MeadowWorld.STAR_TREE_X, 5.9, MeadowWorld.STAR_TREE_Z), 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flight.tween_property(star_reward, "scale", Vector3.ONE * 0.35, 1.15)
	flight.chain().tween_callback(func() -> void:
		if is_instance_valid(star_reward):
			star_reward.visible = false
		if is_instance_valid(tree_crown):
			_celebrate(tree_crown)
	)


func _add_storybook_scenery() -> void:
	var data: Dictionary = catalog.zones["meadow"]
	var blockers: Array[Vector4] = [
		Vector4(0, 0, 7, 0), Vector4(0, 9.5, 6, 0), Vector4(0, 20, 5, 0), Vector4(0, 30, 10, 0), Vector4(0, 25, 7, 0), Vector4(0, 0, 17, 0),
		Vector4(6.4, 21.5, 5, 0), Vector4(-10.5, 14, 4, 0),
	]
	for spec: Dictionary in data.stations + data.puzzles:
		if spec.has("at"):
			var x := float(spec.at[0])
			var z := float(spec.at[2])
			blockers.append(Vector4(x, z, 7.0, 0))
			blockers.append(Vector4(x, z + 5.2, 5.0, 0))
			blockers.append(Vector4(x, z - 5.2, 5.0, 0))
	for spec: Dictionary in data.portals:
		if spec.has("at"):
			blockers.append(Vector4(float(spec.at[0]), float(spec.at[2]), 3.2, 0))
	for i in range(1, 16):
		var t := i / 16.0
		blockers.append(Vector4(sin(t * PI * 2.0) * 1.7, lerpf(30.0, 7.0, t), 2.2, 0))
	var scenery := StorybookScenery.new()
	scenery.setup("meadow", data, $Meadow, blockers)
	add_child(scenery)
	meadow_extras.append(scenery)


func _build_trail() -> void:
	var path := Node3D.new()
	add_child(path)
	meadow_extras.append(path)
	var stone := Scenery.material(Color("#d7ad86"))
	var bronze := Scenery.material(Color("#ab6447"))
	var lamp := Scenery.material(Color("#ffdb9e"), 0.75)
	var start := AdventureContent.vec(catalog.zones["meadow"].spawn)
	var ray := PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.ZERO, 1)
	# Build the trail after the static terrain has registered in physics.
	await get_tree().physics_frame
	for i in range(1, 16):
		var t := i / 16.0
		var point := Vector3(sin(t * PI * 2.0) * 1.7, 0, lerpf(30.0, 7.0, t))
		ray.from = point + Vector3.UP * 3
		ray.to = point - Vector3.UP * 4
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty():
			continue
		point.y = hit.position.y
		var slab := Scenery.column(path, 0.38, 0.07, point + Vector3.UP * 0.018, stone, 7)
		slab.scale.z = 0.62
		slab.rotation.y = i * 0.8
		if i % 4 == 0:
			var side := -1.35 if i % 8 == 0 else 1.35
			var post := point + Vector3(side, 0, -side * 0.5)
			if Vector2(post.x - start.x, post.z - start.z).length() < 8.0:
				continue
			ray.from = post + Vector3.UP * 3
			ray.to = post - Vector3.UP * 4
			var post_hit := get_world_3d().direct_space_state.intersect_ray(ray)
			if not post_hit.is_empty():
				post.y = post_hit.position.y
			Scenery.box(path, Vector3(0.28, 0.12, 0.28), post + Vector3.UP * 0.02, stone)
			Scenery.column(path, 0.10, 0.76, post + Vector3.UP * 0.36, bronze, 7)
			Scenery.column(path, 0.21, 0.1, post + Vector3.UP * 0.78, bronze, 7)
			Scenery.orb(path, 0.16, post + Vector3.UP * 0.95, lamp)
			Scenery.column(path, 0.21, 0.08, post + Vector3.UP * 1.11, bronze, 7)



## Piece 221: up to two built zones stay alive, out of the tree, so a return to
## one costs a refresh pass instead of a build and a first draw.
const ZONE_CACHE_MAX := 2
## Zones whose cached tree the equality probe found identical to a rebuild, node
## by node. 221 held back the Grove and the Cove; 227 showed the Grove identical
## line for line, and the Cove's only difference to be its tide prop, which a
## rebuild and a rebuild differ by too (a different random prop each time), so
## the Cove re-mints its tide on the return and is cached as well. All six are
## on this list now.
const ZONE_CACHE_SAFE := ["meadow", "words", "falls", "peaks", "grove", "cove"]
var island_cache: Array[Dictionary] = []


func _load_island(id: String, previous := "", leave: Array = []) -> void:
	_cancel_narration("travel to " + id)
	# 429: a hint from the old zone must not carry through travel (387 audit).
	# Clear before the new zone is built and entered, so a hint the new zone
	# raises after arrival is not touched.
	if not previous.is_empty() and previous != id and is_instance_valid(hud):
		hud.clear_hint()
	# 388: the left zone's leaving line speaks first; the new zone's arrival
	# line waits behind it by the opening-arc speech rules instead of cutting it
	# in the same frame.
	if not leave.is_empty():
		_record(leave)
	# Piece 221: a zone built in the last two visits stays alive, out of the tree,
	# and comes back without a rebuild. Its save state is fingerprinted when it
	# leaves, and any change of that state frees it instead, so a hit means a
	# rebuild would have produced exactly this zone. See _zone_fingerprint.
	var reused: IslandRuntime = _take_cached_island(id)
	if is_instance_valid(island):
		_retire_island(island)
	var home := id == "meadow"
	$Meadow.visible = false
	if is_instance_valid(world):
		world.set_active(home)
	_set_hub_active(home)
	# The key of starlight belongs to the meadow. Left visible, its lock plate
	# stood in every island's grass and its prompt could fire from anywhere.
	if is_instance_valid(star_finale):
		star_finale.set_active(home)
	if is_instance_valid(reused):
		island = reused
		island.enabled = true
		add_child(island)
		sky_writer = island.get_node_or_null("SkyWriter") as SkyWriter
		if home:
			_build_bridge_lantern()
		if is_instance_valid(star_lantern):
			star_lantern.refresh_island(island)
		_refresh_cached_island()
	else:
		_build_island(id)
	_enter_island(id, previous)
	# 637: the payoff reveal turn in Words first-draws the lit sky lantern, its
	# pylon and the two next-want lanterns. Draw that view once from the payoff
	# spot while the travel veil still covers the screen (deferred, like
	# `_warm_words_far_view`), so the payoff frame only swaps state.
	if id == "words" and is_instance_valid(star_lantern) and not star_lantern.lit:
		star_lantern.warm_payoff_view.call_deferred()


func _build_island(id: String) -> void:
	var home := id == "meadow"
	island = IslandRuntime.new()
	island.setup(id, catalog, progress)
	island.narrated.connect(_on_island_narrated)
	island.lesson_completed.connect(_complete_lesson)
	island.quest_completed.connect(_quest_completed)
	island.portal_reached.connect(_request_travel)
	island.berry_collected.connect(_collect_berry)
	island.discovery_found.connect(_discover)
	island.hour_hinted.connect(_queue_or_record)
	island.bundle_gathered.connect(garden.gather)
	island.lantern_lit.connect(_on_lantern_lit)
	island.prize_taken.connect(_on_fun_prize)
	if island.has_signal("milestone"):
		island.milestone.connect(_on_fun_milestone)
	island.relit_beat.connect(_on_relit_beat)
	island.lantern_state.connect(func(dark: bool) -> void:
		if is_instance_valid(sound):
			sound.set_eater(dark)
	)
	island.shard_found.connect(func(line: Array) -> void:
		_record(line)
		_refresh_status()
		sound.effect("win")
	)
	island.sparkle_found.connect(func(key: String) -> void:
		sound.effect("coin")
		progress.collected[key] = true
		progress.write()
		_refresh_status()
	)
	island.enabled = true
	add_child(island)
	if home:
		_build_bridge_lantern()
	if is_instance_valid(star_lantern):
		star_lantern.refresh_island(island)
	# 662: QA only. Forces the Words travel frame to run long enough that the
	# arrival clip (about 2.4 s on the Dummy driver) ends before `_story_intro()`
	# runs, the shape of the 661 busy1 slow Words travel. A plain busy wait keeps
	# `voice.playing` true until the main thread processes a frame, so the stream
	# is stopped here as the ended clip is seen on the next frame (it emits the
	# same `finished` the engine emits at the end of a clip). Inert when unset.
	var arrival_stall := int(OS.get_environment("STARLIGHT_QA_ARRIVAL_STALL_MS"))
	if arrival_stall > 0 and id == "words":
		OS.delay_msec(arrival_stall)
		var was_stream := _voice_stream_id()
		if voice.playing:
			voice.stop()
		print("WORDS_ARRIVAL_STALL ms=%d clip=%s voice_playing=%s stream=%s ct=%.2f" % [
			arrival_stall, was_stream, str(voice.playing), _voice_stream_id(), hud.caption_time if is_instance_valid(hud) else -1.0])
	# 637: the sky lantern payoff switches the sound to `wishing-lights`, whose
	# 19.2 s theme and 7 s ambience are synthesized sample by sample in GDScript
	# on first use. Building them on the Words arrival (the travel is still
	# behind its veil) moves 635 ms of audio work off the exact payoff frame;
	# it is the same prewarm 11.22 did at boot, now done per landing.
	if id == "words" and is_instance_valid(sound) and sound.has_method("prewarm_themes"):
		sound.prewarm_themes(["wishing-lights"])
	if id == "words" and is_instance_valid(star_lantern) and not star_lantern.lit and is_instance_valid(catalog):
		# 637: the payoff voice lines decode their length on first use (Ogg page
		# scan, 1.4-4.2 ms on the reward frame). Do that here, behind the veil.
		for clip_id: String in ["opening-lantern-lit", "opening-lantern-next"]:
			var stream := catalog.clip(clip_id)
			if stream is AudioStreamOggVorbis:
				(stream as AudioStreamOggVorbis).get_length()
	if is_instance_valid(island.hour):
		island.hour.turned.connect(func() -> void: sound.effect("coin"))
	if is_instance_valid(island.quest):
		island.quest.changed.connect(_refresh_status)
		island.quest.cue.connect(func(name: String) -> void:
			if is_instance_valid(sound):
				sound.effect(name)
		)
	island.find_taken.connect(func(_at: Vector3) -> void:
		if is_instance_valid(sound):
			sound.effect("find")
	)
	if is_instance_valid(island.wishing_lights):
		island.wishing_lights.changed.connect(_refresh_status)
		island.wishing_lights.chime.connect(sound.effect)
		island.wishing_lights.celebrated.connect(func() -> void:
			sound.set_zone("wishing-lights")
			if is_instance_valid(island.honey):
				island.honey.cheer(2.6)
		)
		island.wishing_lights.credits_requested.connect(hud.show_celebration_book)
	if is_instance_valid(island.grove_story):
		island.grove_story.star_revealed.connect(_refresh_status)
		island.grove_story.star_taken.connect(_refresh_status)
	sky_writer = null
	if id == "peaks":
		sky_writer = SkyWriter.new()
		sky_writer.setup(catalog, explorer, progress)
		sky_writer.narrated.connect(_record)
		sky_writer.completed.connect(func() -> void:
			progress.solved[catalog.sky_writer.id] = true
			progress.write()
			_refresh_status()
			_celebrate(sky_writer)
		)
		island.add_child(sky_writer)
	# The fingerprint of the day this zone was built. A return is only a hit when
	# the save still reads exactly this, so a change made *inside* the zone (a
	# keepsake earned, a quest done) frees it instead of returning it as it was.
	island.set_meta("cache_print", _zone_fingerprint(id))
	island.set_meta("cache_fields", _zone_fingerprint_fields(id))
	print("CACHE221 miss zone=%s mem_mb=%.1f" % [id, _mem_mb()])


func _enter_island(id: String, previous: String) -> void:
	var home := id == "meadow"
	var position_on_arrival := AdventureContent.vec(island.definition.spawn) + Vector3.UP * 0.06
	var yaw := float(island.definition.get("spawn_yaw", 0.0))
	if home:
		yaw = 0.0 if previous.is_empty() else yaw
		if not previous.is_empty():
			for exit: Dictionary in island.definition.portals:
				if exit.to == previous:
					var portal := AdventureContent.vec(exit.at)
					var toward_center := Vector3(-portal.x, 0, -portal.z).normalized()
					position_on_arrival = portal + toward_center * 4.8 + Vector3.UP * 0.58
					yaw = atan2(-toward_center.x, -toward_center.z)
	if home and is_instance_valid(world):
		position_on_arrival.y = world.height_at(position_on_arrival.x, position_on_arrival.z) + 0.12
	explorer.position = position_on_arrival
	explorer.rotation.y = yaw
	# 647: the arrival look is level in both views. The chase camera reads
	# `look_pitch`, not the camera node, so without this reset the pitch from the
	# island just left carried through the arch: the arrival view kept looking at
	# the sky and the sky lantern (the opening destination, 22 degrees up from the
	# arrival spot) projected 1-3 px under the bottom edge (qa_opening_loop).
	explorer.look_pitch = 0.0
	explorer.camera.rotation.x = -0.02
	explorer.velocity = Vector3.ZERO
	spawn = explorer.global_transform
	pip.position = position_on_arrival + explorer.basis * Vector3(-1.2, 1.78, -3.2)
	guide_time = 0.0
	_set_sky(island.definition.palette)
	if is_instance_valid(island.hour):
		island.hour.enter($Air.environment, $Sun)
	if is_instance_valid(sound):
		sound.set_zone("wishing-lights" if id == "hollow" and progress.wishing_lights_complete() else island.id)
	_update_tree()
	_set_opening_visibility()
	_qa_flatten_materials()
	_add_wind_uses(id)


## Piece 224, measurement only: draw every island surface with one shared, plain,
## opaque material. It is allowed to look wrong — the question is whether the
## first draw's compile share falls when the island asks for a single material.
## `--qa-one-mat` or `STARLIGHT_QA_ONE_MAT=1`.
var qa_one_material: StandardMaterial3D


func _qa_flatten_materials() -> void:
	if not is_instance_valid(island):
		return
	if not (OS.get_cmdline_args().has("--qa-one-mat") or OS.get_environment("STARLIGHT_QA_ONE_MAT") == "1"):
		return
	if qa_one_material == null:
		qa_one_material = StandardMaterial3D.new()
		qa_one_material.albedo_color = Color(0.72, 0.72, 0.72)
		qa_one_material.roughness = 0.90
		qa_one_material.metallic = 0.0
	var mesh_count := 0
	var multi_count := 0
	for node in island.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).material_override = qa_one_material
		mesh_count += 1
	for node in island.find_children("*", "MultiMeshInstance3D", true, false):
		(node as MultiMeshInstance3D).material_override = qa_one_material
		multi_count += 1
	print("ONE_MAT zone=%s meshes=%d multimeshes=%d material=%d" % [
		island.id, mesh_count, multi_count, qa_one_material.get_instance_id()])


## 287: the zone's wind use. It is placed off the zone's own authored anchor (the
## first sunbeam in the Meadow, the first lesson stop elsewhere) and ground-snapped
## by the island's own ray, so it never floats and never sits in a wall.
func _add_wind_uses(id: String) -> void:
	if not is_instance_valid(island):
		return
	var at := _wind_anchor(id)
	if is_instance_valid(wind_uses) and wind_uses.zone_id == id:
		wind_uses.anchor = at
		return
	if is_instance_valid(wind_uses):
		wind_uses.queue_free()
	wind_uses = WindUses.new()
	wind_uses.name = "WindUses"
	wind_uses.setup(id, at, Callable(island, "_ground_at"), explorer)
	wind_uses.authored_moved.connect(func(kind: String) -> void:
		if is_instance_valid(sound):
			sound.effect("coin")
		# 386: the hint has done its job once the wind moved the prop; it must
		# not stay up in the next place the child walks to.
		# 429: only the wind/puff hint belongs to a wind prop; keep another
		# hint in the shared slot (for example the sail/glide hint).
		if is_instance_valid(hud) and hud.hint_text.ends_with("Puff the wind here"):
			hud.clear_hint()
		print("PUFF287 moved zone=%s kind=%s" % [id, kind])
	)
	wind_uses.use_in_sight.connect(func() -> void:
		if is_instance_valid(hud):
			# 386: 6 s ran out while a caption card held the bottom band, so the
			# badge was drawn 672 ms and was gone before the card cleared and
			# before the child reached the gate. 12 s lets the badge wait for the
			# band and still be on screen at the pinwheel.
			hud.show_hint("✧  Puff the wind here", 12.0)
	)
	add_child(wind_uses)
	print("PUFF287 zone=%s anchor=%s props=%d" % [id, str(at.round()), wind_uses.props.size()])


## 288: the authored use stands clear of the lesson ring, not beside it. 287 put
## the Falls log and the Words bird 3.6 m out from the first lesson stop in each
## zone — 4.44 m from the station itself — so the prop and the station shared
## every frame at the chase camera and a child could confuse the two things.
## Each now stands on the outer ground between stations, and measured from the
## child's own stand 3.8 m away, no station is in the picture at all:
##   falls  (-27.0, 3.0): 17.20 m from falls-count, nearest station in frame 29.6 m
##   words  (-27.0, 4.0): 15.00 m from words-sound, nearest station in frame 32.5 m
## The Meadow keeps its sunbeam, which is not a lesson stop.
const WIND_USE_AT := {
	"falls": Vector3(-27.0, 0.0, 3.0),
	"words": Vector3(-27.0, 0.0, 4.0),
}


func _wind_anchor(id: String) -> Vector3:
	var definition: Dictionary = island.definition
	var at := AdventureContent.vec(definition.get("spawn", [0, 0, 0])) + Vector3(6.0, 0, 2.0)
	if id == "meadow":
		var opening: Dictionary = definition.get("opening", {})
		var beams: Array = opening.get("sunbeams", [])
		if not beams.is_empty():
			at = AdventureContent.vec(beams[0].get("at", at)) + Vector3(5.0, 0, 3.0)
	elif WIND_USE_AT.has(id):
		at = WIND_USE_AT[id]
	else:
		var stations: Array = definition.get("stations", [])
		if not stations.is_empty():
			at = AdventureContent.vec(stations[0].get("at", at)) + Vector3(3.6, 0, 2.6)
	at.y = float(Callable(island, "_ground_at").call(at.x, at.z))
	return at


func _mem_mb() -> float:
	return OS.get_static_memory_usage() / 1048576.0


func _cache_limit() -> int:
	if OS.get_environment("STARLIGHT_QA_NO_ZONE_CACHE") == "1":
		return 0
	if OS.get_cmdline_args().has("--qa-no-cache"):
		return 0
	return ZONE_CACHE_MAX


## Everything a rebuild reads from the save. A cached zone is reused only while
## this is unchanged, so the refresh pass never has to guess a field.
func _zone_fingerprint(id: String) -> int:
	return JSON.stringify(_zone_fingerprint_fields(id)).hash()


## The fingerprint by field, so a stale hit can name what changed instead of
## only hashing it away. Piece 227.
func _zone_fingerprint_fields(id: String) -> Dictionary:
	var state := {
		"solved": progress.solved, "stars": progress.stars,
		"discoveries": progress.discoveries, "collected": progress.collected,
		"ended": progress.ended, "pages": progress.pages,
		"story_pages": progress.story_pages, "gates": progress.gates,
		"arbor": progress.arbor, "wishes": progress.wishes,
		"story": _story_without_arrival(progress.story, id),
		"lantern_ways": progress.lantern_ways, "return_lights": progress.return_lights,
		"quests": progress.quests, "quest_items": progress.quest_items,
		"hours": progress.hours, "shards": progress.shards, "placed": progress.placed,
		"grotto": progress.grotto, "bundles": progress.bundles, "gifts": progress.gifts,
		"upgrades": progress.upgrades, "legacy_bonus": progress.legacy_bonus,
	}
	# A copy, not references: the stored snapshot must not change when the live
	# save does, or a stale hit would compare a field with itself.
	return state.duplicate(true)


## Piece 227: the one story key a zone writes on the visit that builds it — the
## note that its arrival line has been told. It is written by that visit, so the
## zone would be freed the moment the child came back; no rebuild draws anything
## from it (a cached island keeps its own record of what it has told, and a
## rebuilt one replays the line), so the zone is not freed for it. Every other
## story key — a Star Shard taken, the Star Tree planted, Wick's argument heard —
## still frees the zone, because those do change what a build makes.
func _story_without_arrival(story: Dictionary, id: String) -> Dictionary:
	var copy := story.duplicate(true)
	copy.erase("story-%s-arrive" % id)
	# 497: piece 495's one-time guide hint flag is a HUD note written while the
	# Meadow is live; no island build reads it, so it must not free the cached
	# Meadow on the first return (close_clean round 2 logged it as stale).
	copy.erase("first-guide-intro")
	return copy


## Piece 227: print every save field that reads differently between the zone's
## build and the return that frees it. `before` is what the zone was built from,
## `after` is what the save reads now.
func _print_stale_fields(id: String, before: Dictionary, after: Dictionary) -> void:
	var names := PackedStringArray()
	for key: String in after.keys():
		if JSON.stringify(before.get(key)) != JSON.stringify(after.get(key)):
			names.append(key)
	names.sort()
	print("CACHE227 stale zone=%s differing=%s" % [id, ",".join(names) if not names.is_empty() else "none"])
	for key in names:
		print("CACHE227 field zone=%s key=%s before=%s after=%s" % [
			id, key, JSON.stringify(before.get(key)), JSON.stringify(after.get(key))])


func _take_cached_island(id: String) -> IslandRuntime:
	var print_now := _zone_fingerprint(id)
	var keep: Array[Dictionary] = []
	var found: IslandRuntime = null
	for entry: Dictionary in island_cache:
		var node: IslandRuntime = entry.get("node")
		if not is_instance_valid(node):
			continue
		if node.id != id:
			keep.append(entry)
			continue
		if found == null and int(entry.get("print", 0)) == print_now:
			found = node
			continue
		print("CACHE221 stale zone=%s" % id)
		_print_stale_fields(id, entry.get("fields", {}), _zone_fingerprint_fields(id))
		node.queue_free()
	island_cache = keep
	return found


func _retire_island(node: IslandRuntime) -> void:
	remove_child(node)
	# 234: a buried zone is silent. Its sound would belong to a place the child has
	# left, and a player left running out of the tree is what 233 logged as
	# "Playback can only happen when a node is inside the scene tree".
	node.stop_audio()
	var safe := ZONE_CACHE_SAFE.has(node.id)
	if not safe:
		print("CACHE221 free zone=%s why=unproved" % node.id)
	if not safe or _cache_limit() <= 0 or not is_instance_valid(node):
		node.queue_free()
		return
	island_cache.append({
		"id": node.id, "node": node,
		"print": int(node.get_meta("cache_print", 0)),
		"fields": node.get_meta("cache_fields", {}),
	})
	while island_cache.size() > _cache_limit():
		var old: Dictionary = island_cache.pop_front()
		var old_node: IslandRuntime = old.get("node")
		if is_instance_valid(old_node):
			old_node.queue_free()
	print("CACHE221 keep zone=%s cached=%d alive=2 mem_mb=%.1f" % [node.id, island_cache.size() + 1, _mem_mb()])


func _refresh_cached_island() -> void:
	island.refresh_portals()
	island.update_berry()
	if is_instance_valid(island.oddities):
		island.oddities.refresh_visit()
	print("CACHE221 hit zone=%s cached=%d mem_mb=%.1f" % [island.id, island_cache.size(), _mem_mb()])


## Piece 234: a cached zone lives outside the tree, so nothing else frees it when
## the game closes. 233 shipped with those zones still alive: the editor logged 11
## `RID allocations … were leaked at exit` lines, and the exported build's window
## run printed 14,116 buffer and 29 texture leaks and then died mid-word while the
## GL storage was torn down (rc 127; the entry probe gave 139). They are freed
## here, made quiet first, while the servers can still take them back.
func _drop_island_cache() -> void:
	if island_cache.is_empty():
		return
	var dropped := island_cache.size()
	for entry: Dictionary in island_cache:
		var node: IslandRuntime = entry.get("node")
		if not is_instance_valid(node):
			continue
		node.stop_audio()
		node.free()
	island_cache.clear()
	print("CACHE234 drop cached=%d mem_mb=%.1f" % [dropped, _mem_mb()])


func _exit_tree() -> void:
	_drop_island_cache()


## 605: stop the audio beds and the voice, let about 0.25 s pass (one audio mix
## step), then quit. Godot 4.7.2 frees a stopped playback on its next mix step
## and stops the audio driver first at shutdown, so an immediate quit leaks the
## three beds (6 ObjectDB instances) on stderr at exit (piece 604). `stop()`
## latches so the per-frame sound tick cannot re-start a bed during the wait.
## The wait only runs on the way out, so a player never sees it.
## 693: write a pending delayed save now (before the window goes or the game
## quits). The roll stand's seat waits 1.5 s before writing the file; a close
## inside that window would lose the flag. Nothing pending means no write.
func _flush_pending_save() -> void:
	if progress != null and progress.write_pending():
		progress.write()


func _close_game_after_audio() -> void:
	if closing:
		return
	closing = true
	_flush_pending_save()
	if is_instance_valid(sound):
		sound.stop()
	if is_instance_valid(voice):
		voice.stop()
	await get_tree().create_timer(0.25, true, false, true).timeout
	get_tree().quit()


func _hub_objects() -> Array:
	return [station, mossy, mossy_creature, sockets, market, workshop, garden, sun_clock, opening, grove_trail, honey_nest, bridge_lantern]


func _mossy_tick(delta: float) -> void:
	# 568 (O4): the greet cooldown runs in real time, also while the Meadow is
	# cached in another land. It used to sit below the early return, so it froze
	# away from the hub and a greet mid-cooldown could wait out its remaining
	# seconds after the return.
	mossy_greet_cd = maxf(0.0, mossy_greet_cd - delta)
	if not is_instance_valid(mossy_creature):
		return
	# 560 (D36): the hub Puff only greets in the hub. The Meadow stays cached
	# while another island is live, and another island's ground shares the hub
	# xz, so the greet radius used to speak the Mossy Puff fact in Peaks and
	# Cove (over the Starberry pickup).
	if not is_instance_valid(island) or island.id != "meadow":
		return
	if not mossy_at_home:
		return
	mossy_creature.look_at_node(explorer)
	if mossy_greet_cd <= 0.0 and explorer.position.distance_to(mossy_creature.position) < 3.4:
		mossy_greet_cd = 11.0
		mossy_creature.greet()
		# 380: at the vines this greet fired on the rescue beat and replaced
		# the instruction; keep the wave, keep the opening's own line.
		if not _opening_arc():
			_speak(MOSSY_FACT, MOSSY_CAPTION)


func _guide_live_point() -> Vector3:
	# 512: the first step's live target: Mossy Puff at home once he is free and
	# before his sunbeam is woken. Vector3.INF at every other time.
	if not is_instance_valid(opening) or not opening.rescue_ready or is_instance_valid(mossy_creature) == false:
		return Vector3.INF
	if opening.save.discoveries.has("meadow-sunbeam-mossy"):
		return Vector3.INF
	return mossy_creature.global_position


func _send_mossy_home() -> void:
	if not is_instance_valid(mossy_creature) or mossy_at_home:
		return
	mossy_at_home = true
	mossy_creature.react("celebrate", 2.2)
	progress.story["mossy-home"] = true
	progress.write()
	# 512: walk_to moves the creature's anchor with the tween, so the walk lands
	# on the world-space home (4.6, y, 9.4). A tween on `position` alone left
	# x at the vines (-7.8) because _process holds x at base_x.
	var tween: Tween = mossy_creature.walk_to(mossy_home, 2.8)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(func() -> void:
		if is_instance_valid(mossy_creature):
			mossy_creature.set_mood(StorybookCreature.Mood.HAPPY)
			mossy_creature.react("wave", 1.6)
	)


func _update_star_reward() -> void:
	if island.id != "meadow":
		if is_instance_valid(star_reward):
			star_reward.visible = false
		return
	star_planted = bool(progress.story.get("star-planted", false))
	var carried := bool(progress.story.get("star-shard", false)) and not star_planted
	if is_instance_valid(star_reward):
		star_reward.visible = carried
		return
	if not carried:
		return
	star_reward = Node3D.new()
	add_child(star_reward)
	# The star waits on the path in front of the trunk. Placing it against the
	# tree put it on top of the trunk collider, buried in the canopy.
	# 624b: the Star Tree moved north z 4.0 -> 5.4 (623b) and the TreeWorkshop
	# hook board moved with it to z 10.9; at the old spot z 9.6 the seed sat
	# behind the hook board from the path and the board's hooks caught the zap.
	# The seed moves with the tree: 9.6 + 1.4 = 11.0, 0.1 m in front of the
	# board as before.
	# 641: the seed stays 5.6 m south of the tree axis, 0.1 m in front of the board.
	var seed_x := MeadowWorld.STAR_TREE_X
	var seed_z := MeadowWorld.STAR_TREE_Z + 5.6
	star_reward.position = Vector3(seed_x, _ground_at(seed_x, seed_z), seed_z)
	var gold := Scenery.material(Color("#ffd45e"), 1.9)
	var star := PrismMesh.new()
	star.size = Vector3(0.34, 0.5, 0.16)
	star_reward.set_meta("star_mesh", Scenery.place(star_reward, star, Vector3(0, 1.25, 0), gold))
	Scenery.ring(star_reward, 0.62, 0.05, Vector3(0, 0.06, 0), Scenery.material(Color("#fff0b8"), 1.2)).rotation.x = PI * 0.5
	var light := OmniLight3D.new()
	light.light_color = Color("#ffe08a")
	light.light_energy = 1.6
	light.omni_range = 5.0
	star_reward.add_child(light)
	light.position.y = 1.3
	star_target = ZapTarget.new(Vector3(1.5, 2.4, 1.5))
	star_target.position = Vector3(0, 1.2, 0)
	star_reward.add_child(star_target)
	star_target.zapped.connect(_plant_star)


func _plant_star() -> void:
	if star_planted:
		return
	star_planted = true
	progress.story["star-planted"] = true
	progress.stars["grove"] = true
	progress.write()
	# The grove's Golden Star is a main-path star, so it advances the mystery like
	# any berry; without this a third or fifth star earned here said nothing.
	_mystery_clue()
	if is_instance_valid(star_reward):
		star_reward.visible = false
	if is_instance_valid(star_target):
		star_target.collision_layer = 0
		star_target.collision_mask = 0
	if is_instance_valid(sound):
		sound.effect("place")
		sound.effect("restore")
	tree_unfold = 0.0
	if is_instance_valid(restore_canopy):
		restore_canopy.scale = Vector3.ONE * 0.01
		restore_canopy.visible = true
	# Stagger the three boughs so the tree visibly wakes bough by bough, then
	# send a ring of light motes up through the crown.
	var calm := is_instance_valid(explorer) and explorer.reduced_motion
	for i in tree_branches.size():
		var branch: MeshInstance3D = tree_branches[i]
		branch.visible = true
		if calm:
			continue
		branch.scale = Vector3(0.30, 0.22, 0.30)
		var grow := create_tween()
		grow.tween_interval(0.22 * i)
		grow.tween_property(branch, "scale", Vector3(1.45, 0.92, 1.20), 0.62).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_add_restore_motes(calm)
	if is_instance_valid(tree_top_star):
		tree_top_star.visible = true
		tree_top_star.scale = Vector3.ONE * 0.2
		var bloom := create_tween()
		bloom.tween_interval(0.7)
		bloom.tween_property(tree_top_star, "scale", Vector3(1.0, 1.3, 1.0), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(restore_shaft):
		restore_shaft.visible = true
		restore_shaft.scale = Vector3(0.4, 0.02, 0.4)
	for i in bough_mats.size():
		bough_mats[i].emission_enabled = true
		bough_mats[i].emission = Color("#ffe6a0")
		bough_mats[i].emission_energy_multiplier = 0.30
		bough_mats[i].albedo_color = Color("#b9d98f")
		var rise := create_tween()
		rise.tween_property(restore_shaft, "scale", Vector3.ONE, 1.2).set_trans(Tween.TRANS_SINE)
	tree_light.light_energy = 4.0
	_celebrate(tree_crown)
	_fly_star_home()
	if is_instance_valid(mossy_creature) and mossy_at_home:
		mossy_creature.react("celebrate", 2.4)
	_record(["shard-place-c4c84a54", "The Golden Star! It shines like a little sun."])
	# This clip was baked for the short sentence. The path itself opens in the
	# same beat; the caption must not invent a second clause the child did not
	# hear.
	_queue_line(["call-site-cdcb319a", "Water always finds its way downhill."])
	if is_instance_valid(island):
		island.refresh_portals()
		if is_instance_valid(island.honey):
			island.honey.cheer(2.0)
	_refresh_status()


func _add_restore_motes(calm: bool) -> void:
	if calm:
		return
	var motes := CPUParticles3D.new()
	motes.amount = 54
	motes.lifetime = 2.4
	motes.one_shot = true
	motes.explosiveness = 0.86
	motes.local_coords = false
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	motes.emission_sphere_radius = 3.2
	motes.direction = Vector3.UP
	motes.spread = 28.0
	motes.initial_velocity_min = 0.7
	motes.initial_velocity_max = 2.1
	motes.gravity = Vector3(0, 0.45, 0)
	motes.scale_amount_min = 0.4
	motes.scale_amount_max = 1.1
	motes.color = Color("#ffe7a8")
	var mote := SphereMesh.new()
	mote.radius = 0.045
	mote.height = 0.09
	mote.radial_segments = 5
	mote.rings = 3
	mote.material = Scenery.material(Color("#fff1bd"), 1.6)
	motes.mesh = mote
	add_child(motes)
	motes.global_position = Vector3(MeadowWorld.STAR_TREE_X, 5.2, MeadowWorld.STAR_TREE_Z)
	motes.emitting = true
	motes.finished.connect(motes.queue_free)


func _set_hub_active(active: bool) -> void:
	for object in _hub_objects():
		_set_hub_object_active(object, active)
	hub_active = active


func _set_hub_object_active(object: Node, active: bool) -> void:
	if not is_instance_valid(object):
		return
	object.visible = active
	object.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	for body: StaticBody3D in object.find_children("*", "StaticBody3D", true, false):
		if not active and body.collision_layer != 0:
			hub_layers[body] = body.collision_layer
		body.set_deferred("collision_layer", hub_layers.get(body, 2 if body is ZapTarget else 1) if active else 0)
	for area: Area3D in object.find_children("*", "Area3D", true, false):
		if not active:
			hub_area_state[area] = [area.monitoring, area.monitorable]
		var state: Array = hub_area_state.get(area, [true, true])
		area.set_deferred("monitoring", state[0] if active else false)
		area.set_deferred("monitorable", state[1] if active else false)
	if not active:
		for player: AudioStreamPlayer in object.find_children("*", "AudioStreamPlayer", true, false):
			player.stop()
		for player3d: AudioStreamPlayer3D in object.find_children("*", "AudioStreamPlayer3D", true, false):
			player3d.stop()


func _set_opening_visibility() -> void:
	var home := is_instance_valid(island) and island.id == "meadow"
	var open := progress.opening_ready()
	for node in [station, market, workshop, garden, sun_clock, grove_trail]:
		_set_hub_object_active(node, home and open)
	if is_instance_valid(island) and island.id == "meadow":
		for lesson in island.lessons:
			lesson.set_focus(open)
		for portal in island.portals:
			# 490: the way out is always in sight from the load-in. A locked arch
			# keeps its thicket and grey name until its lantern opens it, so the
			# child can always see that there are other lands and which way.
			portal.visible = true


func _request_travel(id: String) -> void:
	if travel_queued:
		return
	# 671: an ending owns the channel and the child's travel. The portal emits
	# `portal_reached` every tick the child stands inside it, so the move happens
	# on the first tick after the ending releases. No travel is deferred into it.
	# 674: a claimed story ending (pending behind the key's wake beat, before any
	# owner) also holds the child home, so the wake cannot be hidden by travel.
	if not ending_owner.is_empty() or story_ending_active:
		return
	travel_queued = true
	_travel_behind_veil.call_deferred(id)


## 219: a player's travel stops the picture while the new zone's view is drawn
## for the first time. Measured inside the shipped EXE with a per-frame log, the
## stop is **1.8 s on every entry** and **4.1 s on the first entry of a session**,
## and it is the same with `_warm_words_far_view()` on or off: the warm rides
## inside the same frame and adds nothing a player can feel. What is left is the
## zone's own build and its first draw, which no warm can split below a frame.
##
## So the stop is put behind the same dark veil the boot warm-up already uses.
## The veil is painted on the frame before the build blocks, so what stays on
## screen for those 1.8-4.1 s is a held dark beat, and the zone appears whole
## instead of the child watching a frozen half-drawn glade. `_travel` itself is
## still synchronous, so probes and tests that call it directly are unchanged.
## `STARLIGHT_QA_NO_TRAVEL_VEIL=1` skips it, so the cost can be measured against
## a body that does not pay it.
const TRAVEL_VEIL_COLOR := Color("#111321")
const ENTRY_BEAT := preload("res://world/entry_beat.gd")
## Piece 294/494: the loading splash the handover veil shows.
const LOADING_SPLASH := preload("res://ui/loading_splash.gd")


## 494: lights the next pip on the splash's progress arc for each warm stage.
func _splash_stage(picture: Control) -> void:
	if picture != null and is_instance_valid(picture):
		picture.call("note_stage")

## Piece 226: the question changed from "is the stop shorter" to "does the stop
## look like a freeze". Nothing can be painted while the main thread is inside
## the build or its first draw, so the answer is to stop having one block: the
## island's surfaces are held back and revealed in batches, one batch per frame,
## and a mark on the veil turns between batches. Every frame that runs is a frame
## the child sees move. `STARLIGHT_QA_NO_ENTRY_BATCH=1` leaves the entry as 219
## left it (one block, a still veiled picture) so the two can be measured against
## each other on one EXE.
const ENTRY_BATCHES := 12

var travel_veil: ColorRect = null
var entry_beat: Control = null
var veil_waiting: Array[Node] = []
var veil_first_ms := 0.0
var veil_worst_ms := 0.0
var veil_frames := 0
var veil_hidden := 0


func _raise_travel_veil() -> void:
	if travel_veil != null and is_instance_valid(travel_veil):
		return
	if DisplayServer.get_name() == "headless" or not is_instance_valid(hud):
		return
	if OS.get_environment("STARLIGHT_QA_NO_TRAVEL_VEIL") == "1":
		return
	travel_veil = ColorRect.new()
	travel_veil.name = "TravelVeil"
	travel_veil.color = TRAVEL_VEIL_COLOR
	travel_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	travel_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	travel_veil.z_index = 1000
	hud.add_child(travel_veil)
	entry_beat = ENTRY_BEAT.new()
	entry_beat.name = "EntryBeat"
	travel_veil.add_child(entry_beat)
	veil_waiting.clear()
	veil_frames = 0
	veil_worst_ms = 0.0
	veil_first_ms = 0.0
	veil_hidden = 0


func _lower_travel_veil() -> void:
	if travel_veil != null and is_instance_valid(travel_veil):
		travel_veil.queue_free()
	travel_veil = null
	entry_beat = null
	veil_waiting.clear()


## Hold every island surface back except the first batch, so the frame after the
## build draws the ground and a twelfth of the props instead of all 1,318.
func _veil_hold_back() -> void:
	if not is_instance_valid(island) or not is_instance_valid(travel_veil):
		return
	# Measured, then switched off: revealing the island in 12 batches over 12 frames
	# gave the veil real frames to move in, but it did not cut the cold stop (its worst
	# gap was 5,005 ms against a one-block 3.9-4.2 s) and it cost the cold entry about
	# 0.7 s to a moving picture against the ±350 ms bar. So it is opt-in, and the
	# player's entry is the one block 219 shipped: `STARLIGHT_QA_ENTRY_BATCH=1` turns
	# the batches back on for a photo or a re-measure.
	if OS.get_environment("STARLIGHT_QA_ENTRY_BATCH") != "1":
		return
	var surfaces: Array[Node] = []
	for node in island.find_children("*", "MeshInstance3D", true, false):
		surfaces.append(node)
	for node in island.find_children("*", "MultiMeshInstance3D", true, false):
		surfaces.append(node)
	if surfaces.size() < 40:
		return
	var per := int(ceil(float(surfaces.size()) / float(ENTRY_BATCHES)))
	# The first `per` stay visible: the first drawn frame must show the zone's
	# ground, not an empty sky, or the beat reads as a broken picture.
	for index in range(per, surfaces.size()):
		var item := surfaces[index] as Node3D
		if item == null or not item.visible:
			continue
		item.visible = false
		veil_waiting.append(item)
	veil_hidden = veil_waiting.size()


func _veil_reveal_batch() -> void:
	if veil_waiting.is_empty():
		return
	var per := maxi(1, int(ceil(float(veil_hidden) / float(ENTRY_BATCHES))))
	for index in mini(per, veil_waiting.size()):
		var item := veil_waiting.pop_front() as Node3D
		if item != null and is_instance_valid(item):
			item.visible = true


## 226: with the entry split into batches the veil is on screen for frames that
## really run, so it can be photographed for the first time. Off unless asked.
func _qa_veil_shot(label: String) -> void:
	var dir := OS.get_environment("STARLIGHT_QA_VEIL_SHOT")
	if dir.is_empty():
		return
	var image := get_viewport().get_texture().get_image()
	if image == null:
		return
	image.save_png(dir.path_join("veil-%s.png" % label))


func _travel_behind_veil(id: String) -> void:
	_raise_travel_veil()
	if travel_veil != null:
		print("TRAVEL_VEIL up zone=%s" % id)
		# One rendered frame, so the veil is on screen before the build blocks.
		await get_tree().process_frame
	var beat_from := Time.get_ticks_usec()
	_travel(id)
	# 226: the island is in the tree but has not been drawn yet. Hold its surfaces
	# back and reveal them a batch at a time, so the per-material draw-state work
	# lands in ~12 frames instead of one, and the mark above turns in between.
	_veil_hold_back()
	var beat := 0
	while veil_waiting.size() > 0:
		await get_tree().process_frame
		veil_frames += 1
		var gap := float(Time.get_ticks_usec() - beat_from) / 1000.0
		beat_from = Time.get_ticks_usec()
		if gap > veil_worst_ms:
			veil_worst_ms = gap
		if beat == 1:
			veil_first_ms = gap
		_veil_reveal_batch()
		beat += 1
		if beat % 3 == 0 and is_instance_valid(entry_beat) and entry_beat.draws > 0:
			print("VEIL226 frame=%d gap_ms=%.1f drawn=%d phase=%.2f" % [
				beat, gap, entry_beat.draws, entry_beat.drawn_phases[entry_beat.drawn_phases.size() - 1]])
		if beat <= 6:
			_qa_veil_shot("beat-%d" % beat)
	if is_instance_valid(entry_beat):
		print("VEIL226 done zone=%s batches=%d hidden_surfaces=%d veil_frames=%d worst_ms=%.1f draws=%d phases=%.2f..%.2f" % [
			id, beat, veil_hidden, veil_frames, veil_worst_ms, entry_beat.draws,
			entry_beat.drawn_phases[0], entry_beat.drawn_phases[entry_beat.drawn_phases.size() - 1]])
	# Hold it until the new picture is moving. The entry has **two** long blocks,
	# measured at 1.87 s each in the shipped EXE: the build with the zone's first
	# draw, and one more frame after it. Lifting the veil between them shows the
	# glade for a single frame and then freezes it, which is worse than the beat.
	var fast := 0
	var frames := 0
	var last := Time.get_ticks_usec()
	while travel_veil != null and fast < 2 and frames < 180:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var ms := float(now - last) / 1000.0
		last = now
		frames += 1
		if ms <= 45.0:
			fast += 1
		else:
			fast = 0
	_lower_travel_veil()
	print("TRAVEL_VEIL down zone=%s frames=%d" % [id, frames])


func _travel(id: String, no_leave := false) -> void:
	var previous := island.id
	if is_instance_valid(explorer):
		explorer.cancel_beat_look()
	# The zone the child just left gets one line from its owner, once, and that
	# line is the arrival's only narration: it is why the place is worth leaving.
	# 388: read it before the load and record it inside _load_island right after
	# the old narration is cancelled, so the new zone's arrival line can wait
	# behind it instead of cutting it in the same frame.
	var leave := [] if no_leave else _leaving_line(previous)
	_load_island(id, previous, leave)
	progress.zone = id
	progress.write()
	travel_queued = false
	opening_step = -1
	hud.practice_step = -1
	_refresh_status()
	if not leave.is_empty():
		return
	if (not _opening_arc() or id == "words") and not _story_intro():
		_guide()


func _leaving_line(zone_id: String) -> Array:
	if zone_id.is_empty() or not progress.zone_lantern_lit(zone_id):
		return []
	if progress.story.get("leave-" + zone_id, false):
		return []
	var spec: Dictionary = IslandRuntime.ZONE_LANTERNS.get(zone_id, {})
	var line: Array = spec.get("leave", [])
	if line.size() < 2:
		return []
	progress.story["leave-" + zone_id] = true
	progress.write()
	return line


func _set_sky(palette: Dictionary) -> void:
	$Sun.rotation_degrees = Vector3(-31.0, -43.0, 0.0)
	var environment: Environment = $Air.environment
	var sky := environment.sky.sky_material as ProceduralSkyMaterial
	var meadow := island.id == "meadow"
	var top := AdventureContent.color(int(palette.skyTop)).darkened(0.34) if meadow else AdventureContent.color(int(palette.skyTop)).darkened(0.20)
	var horizon := AdventureContent.color(int(palette.skyBottom)).lerp(Color("#ffe1bd"), 0.14)
	sky.sky_top_color = top
	sky.sky_horizon_color = horizon
	sky.ground_horizon_color = horizon.darkened(0.08)
	sky.ground_bottom_color = AdventureContent.color(int(palette.grassB)).darkened(0.34)
	sky.sky_curve = 0.20
	sky.sun_angle_max = 22.0
	environment.ambient_light_color = AdventureContent.color(int(palette.ambient)).lerp(Color("#d8e6ff"), 0.24)
	RenderStyle.apply_environment(environment, meadow, horizon)
	RenderStyle.apply_sun($Sun, meadow, island.id == "hollow", AdventureContent.color(int(palette.sun)).lerp(Color("#ffd2a0"), 0.28))
	RenderStyle.apply_fill($SkyFill, $Sun)

## 192: the one thing on the far bank of the pond bridge that pays for the walk.
## A small paper lantern a child zaps once. One story flag, whitelisted in
## AdventureSave (unknown keys are dropped, so an old save loads with it off), no
## new save shape, no new system: the same ZapTarget, the same effect bus and the
## same Scenery primitives every other lantern in the Meadow uses.
const BRIDGE_LANTERN_AT := Vector2(-18.6, 5.2)
var bridge_lantern: Node3D
var bridge_lantern_glow: OmniLight3D
var bridge_lantern_paper: MeshInstance3D
var bridge_lantern_warm: StandardMaterial3D
var bridge_lantern_target: ZapTarget


func _build_bridge_lantern() -> void:
	if is_instance_valid(bridge_lantern):
		return
	if not is_instance_valid(world):
		return
	var post := Node3D.new()
	post.name = "BridgeLantern"
	var ground: float = world.height_at(BRIDGE_LANTERN_AT.x, BRIDGE_LANTERN_AT.y)
	post.position = Vector3(BRIDGE_LANTERN_AT.x, ground, BRIDGE_LANTERN_AT.y)
	# Under the Meadow world, not the scene root: it is Meadow geometry and it must
	# travel with the hub. Registered in `_hub_objects()` as well, so leaving the
	# Meadow also zeroes its zap target's layer: the audit of 192 found that a
	# lantern left at the root stayed zappable — and save-writing — on every island.
	world.add_child(post)
	bridge_lantern = post
	# One lantern implementation for the whole Meadow (`paper_lantern.gd`): 192 had
	# a second copy of this geometry, and that was audit finding four.
	var wood := PaperLantern.wood()
	var brass := PaperLantern.brass()
	PaperLantern.post(post, 1.55, 0.09, Vector3.ZERO, wood, brass, 0.28)
	bridge_lantern_paper = PaperLantern.globe(post, 0.34, Vector3(0, 1.62, 0), PaperLantern.cold_paper(), 1.16)
	PaperLantern.cage(post, 0.35, 0.72, Vector3(0, 1.62, 0), brass, 0.03, 0.13)
	# Built here, at lantern build, not on the frame the child zaps it.
	bridge_lantern_warm = PaperLantern.warm_paper(0.55)
	bridge_lantern_glow = OmniLight3D.new()
	bridge_lantern_glow.light_color = Color("#ffd489")
	bridge_lantern_glow.omni_range = 5.5
	bridge_lantern_glow.shadow_enabled = false
	bridge_lantern_glow.position = Vector3(0, 1.62, 0)
	post.add_child(bridge_lantern_glow)
	if bool(progress.story.get("meadow-bridge-lit", false)):
		_apply_bridge_lantern(true, false)
		return
	bridge_lantern_glow.light_energy = 0.0
	bridge_lantern_target = ZapTarget.new(Vector3(1.6, 1.9, 1.6))
	bridge_lantern_target.position = Vector3(0, 1.62, 0)
	post.add_child(bridge_lantern_target)
	bridge_lantern_target.zapped.connect(_light_bridge_lantern)
	_set_hub_object_active(post, true)


func _light_bridge_lantern() -> void:
	if not is_instance_valid(bridge_lantern) or bool(progress.story.get("meadow-bridge-lit", false)):
		return
	progress.story["meadow-bridge-lit"] = true
	progress.write()
	_apply_bridge_lantern(true, true)


## `pay` is what the child hears and sees on the frame they do it; a returning
## child finds the same lantern already lit, with no sound and no second pay.
func _apply_bridge_lantern(lit: bool, pay: bool) -> void:
	if is_instance_valid(bridge_lantern_glow):
		bridge_lantern_glow.light_energy = 0.85 if lit else 0.0
	if is_instance_valid(bridge_lantern_paper) and lit and is_instance_valid(bridge_lantern_warm):
		bridge_lantern_paper.material_override = bridge_lantern_warm
	if is_instance_valid(bridge_lantern_target):
		bridge_lantern_target.queue_free()
		bridge_lantern_target = null
	if pay and is_instance_valid(sound):
		sound.effect("coin")
		sound.effect("restore")


## A ring, not a loop. `square_armed` clears on the ring and is set again only
## after the child walks well clear, so standing in the square is quiet and a
## second visit is a second welcome.
func _market_arrival(delta: float) -> void:
	square_bell_cd = maxf(0.0, square_bell_cd - delta)
	if not explorer.active or not is_instance_valid(explorer):
		return
	var gap := Vector2(explorer.global_position.x - SQUARE_AT.x, explorer.global_position.z - SQUARE_AT.y).length()
	if gap > SQUARE_REARM:
		square_armed = true
	elif gap < SQUARE_RING and square_armed and square_bell_cd <= 0.0:
		square_armed = false
		square_bell_cd = SQUARE_GAP
		sound.effect("bell_market")
		# 228: the ring now has a bell to see. Same trigger, same clip.
		if is_instance_valid(world):
			world.ring_bell()


func _collect_berry() -> void:
	progress.stars[island.id] = true
	progress.write()
	var outro: Array = island.definition.get("story", {}).get("outro", [])
	if not outro.is_empty() and not progress.story.has(outro[0]):
		progress.story[outro[0]] = true
		progress.write()
		_say_berry_line(outro)
	else:
		_say_berry_line(catalog.lines.found)
	# The berry is a main-path star: the mystery advances here even if this child
	# never found a single hidden treasure.
	_mystery_clue()
	_set_pending_line(catalog.lines.wake if progress.stars.size() == catalog.star_order.size() else catalog.lines.home)
	var next_chapter := _next_chapter_line()
	if not next_chapter.is_empty():
		_queue_line(next_chapter)
	_refresh_status()
	_celebrate(island)


## 560 (D36): the Starberry pickup line always takes the caption at the moment
## of pickup. As a story line it would park behind a clip that is playing, so
## a nearby fact or hint could hold the caption over the berry moment; here it
## is spoken at once (FORCE takes the channel) and the caption is its own.
func _say_berry_line(line: Array) -> void:
	var parsed := SpeechPolicy.parse(SpeechPolicy.forced(line))
	if parsed == null:
		return
	# 568 (O3) / 571 (L3): the berry line still takes the caption at once (560
	# D36) and `_speak(..., true)` keeps whatever it cuts (a clip, a paused clip
	# or a chirp caption) so `_finish_recording` replays or resumes it.
	NarrationLog.add("queued", parsed.clip, island.id if is_instance_valid(island) else "boot", "signal", parsed.caption.left(56))
	if is_instance_valid(island):
		island.note_line(parsed.clip)
	_speak(catalog.clip(parsed.clip) if not parsed.clip.is_empty() else null, parsed.caption, true)


func _discover(id: String) -> void:
	progress.discoveries[id] = true
	progress.write()
	if is_instance_valid(island) and is_instance_valid(island.honey):
		island.honey.cheer(1.3)
	for spec: Dictionary in island.definition.secrets:
		if spec.id == id:
			# A find is the whole reward of the object the child touched, so its line
			# takes the channel instead of waiting in a queue.
			_record(SpeechPolicy.forced(spec.found))
			break
	_mystery_clue()
	_refresh_status()


## The clue trail. Each island's first hidden find is a piece of the Star Tree
## mystery, and the count comes from the save's own discoveries, so nothing new
## is stored and an old save simply arrives with its clues already found.
func _mystery_clue() -> void:
	if not is_instance_valid(island) or not is_instance_valid(island.honey):
		return
	var found_here := 0
	for spec: Dictionary in island.definition.get("secrets", []):
		if progress.discoveries.has(spec.id):
			found_here += 1
	if found_here == 1:
		island.honey.quip_later("clue_" + island.id, 1.4)
	# Story progress comes from finished islands, so any child who plays the main
	# path reaches the confession in any order they like. Secrets only add the
	# per-island clue above; they never gate the key.
	var stage := MysteryTrail.stage(progress.stars, catalog.star_order)
	if stage > int(mystery_beats.get("stage", 0)):
		mystery_beats["stage"] = stage
		if stage == 1:
			island.honey.quip_later("clue_half", 4.0)
		elif stage == 2:
			island.honey.quip_later("clue_all", 4.6)
			# The confession happens wherever the fifth star was earned. The key
			# itself waits at the Star Tree, where it is used.


## The beats that own the child's hands, asked each frame: the carried lantern,
## and any travel veil. A beat that pauses her already does it through
## `set_active`, so it needs no line here. The opening arc is not one of these:
## it filters teacher text and leaves her in control.
func _glide_blocked() -> bool:
	if is_instance_valid(star_lantern) and star_lantern.carrying:
		return true
	# 686: a carry-lesson stone in her hand is never flown over a drop: the
	# glide is not offered while a loose stone is carried.
	if is_instance_valid(island):
		for lesson: LessonStation in island.lessons:
			if lesson.carrying >= 0:
				return true
	return is_instance_valid(entry_beat)


## 386: the beats that take the child's hands away from a find. The opening arc
## is not one of them (it filters teacher text and leaves her in control), so a
## Meadow find answers in minutes 1-10; only the travel veil owns the hand.
func _find_hands_owned() -> bool:
	return is_instance_valid(entry_beat)


## Piece 238: the two finds that stand in the Meadow's own world. Both live under
## `world` for the bundle's reason — a zone rebuild must never bring back what the
## save already took — and both are the same prop, so a child meets one shape
## twice before she meets it in another zone.
func _add_finds() -> void:
	var stone := preload("res://world/adventure/found_secret.gd").new()
	stone.name = "MeadowFoundStone"
	stone.setup(progress, {
		"zone": "meadow",
		"flag": "find-meadow-rock",
		"at": Vector3(16.0, 0.0, -16.0),
		"kind": "stone-with-hole",
		"cover": "rock",
		"find_at": Vector3(0.92, 0.0, -0.30),
		"yaw": 2.4,
	})
	stone.bind(explorer, _find_hands_owned)
	find_stone = stone
	_place_find(stone)
	# The market's own end: the drop sits on the grass beside the right-hand end
	# of the counter, where a child walks round to read the jars from the side,
	# hidden behind a crate. Its spot comes from the market's own frame, so moving
	# the market would move the find with it.
	var local := Vector3(4.20, 0.0, 1.40)
	var spot := Vector3(7.6, 0.0, 11.4)
	if is_instance_valid(market):
		var yaw: float = market.rotation.y
		spot = market.position + Vector3(local.x * cos(yaw) + local.z * sin(yaw), 0.0, -local.x * sin(yaw) + local.z * cos(yaw))
	var drop := preload("res://world/adventure/found_secret.gd").new()
	drop.name = "MarketFoundDrop"
	drop.setup(progress, {
		"zone": "meadow",
		"flag": "find-market-stall",
		"at": spot,
		"kind": "honey-drop",
		"cover": "crate",
		"find_at": Vector3(0.66, 0.0, 0.30),
	})
	drop.bind(explorer, _find_hands_owned)
	find_market = drop
	_place_find(drop)


func _place_find(node: Node3D) -> void:
	node.found.connect(func(_at: Vector3) -> void:
		if is_instance_valid(sound):
			sound.effect("find")
	)
	if is_instance_valid(world):
		world.add_child(node)
	else:
		add_child(node)


func _update_prompt() -> void:
	explorer.glide_blocked = _glide_blocked()
	var message := ""
	# 553: the target a "Click ..." pill names, handed to the explorer so the
	# press lands on it even when a nearer clickable takes the centre ray.
	# 555: clear the stored name first every frame, so a pill that clears or
	# changes never leaves a stale target behind.
	var named: ZapTarget = null
	var named_anchor := Vector3.ZERO
	var named_range := 0.0
	if is_instance_valid(explorer):
		explorer.clear_prompt_target()
	# Piece 229: the dropped bundle asks for a held hand, and only while the child
	# is beside it. It is the first thing asked, because standing next to it is the
	# whole moment.
	if is_instance_valid(bundle):
		message = bundle.prompt_text()
	if message.is_empty() and is_instance_valid(find_stone):
		message = find_stone.prompt_text()
	if message.is_empty() and is_instance_valid(find_market):
		message = find_market.prompt_text()
	# Piece 238: a find inside the current zone writes its own line, in its own
	# zone, the same way every other prop's prompt is written.
	if message.is_empty() and is_instance_valid(island):
		message = island.nearest_find_prompt(explorer.position)
	# 340: a crouch pickup under its low cover asks for a duck in plain words.
	# 429: no crouch prompt while the travel veil owns the hands, the same
	# check the find prompts use.
	if message.is_empty() and is_instance_valid(island) and is_instance_valid(island.fun_pass) and not _find_hands_owned():
		message = island.fun_pass.nearest_crouch_prompt(explorer.position)
	# 386: these prompts belong to the prop in front of the child, not to the
	# opening arc's teacher text, so they show in minutes 1-10 too. The rest of
	# this layer keeps the first three zones quiet as before.
	if not message.is_empty():
		hud.set_prompt(message, not _find_hands_owned())
		return
	# 526: the Star Seed plant spot names the act and the tool in hand, and it
	# shows inside the opening arc too (the walk back from the Grove is in it).
	if island.id == "meadow" and is_instance_valid(star_reward) and star_reward.visible:
		var plant_gap := explorer.position - star_reward.position
		if Vector2(plant_gap.x, plant_gap.z).length() < 3.6 and absf(plant_gap.y) < 3.0:
			if explorer.using_whisk:
				message = "Q  Stow the Leafwhisk  •  then Click: plant the Star Seed"
			else:
				# 571 (L1): "Click" only when the named click would land; otherwise
				# the pill says to turn, move closer or find a clear view first.
				named = star_target
				named_anchor = star_reward.position
				named_range = 3.6
				var plant_block: String = explorer.named_click_block(star_target, star_reward.position, 3.6)
				if plant_block.is_empty():
					message = "Click  plant the Star Seed"
				elif plant_block == "gone":
					# 574 (A2): a gone target would not take the click; no pill, no name.
					named = null
				else:
					message = IslandQuest.turn_pill(plant_block, "the Star Seed", "plant the Star Seed")
	# 526: a Starberry names itself and the button within reach, in the opening
	# arc too. "Click" is the game's word for the zap button (pad X, touch ✦).
	if message.is_empty() and island.id != "meadow" and is_instance_valid(island.berry):
		var berry_gap := explorer.position - island.berry.position
		if Vector2(berry_gap.x, berry_gap.z).length() < 4.2 and berry_gap.y < 3.2 and berry_gap.y > -1.6:
			if explorer.using_whisk:
				message = "Q  Stow the Leafwhisk  •  then Click: take the Starberry"
			else:
				# 571 (L1): "Click" only when the named click would land.
				named = _berry_target()
				named_anchor = island.berry.position
				named_range = 4.2
				var berry_block: String = explorer.named_click_block(named, island.berry.position, 4.2)
				if berry_block.is_empty():
					message = "Click  take the Starberry"
				elif berry_block == "gone":
					# 574 (A2): a gone target would not take the click; no pill, no name.
					named = null
				else:
					message = IslandQuest.turn_pill(berry_block, "the Starberry", "take the Starberry")
	# 568 (O9): the Grove Star Seed in the glade names itself like the Meadow's
	# plant spot and the Starberry. It is a clickable target in its own right
	# (`grove_story.star_target`); before 568 nothing named it, so the pill band
	# was empty at the seed. The card and the arrow stay.
	if message.is_empty() and island.id == "grove" and is_instance_valid(island.grove_story) \
			and island.grove_story.is_waiting_for_star() and is_instance_valid(island.grove_story.star):
		var seed_gap: Vector3 = explorer.position - island.grove_story.star.global_position
		if Vector2(seed_gap.x, seed_gap.z).length() < 3.6 and absf(seed_gap.y) < 3.0:
			# 571 (L5): the named target is set with the Leafwhisk out too, so the
			# seed always has its own named target behind the pill.
			named = island.grove_story.star_target
			named_anchor = island.grove_story.star.global_position
			named_range = 3.6
			if explorer.using_whisk:
				message = "Q  Stow the Leafwhisk  •  then Click: take the Star Seed"
			else:
				# 571 (L1): "Click" only when the named click would land.
				var seed_block: String = explorer.named_click_block(named, named_anchor, 3.6)
				if seed_block.is_empty():
					message = "Click  take the Star Seed"
				elif seed_block == "gone":
					# 574 (A2): a gone target would not take the click; no pill, no name.
					named = null
				else:
					message = IslandQuest.turn_pill(seed_block, "the Star Seed", "take the Star Seed")
	# 579: Mossy Puff is a named click target once the vines are free (the opening
	# asks to zap him). Before this he had no named target, so his pill said only
	# "Zap Mossy Puff" and a click had to land on the collider under the reticle;
	# now the same named rules as the Star Seed decide the pill words (reach 9 m,
	# the prompt's own reach; the child facing him within 60 degrees, the camera
	# within 30 degrees, clear line of sight) and a Click pill always lands.
	if message.is_empty() and island.id == "meadow" and not progress.ended \
			and is_instance_valid(opening) and not progress.opening_ready() \
			and progress.sunbeam_count() == 0 and opening.rescue_ready \
			and is_instance_valid(puff_target) and is_instance_valid(mossy_creature):
		var mossy_gap := explorer.position - mossy_creature.global_position
		if Vector2(mossy_gap.x, mossy_gap.z).length() < 9.0:
			if explorer.using_whisk:
				message = "Q  Stow the Leafwhisk  •  then Click: zap Mossy Puff"
			else:
				named = puff_target
				named_anchor = mossy_creature.global_position
				named_range = 9.0
				var puff_block: String = explorer.named_click_block(puff_target, named_anchor, 9.0)
				if puff_block.is_empty():
					message = "Click  zap Mossy Puff"
				elif puff_block == "gone":
					named = null
				else:
					message = IslandQuest.turn_pill(puff_block, "Mossy Puff", "zap Mossy Puff")
	if not message.is_empty():
		hud.set_prompt(message, not _find_hands_owned())
		_name_prompt(message, named, named_anchor, named_range)
		return
	if _opening_arc():
		# 523/526: the Grove Letterling rescues and the Glade story pages must
		# read from the screen alone even during the opening arc, so the quest
		# prompt stays on in those two lands. The Meadow stays quiet here as
		# before (its lantern, sunbeam and seed prompts are handled elsewhere).
		# 529: the ending prompts stay on in the opening arc too, in the same
		# order as below the arc: the Star Tree key (Meadow) and the Glade's
		# hat/shade choice posts. They were skipped here, so the child saw the
		# floating labels but no prompt pill.
		message = ""
		# 636: at the sleepy vines themselves, one plain action and one key. This
		# is the one prompt the opening arc shows in the Meadow, and only when the
		# child is standing at the vines with the Leafwhisk stowed.
		if island.id == "meadow" and is_instance_valid(opening) and not progress.opening_ready() \
				and progress.sunbeam_count() == 0 and not opening.rescue_ready \
				and not explorer.using_whisk and _at_vines(opening):
			message = "Q  Take out the Leafwhisk"
		if message.is_empty() and island.id == "meadow" and is_instance_valid(star_finale):
			message = star_finale.prompt(explorer.position)
		if message.is_empty() and island.id in ["grove", "words"] \
				and is_instance_valid(island.regional_ending):
			message = island.regional_ending.prompt(explorer.position)
		if message.is_empty() and island.id in ["grove", "words"] and is_instance_valid(island.quest):
			message = island.quest.nearby_prompt(explorer.position)
			if not message.is_empty():
				named = island.quest.prompt_target
				named_anchor = island.quest.prompt_anchor
				named_range = island.quest.prompt_range
		hud.set_prompt(message, not _find_hands_owned())
		_name_prompt(message, named, named_anchor, named_range)
		return
	if island.id == "meadow" and not progress.ended and is_instance_valid(opening) and not progress.opening_ready():
		var count := progress.sunbeam_count()
		if count == 0 and not opening.rescue_ready:
			# 636: shown only at the vines themselves, and only while the Leafwhisk
			# is stowed. One action, one key. With the whisk out the gold ring shows
			# the reach, so no second line sits in the band.
			if not explorer.using_whisk and _at_vines(opening):
				message = "Q  Take out the Leafwhisk"
		elif explorer.position.distance_to(opening.current_position()) < 9.0:
			if count == 0:
				message = "✦  Zap Mossy Puff"
			elif count == 1:
				message = "↑  Catch the sunbeam"
			elif count == 2:
				message = "✦  Zap the golden bud"
	else:
		if is_instance_valid(island.wishing_lights):
			message = island.wishing_lights.prompt(explorer.position)
		# 579: the celebration book in Lantern Hollow is a named click target too.
		# Its prompt ("Read the celebration book", within 3.7 m of the book) used
		# to name nothing, so a click could land on the reticle only. Same named
		# rules as the seed; the target is the book's post (it carries the whisk
		# meta, so the Leafwhisk can still read the book).
		if not message.is_empty() and message.contains("Read the celebration book") \
				and is_instance_valid(island.wishing_lights.page_post):
			var book_anchor: Vector3 = island.wishing_lights.book.global_position
			named = island.wishing_lights.page_post
			named_anchor = book_anchor
			named_range = 3.7
			var book_block: String = explorer.named_click_block(named, named_anchor, 3.7)
			# 587: close to the book in third person the child-facing-to-anchor
			# rule can fail (block "turn") while the reticle ray is on the page
			# post and one press already opens the book. The pill must match the
			# press: when the press would open the book now, name the click and
			# never ask to turn. A case where the press cannot open it (for
			# example the back is turned) keeps the turn hint. Aim rules are
			# unchanged; only the words follow the press's real target.
			var book_press_opens: bool = explorer.current_target == named and not explorer.aim_blocked
			if book_block == "gone":
				named = null
				message = ""
			elif book_block.is_empty() or book_press_opens:
				message = "Click  read the celebration book"
			else:
				message = IslandQuest.turn_pill(book_block, "the celebration book", "read the celebration book")
		# 540 (D26): the counting wheel stand (0, 18) and the sluice handle (3.7, 16.7)
		# are 3.9 m apart, so the sluice's 3.4 m prompt and the wheel's 5 m prompt
		# overlap on the wheel's east side. The sluice line ("Repair the wheel to move
		# this handle") was asked first and won there even with the reticle on the
		# wheel, where a click fits a paddle. Now the target under the reticle wins:
		# with the reticle on the quest's own target the quest prompt is asked first.
		var reticle_on_quest := is_instance_valid(island.quest) and is_instance_valid(island.quest.target_zap) \
				and explorer.current_target == island.quest.target_zap
		if message.is_empty() and reticle_on_quest:
			message = island.quest.nearby_prompt(explorer.position)
			if not message.is_empty():
				named = island.quest.prompt_target
				named_anchor = island.quest.prompt_anchor
				named_range = island.quest.prompt_range
		if message.is_empty() and is_instance_valid(island.sluice):
			message = island.sluice.prompt(explorer.position)
		if message.is_empty() and is_instance_valid(star_finale):
			message = star_finale.prompt(explorer.position)
		if message.is_empty() and is_instance_valid(island.regional_ending):
			message = island.regional_ending.prompt(explorer.position)
		if message.is_empty() and is_instance_valid(island.quest):
			message = island.quest.nearby_prompt(explorer.position)
			if not message.is_empty():
				named = island.quest.prompt_target
				named_anchor = island.quest.prompt_anchor
				named_range = island.quest.prompt_range
		if message.is_empty() and island.id == "meadow" and is_instance_valid(station):
			if station.solved and explorer.position.distance_to(station.position) < 7.0:
				message = "↻  Play again"
		if message.is_empty():
			var nearest := island.nearest_lesson(explorer.position)
			if nearest and nearest.solved and explorer.position.distance_to(nearest.position) < 7.0:
				message = "↻  Play again"
			# The opening arc uses the warm prop cue instead of the old
			# "Zap a sign" line. That sentence was the clearest surviving piece
			# of worksheet UI in the first ten minutes.
			elif island.id not in ["meadow", "grove", "words"] and nearest and not nearest.solved and explorer.position.distance_to(nearest.position) < 7.0:
				message = "✦  Zap a sign"
	# 545: the world's prompt update holds a prompt that clears for the press
	# window (see `hud.set_prompt`); a plain `set_prompt("")` still clears at once.
	# When the travel veil owns the hands (the child has left the zone), the
	# prompt goes at once and is not held.
	hud.set_prompt(message, not _find_hands_owned())
	_name_prompt(message, named, named_anchor, named_range)


## 553: hand the explorer the target the pill names, when it names one.
## 555: with the pill's own reach anchor and range so the explorer can check
## the child is still inside it. Otherwise the name is cleared.
func _name_prompt(message: String, named: ZapTarget, anchor := Vector3.ZERO, range_m := 0.0) -> void:
	if not is_instance_valid(explorer):
		return
	if not message.is_empty() and named != null:
		explorer.name_prompt_target(named, anchor, range_m)
	else:
		explorer.clear_prompt_target()


func _berry_target() -> ZapTarget:
	if not is_instance_valid(island) or not is_instance_valid(island.berry):
		return null
	for child in island.berry.get_children():
		if child is ZapTarget:
			return child
	return null


func _opening_arc() -> bool:
	# One explicit opening-session owner: Honey's ask arms it, and only the lit
	# lantern ends it. Solving a lesson on the way does not re-enable teacher
	# text, and a normal campaign save that never heard the ask stays normal.
	return island.id in ["meadow", "grove", "words"] \
		and not progress.story.get("star-lantern-lit", false) \
		and progress.story.get("opening-lantern-ask", false)


func _protect_handoff(seconds: float) -> void:
	handoff_quiet = maxf(handoff_quiet, seconds)


func _frame_opening_destination() -> void:
	# Put the destination in the middle of the first frame: the lantern was
	# visible but clipped at the upper-left edge, so the child had to hunt for
	# the one thing the opening is about. This is only the initial gaze; input
	# takes over immediately and movement is unchanged.
	if not is_instance_valid(explorer):
		return
	if is_instance_valid(island) and island.id == "meadow":
		# 490: load facing the hub axis (the Star Tree and the ring of land
		# arches), not 29 degrees off-axis at the opening lantern alone. The
		# lantern now sits 29 degrees left of centre, still on screen.
		var here := explorer.global_position
		explorer.rotation.y = atan2(here.x, here.z - 4.0)
		explorer.camera.rotation.x = 0.0
		return
	if not is_instance_valid(star_lantern):
		return
	var at: Vector3 = star_lantern.destination_world_position()
	explorer.rotation.y = atan2(-(at.x - explorer.global_position.x), -(at.z - explorer.global_position.z))
	var eye := explorer.camera.global_position
	var flat := Vector2(at.x - eye.x, at.z - eye.z).length()
	explorer.camera.rotation.x = clampf(atan2(at.y - eye.y, maxf(flat, 0.01)), -1.2, 1.2)


func _migrate_opening_ask() -> void:
	# Builds before the explicit flag could save a child mid-opening. If that
	# save has already reached the beams (or the storybook wick) and has not
	# solved a lesson, infer the same opening state once and persist it. Normal
	# campaign saves have moved past the shape lesson, so they stay normal.
	if progress.story.get("opening-lantern-ask", false) or progress.story.get("star-lantern-lit", false):
		return
	if not progress.solved.is_empty():
		return
	if not progress.opening_ready() and not progress.story.get("star-wick", false):
		return
	progress.story["opening-lantern-ask"] = true
	progress.write()


func _guide(speak := true, from_replay := false) -> void:
	if _opening_arc() and island.id != "words":
		return
	var line: Array
	var at := explorer.position
	if island.id == "hollow":
		var next := island.wishing_lights.guide(at)
		navigation = next.get("at", Vector3(0, 0, 6))
		line = next.get("line", catalog.lines.hollow)
	elif island.id == "meadow":
		if progress.ended:
			navigation = _guide_to_arch("hollow")
			line = catalog.finale.lines.home if progress.wishing_lights_complete() else catalog.finale.lines.invite
		elif _carrying_seed():
			navigation = star_reward.global_position if is_instance_valid(star_reward) else Vector3(0, 0, 11.0)
			line = catalog.finale.lines.seed_carried
		elif not progress.opening_ready() and progress.stars.is_empty() and not progress.island_unlocked("grove"):
			navigation = opening.current_position() if is_instance_valid(opening) else Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z)
			line = opening.guide_line() if is_instance_valid(opening) else catalog.lines.explore
		elif progress.stars.size() == catalog.star_order.size():
			navigation = Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z)
			line = catalog.lines.wake
		else:
			navigation = _guide_to_arch(progress.next_island())
			line = catalog.lines.arches
	elif is_instance_valid(island.return_lantern):
		navigation = island.return_lantern.global_position
		line = catalog.finale.lines.return_lantern
	elif is_instance_valid(island.grove_story) and island.grove_story.is_waiting_for_star():
		navigation = island.grove_story.star.global_position
		line = catalog.finale.lines.seed_revealed
	elif progress.stars.has(island.id) or (island.id == "grove" and _carrying_seed()):
		navigation = _guide_to_arch("meadow")
		line = catalog.lines.home
	elif is_instance_valid(island.berry):
		navigation = island.berry.position
		line = island.quest.definition.berry_unlock.line if progress.adventure_berry_ready(island.id) else catalog.lines.collect
	elif is_instance_valid(island.sluice) and island.quest.complete and not island.sluice.is_open:
		navigation = island.sluice.global_position
		line = island.sluice.spec.get("ready", catalog.lines.explore)
	elif is_instance_valid(island.regional_ending) and island.regional_ending.pending():
		navigation = island.regional_ending.global_position
		line = island.regional_ending.spec.ready
	elif is_instance_valid(island.quest) and not island.quest.complete:
		navigation = island.quest.navigation_target(at)
		line = island.quest.definition.get("guide", catalog.lines.explore)
	else:
		var lesson := island.next_lesson(at)
		navigation = lesson.position if lesson else Vector3.ZERO
		line = catalog.lines.explore
	guide_time = 5.0
	if speak:
		# 593 (item 7): R on the same guide line inside the hold keeps the line
		# on screen and never restarts its clip (578 walk: twice in 4 s).
		if from_replay and line.size() >= 2:
			var now := Time.get_ticks_msec()
			if str(line[1]) == _replay_guide_text and now - _replay_guide_msec < REPLAY_GUIDE_HOLD_MS:
				_replay_guide_msec = now
				return
			_replay_guide_text = str(line[1])
			_replay_guide_msec = now
		_record(line)


## 526: a Leafwhisk swing at the Star Seed plant spot is answered, not silent:
## the caption says the spot needs the Starbolt and which key switches to it
## (529: Q, the `tool` action). Fires once per swing and at most once every 5 s;
## the blaster still plants it.
func _tick_plant_whisk(delta: float) -> void:
	plant_whisk_note = maxf(0.0, plant_whisk_note - delta)
	if not is_instance_valid(explorer) or not is_instance_valid(island) or island.id != "meadow":
		return
	var swing: float = explorer.whisk_swing
	var rising := swing > plant_whisk_swing + 0.15
	plant_whisk_swing = swing
	if not rising or plant_whisk_note > 0.0 or not is_instance_valid(star_reward) or not star_reward.visible:
		return
	var gap := explorer.position - star_reward.position
	if Vector2(gap.x, gap.z).length() > 3.8 or absf(gap.y) > 3.0:
		return
	var facing := -explorer.camera.global_transform.basis.z
	if facing.dot((star_reward.global_position - explorer.camera.global_position).normalized()) < 0.72:
		return
	plant_whisk_note = 5.0
	# 529: Q is the input action `tool`, the one that switches tools (F is
	# `puff`, the wind puff). The caption names the key the code reads.
	_record(["", "The Star Seed needs the Starbolt. Press Q to switch."])


func _guide_to_arch(destination: String) -> Vector3:
	for portal in island.portals:
		if portal.get_meta("destination", "") == destination:
			return portal.global_position
	return explorer.global_position


func _carrying_seed() -> bool:
	return progress.story.has("star-shard") and not progress.story.has("star-planted")


func _refresh_status() -> void:
	# The fifth star is earned mid-session. The finale is built once at boot, so
	# without this the one scene the whole mystery exists for never arms for the
	# child who just finished the path.
	if is_instance_valid(star_finale):
		star_finale.refresh()
	if is_instance_valid(island) and is_instance_valid(hud):
		var fp = island.get("fun_pass")
		hud.sync_pickup_tally(island.id, int(fp.taken_count) if is_instance_valid(fp) else 0)
	var chapter: Dictionary = island.definition.get("chapter", {})
	var title: String = "%s  •  %s" % [chapter.get("title", island.definition.name), island.definition.name]
	var count := progress.stars.size()
	if workshop:
		workshop.refresh()
	explorer.rainbow = progress.upgrades.has("rainbow")
	if market:
		market._refresh()
	var goal := "Follow the glowing arches"
	if island.id == "hollow":
		goal = island.wishing_lights.objective()
	elif progress.ended and island.id == "meadow":
		if not progress.wishing_lights_complete():
			goal = "Follow the moon lanterns to Lantern Hollow"
		elif progress.festival_ready():
			goal = "The whole hollow is singing"
		else:
			goal = "Light the return lanterns  •  %d / %d" % [progress.lantern_count(), catalog.star_order.size()]
	elif progress.ended:
		goal = "Find and light the return lantern" if is_instance_valid(island.return_lantern) else "Explore or return through the meadow arch"
	elif island.id == "meadow" and count == catalog.star_order.size():
		goal = "Turn the key at the Star Tree"
	elif island.id == "meadow":
		if _carrying_seed():
			goal = "Plant the golden Seed at the Star Tree"
		elif not progress.opening_ready() and progress.stars.is_empty() and not progress.island_unlocked("grove"):
			goal = "%s  •  %d / 3 sunbeams" % [opening.objective_text() if is_instance_valid(opening) else "Wake the Star Tree", progress.sunbeam_count()]
		else:
			var next_id := progress.next_island()
			if not next_id.is_empty():
				goal = "Next: %s  •  %d / %d Starberries" % [catalog.zones[next_id].name, count, catalog.star_order.size()]
	elif island.id != "meadow":
		var solved_count := 0
		for lesson: Dictionary in island.definition.stations:
			if progress.solved.has(lesson.id):
				solved_count += 1
		goal = "%d / %d signs" % [solved_count, island.definition.stations.size()]
		if is_instance_valid(island.grove_story) and island.grove_story.is_waiting_for_star():
			goal = "Find the Star Seed beyond the Sun Arch"
		elif progress.stars.has(island.id) or (island.id == "grove" and _carrying_seed()):
			goal = "Return through the meadow arch"
		elif is_instance_valid(island.berry):
			goal = "Find the Starberry"
		elif is_instance_valid(island.sluice) and island.quest.complete and not island.sluice.is_open:
			goal = "Pull the sluice handle"
		elif is_instance_valid(island.regional_ending) and island.regional_ending.pending():
			goal = island.regional_ending.spec.goal
		elif is_instance_valid(island.quest) and not island.quest.complete:
			goal = island.quest.objective_text()
	hud.complete = station.solved and island.id == "meadow"
	hud.set_adventure(title, goal, count, progress.sparkles())
	# Opening-arc goal is diegetic: the lantern on the horizon, the wick in the
	# storybook and Honey's changing lines. The card returns in the later zones.
	hud.adventure_hidden = island.id in ["meadow", "grove", "words"]
	if island.id == "meadow":
		hud.set_opening(progress.sunbeam_count(), 3)
	_refresh_first_guide()
	hud.set_tool(explorer.using_whisk, progress.bundles)
	if is_instance_valid(island):
		var opened := island.refresh_portals()
		if not opened.is_empty():
			if is_instance_valid(sound):
				sound.effect("win")
			if is_instance_valid(island.honey):
				island.honey.cheer(1.4)


## The terrain height under a point, and only the terrain. A plain first hit can
## be the child's own body at the spawn or the Star Tree's collider at (0, 4),
## where it returned 9.9 m and lifted the golden bud 10 m above the tree. Skip
## every collider that is not ground and ask again.
func _ground_at(x: float, z: float) -> float:
	return GroundProbe.height(self, x, z)


## 495: keep the first-puzzle guide card, prompt and edge arrow in step with
## the opening. Active in the Meadow hub only: until the third sunbeam, then
## for 30 s while it points at the first land arch (Letterleaf Grove).
func _refresh_first_guide() -> void:
	if not is_instance_valid(hud) or not is_instance_valid(island):
		return
	if island.id == "grove":
		_refresh_grove_guide()
		return
	if island.id == "words":
		_refresh_words_guide()
		return
	if island.id == "meadow":
		_refresh_meadow_guide()
		return
	hud.set_first_guide(false, "", "", "", "", Vector3.INF, false)


## 495/526: the Meadow task card. Until the third sunbeam, and through the 30 s
## open-lands window, it keeps the original opening guide text; after that, and
## whenever the child carries the Star Seed, it carries the Meadow's own goal:
## plant the seed, then visit the next land (or turn the key, or the ending).
func _refresh_meadow_guide() -> void:
	if not is_instance_valid(hud) or not is_instance_valid(island):
		return
	if island.id != "meadow" or not is_instance_valid(opening):
		hud.set_first_guide(false, "", "", "", "", Vector3.INF, false)
		return
	var count := progress.stars.size()
	var total := catalog.star_order.size()
	var objective := ""
	var step := "Starberries %d/%d" % [count, total]
	var prompt := ""
	var target := Vector3.INF
	var arrow := false
	var opening_phase := not progress.opening_ready() and progress.stars.is_empty() and not progress.island_unlocked("grove")
	if _carrying_seed():
		objective = "Plant the Star Seed at the Star Tree"
		step = "Star Seed 1/1"
		if is_instance_valid(star_reward):
			target = star_reward.global_position + Vector3.UP * 0.8
			arrow = true
	elif progress.ended:
		if not progress.wishing_lights_complete():
			objective = "Follow the moon lanterns to Lantern Hollow"
			target = _guide_to_arch("hollow") + Vector3.UP * 2.0
			arrow = true
		elif progress.festival_ready():
			objective = "The whole hollow is singing"
		else:
			objective = "Light the return lanterns"
			step = "Lanterns %d/%d" % [progress.lantern_count(), total]
			target = _guide_to_arch("hollow") + Vector3.UP * 2.0
			arrow = true
	elif count == total:
		objective = "Turn the key at the Star Tree"
		step = "Starberries %d/%d" % [total, total]
		target = Vector3(MeadowWorld.STAR_TREE_X, 6.2, MeadowWorld.STAR_TREE_Z - 0.4)
		arrow = true
	elif opening_phase or (progress.opening_ready() and first_guide_lands_time > 0.0):
		objective = opening.guide_objective()
		step = opening.guide_step_text()
		prompt = opening.guide_prompt()
		if progress.opening_ready():
			target = _guide_to_arch("grove") + Vector3.UP * 2.0
		else:
			# 579: point the edge arrow at the task itself (the vines, or Mossy Puff
			# once he is free), not at the marker 7.8 m above the vines. From the
			# spawn the arrow now runs along the ground toward the golden beam.
			target = opening.current_position() + Vector3.UP * 1.2
		arrow = true
	else:
		var next_id := progress.next_island()
		if next_id.is_empty():
			objective = "Explore Sunbeam Meadow"
		else:
			objective = "Visit %s" % str(catalog.zones[next_id].name)
			target = _guide_to_arch(next_id) + Vector3.UP * 2.0
			arrow = true
	hud.set_first_guide(true, "Sunbeam Meadow", objective, step, prompt, target, arrow)


## 526: the Storysong Glade task card, in the Grove card's style: a plain goal
## line, live page progress and the edge arrow to the next page, the Story Stage
## or the Starberry. It shows during the opening arc too.
func _refresh_words_guide() -> void:
	if not is_instance_valid(hud) or not is_instance_valid(island):
		return
	var quest = island.quest
	if not is_instance_valid(quest) or quest.kind != "story":
		hud.set_first_guide(false, "", "", "", "", Vector3.INF, false)
		return
	var total: int = quest.item_specs.size()
	var found: int = quest.placed.size() + (0 if quest.carrying.is_empty() else 1)
	var objective := "Find 3 story pages"
	var step := "Pages %d/%d" % [found, total]
	var target := Vector3.INF
	var arrow := false
	if quest.complete:
		if is_instance_valid(island.berry):
			objective = "Find the Starberry"
			target = island.berry.global_position
			arrow = true
		elif progress.stars.has("words"):
			objective = "Return through the meadow arch"
			target = _guide_to_arch("meadow") + Vector3.UP * 2.0
			arrow = true
		else:
			objective = "Explore Storysong Glade"
	elif not quest.carrying.is_empty():
		objective = "Carry the %s page to the Story Stage" % quest.carrying_label()
		if is_instance_valid(quest.target_node):
			target = quest.target_node.global_position + Vector3.UP * 1.2
			arrow = true
	else:
		var next_id: String = QuestRules.next_story_page(quest.definition, quest.placed)
		if not next_id.is_empty() and quest.item_nodes.has(next_id):
			var node: Node3D = quest.item_nodes[next_id]
			if is_instance_valid(node):
				target = node.global_position + Vector3.UP * 1.1
				arrow = true
	hud.set_first_guide(true, "Storysong Glade", objective, step, "", target, arrow)


func _speech_busy() -> bool:
	return voice.playing or not line_queue.is_empty() or not queued_recording.is_empty() \
		or not ending_pending.is_empty() \
		or (is_instance_valid(hud) and hud.caption_card.visible)


## 523: the Grove task card in the same guide style as the Meadow card: the
## goal in plain words and live Letter progress, readable without sound. It
## also drives the edge arrow to the next sleeping Letterling (or the Sun Arch
## / Star Seed / home arch), so the next rescue can be found from the screen.
func _refresh_grove_guide() -> void:
	if not is_instance_valid(hud) or not is_instance_valid(island):
		return
	var quest = island.quest
	var story = island.grove_story
	if not is_instance_valid(quest) or quest.kind != "letters":
		hud.set_first_guide(false, "", "", "", "", Vector3.INF, false)
		return
	var total: int = quest.item_specs.size()
	var found: int = quest.placed.size() + (0 if quest.carrying.is_empty() else 1)
	var objective := "Explore Letterleaf Grove"
	var step := "Letters %d/%d" % [found, total]
	var target := Vector3.INF
	var arrow := false
	if quest.complete:
		if is_instance_valid(story) and story.is_waiting_for_star() and is_instance_valid(story.star):
			objective = "Find the Star Seed beyond the Sun Arch"
			target = story.star.global_position + Vector3.UP
			arrow = true
		elif progress.stars.has("grove") or _carrying_seed():
			objective = "Return through the Sunbeam Meadow arch"
			target = _guide_to_arch("meadow") + Vector3.UP * 2.0
			arrow = true
	elif not quest.carrying.is_empty():
		objective = "Carry the letter %s to the Sun Arch" % quest.carrying_label()
		if is_instance_valid(quest.target_node):
			target = quest.target_node.global_position + Vector3.UP * 1.15
			arrow = true
	else:
		objective = "Find 3 letters and open the Sun Arch"
		var next_id: String = quest.next_letter_id()
		if not next_id.is_empty() and is_instance_valid(story) and story.entries.has(next_id):
			var node: Node3D = story.entries[next_id].node
			if is_instance_valid(node):
				target = node.global_position + Vector3.UP * 0.85
				arrow = true
	hud.set_first_guide(true, "Letterleaf Grove", objective, step, "", target, arrow)


func _tick_first_guide(delta: float) -> void:
	if is_instance_valid(island) and is_instance_valid(hud) and island.id in ["grove", "words"]:
		if island.id == "grove":
			_refresh_grove_guide()
		else:
			_refresh_words_guide()
		return
	if not is_instance_valid(island) or island.id != "meadow" or not is_instance_valid(opening):
		if is_instance_valid(hud) and hud.guide_active:
			hud.set_first_guide(false, "", "", "", "", Vector3.INF, false)
		return
	if first_guide_lands_time > 0.0:
		first_guide_lands_time = maxf(0.0, first_guide_lands_time - delta)
	# The one-time controls line waits behind the lantern and Moss speech so it
	# never cuts or repeats over them, then stays as the small guide prompt.
	if first_guide_hint_pending and not _speech_busy() and not progress.opening_ready():
		first_guide_hint_pending = false
		hud.show_hint(opening.guide_intro_line(), 7.0)
		progress.story["first-guide-intro"] = true
		progress.write()
	elif first_guide_lands_hint_pending and not _speech_busy():
		first_guide_lands_hint_pending = false
		hud.show_hint(opening.lands_open_line(), 7.0)
	_refresh_first_guide()


func _on_rescue_cleared() -> void:
	if is_instance_valid(mossy_creature):
		mossy_creature.react("celebrate", 2.4)
		mossy_creature.set_mood(StorybookCreature.Mood.HAPPY)
	_send_mossy_home()
	# 509: the vine job is done. Put the Leafwhisk away so the hand holds the
	# Starbolt that the card now asks for ("Zap Mossy Puff to wake the sunbeam");
	# a click with the Leafwhisk out only swings it and zaps nothing.
	if is_instance_valid(explorer) and explorer.using_whisk:
		explorer._switch_tool()
	puff_target.collision_layer = 2
	honey_sneeze = 0.7
	if is_instance_valid(island) and is_instance_valid(island.honey):
		island.honey.cheer(1.2)
	var line: Array = catalog.zones["meadow"].opening.get("mossy", [])
	# 380: the instruction to zap Mossy is the reward of the hold that just
	# freed him, so it takes the channel at once instead of waiting behind a
	# story line (where the next tool switch dropped it).
	var reward := SpeechPolicy.forced(line)
	if not (_opening_arc() and voice.playing and _is_protected_opening_clip(_voice_stream_id()) and _defer_opening_line(reward)):
		_record(reward)
	_refresh_status()


func _style_star_tree() -> void:
	# The Alpha 2 placeholder tree still ships inside the meadow scene and its
	# flat board branches read as a beach umbrella over the modelled Star Tree,
	# so the placeholder is switched off instead of recoloured.
	var legacy: Array[String] = ["wish-tree-static", "wish-tree-static2", "Mesh3", "Mesh4", "Mesh5", "Mesh6", "Mesh7"]
	for name in legacy:
		var piece := find_child(name, true, false) as MeshInstance3D
		if piece:
			piece.visible = false


## The Meadow's one "go somewhere" prop: a worn path, edge stones, a tall
## breathing beacon at the Grove arch, and a crest that opens the camera once.
## Built for every child, not only after the gate: the walk out of the Meadow is
## the first place the game asks them to choose a direction.
func _add_route_lure(portal: Vector3, gate_yaw := 0.0) -> void:
	var here := AdventureContent.vec(catalog.zones["meadow"].spawn)
	var lure := MeadowRouteLure.new()
	lure.name = "MeadowRouteLure"
	lure.setup(self, portal, Vector3(here.x, _ground_at(here.x, here.z), here.z), gate_yaw)
	add_child(lure)
	meadow_extras.append(lure)


func _add_grove_trail(portal: Vector3) -> void:
	grove_trail = Node3D.new()
	add_child(grove_trail)
	meadow_extras.append(grove_trail)
	var gold := Scenery.material(Color("#ffd98b"), 1.1)
	for i in 13:
		var t := float(i) / 12.0
		var at := Vector3(MeadowWorld.STAR_TREE_X, _ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z) + 0.35, MeadowWorld.STAR_TREE_Z).lerp(portal + Vector3.UP * 0.45, t)
		at.y = _ground_at(at.x, at.z) + 0.45
		var mote := Scenery.orb(grove_trail, 0.20, at + Vector3.UP * 0.22, gold)
		mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grove_trail.visible = false


func _limb(parent: Node3D, from: Vector3, to: Vector3, radius: float, surface: Material) -> void:
	var span := to - from
	if span.length() < 0.01:
		return
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.35
	mesh.bottom_radius = radius
	mesh.height = span.length()
	mesh.radial_segments = 8
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = surface
	parent.add_child(node)
	node.position = (from + to) * 0.5
	node.look_at_from_position(node.position, to, Vector3.UP if absf(span.normalized().y) < 0.98 else Vector3.FORWARD)
	node.rotate_object_local(Vector3.RIGHT, PI * 0.5)


## Honey's private corner: a twig nest tucked under a Star Tree bough. It is
## present from the first visit so exploration can find it before the finale,
## and the warm light stays on after the page is earned. Nothing here adds a
## landmark branch; it is a character prop with one ZapTarget and a story page.
func _add_honey_nest() -> void:
	honey_nest = Node3D.new()
	honey_nest.name = "HoneyNest"
	honey_nest.position = Vector3(MeadowWorld.STAR_TREE_X + 2.8, 2.52, MeadowWorld.STAR_TREE_Z + 1.6)
	add_child(honey_nest)
	var twig := Scenery.material(Color("#6b4933"), 0.0)
	var bark := Scenery.material(Color("#76543a"), 0.0)
	# A short bough carries the nest out of the trunk so its silhouette reads
	# against the sky instead of disappearing into the crown.
	# Local to the nest so the hub activation owner hides the bough with it.
	_limb(honey_nest, Vector3(-2.1, -0.57, -0.9), Vector3(0, -0.10, 0), 0.18, bark)
	# Three shrinking rings make a woven bowl instead of a single hoop. The
	# radial twigs are the basket; the rings are only its courses.
	Scenery.ring(honey_nest, 0.48, 0.085, Vector3(0, 0, 0), twig)
	Scenery.ring(honey_nest, 0.37, 0.060, Vector3(0, -0.13, 0), twig)
	Scenery.ring(honey_nest, 0.22, 0.045, Vector3(0, -0.25, 0), twig)
	var twigs: Array[Transform3D] = []
	for i in 9:
		var angle := TAU * float(i) / 9.0
		var lip := Vector3(cos(angle) * 0.43, -0.02, sin(angle) * 0.43)
		var heart := Vector3(cos(angle + 0.4) * 0.07, -0.31, sin(angle + 0.4) * 0.07)
		twigs.append(_twig_transform(lip, heart, 0.045))
	# A few ends stick out of the bowl and break the machine-made silhouette.
	for i in 7:
		var angle := TAU * float(i) / 7.0 + 0.19
		var from := Vector3(cos(angle) * 0.44, -0.01, sin(angle) * 0.44)
		var to := Vector3(cos(angle) * 0.58, 0.075 + float(i % 3) * 0.035, sin(angle) * 0.58)
		twigs.append(_twig_transform(from, to, 0.033))
	_add_twig_bundle(twigs, twig)
	# Moss gathered around the bough makes the nest sit in the tree rather than
	# hover on a bare stick.
	for i in 2:
		var moss := Scenery.orb(honey_nest, 0.20 + i * 0.04, Vector3(-1.08 + i * 0.42, -0.19 - i * 0.02, -0.30 + i * 0.10), Scenery.material(Color("#6f8a4d"), 0.0))
		moss.scale = Vector3(1.5, 0.45, 1.15)
		moss.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cushion := Scenery.orb(honey_nest, 0.19, Vector3(0, -0.26, 0), Scenery.material(Color("#7a4c31"), 0.12))
	cushion.scale = Vector3(1.0, 0.34, 1.0)
	var keepsake := Scenery.orb(honey_nest, 0.075, Vector3(-0.12, -0.10, 0.04), Scenery.material(Color("#8bc7c2"), 0.65))
	keepsake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var spark := Scenery.material(Color("#ffe6a1"), 1.35)
	honey_nest_glow = Scenery.orb(honey_nest, 0.105, Vector3(0, -0.04, 0), spark)
	honey_nest_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var halo := Scenery.material(Color(1.0, 0.84, 0.50, 0.15))
	halo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo.emission_enabled = true
	halo.emission = Color("#ffd889")
	halo.emission_energy_multiplier = 0.8
	honey_nest_halo = Scenery.orb(honey_nest, 0.62, Vector3(0, 0.02, 0), halo)
	honey_nest_halo.scale = Vector3(1.0, 0.55, 1.0)
	honey_nest_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var page_mesh := BoxMesh.new()
	page_mesh.size = Vector3(0.34, 0.018, 0.25)
	honey_nest_page = Scenery.place(honey_nest, page_mesh, Vector3(0.04, 0.35, -0.01), Scenery.material(Color("#fff1c9"), 0.42))
	honey_nest_page.rotation = Vector3(-1.12, 0.35, 0.04)
	honey_nest_page.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	honey_nest_light = OmniLight3D.new()
	honey_nest.add_child(honey_nest_light)
	honey_nest_light.position = Vector3(0, 0.18, 0)
	honey_nest_light.light_color = Color("#ffd58a")
	honey_nest_light.omni_range = 3.4
	honey_nest_motes = CPUParticles3D.new()
	honey_nest.add_child(honey_nest_motes)
	honey_nest_motes.position = Vector3(0, 0.05, 0)
	honey_nest_motes.amount = 10
	honey_nest_motes.lifetime = 2.2
	honey_nest_motes.local_coords = false
	honey_nest_motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	honey_nest_motes.emission_sphere_radius = 0.28
	honey_nest_motes.direction = Vector3.UP
	honey_nest_motes.spread = 42.0
	honey_nest_motes.gravity = Vector3(0, -0.10, 0)
	honey_nest_motes.initial_velocity_min = 0.10
	honey_nest_motes.initial_velocity_max = 0.35
	honey_nest_motes.scale_amount_min = 0.25
	honey_nest_motes.scale_amount_max = 0.55
	honey_nest_motes.color = Color("#ffe1a0")
	var mote_mesh := SphereMesh.new()
	mote_mesh.radius = 0.035
	mote_mesh.height = 0.07
	mote_mesh.radial_segments = 5
	mote_mesh.rings = 3
	mote_mesh.material = Scenery.material(Color("#fff0b1"), 1.5)
	honey_nest_motes.mesh = mote_mesh
	honey_nest_target = ZapTarget.new(Vector3(1.35, 1.25, 1.35))
	honey_nest_target.name = "HoneyNestTarget"
	honey_nest_target.position = Vector3(0, 0.06, 0)
	honey_nest.add_child(honey_nest_target)
	honey_nest_target.zapped.connect(_zap_honey_nest)
	_refresh_honey_nest()


## All sixteen twig rods share one MultiMesh, so the character prop costs one
## draw call for the basket instead of sixteen separate MeshInstance3D nodes.
func _twig_transform(from: Vector3, to: Vector3, radius: float) -> Transform3D:
	var span := to - from
	var length := span.length()
	if length < 0.001:
		return Transform3D(Basis(), from)
	var axis_y := span / length
	var reference := Vector3.UP if absf(axis_y.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
	var axis_x := reference.cross(axis_y).normalized()
	var axis_z := axis_x.cross(axis_y).normalized()
	var thickness := radius / 0.04
	return Transform3D(Basis(axis_x * thickness, axis_y * length, axis_z * thickness), (from + to) * 0.5)


func _add_twig_bundle(twigs: Array[Transform3D], surface: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.04
	mesh.bottom_radius = 0.04
	mesh.height = 1.0
	mesh.radial_segments = 5
	mesh.material = surface
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = twigs.size()
	for i in twigs.size():
		batch.set_instance_transform(i, twigs[i])
	batch.custom_aabb = AABB(Vector3(-0.70, -0.42, -0.70), Vector3(1.40, 0.82, 1.40))
	var bundle := MultiMeshInstance3D.new()
	bundle.name = "NestTwigs"
	bundle.multimesh = batch
	honey_nest.add_child(bundle)


func _refresh_honey_nest() -> void:
	var found: bool = progress.story_pages.has(AdventureSave.STORY_PAGE_HONEY_NEST)
	honey_nest_page_ready = found
	if is_instance_valid(honey_nest_glow):
		var glow_mat := honey_nest_glow.material_override as StandardMaterial3D
		if glow_mat != null:
			glow_mat.emission_energy_multiplier = 1.75 if found else 0.55
	if is_instance_valid(honey_nest_halo):
		honey_nest_halo.visible = found
	if is_instance_valid(honey_nest_page):
		honey_nest_page.visible = found
	if is_instance_valid(honey_nest_light):
		honey_nest_light.light_energy = 1.05 if found else 0.0
	if is_instance_valid(honey_nest_motes):
		honey_nest_motes.visible = found
		honey_nest_motes.emitting = found and not explorer.reduced_motion


func _zap_honey_nest() -> void:
	if not honey_nest_page_ready:
		progress.story_pages[AdventureSave.STORY_PAGE_HONEY_NEST] = true
		progress.story[AdventureSave.STORY_PAGE_HONEY_NEST] = true
		progress.write()
		_refresh_honey_nest()
		if is_instance_valid(sound):
			sound.effect("coin")
		if is_instance_valid(island) and is_instance_valid(island.honey):
			island.honey.perform("warm", 4.0)
			honey_nest_hold_target = honey_nest.global_position + Vector3(-0.95, 0.48, 1.15)
			island.honey.hold_at = honey_nest_hold_target
			get_tree().create_timer(4.2).timeout.connect(_release_honey_nest.bind(honey_nest_hold_target))
	# Re-zapping replays the caption but never pays a second page.
	_record(HONEY_NEST_LINE)


func _release_honey_nest(target: Vector3) -> void:
	# A later festival or finale hold may own Honey's attention now; only release
	# the exact nest hold this timer created.
	if is_instance_valid(island) and is_instance_valid(island.honey) and island.honey.hold_at.is_equal_approx(target):
		island.honey.hold_at = Vector3.INF
		honey_nest_hold_target = Vector3.INF


func _honey_nest_tick(_delta: float) -> void:
	if not is_instance_valid(honey_nest_light) or not honey_nest_page_ready:
		return
	var calm := explorer.reduced_motion
	if is_instance_valid(honey_nest_motes):
		honey_nest_motes.emitting = not calm
	if is_instance_valid(honey_nest_page):
		honey_nest_page.rotation.y = 0.35 if calm else 0.35 + sin(clock * 0.85) * 0.20
	honey_nest_light.light_energy = 1.05 if calm else 1.10 + sin(clock * 2.1) * 0.08


func _add_tree_sockets() -> void:
	sockets = Node3D.new()
	add_child(sockets)
	sockets.position = Vector3(MeadowWorld.STAR_TREE_X, _ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z + 1.4) + 0.9, MeadowWorld.STAR_TREE_Z + 1.4)
	var rose := Scenery.material(Color("#ff83aa"), 0.86)
	for i in catalog.star_order.size():
		var at := Vector3((i - 2) * 1.45, 1.85, 0)
		Scenery.orb(sockets, 0.29, at, rose)
	_add_tree_crown()
	_style_star_tree()
	tree_light = OmniLight3D.new()
	add_child(tree_light)
	meadow_extras.append(tree_light)
	tree_light.position = Vector3(MeadowWorld.STAR_TREE_X, 5.8, MeadowWorld.STAR_TREE_Z)
	tree_light.light_color = Color("#ffd09c")
	tree_light.light_energy = 3.0
	tree_light.omni_range = 25.0


func _add_tree_crown() -> void:
	var crown := Node3D.new()
	crown.position = Vector3(MeadowWorld.STAR_TREE_X, 4.7, MeadowWorld.STAR_TREE_Z)
	add_child(crown)
	meadow_extras.append(crown)
	var glow := Scenery.material(Color("#ffe6a6"), 1.4)
	var soft := Scenery.material(Color("#fff4cf"), 0.55)
	tree_crown = crown
	for i in 34:
		var angle := i * 2.399963
		var ring := 1.1 + float(i % 5) * 0.42
		var tilt := float(i % 7) / 7.0
		var at := Vector3(cos(angle) * ring, -1.6 + tilt * 3.4, sin(angle) * ring)
		var star := Scenery.orb(crown, 0.075 + float(i % 3) * 0.025, at, glow if i % 3 else soft)
		star.scale.y = 1.4
	# Three leafy boughs instead of three big glowing spheres: the old orbs read
	# as pale boulders sitting on the trunk. The bark limbs are new geometry; the
	# leaf clusters are what `tree_branches` hides and shows as sunbeams return.
	var bark := Scenery.material(Color("#6d4a33"))
	bough_mats = [Scenery.material(Color("#4f8f5e"), 0.06), Scenery.material(Color("#5ea268"), 0.06), Scenery.material(Color("#77b677"), 0.06)]
	for mat in bough_mats:
		bough_colors.append(mat.albedo_color)
	var branch_spots := [Vector3(0.0, -2.25, 3.25), Vector3(-2.85, -1.65, 1.35), Vector3(2.85, -1.15, 1.75)]
	for i in 3:
		var spot: Vector3 = branch_spots[i]
		_limb(crown, Vector3(0, -2.9, 0.1), spot, 0.15, bark)
		var cluster := Scenery.orb(crown, 0.62, spot, bough_mats[i])
		cluster.scale = Vector3(1.45, 0.92, 1.20)
		cluster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tree_branches.append(cluster)
		for j in 5:
			var angle := TAU * j / 5.0 + i * 0.8
			var puff := Scenery.orb(crown, 0.30, spot + Vector3(cos(angle) * 0.66, 0.24 + sin(j * 2.1) * 0.14, sin(angle) * 0.52), bough_mats[(i + j) % 3])
			puff.scale = Vector3(1.2, 0.82, 1.05)
			puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The restored star rides above the crown so the change of state is readable
	# from the path, not buried inside the foliage.
	var star_mat := Scenery.material(Color("#ffd45e"), 1.9)
	# The crown is deep; without this the restored star hides inside the leaves.
	star_mat.no_depth_test = true
	star_mat.render_priority = 3
	tree_top_star = Scenery.orb(crown, 0.78, Vector3(0, 6.6, 3.2), star_mat)
	tree_top_star.scale = Vector3(1.0, 1.3, 1.0)
	var halo := TorusMesh.new()
	halo.inner_radius = 0.72
	halo.outer_radius = 0.86
	halo.rings = 18
	halo.ring_segments = 6
	var halo_mat := Scenery.material(Color("#fff0b8"), 0.8)
	halo_mat.no_depth_test = true
	halo_mat.render_priority = 3
	halo.material = halo_mat
	var halo_mesh := MeshInstance3D.new()
	halo_mesh.mesh = halo
	halo_mesh.name = "StarHalo"
	halo_mesh.rotation_degrees.x = 78.0
	halo_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tree_top_star.add_child(halo_mesh)
	# A soft shaft of light only present after the Seed is planted.
	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.10
	shaft_mesh.bottom_radius = 1.65
	shaft_mesh.height = 7.5
	shaft_mesh.radial_segments = 14
	var shaft_mat := StandardMaterial3D.new()
	shaft_mat.albedo_color = Color(1.0, 0.93, 0.66, 0.16)
	shaft_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shaft_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shaft_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	shaft_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	shaft_mesh.material = shaft_mat
	restore_shaft = MeshInstance3D.new()
	restore_shaft.name = "RestoreShaft"
	restore_shaft.mesh = shaft_mesh
	restore_shaft.position = Vector3(0, 8.0, 0)
	restore_shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	restore_shaft.visible = false
	crown.add_child(restore_shaft)
	# Foliage that only exists once the golden star is planted, so the tree is
	# visibly fuller afterwards instead of only brighter.
	restore_canopy = Node3D.new()
	crown.add_child(restore_canopy)
	var leaf_mats := [Scenery.material(Color("#4f9d6a")), Scenery.material(Color("#63b174")), Scenery.material(Color("#7cc487"))]
	for i in 22:
		var angle := i * 2.399963
		var ring := 1.55 + float(i % 4) * 0.5
		var tilt := float(i % 5) / 5.0
		var at := Vector3(cos(angle) * ring, -1.1 + tilt * 3.0, sin(angle) * ring)
		var leaf := Scenery.orb(restore_canopy, 0.42 + float(i % 3) * 0.09, at, leaf_mats[i % 3])
		leaf.scale = Vector3(1.15, 0.72, 1.15)
		leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	restore_canopy.scale = Vector3.ONE * 0.01
	restore_canopy.visible = bool(progress.story.get("star-planted", false))
	if restore_canopy.visible:
		restore_canopy.scale = Vector3.ONE


func _update_tree() -> void:
	for i in catalog.star_order.size():
		sockets.get_child(i).visible = progress.stars.has(catalog.star_order[i])
	var beams := progress.sunbeam_count() if is_instance_valid(progress) else 0
	var restored := bool(progress.story.get("star-planted", false))
	for i in tree_branches.size():
		tree_branches[i].visible = restored or beams > i
	if is_instance_valid(tree_top_star):
		tree_top_star.visible = restored or beams > 0
	tree_light.visible = island.id == "meadow"
	if island.id == "meadow":
		tree_light.light_energy = 4.0 if restored else 1.0 + beams * 0.8
	else:
		tree_light.light_energy = 0.0
	if is_instance_valid(restore_canopy):
		restore_canopy.visible = restored
	if is_instance_valid(restore_shaft):
		restore_shaft.visible = restored and island.id == "meadow"
	for i in bough_mats.size():
		var mat := bough_mats[i]
		mat.emission_enabled = restored
		mat.emission = Color("#ffe6a0")
		mat.emission_energy_multiplier = 0.30 if restored else 0.0
		mat.albedo_color = Color("#b9d98f") if restored else bough_colors[i]
	if is_instance_valid(grove_trail):
		grove_trail.visible = island.id == "meadow" and progress.opening_ready()
	if is_instance_valid(festival_lights):
		festival_lights.visible = island.id == "meadow" and progress.festival_ready()
	if is_instance_valid(moon_trail):
		moon_trail.visible = island.id == "meadow" and progress.ended
	if is_instance_valid(ending_bloom):
		ending_bloom.visible = island.id == "meadow" and progress.ended
	if progress.ended:
		for branch in tree_branches:
			branch.visible = true
		if is_instance_valid(tree_top_star):
			tree_top_star.visible = true
		tree_light.light_energy = 4.2
	# 643: the story's ending lights the tree's star for good, brighter than the
	# Seed's own restoration (4.2 -> 5.2), and a reloaded save keeps it lit.
	if story_star_lit or progress.story_ending_done():
		for branch in tree_branches:
			branch.visible = true
		if is_instance_valid(tree_top_star):
			tree_top_star.visible = true
		if island.id == "meadow":
			tree_light.light_energy = 5.2
			if progress.story_ending_done():
				story_star_warm = true


## 671: keeps the shared pending slot pointing at the next owned line while an
## ending owns the channel. The existing QA watches decide the channel is quiet
## from the shared slots alone (`queued_recording`, `line_queue`, `cut_line`),
## and the ending's lines do not sit in them; without this a watch would see the
## one frame where the audio stream has ended but its `finished` signal has not
## run yet and stop 0.6 s later, in the middle of the next owned line. The
## ending never reads the slot back (its script and `ending_pending` are the
## only source), nothing else can write it while the ending owns, and release
## clears it.
func _ending_mirror_next() -> void:
	var next: Array = []
	if ending_step < ending_script.size():
		next = ending_script[ending_step]
	elif not ending_pending.is_empty():
		next = ending_pending[0]
	elif ending_owner != "story" and story_ending_pending and not STORY_ENDING_LINES.is_empty():
		next = STORY_ENDING_LINES[0]
	queued_recording = next.duplicate() if not next.is_empty() else []


## 671: the one ending gate. Called at the very start of `_wake_star_tree`,
## `_begin_ending` and `_begin_story_ending`, before any line is recorded. It
## stops any chirp, empties the cut slot, moves the shared queues into
## `ending_pending` by the ending rule, takes the channel for a beat script (the
## story ending lets the pre-ending clip finish whole), turns ownership on and
## starts the first script line.
func _ending_take(owner: String, script: Array) -> void:
	_chirp_seq += 1
	_chirp_until_msec = 0
	ending_queue_closed = false
	if not cut_line.is_empty() and not str(cut_line[0]).is_empty():
		_note_speech_drop(str(cut_line[0]), "ending_owns_channel")
	cut_line = []
	cut_clip = ""
	cut_resume = -1.0
	ending_pending.clear()
	var parked: Array = queued_recording if queued_recording is Array else []
	if not parked.is_empty():
		if parked[0] is Array:
			for item in parked:
				if item is Array:
					_ending_queue_line(item)
		else:
			_ending_queue_line(parked)
	queued_recording = []
	for item in line_queue:
		if item is Array:
			_ending_queue_line(item)
	line_queue.clear()
	if owner != "story" and (voice.playing or voice.stream_paused):
		var cut_id := _voice_stream_id()
		if not cut_id.is_empty():
			_note_speech_drop(cut_id, "ending_owns_channel")
		suppress_finish = true
		voice.stop()
		suppress_finish = false
		voice.stream_paused = false
	ending_owner = owner
	ending_script = script.duplicate()
	ending_step = 0
	_ending_line_done = false
	caption_hold_pending = false
	caption_hold_owed = false
	_ending_mirror_next()
	_ending_advance()


## 671: the one rule for a line that arrives while an ending owns the channel,
## and for a line already waiting when the gate runs. A story line, or a
## WAIT/FORCE line, waits in `ending_pending` in arrival order; every other line
## (and every line after the closing card opens) is dropped with the log reason.
func _ending_queue_line(line: Array) -> void:
	var parsed := SpeechPolicy.parse(line)
	if parsed == null:
		return
	if ending_queue_closed or parsed.clip.is_empty():
		_note_speech_drop(parsed.clip, "ending_owns_channel")
		return
	var keep: bool = _is_story_clip(parsed.clip) \
		or parsed.policy == SpeechPolicy.Mode.WAIT \
		or parsed.policy == SpeechPolicy.Mode.FORCE
	if not keep:
		_note_speech_drop(parsed.clip, "ending_owns_channel")
		return
	ending_pending.append([parsed.clip, parsed.caption])


## 671: the one way a non-ending caller parks a single pending line. While an
## ending owns the channel the line meets the ending rule instead of overwriting
## the shared slot.
func _set_pending_line(line: Array) -> void:
	if line.is_empty():
		return
	if not ending_owner.is_empty():
		_ending_queue_line(line)
		return
	queued_recording = line


## 671: the ending's own advance for the beat scripts (`tree_beat`, `finale`).
## Runs from the gate (first line) and from `_finish_recording` when an owned
## line ends. The story ending's shots are followed by its coroutine awaiting
## `ending_line_finished`.
func _ending_advance() -> void:
	if ending_owner.is_empty() or ending_owner == "story":
		return
	if ending_step < ending_script.size():
		var line: Array = ending_script[ending_step]
		ending_step += 1
		_ending_play_line(line)
		return
	if not ending_pending.is_empty():
		_ending_play_line(ending_pending.pop_front())
		return
	if story_ending_pending:
		story_ending_pending = false
		var source := story_ending_source
		_ending_release()
		_ending_start_story(source)
		return
	_ending_release()


func _ending_play_line(line: Array) -> void:
	if not _ending_start_owned(line):
		get_tree().create_timer(2.2).timeout.connect(_ending_finish_missing_clip)


func _ending_finish_missing_clip() -> void:
	if ending_owner.is_empty() or _ending_writing:
		return
	if ending_owner == "story":
		_ending_line_done = true
		ending_line_finished.emit()
	else:
		_ending_advance()


## 671: starts one owned line on the channel and returns true when a clip is
## playing (the caller then waits for its finish). A missing clip is captioned
## for the same hold a chirp would use so the script cannot strand.
func _ending_start_owned(line: Array) -> bool:
	if line.size() < 2:
		return false
	var clip_id := str(line[0])
	var caption := str(line[1])
	var clip: AudioStream = catalog.clip(clip_id) if not clip_id.is_empty() else null
	if clip == null:
		_voice_caption = caption
		_chirp_until_msec = 0
		NarrationLog.add("playing", clip_id if not clip_id.is_empty() else "chirp", island.id if is_instance_valid(island) else "boot", "captioned", caption.left(56))
		if is_instance_valid(hud):
			hud.say(caption, 2.2)
		_ending_mirror_next()
		return false
	_ending_line_done = false
	_ending_writing = true
	_speak(clip, caption, true)
	_ending_writing = false
	_ending_mirror_next()
	return true


func _ending_play_owned(line: Array) -> void:
	if _ending_start_owned(line):
		while not _ending_line_done:
			await ending_line_finished
	else:
		await _story_ending_wait(2.2)


func _ending_start_next_shot() -> bool:
	if ending_step >= ending_script.size():
		return false
	var line: Array = ending_script[ending_step]
	ending_step += 1
	return _ending_start_owned(line)


func _ending_await_shot(started: bool) -> void:
	if started:
		while not _ending_line_done:
			await ending_line_finished
	else:
		await _story_ending_wait(2.2)


## 671: the story ending waits until the pre-ending clip (normally the last
## lantern's owner line) has ended whole and is not paused. Nothing can start
## behind it because the ending already owns the channel.
func _ending_wait_channel_idle() -> void:
	while voice != null and (voice.playing or voice.stream_paused):
		await get_tree().process_frame


## 671: the one release of ownership. Called when a beat script ends and by
## `_return_to_title_from_ending` (through `_ending_abort_story`).
func _ending_release() -> void:
	ending_owner = ""
	ending_script = []
	ending_step = 0
	ending_pending.clear()
	ending_queue_closed = false
	_ending_writing = false
	_ending_line_done = false
	queued_recording = []


func _ending_drop_pending() -> void:
	for item in ending_pending:
		if item is Array and not item.is_empty():
			_note_speech_drop(str(item[0]), "ending_owns_channel")
	ending_pending.clear()


func _ending_abort_story() -> void:
	_ending_drop_pending()
	_ending_release()
	story_ending_active = false
	story_ending_pending = false
	_set_ending_key_lock(false)


## 671: the key of starlight is quiet while the story ending owns the tree:
## no prompt, no turn, no target collider, and the travel to Meadow cannot
## re-arm it. After the title the key is live again at the same stage.
func _set_ending_key_lock(locked: bool) -> void:
	if is_instance_valid(star_finale):
		star_finale.locked = locked
		star_finale._refresh_target()


## 671: Honey's after line at the Star Tree, built from her own bank so the
## ending's script carries it instead of a shared queue.
func _honey_after_line() -> Array:
	if not is_instance_valid(star_finale):
		return []
	var pool: Array = star_finale.lines.script(StarFinale.AFTER_POOL)
	if pool.is_empty():
		return []
	var text := String(pool[0][0])
	var clip_id := str(star_finale.lines.clip_id(text))
	if clip_id.is_empty():
		return []
	return [clip_id, text]


func _play_honey_after_pose() -> void:
	if not is_instance_valid(star_finale):
		return
	var pool: Array = star_finale.lines.script(StarFinale.AFTER_POOL)
	if pool.is_empty():
		return
	if is_instance_valid(star_finale.honey):
		star_finale.honey.hold_at = Vector3.INF
		star_finale.honey.perform(String(pool[0][1]), 3.6)


const STORY_ENDING_LINES := [
	["moss-ending", "I came. You kept a light on for me."],
	["boat-ending-one", "I am free! The dark has let me go."],
	["boat-ending-two", "I will sail home across the stars. Thank you!"],
]


func _begin_ending() -> void:
	ending_time = 0.0
	if is_instance_valid(ending_light):
		ending_light.light_energy = 2.2
	# 671: the same gate. Its own ordered script: finale, thanks.
	_ending_take("finale", [catalog.lines.get("finale", catalog.lines.ending), catalog.lines.thanks])


## The key of starlight and Honey's restitution, built on every visit whether
## or not this save has earned them. `FinaleRules` decides whether it arms, so a
## postgame save rebuilds the same scene dormant rather than a tree with a hole
## in it.
func _add_star_finale() -> void:
	star_finale = StarFinale.new()
	star_finale.narrated.connect(_record)
	star_finale.woke.connect(_wake_star_tree)
	star_finale.setup(progress, _ground_at)
	add_child(star_finale)
	meadow_extras.append(star_finale)


## The tree wakes exactly once per save. The finale and the fallback both land
## here, and the guard makes the second caller a no-op rather than a second
## ceremony.
func _wake_star_tree() -> void:
	if progress.ended:
		return
	progress.ended = true
	progress.write()
	_update_tree()
	_refresh_status()
	_celebrate(sockets)
	if is_instance_valid(island) and is_instance_valid(island.honey):
		island.honey.region = "after"
	if is_instance_valid(mossy_creature) and not explorer.reduced_motion:
		mossy_creature.react("celebrate", 2.8)
	# 671: the wake beat owns the channel from its first line. Its three lines
	# are its own ordered script: ending line, invite, Honey's after line.
	var script: Array = [catalog.lines.ending, catalog.finale.lines.invite]
	var after_line := _honey_after_line()
	if not after_line.is_empty():
		script.append(after_line)
	if is_instance_valid(star_finale):
		star_finale.after_spoken = true
		_play_honey_after_pose()
	_ending_take("tree_beat", script)


func _add_ending_bloom() -> void:
	ending_bloom = Node3D.new()
	ending_bloom.position = Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z)
	add_child(ending_bloom)
	meadow_extras.append(ending_bloom)
	var beam := StandardMaterial3D.new()
	beam.albedo_color = Color(1.0, 0.88, 0.58, 0.16)
	beam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam.emission_enabled = true
	beam.emission = Color("#ffe3a1")
	beam.emission_energy_multiplier = 1.6
	for i in 3:
		var shaft := CylinderMesh.new()
		shaft.top_radius = 0.16 + i * 0.10
		shaft.bottom_radius = 0.55 + i * 0.12
		shaft.height = 8.6
		shaft.radial_segments = 10
		var column := Scenery.place(ending_bloom, shaft, Vector3((i - 1) * 0.9, 4.3, 0), beam)
		column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in catalog.star_order.size():
		var zone_id: String = catalog.star_order[i]
		var palette: Dictionary = catalog.zones[zone_id].palette
		var glow := Scenery.material(AdventureContent.color(int(palette.accent)), 0.75)
		var star := Scenery.orb(ending_bloom, 0.34, Vector3(0, 2.2, 0), glow)
		star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ending_stars.append(star)
	ending_light = OmniLight3D.new()
	ending_light.light_color = Color("#ffe3a1")
	ending_light.light_energy = 0.0
	ending_light.omni_range = 18.0
	ending_light.position = Vector3(0, 4.2, 0)
	ending_bloom.add_child(ending_light)
	ending_bloom.visible = false


func _animate_ending(delta: float) -> void:
	if not is_instance_valid(ending_bloom) or not ending_bloom.visible:
		return
	ending_time += delta
	var calm := explorer.reduced_motion
	for i in ending_stars.size():
		var angle := TAU * i / float(ending_stars.size()) + (0.0 if calm else ending_time * 0.55)
		var height := 2.1 + sin(ending_time * 1.4 + i * 0.9) * 0.32
		ending_stars[i].position = Vector3(cos(angle) * 2.45, height, sin(angle) * 2.45)
		ending_stars[i].rotation.y = 0.0 if calm else ending_time * 0.8 + i
		ending_stars[i].scale = Vector3.ONE * (1.0 + sin(ending_time * 2.2 + i) * 0.10)
	if is_instance_valid(ending_light):
		ending_light.light_energy = 2.2 + (0.0 if calm else sin(ending_time * 1.7) * 0.45)
	if is_instance_valid(tree_crown) and not calm:
		tree_crown.rotation.y += delta * 0.06


func _next_chapter_line() -> Array:
	for id: String in catalog.star_order:
		if not progress.stars.has(id):
			return catalog.zones[id].get("story", {}).get("intro", [])
	return []


func _story_intro() -> bool:
	# 526: the Storysong Glade speaks its arrival line during the opening arc
	# too; the other opening lands keep their own intro paths.
	if _opening_arc() and island.id != "words":
		return false
	if island.id == "meadow":
		return false
	# The Grove Guardian owns its own greeting, spoken in person beside the Sun
	# Arch, so the zone intro must not play the same clip from empty air first.
	if island.id == "grove":
		return false
	var line: Array = island.definition.get("story", {}).get("intro", [])
	if line.is_empty() or progress.story.has(line[0]):
		return false
	progress.story[line[0]] = true
	progress.write()
	if is_instance_valid(island.regional_ending) and not island.quest.complete:
		line = island.quest.definition.get("guide", line)
		# 404: the arrival objective is a non-story quest guide. Outside the arc
		# it must not cut a playing story line (the Words look-ahead line now
		# plays whole); it waits in line_queue behind it with the existing WAIT
		# policy and speaks when the story line ends.
		if voice.playing and _is_story_clip(_voice_stream_id()):
			line = SpeechPolicy.waiting(line)
	# 662: the arrival clip can end before this runs (a travel frame long enough
	# for the clip to finish while the island is built). Its caption is still on
	# the card with display time left; the intro line must not replace it. It
	# waits in the same queue as the playing case (the WAIT append above) and the
	# 659 hold releases it at the caption's tail. Only an arrival caption can
	# hold; an ending or Storysong line never does (661).
	var owed_arrival := not voice.playing and _arrival_caption_owed()
	if OS.get_environment("STARLIGHT_QA_STORY_TRACE") == "1":
		print("STORY_INTRO zone=%s line=%s voice_playing=%s stream=%s ct=%.2f card=%s queue=%d parked=%s hold=%s owed_arrival=%s" % [
			island.id, str(line[0]), str(voice.playing), _voice_stream_id(),
			hud.caption_time if is_instance_valid(hud) else -1.0,
			str(hud.caption_card.visible) if is_instance_valid(hud) else "?",
			line_queue.size(), str(queued_recording), str(caption_hold_pending), str(owed_arrival)])
	if owed_arrival:
		line_queue.append(line)
		if caption_hold_needed():
			return true
		line_queue.pop_back()
	_record(line)
	return true


func _queue_line(line: Array) -> void:
	if line.is_empty():
		return
	if not ending_owner.is_empty():
		_ending_queue_line(line)
		return
	line_queue.append(line)


## Fifo for opening clues: a sunbeam or spark line must wait its turn, not
## overwrite another line that is already waiting.
func _queue_or_record(line: Array) -> void:
	if line.is_empty():
		return
	if not ending_owner.is_empty():
		_ending_queue_line(line)
		return
	# 637: an owed action prompt (the chapter 2 ask and its hold hint) outranks
	# scenery. Scenery lines (the arch line, the hourglass line, Honey's quips)
	# are dropped while a prompt plays or waits, and a prompt cuts a scenery line
	# instead of queueing behind it, so the line that tells the child what to do
	# is never pushed out by scenery.
	var incoming := SpeechPolicy.parse(line)
	if incoming != null:
		if _is_owed_prompt_clip(incoming.clip):
			if voice.playing and _is_story_clip(_voice_stream_id()):
				line_queue.append([incoming.clip, incoming.caption])
				return
			_record(line)
			return
		if not _is_story_clip(incoming.clip) and incoming.policy == SpeechPolicy.Mode.CUT and _prompt_on_channel():
			_note_speech_drop(incoming.clip, "owed_prompt")
			return
	if voice.playing:
		# 406/408: while a clip plays with a story line parked behind it, a later
		# non-story line is dropped instead of queued (the parked story line and
		# the playing clip both stay whole). WAIT lines still wait in line_queue.
		if _parked_story_waits() and not _is_story_clip(str(line[0])) \
				and SpeechPolicy.of(line) != SpeechPolicy.Mode.WAIT:
			_note_speech_drop(str(line[0]), _parked_story_waits_reason())
			return
		# 392: in the opening arc no cut-style non-story line cuts or queues
		# behind a playing story line: it is dropped. A WAIT conversation line
		# still waits in line_queue (it never cuts). A story line waits in the
		# one pending slot behind any playing clip (434).
		if _opening_speech_protected():
			var clip := str(line[0])
			var playing := _voice_stream_id()
			if _is_story_clip(clip):
				# 434: any story line parks behind any playing clip (the same
				# rule as _record), so it never cuts a non-story clip.
				_park_story_line(line, "story_waits")
				return
			if _is_story_clip(playing) and SpeechPolicy.of(line) != SpeechPolicy.Mode.WAIT:
				_note_speech_drop(clip, "non_story_cuts_story")
				return
		line_queue.append(line)
	else:
		_record(line)


func _drop_stale_opening_lines() -> void:
	if line_queue.is_empty():
		return
	var keep: Array = []
	for queued in line_queue:
		if queued is Array and not queued.is_empty():
			var id := str(queued[0])
			if (id.begins_with("opening-") and id != "opening-spark-found") or id.begins_with("story-open-"):
				continue
		keep.append(queued)
	line_queue = keep


func _on_fun_prize(at: Vector3, big: bool, streak: int, total: int) -> void:
	if is_instance_valid(hud):
		hud.prize_flight(at, big, streak, total)
	# 343: opt-in with the TOUCH lines; the print itself cost 1.2-2.9 ms on the
	# take frame in the QA stdout capture.
	if OS.get_environment("STARLIGHT_QA_LOG_TOUCH") == "1":
		print("FEEL331 TAKE at=(%.2f,%.2f,%.2f) big=%s streak=%d total=%d" % [at.x, at.y, at.z, str(big), streak, total])


## 634: every fifth pickup of a visit: one HUD pulse and one soft two-note
## answer. It changes no count, no reward and nothing saved.
func _on_fun_milestone(count: int) -> void:
	if is_instance_valid(hud):
		hud.pickup_milestone(count)
	if is_instance_valid(sound):
		sound.effect("milestone")
	# Opt-in only: a print on the take frame costs milliseconds in the QA stdout
	# capture (piece 343), too much for a fair frame-cost sample.
	if OS.get_environment("STARLIGHT_QA_LOG_TOUCH") == "1":
		print("J634_MILESTONE zone=%s count=%d" % [island.id if is_instance_valid(island) else "?", count])


func _on_relit_beat(zone: String, lantern_at: Vector3, opened: Array, hold: bool) -> void:
	if is_instance_valid(sound):
		sound.effect("relight")
	if hold and is_instance_valid(explorer) and explorer.active and not explorer.reduced_motion:
		explorer.begin_beat_look(lantern_at + Vector3.UP * 1.72, 1.25)
	print("FEEL331 RELIGHT zone=%s opened=%s hold=%s sound=%s beat=%.2f" % [
		zone, str(opened), str(hold),
		sound.last_effect if is_instance_valid(sound) else "-",
		explorer.beat_look_time if is_instance_valid(explorer) else 0.0,
	])
	# 643: the last zone lantern is lit. The ending starts from the same per-zone
	# flags the night and the hum already read; the save flag makes it once.
	if _story_lanterns_all_lit() and not progress.story_ending_done():
		_begin_story_ending("relit")


## 643: every zone's story lantern is lit, counted from the existing
## `lantern-<zone>` flags through `AdventureSave.story_lantern_count()`.
func _story_lanterns_all_lit() -> bool:
	return progress.story_lantern_count() >= IslandRuntime.ZONE_LANTERNS.size()


func _begin_story_ending(source: String) -> void:
	if story_ending_active or progress.story_ending_done():
		return
	story_ending_active = true
	# 671: an ending already owns the channel. The story ending waits for it
	# (after its own lines and pending lines) and starts through the same gate.
	if not ending_owner.is_empty():
		story_ending_pending = true
		story_ending_source = source
		return
	# 674: the key is turned and the tree's wake beat is on its way (stage 4 is
	# the turn line's flight). That beat owns the channel first, exactly like a
	# beat that already owns: the story ending waits behind it, so Honey's
	# ending, invite and after lines play before Moss and the boat.
	if _key_turn_in_flight():
		story_ending_pending = true
		story_ending_source = source
		return
	_ending_start_story(source)


## 674: the key was zapped and the tree has not woken yet. `star_finale.stage`
## is 4 between `turn()` and `_wake()`, and the wake beat is then on its way.
func _key_turn_in_flight() -> bool:
	return is_instance_valid(star_finale) and star_finale.stage == 4


func _ending_start_story(source: String) -> void:
	story_ending_active = true
	story_ending_pending = false
	story_ending_plays += 1
	story_ending_started_ms = Time.get_ticks_msec()
	story_ending_last_ms = 0
	# The finish mark is written before the first shot, so a reload during the
	# ending never replays it, and a fresh save starts without it.
	progress.story["story-ending"] = true
	progress.write()
	print("END643 start plays=%d source=%s lit=%d zone=%s" % [
		story_ending_plays, source, progress.story_lantern_count(),
		island.id if is_instance_valid(island) else "-",
	])
	_ending_take("story", STORY_ENDING_LINES)
	_set_ending_key_lock(true)
	_run_story_ending.call_deferred()


func _story_ending_mark(name: String, extra := "") -> void:
	var now := Time.get_ticks_msec()
	var shot := 0.0 if story_ending_last_ms == 0 else float(now - story_ending_last_ms) / 1000.0
	story_ending_last_ms = now
	var line := "END643 mark=%s at=%.2f shot=%.2f plays=%d zone=%s star=%s hum_stopped=%s card=%s active=%s%s" % [
		name, float(now - story_ending_started_ms) / 1000.0, shot, story_ending_plays,
		island.id if is_instance_valid(island) else "-", str(story_star_lit),
		str(is_instance_valid(sound) and not sound.eater.playing),
		str(hud.ending_card_open()),
		str(is_instance_valid(explorer) and explorer.active), extra,
	]
	# 644: the diagnostic line prints a few frames later. A stdout write on the
	# star, a line-start or the card frame cost 3-4 ms in the QA capture and
	# pushed those frames over the 22.2 ms bar; the mark's own time is taken here.
	await get_tree().create_timer(0.1).timeout
	print(line)


## 674: the pause card is up while the child is still in play (the title is not
## play, the ending card is not play).
func _ending_paused() -> bool:
	return entered and is_instance_valid(explorer) and not explorer.active


## 674: the story ending's waits freeze while the pause card is up, so no shot
## starts or speaks under it; the remainder runs after resume.
func _story_ending_wait(seconds: float) -> void:
	var left := int(round(seconds * 1000.0))
	var last := Time.get_ticks_msec()
	while left > 0:
		await get_tree().process_frame
		var now := Time.get_ticks_msec()
		if not _ending_paused():
			left -= now - last
		last = now


## The child stands south of the Star Tree, facing it, on the real meadow
## ground. `spawn` follows, so an out-of-bounds reset cannot undo this.
func _place_at_story_tree() -> void:
	if not is_instance_valid(explorer):
		return
	var at := STORY_TREE_STAND
	if is_instance_valid(world):
		at.y = world.height_at(at.x, at.z) + 0.12
	explorer.position = at
	explorer.rotation.y = 0.0
	explorer.camera.rotation.x = -0.02
	explorer.velocity = Vector3.ZERO
	explorer.cancel_beat_look()
	spawn = explorer.global_transform
	pip.position = at + explorer.basis * Vector3(-1.2, 1.78, -3.2)
	guide_time = 0.0


## The tree's star lights, the night pulls further back than a relight (the
## ending boost in IslandHour.apply_hour), and the Eater's hum stops for good.
func _light_story_tree() -> String:
	story_star_lit = true
	# 644: a Meadow rebuilt during the ending's travel (the save already records
	# the ending) carries the star, the 5.2 light and the ending night from its
	# own build under the dark veil. Only a Meadow that was already on screen
	# before the ending (owed ending, not yet recorded) applies them here.
	if not story_star_warm:
		_update_tree()
		if is_instance_valid(island) and is_instance_valid(island.hour):
			island.hour.apply_hour(island.hour.hour_key, false)
	story_star_warm = true
	if is_instance_valid(sound):
		sound.stop_eater()
		sound.effect("restore")
	var env: Environment = $Air.environment
	return " star_state light=%.2f fog=%.6f ambient=%.3f star_visible=%s hum_playing=%s hum_db=%.1f ending=%s" % [
		tree_light.light_energy if is_instance_valid(tree_light) else 0.0,
		env.fog_density, env.ambient_light_energy,
		str(is_instance_valid(tree_top_star) and tree_top_star.visible),
		str(sound.eater.playing) if is_instance_valid(sound) else "-",
		sound.eater.volume_db if is_instance_valid(sound) else 0.0,
		str(progress.story_ending_done()),
	]


## 643: the ending's shots. Every shot is under 8 s and the whole run under
## 60 s: home (the last lantern's line, then the travel veil), the star, Moss's
## answer to the opening, the Paper Boat's two freed lines, the closing card,
## and the title. 671: the ending owns the channel for all of it. Its own three
## lines play from `ending_script`, each once, and the travel home waits for
## the pre-ending clip to finish whole and not paused. Lines that arrive in
## between wait in `ending_pending` and play after the third shot, before the
## card;
## the card closes the queue.
func _run_story_ending() -> void:
	if not is_instance_valid(explorer) or not is_instance_valid(hud):
		_ending_abort_story()
		return
	_story_ending_mark("start")
	await _ending_wait_channel_idle()
	if not is_instance_valid(island):
		_ending_abort_story()
		return
	if island.id != "meadow":
		_raise_travel_veil()
		if travel_veil != null:
			await get_tree().process_frame
		_travel("meadow", true)
		_place_at_story_tree()
		await get_tree().process_frame
		await get_tree().process_frame
		_lower_travel_veil()
	else:
		_place_at_story_tree()
	_story_ending_mark("tree")
	await _story_ending_wait(1.5)
	var star_line := _light_story_tree()
	_story_ending_mark("star", star_line)
	await _story_ending_wait(0.8)
	var started_moss := _ending_start_next_shot()
	_story_ending_mark("moss_line")
	await _ending_await_shot(started_moss)
	await _story_ending_wait(0.4)
	var started_one := _ending_start_next_shot()
	_story_ending_mark("boat_one")
	await _ending_await_shot(started_one)
	await _story_ending_wait(0.4)
	var started_two := _ending_start_next_shot()
	_story_ending_mark("boat_two")
	await _ending_await_shot(started_two)
	while not ending_pending.is_empty():
		await _ending_play_owned(ending_pending.pop_front())
	ending_queue_closed = true
	story_ending_closed = false
	var card_until := Time.get_ticks_msec() + 9000
	hud.show_ending_card(6.0)
	_story_ending_mark("card")
	while not story_ending_closed and Time.get_ticks_msec() < card_until:
		await get_tree().process_frame
	if hud.ending_card_open():
		hud.close_ending_card()
	_return_to_title_from_ending()
	_story_ending_mark("title")


func _return_to_title_from_ending() -> void:
	caption_hold_pending = false
	caption_hold_owed = false
	# 671: the one release point. Any line still waiting is dropped (the card was
	# the closed door); the key and the ending state are cleared.
	_ending_abort_story()
	entered = false
	opening_step = -1
	hud.practice_step = -1
	if is_instance_valid(sound):
		sound.effect("win")
	voice.stream_paused = false
	explorer.set_active(false)
	hud.show_menu(false)
	print("END643 title_restored title=%s play=%s active=%s ended=%s" % [
		str(hud.start_card.visible), hud.enter_button.text, str(explorer.active),
		str(progress.story_ending_done()),
	])


func _on_lantern_lit(_id: String) -> void:
	_refresh_status()
	_celebrate(island)
	if progress.festival_ready():
		_queue_line(["story-festival", "Every lantern is lit! The whole hollow is singing. This is your home now."])
		_queue_line(["story-festival-thanks", "Thank you, explorer. Come back whenever you like. The lanterns will wait for you."])
		progress.story["story-festival"] = true
		progress.write()
	else:
		_queue_line(["story-lantern-progress", "Another lantern is shining! The hollow is getting brighter."])


func _add_moon_trail() -> void:
	moon_trail = Node3D.new()
	add_child(moon_trail)
	moon_trail.hide()
	var brass := Scenery.material(Color("#ad806e"))
	var pearl := Scenery.material(Color("#ffde9a"), 0.41)
	for point: Vector2 in [Vector2(5.4, 6.2), Vector2(7.4, 1.6), Vector2(9.7, -3.0),
			Vector2(12.7, -9.6), Vector2(14.6, -16.8), Vector2(17.7, -23.3), Vector2(21.6, -29.1)]:
		var at := Vector3(point.x, world.height_at(point.x, point.y), point.y)
		Scenery.column(moon_trail, 0.13, 0.78, at + Vector3.UP * 0.37, brass, 7)
		Scenery.orb(moon_trail, 0.20, at + Vector3.UP * 0.90, pearl)


func _add_festival_lights() -> void:
	festival_lights = Node3D.new()
	add_child(festival_lights)
	festival_lights.position = Vector3(MeadowWorld.STAR_TREE_X, 5.8, MeadowWorld.STAR_TREE_Z)
	var glow := Scenery.material(Color("#ffe6a6"), 1.6)
	for i in 18:
		var angle := TAU * i / 18.0
		var at := Vector3(cos(angle) * (3.2 + (i % 3) * 0.42), sin(angle * 2.0) * 1.2, sin(angle) * (3.2 + (i % 2) * 0.4))
		Scenery.orb(festival_lights, 0.10, at, glow)
	festival_lights.visible = false


func _import_legacy(code: String) -> void:
	if progress.import_legacy(code):
		get_tree().reload_current_scene.call_deferred()
	else:
		hud.show_import_error()


func _update_opening() -> void:
	if opening_step < 0 or voice.playing:
		return
	if island.id == "meadow" and not progress.opening_ready():
		opening_step = -1
		hud.practice_step = -1
		return
	if opening_step == 0:
		opening_step = 1
		_record(catalog.hub.onboarding[1])
	elif opening_step == 1 and explorer.position.distance_to(opening_origin) > 1.0:
		opening_step = 2
		_record(catalog.hub.onboarding[2])
	elif opening_step == 2 and absf(angle_difference(opening_yaw, explorer.rotation.y)) > 0.18:
		# The old idle reminder was a line of teacher text on the first route.
		# The sparkling sunbeams and Honey's practice hand already show the
		# next step; nothing needs to be said twice.
		opening_step = -1
	hud.practice_step = opening_step
