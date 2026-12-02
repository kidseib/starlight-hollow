extends Node3D

const GUIDE := preload("res://assets/voice/call-site-3dd02333.wav")
const MOSSY_FACT := preload("res://assets/voice/creature-intro-44a7651a.wav")
const GUIDE_CAPTION := "Follow Pip to a glowing sign. Listen to the question, then zap the picture or word you choose."
const MOSSY_CAPTION := "This is a Mossy Puff. A Mossy Puff eats sunbeams for breakfast. Munch munch!"

@onready var explorer: Explorer = $Explorer
@onready var station: ShapeStation = $ShapeStation
@onready var hud = $Screen/HUD
@onready var voice: AudioStreamPlayer = $Explorer/Voice
@onready var pip: Node3D = $Pip
@onready var left_wing: Node3D = $Pip/Pip/LeftWing
@onready var right_wing: Node3D = $Pip/Pip/RightWing
@onready var mossy: Node3D = $Mossy
@onready var spawn: Transform3D = explorer.global_transform

var save_base := "user://starlight-hollow-adventure"
var catalog: AdventureContent
var progress: AdventureSave
var island: IslandRuntime
var meadow_extras: Array[Node3D] = []
var sun_clock: SunClock
var garden: MeadowGarden
var market: MoonMarket
var workshop: TreeWorkshop
var sound: AdventureSound
var opening: OpeningQuest
var opening_step := -1
var opening_origin := Vector3.ZERO
var opening_yaw := 0.0
var idle_guide := 0.0
var sky_writer: SkyWriter
var sockets: Node3D
var tree_light: OmniLight3D
var navigation := Vector3.INF
var guide_time := 0.0
var travel_queued := false
var queued_recording: Array = []
var entered := false
var clock := 0.0
var cheer := 0.0
var puff_hop := 0.0


