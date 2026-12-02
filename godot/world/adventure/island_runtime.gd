class_name IslandRuntime
extends Node3D

signal narrated(line: Array)
signal lesson_completed(lesson: LessonStation)
signal portal_reached(destination: String)
signal berry_collected
signal discovery_found(id: String)
signal sparkle_found(id: String)
signal bundle_gathered(kind: String)
signal shard_found(line: Array)

var id: String
var catalog: AdventureContent
var checkpoint: AdventureSave
var definition: Dictionary
var lessons: Array[LessonStation] = []
var portals: Array[Node3D] = []
var friends: Array[Node3D] = []
var friend_hops: Array[float] = []
var secrets: Dictionary = {}
var accent: Color
var berry: Node3D
var time := 0.0
var enabled := false
var stage_art: Node3D
var stage_parts: Dictionary = {}
var stage_colliders: Dictionary = {}
var partial_stages := {}
var sparkles: MultiMeshInstance3D
var active_sparkles: Dictionary = {}
var curios: Array[Dictionary] = []
var gate_items: Dictionary = {}
var gather_target: Node3D
var gather_time := 0.0
var shard: Node3D
var shard_spec: Dictionary
var honey: Honey
var honey_idle := 0.0


func setup(zone_id: String, data: AdventureContent, progress: AdventureSave) -> void:
	id = zone_id
	catalog = data
	checkpoint = progress
	definition = data.zones[id]
	accent = AdventureContent.color(int(definition.palette.accent))


func _ready() -> void:
	if id != "meadow":
		var landscape: Node3D = load("res://assets/models/%s.glb" % id).instantiate()
		add_child(landscape)
		Scenery.restore_vertex_colors(landscape)
		Scenery.pastel_imported_art(landscape)
		landscape.find_child("Walkable", true, false).create_trimesh_collision()
		var scenery := StorybookScenery.new()
		scenery.setup(id, definition, landscape, _scenery_exclusions())
		add_child(scenery)
	if not definition.puzzles.is_empty():
		var art := load("res://assets/models/%s-puzzles.glb" % id) as PackedScene
		if art:
			stage_art = art.instantiate()
			add_child(stage_art)
	for spec: Dictionary in definition.stations + definition.puzzles:
		if spec.id == "meadow-shape":
			continue
		var lesson := LessonStation.new()
		lesson.name = spec.id
		lesson.help_after = checkpoint.help_after(spec.get("study", ""))
		lesson.setup(spec, catalog, accent, checkpoint.solved.has(spec.id), int(checkpoint.pages.get(spec.id, 0)))
		if id == "meadow" and spec.id == "meadow-color":
			lesson.rotation.y = -0.92
		elif lesson.position.z > 8 and spec.has("subject") and not spec.has("reward"):
			var approach := Vector3(0, 0, 24) - lesson.position
			lesson.rotation.y = atan2(approach.x, approach.z)
		lesson.page_turned.connect(func(key: String, page: int) -> void:
			checkpoint.pages[key] = page
			checkpoint.write()
		)
		lesson.narrated.connect(func(line: Array) -> void: narrated.emit(line))
		lesson.completed.connect(func(item: LessonStation) -> void:
			if is_instance_valid(honey):
				honey.cheer()
			lesson_completed.emit(item)
		)
		add_child(lesson)
		lessons.append(lesson)
		if stage_art and spec.has("art"):
			_attach_stage(spec)
			lesson.advanced.connect(_step_forward)
			lesson.completed.connect(func(item: LessonStation) -> void: _stage_state(item.definition.id, true))
	for spec: Dictionary in definition.portals:
		_add_portal(spec)
	_add_friends()
	_add_curios()
	for spec: Dictionary in definition.secrets:
		if checkpoint.discoveries.has(spec.id):
			continue
		if spec.gate is Dictionary and not checkpoint.gates.has(spec.gate.id):
			_add_secret_gate(spec)
		else:
			_add_discovery(spec)
	_add_sparkles()
	_add_shard()
	honey = Honey.new()
	add_child(honey)
	honey.spoke.connect(func(line: Array) -> void: narrated.emit(line))
	honey.petted.connect(func() -> void: narrated.emit(catalog.lines.praise))
	update_berry()


