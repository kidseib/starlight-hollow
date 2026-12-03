class_name LessonStation
extends Node3D

signal narrated(line: Array)
signal completed(lesson: LessonStation)
signal page_turned(id: String, page: int)
signal advanced(lesson: LessonStation, step: int)

var definition: Dictionary
var catalog: AdventureContent
var accent: Color
var solved := false
var prompted := false
var progress := 0
var misses := 0
var total_misses := 0
var help_after := 2
var targets: Array[ZapTarget] = []
var tiles: Array[MeshInstance3D] = []
var icons: Array[Sprite3D] = []
var markers: Array[MeshInstance3D] = []
var beacon: MeshInstance3D
var idle_surface: Material
var bright_surface: Material
var dim_surface: Material
var narrowed: Array[int] = []
var time := 0.0
var show_step := -1
var moving := false
var choice_home: Array[Vector3] = []
var wait := 0.0
var watching := false
var feedback := 0.0
var sign_icon: Sprite3D
var center_target: ZapTarget
var page := 0
var round_ask: Array = []
var choices: Array
var answers: Array
var section := 0
var beat_player: AudioStreamPlayer3D
var beat_audio := {}
var focused := true
var focus_layers := {}


func setup(data: Dictionary, content: AdventureContent, color: Color, finished: bool, saved_page := 0) -> void:
	definition = data
	catalog = content
	accent = color
	solved = finished
	page = saved_page
	choices = definition.choices
	answers = definition.answers
	moving = bool(data.get("moving", false))
	if definition.kind == "pages":
		choices = definition.rounds[page].choices
		answers = [definition.rounds[page].answer]
	position = AdventureContent.vec(data.at)
	rotation.y = data.yaw


