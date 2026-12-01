extends Node3D

const GUIDE := preload("res://assets/voice/call-site-3dd02333.wav")
const DESKTOP := preload("res://assets/voice/pip-line-3d7fb4d3.wav")
const TOUCH := preload("res://assets/voice/pip-line-d95988b4.wav")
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
	hud.explorer = explorer
	hud.entered.connect(_enter)
	hud.legacy_imported.connect(_import_legacy)
	explorer.pause_requested.connect(_pause)
	explorer.narration_requested.connect(_replay)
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
	)
	pip.position = Vector3(-2.8, 1.0, 26)
	_add_tree_sockets()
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
	_refresh_status()


func _unhandled_input(event: InputEvent) -> void:
	if not explorer.active and (event.is_action_pressed("start") or (entered and event.is_action_pressed("pause"))):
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
	if island.id != "meadow":
		_guide()
	elif explorer.touch_mode:
		_speak(TOUCH, "Move with the thumb pad, drag to look around, and tap the glowing zap button when you see a sign. Tap the speaker by your goal to hear what to do next!")
	elif Input.get_connected_joypads().is_empty():
		_speak(DESKTOP, "Walk with W A S D, look with the mouse, and hop with space. When you see a glowing sign, click to zap it!")
	else:
		_speak(GUIDE, GUIDE_CAPTION)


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
	progress.solved["meadow-shape"] = true
	progress.write()
	_refresh_status()
	_celebrate(station)
	if progress.solved.has("meadow-color"):
		queued_recording = catalog.lines.arches


func _complete_lesson(lesson: LessonStation) -> void:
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
	if travel_queued:
		return
	if is_instance_valid(sky_writer):
		sky_writer.tick(delta)
		if explorer.position.distance_to(sky_writer.position) < 7.5:
			sky_writer.approach()
	var nearby := island.nearest_lesson(explorer.position)
	if nearby:
		nearby.approach()
	if island.id == "meadow":
		sun_clock.tick(delta)
		if explorer.position.distance_to(sun_clock.position) < 7.5:
			sun_clock.approach()
		if explorer.position.distance_to(station.position) < 8.8:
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
	cheer = maxf(0.0, cheer - delta)
	puff_hop = maxf(0.0, puff_hop - delta * 1.5)
	if explorer.active:
		var offset := explorer.basis * Vector3(-1.12, 1.6 + sin(clock * 4) * 0.15, -2.85)
		var destination := explorer.position + offset
		guide_time = maxf(0.0, guide_time - delta)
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
	island.sparkle_found.connect(func(key: String) -> void:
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
	_refresh_status()
	_guide()


func _set_sky(palette: Dictionary) -> void:
	var environment: Environment = $Air.environment
	var sky := environment.sky.sky_material as ProceduralSkyMaterial
	sky.sky_top_color = AdventureContent.color(int(palette.skyTop)).darkened(0.15)
	sky.sky_horizon_color = AdventureContent.color(int(palette.skyBottom)).darkened(0.06)
	sky.ground_horizon_color = sky.sky_horizon_color
	environment.fog_light_color = AdventureContent.color(int(palette.fog)).darkened(0.08)
	environment.ambient_light_color = AdventureContent.color(int(palette.ambient))
	$Sun.light_energy = 0.44 if island.id == "hollow" else 0.77
	$Sun.light_color = AdventureContent.color(int(palette.sun))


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
		if progress.ended or progress.stars.size() == catalog.star_order.size():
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
	var goal := "Follow the glowing arches"
	if island.id == "hollow":
		goal = "Explore by moonlight"
	elif progress.ended and island.id == "meadow":
		goal = "The Star Tree is awake"
	elif island.id == "meadow" and count == catalog.star_order.size():
		goal = "Visit the Star Tree"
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
	hud.set_tool(explorer.using_whisk, progress.bundles)


func _add_tree_sockets() -> void:
	sockets = Node3D.new()
	add_child(sockets)
	sockets.position = Vector3(0, -1.07, 7.43)
	var rose := Scenery.material(Color("#ff83aa"), 0.86)
	for i in catalog.star_order.size():
		var at := Vector3((i - 2) * 1.45, 1.85, 0)
		Scenery.orb(sockets, 0.29, at, rose)
	tree_light = OmniLight3D.new()
	add_child(tree_light)
	meadow_extras.append(tree_light)
	tree_light.position = Vector3(0, 5.8, 4)
	tree_light.light_color = Color("#ffd09c")
	tree_light.light_energy = 2.4
	tree_light.omni_range = 23.0


func _update_tree() -> void:
	for i in catalog.star_order.size():
		sockets.get_child(i).visible = progress.stars.has(catalog.star_order[i])
	tree_light.visible = progress.ended and island.id == "meadow"


func _import_legacy(code: String) -> void:
	if progress.import_legacy(code):
		get_tree().reload_current_scene.call_deferred()
	else:
		hud.show_import_error()