func _ready() -> void:
	catalog = AdventureContent.new()
	progress = AdventureSave.new(catalog, save_base)
	Scenery.restore_vertex_colors($Meadow)
	Scenery.pastel_imported_art($Meadow)
	$Meadow.find_child("Walkable", true, false).create_trimesh_collision()
	var tree_block := StaticBody3D.new()
	var trunk := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 1.55
	cylinder.height = 6.0
	trunk.shape = cylinder
	tree_block.add_child(trunk)
	tree_block.position = Vector3(0, 2.0, 4)
	add_child(tree_block)
	meadow_extras.append(tree_block)
	_build_trail()
	_add_storybook_scenery()
	hud.explorer = explorer
	hud.entered.connect(_enter)
	hud.legacy_imported.connect(_import_legacy)
	hud.bind_settings(explorer, progress, voice)
	sound = AdventureSound.new()
	add_child(sound)
	sound.bus_volume = hud.effects_volume
	hud.effects_changed = func(volume: float) -> void: sound.bus_volume = volume
	explorer.zap_fired.connect(func() -> void: sound.effect("zap"))
	explorer.pause_requested.connect(_pause)
	explorer.narration_requested.connect(_replay)
	explorer.codex_requested.connect(func() -> void: hud.toggle_codex())
	explorer.tool_changed.connect(func(whisk: bool) -> void:
		_record(catalog.lines.whisk if whisk else catalog.lines.bolt)
		_refresh_status()
	)
	explorer.target_changed.connect(func(target: ZapTarget) -> void: hud.aiming = target != null)
	station.narrated.connect(_speak)
	station.completed.connect(_complete)
	station.restore_solved(progress.solved.has("meadow-shape"))
	voice.finished.connect(_finish_recording)
	var puff_target := ZapTarget.new(Vector3(2, 1.65, 2))
	mossy.add_child(puff_target)
	puff_target.position.y = 0.68
	puff_target.zapped.connect(func() -> void:
		puff_hop = 1.0
		_speak(MOSSY_FACT, MOSSY_CAPTION)
		if is_instance_valid(opening):
			opening.collect("meadow-sunbeam-mossy")
	)
	pip.position = Vector3(-2.8, 1.0, 26)
	_add_tree_sockets()
	market = MoonMarket.new()
	market.setup(catalog, progress)
	market.narrated.connect(_record)
	market.chimed.connect(func() -> void: sound.effect("coin"))
	market.purchased.connect(func(confirmation: Array) -> void:
		queued_recording = confirmation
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
		queued_recording = catalog.lines.awake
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
	opening.found.connect(_opening_found)
	opening.completed.connect(_opening_complete)
	opening.starling_found.connect(_opening_starling)
	add_child(opening)
	meadow_extras.append(opening)
	_refresh_status()


func _unhandled_input(event: InputEvent) -> void:
	if not explorer.active and not hud.modal_open() and (event.is_action_pressed("start") or (entered and event.is_action_pressed("pause"))):
		_enter()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and explorer.active:
		_pause()


func _enter() -> void:
	explorer.set_active(true)
	hud.hide_menu()
	voice.stream_paused = false
	if entered:
		return
	entered = true
	if is_instance_valid(island.honey):
		island.honey.cheer(0.6)
	if island.id != "meadow":
		_guide()
	elif not progress.opening_ready():
		opening_step = -1
		hud.practice_step = -1
		if is_instance_valid(opening):
			_record(opening.intro_line())
	elif progress.solved.is_empty():
		opening_step = 0
		opening_origin = explorer.position
		opening_yaw = explorer.rotation.y
		_record(catalog.hub.onboarding[0])
		hud.practice_step = 0
	else:
		_guide()


func _pause() -> void:
	explorer.set_active(false)
	voice.stream_paused = true
	hud.show_menu(true)


func _replay() -> void:
	if island.id == "meadow" and explorer.position.distance_to(sun_clock.position) < 10.5:
		sun_clock.replay_hint()
		return
	if is_instance_valid(sky_writer) and explorer.position.distance_to(sky_writer.position) < 9.0:
		sky_writer.replay()
		return
	var nearest := island.nearest_lesson(explorer.position)
	if nearest and not nearest.solved:
		nearest.replay()
		return
	if island.id == "meadow" and not station.solved and explorer.position.distance_to(station.position) < 14.0:
		station.replay()
		return
	_guide()


func _speak(clip: AudioStream, caption: String) -> void:
	queued_recording = []
	voice.stream = clip
	voice.play()
	hud.say(caption, clip.get_length())


func _record(line: Array) -> void:
	if not line.is_empty():
		_speak(catalog.clip(line[0]), line[1])


func _finish_recording() -> void:
	if not queued_recording.is_empty():
		_record(queued_recording)


func _complete() -> void:
	progress.record_learning("patterns", station.misses)
	progress.solved["meadow-shape"] = true
	progress.write()
	_refresh_status()
	_celebrate(station)
	if progress.solved.has("meadow-color"):
		queued_recording = catalog.lines.arches


func _opening_found(_id: String, line: Array) -> void:
	if voice.playing and not line.is_empty():
		queued_recording = line
	else:
		_record(line)
	_refresh_status()


func _opening_complete() -> void:
	_update_tree()
	_refresh_status()
	_celebrate(sockets)
	if is_instance_valid(opening):
		_record(opening.guide_line())
	if is_instance_valid(island):
		island.refresh_portals()
		if is_instance_valid(island.honey):
			island.honey.cheer(1.8)
	var bloom := CPUParticles3D.new()
	bloom.amount = 42
	bloom.lifetime = 2.6
	bloom.one_shot = true
	bloom.explosiveness = 0.72
	bloom.local_coords = false
	bloom.direction = Vector3.UP
	bloom.spread = 80.0
	bloom.initial_velocity_min = 1.4
	bloom.initial_velocity_max = 3.8
	bloom.gravity = Vector3(0, -1.2, 0)
	bloom.scale_amount_min = 0.3
	bloom.scale_amount_max = 0.8
	bloom.color = Color("#ffd884")
	var spark := SphereMesh.new()
	spark.radius = 0.055
	spark.height = 0.11
	spark.material = Scenery.material(Color("#fff0b4"), 1.7)
	bloom.mesh = spark
	add_child(bloom)
	bloom.global_position = Vector3(0, 5.5, 4)
	bloom.emitting = true
	bloom.finished.connect(bloom.queue_free)


func _opening_starling() -> void:
	if is_instance_valid(island) and is_instance_valid(island.honey):
		island.honey.cheer(1.8)
	_record(catalog.zones["meadow"].opening.starling.found)


func _complete_lesson(lesson: LessonStation) -> void:
	progress.record_learning(lesson.definition.get("study", ""), lesson.total_misses)
	progress.solved[lesson.definition.id] = true
	progress.write()
	_celebrate(lesson)
	if island.update_berry():
		queued_recording = catalog.lines.collect
	elif island.id == "meadow" and progress.solved.has("meadow-color") and station.solved:
		queued_recording = catalog.lines.arches
	_refresh_status()


func _celebrate(at: Node3D) -> void:
	cheer = 1.65
	sound.effect("win")
	if is_instance_valid(island) and is_instance_valid(island.honey):
		island.honey.cheer(1.5)
	var confetti := GPUParticles3D.new()
	confetti.amount = 28
	confetti.lifetime = 1.2
	confetti.one_shot = true
	confetti.explosiveness = 1.0
	confetti.emitting = false
	var motion := ParticleProcessMaterial.new()
	motion.direction = Vector3.UP
	motion.spread = 52
	motion.initial_velocity_min = 2.0
	motion.initial_velocity_max = 4.3
	motion.gravity = Vector3(0, -4, 0)
	confetti.process_material = motion
	var sparkle := PrismMesh.new()
	sparkle.size = Vector3(0.11, 0.18, 0.08)
	sparkle.material = Scenery.material(Color("#ffe18d"), 0.8)
	confetti.draw_pass_1 = sparkle
	at.add_child(confetti)
	confetti.position.y = 2.2
	confetti.finished.connect(confetti.queue_free)
	confetti.emitting = true

func _physics_process(delta: float) -> void:
	if not explorer.active:
		return
	if explorer.position.y < -18 or Vector2(explorer.position.x, explorer.position.z).length() > float(island.definition.radius) * 0.982:
		explorer.global_transform = spawn
		explorer.camera.rotation.x = -0.02
		explorer.velocity = Vector3.ZERO
	island.tick(delta, explorer)
	if island.id == "meadow" and is_instance_valid(opening):
		opening.tick(delta)
	sound.tick(delta, voice.playing and not voice.stream_paused, explorer.velocity.length() > 2 and explorer.is_on_floor())
	_update_opening()
	if explorer.velocity.length() > 1.2 or voice.playing:
		idle_guide = 0
	else:
		idle_guide += delta
		var wait := 11.0 if progress.upgrades.has("bell") else 24.0
		if idle_guide >= wait:
			idle_guide = 0
			_guide()
	if travel_queued:
		return
	if is_instance_valid(sky_writer):
		sky_writer.tick(delta)
		if explorer.position.distance_to(sky_writer.position) < 7.5:
			sky_writer.approach()
	var nearby := island.nearest_lesson(explorer.position)
	var shopping := island.id == "meadow" and market.quote >= 0
	if nearby and not shopping:
		nearby.help_after = progress.help_after(nearby.definition.get("study", ""))
		nearby.approach()
	if island.id == "meadow":
		sun_clock.tick(delta)
		if explorer.position.distance_to(sun_clock.position) < 7.5:
			sun_clock.approach()
		if explorer.position.distance_to(station.position) < 8.8:
			opening_step = -1
			hud.practice_step = -1
			station.approach()
		if not progress.ended and progress.stars.size() == catalog.star_order.size() and explorer.position.distance_to(Vector3(0, 0, 4)) < 8.0:
			progress.ended = true
			progress.write()
			_update_tree()
			_refresh_status()
			_celebrate(sockets)
			_record(catalog.lines.ending)
			queued_recording = catalog.lines.thanks


func _process(delta: float) -> void:
	clock += delta
	if not explorer.active:
		sound.tick(delta, voice.playing and not voice.stream_paused, false)
	cheer = maxf(0.0, cheer - delta)
	puff_hop = maxf(0.0, puff_hop - delta * 1.5)
	if explorer.active:
		var offset := explorer.basis * Vector3(-1.55, 1.48 + sin(clock * 4) * 0.13, -3.55)
		var destination := explorer.position + offset
		if explorer.reduced_motion:
			destination = explorer.position + explorer.basis * Vector3(-1.18, 1.65, -2.9)
		guide_time = maxf(0.0, guide_time - delta)
		if opening_step == 1 and not explorer.reduced_motion:
			destination += explorer.basis.x * sin(clock * 2.7) * 0.62
		elif opening_step == 2 and not explorer.reduced_motion:
			destination += explorer.basis.x * sin(clock * 2.4) * 0.95
		if guide_time > 0.0:
			var point := navigation - explorer.position
			var direction := Vector3(point.x, 0, point.z).normalized()
			destination = explorer.position + direction * 3.1 + Vector3.UP * 2.15
		pip.position = pip.position.lerp(destination + Vector3.UP * sin(cheer * 3.8) * 0.22, 1.0 - exp(-delta * 5.0))
	pip.look_at(explorer.camera.global_position + Vector3.UP * 0.04)
	left_wing.rotation.z = sin(clock * 24) * 0.62
	right_wing.rotation.z = -left_wing.rotation.z
	mossy.position.y = -0.79 + absf(sin(clock * 2.0)) * 0.06 + sin(PI * puff_hop) * 0.64
	mossy.look_at(Vector3(explorer.position.x, mossy.position.y, explorer.position.z))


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
		blockers.append(Vector4(-13 * t + sin(t * PI) * 1.15, lerpf(30, 21.6, t), 2.2, 0))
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
	var ray := PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.ZERO, 1)
	# Build the trail after the static terrain has registered in physics.
	await get_tree().physics_frame
	for i in range(1, 16):
		var t := i / 16.0
		var point := Vector3(-13 * t + sin(t * PI) * 1.15, 0, lerpf(30, 21.6, t))
		ray.from = point + Vector3.UP * 3
		ray.to = point - Vector3.UP * 4
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty():
			continue
		point.y = hit.position.y
		var slab := Scenery.column(path, 0.63, 0.09, point + Vector3.UP * 0.021, stone, 7)
		slab.scale.z = 0.78
		slab.rotation.y = i * 0.8
		if i % 4 == 0:
			var side := -1.35 if i % 8 == 0 else 1.35
			var post := point + Vector3(side, 0, -side * 0.5)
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