func _ready() -> void:
	_settle_on_ground()
	_add_base_collision()
	var wood := Scenery.material(Color("#8a5b3c"))
	var stone := Scenery.material(Color("#b9aa92"))
	var ink := Scenery.material(Color("#3e342f"))
	var cream := Scenery.material(Color("#fff1cf"))
	idle_surface = cream
	bright_surface = Scenery.material(Color("#ffd36e"), 0.8)
	dim_surface = Scenery.material(Color("#c9bda8"))
	Scenery.column(self, 2.48, 0.22, Vector3(0, 0.09, 0), ink)
	Scenery.column(self, 2.31, 0.1, Vector3(0, 0.23, 0), stone)
	Scenery.ring(self, 2.25, 0.08, Vector3(0, 0.28, 0), wood)
	center_target = ZapTarget.new(Vector3(1.65, 1.6, 0.8))
	add_child(center_target)
	center_target.position = Vector3(0, 3.24, 0)
	center_target.zapped.connect(replay)
	var center_card := FaceCamera.new()
	center_target.add_child(center_card)
	Scenery.orb(center_card, 0.79, Vector3.ZERO, ink).scale.z = 0.33
	sign_icon = Scenery.picture(center_card, catalog.glyph(definition.sign), 1.63, Vector3(0, 0, 0.36), false)

	# The old floating triangle above every station read as litter on the
	# horizon. A little timber frame with a hanging lantern marks the same
	# "this one is live" beacon in the world instead of in mid-air.
	var beam_y := 3.55
	for side in [-1.0, 1.0]:
		Scenery.column(self, 0.11, beam_y, Vector3(side * 1.62, beam_y * 0.5, -0.9), wood, 8)
		Scenery.orb(self, 0.17, Vector3(side * 1.62, beam_y + 0.06, -0.9), stone)
	Scenery.box(self, Vector3(3.62, 0.16, 0.20), Vector3(0, beam_y, -0.9), wood)
	Scenery.box(self, Vector3(3.30, 0.10, 0.26), Vector3(0, beam_y + 0.14, -0.9), stone)
	for i in 7:
		var leaf := Scenery.orb(self, 0.10, Vector3(-1.55 + i * 0.52, beam_y + 0.27 + sin(i * 1.7) * 0.07, -0.9), Scenery.material(Color("#5c9a5e")))
		leaf.scale = Vector3(1.35, 0.55, 0.75)
	Scenery.column(self, 0.018, 0.42, Vector3(0, beam_y - 0.22, -0.9), stone, 5)
	beacon = Scenery.orb(self, 0.20, Vector3(0, beam_y - 0.55, -0.9), bright_surface)
	Scenery.ring(self, 0.24, 0.035, Vector3(0, beam_y - 0.34, -0.9), stone)
	Scenery.ring(self, 0.17, 0.03, Vector3(0, beam_y - 0.78, -0.9), stone)
	# A worn moss ring and two stepping stones seat the booth on the ground.
	Scenery.column(self, 2.62, 0.035, Vector3(0, 0.005, 0), Scenery.material(Color("#6f9b58"))).scale.z = 0.82
	for i in 2:
		var step := Scenery.column(self, 0.42, 0.06, Vector3((i - 0.5) * 0.62, 0.03, 1.52 + i * 0.42), stone, 7)
		step.scale.z = 0.62
	var count: int = choices.size()
	if definition.kind == "pages":
		for item: Dictionary in definition.rounds:
			count = maxi(count, item.choices.size())
	for i in count:
		var at := Vector3((i - (count - 1) * 0.5) * 1.62, 2.32, 0.77)
		var target := ZapTarget.new(Vector3(1.38, 1.36, 1.10))
		add_child(target)
		target.position = at
		choice_home.append(at)
		target.zapped.connect(select.bind(i))
		targets.append(target)
		Scenery.column(self, 0.13, 1.82, Vector3(at.x, 0.93, at.z), wood, 8)
		var card := FaceCamera.new()
		target.add_child(card)
		Scenery.ring(card, 0.79, 0.055, Vector3(0, 0, 0.02), wood)
		tiles.append(Scenery.orb(card, 0.72, Vector3.ZERO, idle_surface))
		tiles.back().scale.z = 0.52
		Scenery.orb(card, 0.64, Vector3(0, 0, 0.045), ink).scale.z = 0.52
		icons.append(Scenery.picture(card, catalog.glyph(choices[mini(i, choices.size() - 1)].glyph), 1.18, Vector3(0, 0, 0.39), false))
	if not definition.pattern.is_empty():
		var pattern_card := FaceCamera.new()
		add_child(pattern_card)
		pattern_card.position = Vector3(0, 2.58, 0)
		for i in definition.pattern.size():
			Scenery.picture(pattern_card, catalog.glyph(definition.pattern[i]), 0.86,
				Vector3((i - (definition.pattern.size() - 1) * 0.5) * 0.96, 0, 0.73), false)
	if definition.kind in ["sequence", "memory", "rhythm"]:
		for i in definition.answers.size():
			var x: float = (i - (definition.answers.size() - 1) * 0.5) * 0.42
			markers.append(Scenery.orb(self, 0.12, Vector3(x, 2.35, 0.91), ink))
	if definition.kind == "pages":
		_set_page()
	if definition.kind == "rhythm":
		beat_player = AudioStreamPlayer3D.new()
		add_child(beat_player)
		beat_player.unit_size = 6
		beat_audio = {"clap": _beat_tone(183.0, 0.20, 0.84), "stomp": _beat_tone(64.0, 0.27, 0.28),
			"tap": _beat_tone(710.0, 0.12, 0.45)}
	if solved:
		_finish_visuals()


func _settle_on_ground() -> void:
	var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30.0, global_position - Vector3.UP * 30.0, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		global_position.y = hit.position.y + 0.04


func set_focus(active: bool) -> void:
	if active == focused:
		return
	var leaving := not active and focused
	focused = active
	visible = active
	for body: StaticBody3D in find_children("*", "StaticBody3D", true, false):
		if body is ZapTarget:
			if leaving:
				focus_layers[body] = body.collision_layer
			body.set_deferred("collision_layer", focus_layers.get(body, 2) if active else 0)
		else:
			if leaving:
				focus_layers[body] = body.collision_layer
			body.set_deferred("collision_layer", focus_layers.get(body, 1) if active else 0)


func _add_base_collision() -> void:
	RenderStyle.blob_shadow(self, 2.15, 0.20)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 2.35
	cylinder.height = 0.30
	shape.shape = cylinder
	shape.position.y = 0.15
	body.add_child(shape)
	add_child(body)