func _scenery_exclusions() -> Array[Vector4]:
	var out: Array[Vector4] = [Vector4(0, 0, 7, 0)]
	for spec: Dictionary in definition.stations + definition.puzzles:
		if spec.has("at"):
			out.append(Vector4(float(spec.at[0]), float(spec.at[2]), 4.0, 0))
	for spec: Dictionary in definition.portals:
		if spec.has("at"):
			out.append(Vector4(float(spec.at[0]), float(spec.at[2]), 3.2, 0))
	for spec: Dictionary in definition.friends:
		out.append(Vector4(float(spec.at[0]), float(spec.at[2]), 2.4, 0))
	for spec: Dictionary in definition.secrets:
		out.append(Vector4(float(spec.at[0]), float(spec.at[2]), 1.8, 0))
	return out


func tick(delta: float, explorer: Explorer) -> void:
	if not enabled:
		return
	time += delta
	if is_instance_valid(honey):
		if honey.target == null:
			honey.follow(explorer)
		if explorer.velocity.length() < 0.18:
			honey_idle += delta
		else:
			honey_idle = 0.0
		if honey_idle > 24.0:
			honey_idle = 0.0
			var hint_target := nearest_lesson(explorer.position)
			if hint_target and not hint_target.solved:
				honey.say(hint_target.definition.hint)
	for lesson in lessons:
		lesson.face_player(explorer, delta)
	for i in friends.size():
		var friend := friends[i]
		friend_hops[i] = maxf(0, friend_hops[i] - delta * 1.45)
		friend.position.y = float(definition.friends[i].at[1]) + 0.07 * absf(sin(time * 2.2 + i)) + 0.7 * sin(PI * friend_hops[i])
		var look := Vector3(explorer.position.x, friend.position.y, explorer.position.z)
		if look.distance_squared_to(friend.position) > 0.02:
			friend.rotation.y = atan2(look.x - friend.position.x, look.z - friend.position.z)
	for portal in portals:
		var swirl: MeshInstance3D = portal.get_meta("swirl")
		swirl.rotate_y(delta * 0.45)
		var gap := explorer.position.distance_to(portal.position)
		if portal.get_meta("locked"):
			if gap < 4.5 and not portal.get_meta("told"):
				portal.set_meta("told", true)
				narrated.emit(catalog.lines.sleepy if portal.get_meta("destination") == "hollow" else catalog.lines.arches)
		elif gap < 2.35:
			portal_reached.emit(portal.get_meta("destination"))
			return
	_tick_curios(delta, explorer)
	if is_instance_valid(berry):
		berry.position.y = float(definition.center[1]) + 1.25 + sin(time * 2.4) * 0.21
		berry.rotation.y += delta * 0.85
		if explorer.position.distance_to(berry.position) < 2.3:
			berry.queue_free()
			berry = null
			if is_instance_valid(honey):
				honey.cheer()
			berry_collected.emit()
	_tick_sparkles(explorer.position + Vector3.UP * 0.75, delta)
	if is_instance_valid(shard):
		shard.rotation.y = time
		if explorer.position.distance_to(shard.position) < 1.8:
			checkpoint.shards[shard_spec.id] = true
			checkpoint.write()
			shard.queue_free()
			shard = null
			shard_found.emit(shard_spec.collect)
	for key: String in secrets.keys():
		var treasure: Node3D = secrets[key]
		treasure.rotation.y += delta * 0.48
		if explorer.position.distance_to(treasure.position) < 1.85:
			treasure.queue_free()
			secrets.erase(key)
			if is_instance_valid(honey):
				honey.cheer()
			discovery_found.emit(key)


func nearest_lesson(at: Vector3) -> LessonStation:
	var closest: LessonStation
	var distance := 10.5
	for lesson in lessons:
		var gap := at.distance_to(lesson.position)
		if gap < distance:
			distance = gap
			closest = lesson
	return closest


func next_lesson(at: Vector3) -> LessonStation:
	var closest: LessonStation
	var distance := INF
	for lesson in lessons:
		if lesson.solved or int(lesson.definition.get("reward", 6)) != 6:
			continue
		var gap := at.distance_squared_to(lesson.position)
		if gap < distance:
			distance = gap
			closest = lesson
	return closest