func _load_island(id: String, previous := "") -> void:
	if is_instance_valid(island):
		remove_child(island)
		island.queue_free()
	var home := id == "meadow"
	for object: Node3D in [$Meadow, station, mossy, sockets] + meadow_extras:
		object.visible = home
		object.process_mode = Node.PROCESS_MODE_INHERIT if home else Node.PROCESS_MODE_DISABLED
	island = IslandRuntime.new()
	island.setup(id, catalog, progress)
	island.narrated.connect(_record)
	island.lesson_completed.connect(_complete_lesson)
	island.portal_reached.connect(_request_travel)
	island.berry_collected.connect(_collect_berry)
	island.discovery_found.connect(_discover)
	island.bundle_gathered.connect(garden.gather)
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
	var position_on_arrival := AdventureContent.vec(island.definition.spawn) + Vector3.UP * 0.06
	var yaw := 0.0
	if home:
		yaw = deg_to_rad(47)
		if not previous.is_empty():
			for exit: Dictionary in island.definition.portals:
				if exit.to == previous:
					var portal := AdventureContent.vec(exit.at)
					var toward_center := Vector3(-portal.x, 0, -portal.z).normalized()
					position_on_arrival = portal + toward_center * 4.8 + Vector3.UP * 0.58
					yaw = atan2(-toward_center.x, -toward_center.z)
	explorer.position = position_on_arrival
	explorer.rotation.y = yaw
	explorer.camera.rotation.x = -0.02
	explorer.velocity = Vector3.ZERO
	spawn = explorer.global_transform
	pip.position = position_on_arrival + explorer.basis * Vector3(-1.2, 1.78, -3.2)
	guide_time = 0.0
	_set_sky(island.definition.palette)
	if is_instance_valid(sound):
		sound.set_zone(island.id)
	_update_tree()