func approach() -> void:
	if not prompted and not solved:
		replay()


func replay() -> void:
	if solved:
		narrated.emit(definition.get("success", catalog.lines.praise))
		return
	var first := not prompted
	prompted = true
	if definition.kind == "pages":
		var ask: Array = definition.rounds[page].ask
		if first and page == 0:
			_queue_line(definition.prompt, ask)
		else:
			_queue_line([], ask)
		return
	if definition.kind == "rhythm":
		var cue: Array = definition.rounds[section].ask
		watching = true
		show_step = -1
		if first:
			_queue_line(definition.prompt, cue)
		else:
			_queue_line([], cue)
		return
	narrated.emit(definition.prompt)
	if definition.kind == "memory":
		watching = true
		show_step = -1
		wait = catalog.clip(definition.prompt[0]).get_length() + 0.15
		_light(-1)


func select(index: int) -> void:
	if solved or watching or feedback > 0.0 or not round_ask.is_empty() or index >= choices.size():
		return
	if definition.kind in ["memory", "pages", "rhythm"] and not prompted:
		replay()
		return
	prompted = true
	if definition.kind == "rhythm":
		_play_beat(choices[index].key)
	if choices[index].key != answers[progress]:
		misses += 1
		total_misses += 1
		var line: Array = definition.get("wrong", catalog.lines.retry) if misses == 1 else definition.hint
		narrated.emit(line)
		var wobble := create_tween()
		wobble.tween_property(tiles[index], "rotation_degrees:z", 5.0, 0.05)
		wobble.tween_property(tiles[index], "rotation_degrees:z", -5.0, 0.08)
		wobble.tween_property(tiles[index], "rotation_degrees:z", 0.0, 0.06)
		feedback = 0.45
		if misses >= help_after and definition.kind != "memory":
			_narrow()
			for i in choices.size():
				if choices[i].key == answers[progress]:
					_light(i)
		return
	misses = 0
	_restore_choices()
	if definition.kind == "pages":
		var last: bool = page >= definition.rounds.size() - 1
		if last:
			_complete()
		else:
			var praise: Array = definition.rounds[page].praise
			page += 1
			page_turned.emit(definition.id, page)
			_set_page()
			_queue_line(praise, definition.rounds[page].ask)
		return
	var pop := create_tween()
	var base_scale := tiles[index].scale
	pop.tween_property(tiles[index], "scale", base_scale * 1.14, 0.10)
	pop.tween_property(tiles[index], "scale", base_scale, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_answer_sparkle(targets[index])
	progress += 1
	advanced.emit(self, progress)
	if progress >= answers.size():
		_complete()
		return
	_light(index)
	markers[progress - 1].material_override = bright_surface
	if definition.kind == "rhythm" and section == 0 and progress == definition.rounds[0].beats.size():
		section = 1
		replay()
		return
	var spoken: Array = choices[index].get("say", [])
	if not spoken.is_empty():
		narrated.emit(spoken)
	feedback = 0.22


func _answer_sparkle(at: Node3D) -> void:
	var burst := CPUParticles3D.new()
	burst.amount = 12
	burst.lifetime = 0.65
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.local_coords = false
	burst.direction = Vector3.UP
	burst.spread = 55.0
	burst.initial_velocity_min = 0.7
	burst.initial_velocity_max = 1.7
	burst.gravity = Vector3(0, -2.0, 0)
	burst.scale_amount_min = 0.35
	burst.scale_amount_max = 0.8
	var spark := SphereMesh.new()
	spark.radius = 0.04
	spark.height = 0.08
	spark.radial_segments = 5
	spark.rings = 3
	spark.material = Scenery.material(Color("#ffe7a0"), 1.4)
	burst.mesh = spark
	add_child(burst)
	burst.global_position = at.global_position + Vector3.UP * 0.35
	burst.emitting = true
	burst.finished.connect(burst.queue_free)


func face_player(_player: Node3D, _delta: float) -> void:
	# Answer hitboxes stay world-stable; only their visual cards face the player.
	pass


func _process(delta: float) -> void:
	time += delta
	beacon.position.y = 4.68 + sin(time * 2.6) * 0.17
	if moving and not solved:
		for i in mini(targets.size(), choice_home.size()):
			targets[i].position = choice_home[i] + Vector3(sin(time * 0.95 + i * 1.7) * 0.16, sin(time * 1.35 + i * 0.8) * 0.055, 0.0)
	if feedback > 0.0:
		feedback -= delta
		if feedback <= 0.0 and misses < help_after and not solved:
			_light(-1)
	if not round_ask.is_empty():
		wait -= delta
		if wait <= 0.0:
			var cue := round_ask
			round_ask = []
			_queue_line([], cue)
		return
	if not watching:
		return
	wait -= delta
	if wait > 0.0:
		return
	show_step += 1
	var demo: Array = definition.rounds[section].beats if definition.kind == "rhythm" else answers
	if show_step >= demo.size():
		watching = false
		_light(-1)
		narrated.emit(catalog.lines.copy)
		return
	for i in choices.size():
		if choices[i].key == demo[show_step]:
			_light(i)
			if definition.kind == "rhythm":
				_play_beat(demo[show_step])
	wait = 0.85


func _light(index: int) -> void:
	for i in tiles.size():
		tiles[i].material_override = bright_surface if index == i else (dim_surface if narrowed.has(i) else idle_surface)
		if index < 0 or index == i:
			icons[i].modulate = Color(1, 1, 1)
		elif narrowed.has(i):
			icons[i].modulate = Color(0.42, 0.42, 0.50, 0.38)
		else:
			icons[i].modulate = Color(0.58, 0.60, 0.68)


func _narrow() -> void:
	if definition.kind in ["memory", "rhythm"]:
		return
	for i in choices.size():
		if choices[i].key != answers[progress] and not narrowed.has(i):
			narrowed.append(i)
			targets[i].set_deferred("collision_layer", 0)
			return


func _restore_choices() -> void:
	narrowed.clear()
	for i in targets.size():
		targets[i].set_deferred("collision_layer", 2)
	_light(-1)


func _finish_visuals() -> void:
	var finished := Scenery.material(Color("#c0ff97"), 0.7)
	beacon.visible = false
	for tile in tiles:
		tile.material_override = finished
	for marker in markers:
		marker.material_override = finished
	for icon in icons:
		icon.modulate = Color.WHITE


func _complete() -> void:
	solved = true
	_restore_choices()
	_finish_visuals()
	narrated.emit(definition.get("success", catalog.lines.praise))
	completed.emit(self)


func _set_page() -> void:
	narrowed.clear()
	var current: Dictionary = definition.rounds[page]
	choices = current.choices
	answers = [current.answer]
	sign_icon.texture = catalog.glyph(current.sign)
	for i in icons.size():
		var enabled := i < choices.size()
		icons[i].visible = enabled
		targets[i].set_deferred("collision_layer", 2 if enabled else 0)
		if enabled:
			icons[i].texture = catalog.glyph(choices[i].glyph)
	_light(-1)


func _queue_line(before: Array, after: Array) -> void:
	round_ask = []
	if not before.is_empty():
		narrated.emit(before)
		wait = catalog.clip(before[0]).get_length() + 0.13
		round_ask = after
	else:
		narrated.emit(after)
		var duration := catalog.clip(after[0]).get_length()
		wait = duration + 0.15
		if definition.kind == "pages":
			feedback = duration * 0.55


func _play_beat(key: String) -> void:
	beat_player.stream = beat_audio[key]
	beat_player.play()


func _beat_tone(frequency: float, length_seconds: float, noise_mix: float) -> AudioStreamWAV:
	const RATE := 16000
	var frames := roundi(length_seconds * RATE)
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	var random := RandomNumberGenerator.new()
	random.seed = frames
	for frame in frames:
		var t := float(frame) / RATE
		var envelope := exp(-t * 32.0) * minf(1.0, t * 950.0)
		var tone := sin(TAU * frequency * t / (1.0 + 3.0 * t))
		var sound := lerpf(tone, random.randf_range(-1.0, 1.0), noise_mix) * envelope
		bytes.encode_s16(frame * 2, roundi(sound * 21000.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = bytes
	return clip