func update_berry() -> bool:
	if id not in catalog.star_order or checkpoint.stars.has(id) or is_instance_valid(berry):
		return false
	for spec: Dictionary in definition.stations:
		if not checkpoint.solved.has(spec.id):
			return false
	berry = Node3D.new()
	add_child(berry)
	berry.position = AdventureContent.vec(definition.center) + Vector3.UP * 1.25
	var rose := Scenery.material(Color("#ff5e9c"), 0.68)
	var leaf := Scenery.material(Color("#b6fa8a"), 0.28)
	var gem := Scenery.orb(berry, 0.55, Vector3.ZERO, rose)
	gem.scale = Vector3(1.0, 1.24, 1.0)
	for i in 5:
		var petal := Scenery.orb(berry, 0.19, Vector3(sin(i * TAU / 5), 0, cos(i * TAU / 5)) * 0.32 + Vector3.UP * 0.49, leaf)
		petal.scale.y = 0.44
	var beam := Scenery.material(Color("#ffaad0"), 0.53)
	beam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam.albedo_color.a = 0.19
	var beam_mesh := Scenery.column(berry, 0.32, 15, Vector3(0, 6, 0), beam)
	beam_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Scenery.ring(berry, 0.95, 0.046, Vector3(0, -0.26, 0), rose)
	return true


func _add_portal(spec: Dictionary) -> void:
	var arch := Node3D.new()
	add_child(arch)
	arch.position = AdventureContent.vec(spec.at)
	arch.rotation.y = spec.yaw
	arch.set_meta("destination", spec.to)
	arch.set_meta("told", false)
	var locked: bool = not checkpoint.island_unlocked(spec.to)
	arch.set_meta("locked", locked)
	var stone := Scenery.material(Color("#ded0e7"))
	var glow := Scenery.material(AdventureContent.color(int(spec.color)), 0.42)
	var plinth := Scenery.material(Color("#68658a"))
	for side in [-1.0, 1.0]:
		Scenery.column(arch, 0.40, 2.52, Vector3(side * 2.05, 1.30, 0), stone, 8)
		Scenery.column(arch, 0.65, 0.24, Vector3(side * 2.05, 0.12, 0), plinth, 8)
		Scenery.orb(arch, 0.19, Vector3(side * 2.05, 2.42, 0), glow)
	for i in 13:
		var angle := PI * i / 12
		var block := Scenery.box(arch, Vector3(0.53, 0.46, 0.73), Vector3(cos(angle) * 2.05, 2.62 + sin(angle) * 2.05, 0), stone)
		block.rotation.z = angle
	var swirl := Scenery.ring(arch, 1.54, 0.075, Vector3(0, 1.91, 0), glow)
	swirl.rotation.x = PI / 2
	swirl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arch.set_meta("swirl", swirl)
	var veil := glow.duplicate() as StandardMaterial3D
	veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	veil.albedo_color.a = 0.19
	Scenery.orb(arch, 1.75, Vector3(0, 1.88, 0), veil).scale = Vector3(1, 1.06, 0.065)
	if locked:
		var thicket := Node3D.new()
		arch.add_child(thicket)
		arch.set_meta("thicket", thicket)
		var moss := Scenery.material(Color("#576e78"))
		for i in 7:
			var stem := Scenery.box(thicket, Vector3(0.21, 2.82, 0.25), Vector3((i - 3) * 0.49, 1.58, 0.24), moss)
			stem.rotation.z = cos(i * 1.6) * 0.29
	var title := Label3D.new()
	title.text = spec.title
	title.font_size = 52
	title.pixel_size = 0.013
	title.outline_size = 11
	title.modulate = Color("#fff3d9") if not locked else Color("#b9b2c8")
	title.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	arch.add_child(title)
	title.position = Vector3(0, 5.18, 0)
	arch.set_meta("title_label", title)
	if checkpoint.stars.has(spec.to):
		Scenery.orb(arch, 0.26, Vector3(0, 5.94, 0), glow)
	portals.append(arch)