func _request_travel(id: String) -> void:
	if travel_queued:
		return
	travel_queued = true
	_travel.call_deferred(id)


func _travel(id: String) -> void:
	var previous := island.id
	_load_island(id, previous)
	progress.zone = id
	progress.write()
	travel_queued = false
	opening_step = -1
	hud.practice_step = -1
	_refresh_status()
	_guide()


func _set_sky(palette: Dictionary) -> void:
	var environment: Environment = $Air.environment
	var sky := environment.sky.sky_material as ProceduralSkyMaterial
	var top := AdventureContent.color(int(palette.skyTop)).darkened(0.10)
	var horizon := AdventureContent.color(int(palette.skyBottom)).lerp(Color("#fff3dc"), 0.07)
	sky.sky_top_color = top
	sky.sky_horizon_color = horizon
	sky.ground_horizon_color = horizon
	sky.ground_bottom_color = AdventureContent.color(int(palette.grassB)).darkened(0.12)
	sky.sky_curve = 0.22
	sky.sun_angle_max = 14.0
	environment.background_energy_multiplier = 0.96
	environment.ambient_light_color = AdventureContent.color(int(palette.ambient)).lerp(Color("#ffe3bf"), 0.30)
	environment.ambient_light_energy = 0.52
	environment.ambient_light_sky_contribution = 0.42
	environment.reflected_light_source = 2
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.tonemap_exposure = 0.94
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.015
	environment.adjustment_contrast = 1.03
	environment.adjustment_saturation = 0.84
	environment.fog_light_color = AdventureContent.color(int(palette.fog)).lerp(horizon, 0.46)
	environment.fog_density = 0.0024
	environment.fog_sky_affect = 0.08
	$Sun.light_energy = 0.52 if island.id == "hollow" else 0.78
	$Sun.light_color = AdventureContent.color(int(palette.sun)).lerp(Color("#ffe2bd"), 0.24)
	$Sun.light_angular_distance = 1.2
	$Sun.shadow_blur = 1.1
	$Sun.directional_shadow_max_distance = 68.0