func _add_friends() -> void:
	var cast: Node3D = load("res://assets/models/%s-friends.glb" % id).instantiate()
	add_child(cast)
	for spec: Dictionary in definition.friends:
		var friend := cast.find_child(spec.id, true, false) as Node3D
		friend.position = AdventureContent.vec(spec.at)
		var target := ZapTarget.new(Vector3(2, 1.7, 2))
		friend.add_child(target)
		target.position.y = 0.7
		target.zapped.connect(_greet.bind(friends.size(), spec.fact))
		_decorate_friend(friend)
		_keep_out(friend)
		friends.append(friend)
		friend_hops.append(0.0)


func _decorate_friend(friend: Node3D) -> void:
	var ink := Scenery.material(Color("#25283d"))
	var blush := Scenery.material(Color("#ff9fb2"), 0.55)
	var foot := Scenery.material(Color("#6c5b7b"))
	var mouth := Scenery.orb(friend, 0.12, Vector3(0, 0.47, 0.60), ink)
	mouth.scale = Vector3(1.35, 0.45, 0.32)
	for side in [-1.0, 1.0]:
		var cheek := Scenery.orb(friend, 0.10, Vector3(side * 0.33, 0.55, 0.51), blush)
		cheek.scale = Vector3(1.3, 0.75, 0.4)
		var shoe := Scenery.orb(friend, 0.14, Vector3(side * 0.22, 0.08, 0.28), foot)
		shoe.scale = Vector3(1.1, 0.7, 1.35)
	var tuft_mesh := PrismMesh.new()
	tuft_mesh.size = Vector3(0.28, 0.36, 0.20)
	var tuft := Scenery.place(friend, tuft_mesh, Vector3(0, 1.30, 0.08), blush)
	tuft.rotation.z = PI


func _keep_out(friend: Node3D) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 0.78
	cylinder.height = 1.5
	shape.shape = cylinder
	shape.position.y = 0.75
	body.add_child(shape)
	friend.add_child(body)


func _greet(index: int, recording: Array) -> void:
	friend_hops[index] = 1.0
	narrated.emit(recording)


func _add_discovery(spec: Dictionary) -> void:
	var treasure := Node3D.new()
	add_child(treasure)
	treasure.position = AdventureContent.vec(spec.at) + Vector3.UP * 0.68
	var shiny := Scenery.material(AdventureContent.color(int(spec.color)), 0.40)
	match spec.trophy:
		"book":
			Scenery.box(treasure, Vector3(0.63, 0.16, 0.48), Vector3.ZERO, shiny)
		"lantern", "chime":
			Scenery.column(treasure, 0.24, 0.49, Vector3.ZERO, shiny, 7)
		_:
			Scenery.orb(treasure, 0.31, Vector3.ZERO, shiny).scale = Vector3(1.0, 1.28, 0.91)
	secrets[spec.id] = treasure


func _attach_stage(spec: Dictionary) -> void:
	var closed := stage_art.find_child("Puzzle%dClosed" % int(spec.art), true, false) as Node3D
	var open := stage_art.find_child("Puzzle%dOpen" % int(spec.art), true, false) as Node3D
	stage_parts[spec.id] = [closed, open]
	var colliders: Array[StaticBody3D] = []
	for stage: Node3D in [closed, open]:
		var surface := stage.find_child("WalkSurface", true, false) as MeshInstance3D
		if surface:
			surface.hide()
			surface.create_trimesh_collision()
			colliders.append(surface.get_child(0))
		else:
			colliders.append(null)
	stage_colliders[spec.id] = colliders
	_stage_state(spec.id, checkpoint.solved.has(spec.id))
	var steps: Array[Node3D] = []
	for step in range(1, int(spec.get("physical_steps", 1))):
		var part := stage_art.find_child("Puzzle%dStep%d" % [int(spec.art), step], true, false) as Node3D
		if part:
			part.hide()
			# These optional intermediate surfaces are replaced by the full
			# collision surface when the whole mechanism opens.
			var mesh := part.find_child("WalkSurface", true, false) as MeshInstance3D
			if mesh:
				mesh.hide()
				mesh.create_trimesh_collision()
				mesh.get_child(0).set_deferred("collision_layer", 0)
			steps.append(part)
	partial_stages[spec.id] = steps


func _stage_state(key: String, open: bool) -> void:
	var stages: Array = stage_parts[key]
	var colliders: Array = stage_colliders[key]
	for part: Node3D in partial_stages.get(key, []):
		_show_partial(part, false)
	for i in 2:
		var visible_stage := (i == 1) == open
		stages[i].visible = visible_stage
		if colliders[i]:
			colliders[i].set_deferred("collision_layer", 1 if visible_stage else 0)


func _add_sparkles() -> void:
	sparkles = MultiMeshInstance3D.new()
	sparkles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sparkles)
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	var jewel := PrismMesh.new()
	jewel.size = Vector3(0.33, 0.49, 0.30)
	jewel.material = Scenery.material(Color("#ffe286"), 0.95)
	multimesh.mesh = jewel
	multimesh.instance_count = definition.sparkles.size()
	sparkles.multimesh = multimesh
	for i in definition.sparkles.size():
		if not checkpoint.collected.has("%s:%d" % [id, i]):
			active_sparkles[i] = AdventureContent.vec(definition.sparkles[i])
		multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), Vector3.ZERO))


func _tick_sparkles(player: Vector3, delta: float) -> void:
	for index: int in active_sparkles.keys():
		var point: Vector3 = active_sparkles[index]
		var distance := point.distance_to(player)
		if distance < 1.12:
			active_sparkles.erase(index)
			sparkles.multimesh.set_instance_transform(index, Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), point))
			sparkle_found.emit("%s:%d" % [id, index])
			continue
		if distance < (7.3 if checkpoint.upgrades.has("magnet") else 3.3):
			point = point.lerp(player, 1.0 - exp(-delta * 6.0))
			active_sparkles[index] = point
		var sway := Vector3.UP * sin(time * 2.6 + index) * 0.13
		sparkles.multimesh.set_instance_transform(index, Transform3D(Basis(Vector3.UP, time + index), point + sway))


func refresh_portals() -> Array[String]:
	var opened: Array[String] = []
	for portal in portals:
		var destination: String = portal.get_meta("destination")
		if portal.get_meta("locked") and checkpoint.island_unlocked(destination):
			portal.set_meta("locked", false)
			portal.set_meta("told", false)
			var thicket: Node = portal.get_meta("thicket")
			if is_instance_valid(thicket):
				thicket.queue_free()
			var label: Label3D = portal.get_meta("title_label")
			if is_instance_valid(label):
				label.modulate = Color("#fff3d9")
			opened.append(destination)
	return opened


func unlock_hollow() -> void:
	refresh_portals()


func _add_curios() -> void:
	var scenery: Node3D = load("res://assets/models/%s-curios.glb" % id).instantiate()
	add_child(scenery)
	for spec: Dictionary in definition.curios:
		var prop := scenery.find_child(spec.model, true, false) as Node3D
		var at := {"stone": 0.96, "mote": 1.2, "petal": 0.95, "dust": 0.6}
		var target := ZapTarget.new(Vector3(1.64, 1.45, 1.64))
		prop.add_child(target)
		target.position.y = at.get(spec.kind, 0.55)
		var item := {"model": prop, "target": target, "ready": 0.0, "spec": spec, "gaze": 0.0, "told": false}
		target.zapped.connect(_zap_curio.bind(item))
		curios.append(item)


func _zap_curio(item: Dictionary) -> void:
	if item.spec.kind == "stone":
		narrated.emit(item.spec.effect)
	elif item.ready <= 0:
		_rest_curio(item)
		narrated.emit(item.spec.effect)
	else:
		narrated.emit(item.spec.regrowth)


func _rest_curio(item: Dictionary) -> void:
	item.ready = float(item.spec.regrow)
	var model: Node3D = item.model
	var tween := model.create_tween()
	tween.tween_property(model, "scale", Vector3(0.70, 0.25, 0.70), 0.22)