func _collect_berry() -> void:
	progress.stars[island.id] = true
	progress.write()
	_record(catalog.lines.found)
	queued_recording = catalog.lines.wake if progress.stars.size() == catalog.star_order.size() else catalog.lines.home
	_refresh_status()
	_celebrate(island)


func _discover(id: String) -> void:
	progress.discoveries[id] = true
	progress.write()
	if is_instance_valid(island) and is_instance_valid(island.honey):
		island.honey.cheer(1.3)
	for spec: Dictionary in island.definition.secrets:
		if spec.id == id:
			_record(spec.found)
			break
	_refresh_status()


func _guide() -> void:
	var line: Array
	var at := explorer.position
	if island.id == "hollow":
		navigation = Vector3(0, 0, 6)
		line = catalog.lines.hollow
	elif island.id == "meadow":
		if not progress.opening_ready():
			navigation = opening.current_position() if is_instance_valid(opening) else Vector3(0, 0, 4)
			line = opening.guide_line() if is_instance_valid(opening) else catalog.lines.explore
		elif progress.ended or progress.stars.size() == catalog.star_order.size():
			navigation = Vector3(0, 0, 5)
			line = catalog.lines.ending if progress.ended else catalog.lines.wake
		else:
			var distance := INF
			for portal in island.portals:
				var gap := at.distance_squared_to(portal.position)
				if gap < distance and not portal.get_meta("locked") and not progress.stars.has(portal.get_meta("destination")):
					distance = gap
					navigation = portal.position
			line = catalog.lines.arches
	elif progress.stars.has(island.id):
		navigation = island.portals[0].position
		line = catalog.lines.home
	elif is_instance_valid(island.berry):
		navigation = island.berry.position
		line = catalog.lines.collect
	else:
		var lesson := island.next_lesson(at)
		navigation = lesson.position if lesson else Vector3.ZERO
		line = catalog.lines.explore
	guide_time = 5.0
	_record(line)