func _tick_curios(delta: float, player: Explorer) -> void:
	var camera := player.camera
	var forward := -camera.global_basis.z
	var nearest: Dictionary = {}
	var score := 0.88
	for item in curios:
		if item.ready > 0.0:
			item.ready -= delta
			if item.ready <= 0.0:
				item.model.create_tween().tween_property(item.model, "scale", Vector3.ONE, 0.5)
			continue
		var prop: ZapTarget = item.target
		var ray := prop.global_position - camera.global_position
		var facing := forward.dot(ray.normalized())
		if item.spec.kind == "stone":
			item.gaze = float(item.gaze) + delta if facing > 0.946 and ray.length() < 4.6 else 0.0
			if item.gaze > 0.7 and not item.told:
				item.told = true
				narrated.emit(item.spec.effect)
		elif item.spec.gather and facing >= score and ray.length() < 7.5:
			nearest = item
			score = facing
	for gate: Dictionary in gate_items.values():
		var prop: ZapTarget = gate.target
		var ray := prop.global_position - camera.global_position
		var facing := forward.dot(ray.normalized())
		if ray.length() < 5.7 and not gate.told:
			gate.told = true
			narrated.emit(gate.spec.gate.teach)
		if gate.spec.gate.kind == "drift" and facing >= score and ray.length() < 7.5:
			nearest = gate
			score = facing
	if nearest.is_empty() or not player.using_whisk or not player.zap_held():
		gather_time = 0.0
		gather_target = null
		return
	if gather_target != nearest.target:
		gather_target = nearest.target
		gather_time = 0.0
	gather_time += delta
	if gather_time < 1.7:
		return
	gather_time = 0.0
	if nearest.has("gate"):
		_open_secret_gate(nearest)
	else:
		_rest_curio(nearest)
		bundle_gathered.emit(nearest.spec.kind)
		narrated.emit(catalog.garden.gifts[nearest.spec.kind].gathered if catalog.garden.gifts.has(nearest.spec.kind) else nearest.spec.effect)


func _add_secret_gate(spec: Dictionary) -> void:
	var gate := ZapTarget.new(Vector3(1.6, 1.9, 1.48))
	add_child(gate)
	gate.position = AdventureContent.vec(spec.gate.at) + Vector3.UP * 0.66
	var veil := Scenery.material(Color("#a0e6ff") if spec.gate.kind != "drift" else Color("#90ec90"), 0.33)
	for i in 5:
		var leaf := Scenery.orb(gate, 0.34, Vector3((i - 2) * 0.26, sin(i * 0.7) * 0.56, 0), veil)
		leaf.scale = Vector3(0.75, 1.74, 0.53)
	var item := {"gate": true, "target": gate, "spec": spec, "told": false}
	gate_items[spec.gate.id] = item
	if spec.gate.kind != "drift":
		gate.zapped.connect(_open_secret_gate.bind(item))


func _open_secret_gate(item: Dictionary) -> void:
	var spec: Dictionary = item.spec
	if checkpoint.gates.has(spec.gate.id):
		return
	checkpoint.gates[spec.gate.id] = true
	checkpoint.write()
	item.target.queue_free()
	gate_items.erase(spec.gate.id)
	_add_discovery(spec)
	narrated.emit(spec.gate.open)


func _add_shard() -> void:
	for spec: Dictionary in catalog.hub.ornaments:
		if spec.get("zone") != id or checkpoint.shards.has(spec.id):
			continue
		shard_spec = spec
		var at := AdventureContent.vec(definition.shard)
		var crystal := PrismMesh.new()
		crystal.size = Vector3(0.57, 0.95, 0.42)
		var glow := Scenery.material(AdventureContent.color(int(spec.color)), 0.8)
		shard = Scenery.place(self, crystal, at + Vector3.UP * 1.17, glow)
		Scenery.column(self, 0.72, 0.31, at + Vector3.UP * 0.13, Scenery.material(Color("#7b6d91")))
		Scenery.ring(self, 0.68, 0.07, at + Vector3.UP * 0.32, glow)
		break


func _step_forward(lesson: LessonStation, step: int) -> void:
	var key: String = lesson.definition.id
	var parts: Array = partial_stages.get(key, [])
	if step > parts.size():
		return
	_stage_state(key, false)
	stage_parts[key][0].hide()
	if stage_colliders[key][0]:
		stage_colliders[key][0].set_deferred("collision_layer", 0)
	_show_partial(parts[step - 1], true)


func _show_partial(part: Node3D, showing: bool) -> void:
	part.visible = showing
	var mesh := part.find_child("WalkSurface", true, false)
	if mesh:
		mesh.get_child(0).set_deferred("collision_layer", 1 if showing else 0)