func _refresh_status() -> void:
	var title: String = island.definition.name
	var count := progress.stars.size()
	if workshop:
		workshop.refresh()
	explorer.rainbow = progress.upgrades.has("rainbow")
	if market:
		market._refresh()
	var goal := "Follow the glowing arches"
	if island.id == "hollow":
		goal = "Explore by moonlight"
	elif progress.ended and island.id == "meadow":
		goal = "The Star Tree is awake"
	elif island.id == "meadow" and count == catalog.star_order.size():
		goal = "Visit the Star Tree"
	elif island.id == "meadow":
		if not progress.opening_ready():
			goal = "Wake the Star Tree  •  %d / 3 sunbeams" % progress.sunbeam_count()
		elif not (progress.solved.has("meadow-shape") and progress.solved.has("meadow-color")):
			goal = "Follow the Grove arch"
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
		if progress.stars.has(island.id):
			goal = "Return through the meadow arch"
		elif is_instance_valid(island.berry):
			goal = "Find the Starberry"
	hud.complete = station.solved and island.id == "meadow"
	hud.set_adventure(title, goal, count, progress.sparkles())
	if island.id == "meadow":
		hud.set_opening(progress.sunbeam_count(), 3)
	hud.set_tool(explorer.using_whisk, progress.bundles)
	if is_instance_valid(island):
		var opened := island.refresh_portals()
		if not opened.is_empty():
			if is_instance_valid(sound):
				sound.effect("win")
			if is_instance_valid(island.honey):
				island.honey.cheer(1.4)


func _add_tree_sockets() -> void:
	sockets = Node3D.new()
	add_child(sockets)
	sockets.position = Vector3(0, -1.07, 7.43)
	var rose := Scenery.material(Color("#ff83aa"), 0.86)
	for i in catalog.star_order.size():
		var at := Vector3((i - 2) * 1.45, 1.85, 0)
		Scenery.orb(sockets, 0.29, at, rose)
	_add_tree_crown()
	tree_light = OmniLight3D.new()
	add_child(tree_light)
	meadow_extras.append(tree_light)
	tree_light.position = Vector3(0, 5.8, 4)
	tree_light.light_color = Color("#ffd09c")
	tree_light.light_energy = 3.0
	tree_light.omni_range = 25.0


func _add_tree_crown() -> void:
	var crown := Node3D.new()
	crown.position = Vector3(0, 4.7, 4.0)
	add_child(crown)
	meadow_extras.append(crown)
	var glow := Scenery.material(Color("#ffe6a6"), 1.4)
	var soft := Scenery.material(Color("#fff4cf"), 0.55)
	for i in 34:
		var angle := i * 2.399963
		var ring := 1.1 + float(i % 5) * 0.42
		var tilt := float(i % 7) / 7.0
		var at := Vector3(cos(angle) * ring, -1.6 + tilt * 3.4, sin(angle) * ring)
		var star := Scenery.orb(crown, 0.075 + float(i % 3) * 0.025, at, glow if i % 3 else soft)
		star.scale.y = 1.4


func _update_tree() -> void:
	for i in catalog.star_order.size():
		sockets.get_child(i).visible = progress.stars.has(catalog.star_order[i])
	tree_light.visible = island.id == "meadow" and (progress.ended or progress.opening_ready())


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
		opening_step = -1
		_speak(GUIDE, GUIDE_CAPTION)
	hud.practice_step = opening_step
