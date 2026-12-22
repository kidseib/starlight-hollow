class_name ShapeStation
extends Node3D

signal narrated(clip: AudioStream, caption: String)
signal completed

@export var lesson: ShapeLesson
var solved := false
var prompted := false
## Practice re-arms a solved pad without paying a second page, star or berry.
var practice := false
var misses := 0
var pads: Array[MeshInstance3D] = []
var pad_nodes: Array[ZapTarget] = []
var pad_materials: Array[Material] = []
var pad_markers: Array[FaceCamera] = []
var narrowed: Array[int] = []
var step_latch := -1
var signpost: ZapTarget
var practice_ring: MeshInstance3D
var solve_player: AudioStreamPlayer3D
var beacon: MeshInstance3D
var clock := 0.0


func _ready() -> void:
	_settle_on_ground()
	var stone := Scenery.material(Color("#575b83"))
	var lavender := Scenery.material(Color("#bcb5df"))
	var wood := Scenery.material(Color("#784b4c"))
	var gold := Scenery.material(Color("#ffcf83"), 0.32)
	Scenery.column(self, 2.7, 0.25, Vector3(0, 0.08, 0), stone)
	Scenery.column(self, 2.45, 0.11, Vector3(0, 0.24, 0), lavender)
	Scenery.column(self, 2.2, 0.035, Vector3(0, 0.31, 0), gold)
	Scenery.column(self, 2.09, 0.045, Vector3(0, 0.32, 0), stone)
	# The shapes live on the ground as stepping stones. The old row of cards at
	# head height taught the shape but asked a child to stand still and zap; a
	# stone on the path is the verb the lesson is actually about (10.9).
	for i in lesson.choices.size():
		var angle := deg_to_rad(50.0 + i * 40.0)
		var at := Vector3(sin(angle) * 3.65, 0.0, cos(angle) * 3.65 + 0.18)
		var surface := Scenery.material(lesson.colors[i], 0.25)
		var step := Scenery.column(self, 0.72, 0.12, at + Vector3(0, 0.06, 0), stone, 22)
		step.scale.z = 0.86
		var halo := Scenery.ring(self, 0.76, 0.04, at + Vector3(0, 0.12, 0), gold)
		halo.rotation.x = PI * 0.5
		var glyph: MeshInstance3D
		match lesson.choices[i]:
			"triangle":
				var triangle := PrismMesh.new()
				triangle.size = Vector3(0.70, 0.62, 0.10)
				glyph = Scenery.place(self, triangle, at + Vector3(0, 0.16, 0), surface)
				glyph.rotation_degrees.x = -90
			"square":
				glyph = Scenery.box(self, Vector3(0.56, 0.07, 0.56), at + Vector3(0, 0.15, 0), surface)
			"circle":
				glyph = Scenery.column(self, 0.34, 0.07, at + Vector3(0, 0.15, 0), surface, 24)
			_:
				push_error("Unknown shape in lesson: " + lesson.choices[i])
				continue
		pads.append(glyph)
		pad_materials.append(surface)
		var pad := ZapTarget.new(Vector3(1.20, 1.30, 1.20))
		add_child(pad)
		pad.position = at + Vector3(0, 0.72, 0)
		pad.set_meta("whisk", true)  # 534: a Leafwhisk click picks the shape too.
		pad.zapped.connect(select.bind(i))
		pad_nodes.append(pad)
		# A small standing marker carries the same shape at eye height so the
		# stone is legible from the path, not only when the child is on top of it.
		Scenery.column(self, 0.045, 0.60, at + Vector3(0, 0.38, 0), wood, 6)
		var card := FaceCamera.new()
		add_child(card)
		card.position = at + Vector3(0, 1.05, 0)
		pad_markers.append(card)
		Scenery.orb(card, 0.40, Vector3.ZERO, stone).scale.z = 0.18
		# The marker has to carry the shape itself; a plain coloured dot made
		# the stones indistinguishable from the market's ornaments.
		match lesson.choices[i]:
			"triangle":
				var mark := PrismMesh.new()
				mark.size = Vector3(0.50, 0.44, 0.08)
				Scenery.place(card, mark, Vector3(0, 0, 0.07), surface)
			"square":
				Scenery.box(card, Vector3(0.40, 0.40, 0.08), Vector3(0, 0, 0.07), surface)
			"circle":
				var disc := Scenery.column(card, 0.23, 0.08, Vector3(0, 0, 0.07), surface, 24)
				disc.rotation_degrees.x = 90
	signpost = ZapTarget.new(Vector3(1.4, 1.25, 0.7))
	add_child(signpost)
	signpost.position = Vector3(0, 2.95, -0.32)
	signpost.set_meta("whisk", true)  # 534: a Leafwhisk click reads the sign too.
	signpost.zapped.connect(_on_sign)
	Scenery.box(self, Vector3(0.18, 2.75, 0.19), Vector3(0, 1.65, -0.34), wood)
	var sign_card := FaceCamera.new()
	signpost.add_child(sign_card)
	var sign := Scenery.column(sign_card, 0.7, 0.33, Vector3.ZERO, gold, 8)
	sign.rotation_degrees.x = 90
	var inset := Scenery.column(sign_card, 0.61, 0.32, Vector3(0, 0, 0.07), stone, 8)
	inset.rotation_degrees.x = 90
	for angle in [-45, 45]:
		Scenery.box(sign_card, Vector3(0.13, 0.67, 0.07), Vector3(0, 0, 0.27), gold).rotation_degrees.z = angle
	practice_ring = Scenery.ring(sign_card, 0.80, 0.045, Vector3(0, 0, 0.05), Scenery.material(Color("#ffe6a1"), 0.9))
	practice_ring.rotation.x = PI * 0.5
	practice_ring.visible = false
	solve_player = AudioStreamPlayer3D.new()
	solve_player.name = "SolveChime"
	solve_player.unit_size = 8.0
	add_child(solve_player)
	var marker := PrismMesh.new()
	marker.size = Vector3(0.55, 0.45, 0.12)
	beacon = Scenery.place(self, marker, Vector3(0, 4.05, 0), gold)
	beacon.rotation_degrees.z = 180


func _settle_on_ground() -> void:
	var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30.0, global_position - Vector3.UP * 30.0, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty() and hit.position.y > global_position.y + 0.05:
		global_position.y = hit.position.y + 0.04


func _process(delta: float) -> void:
	clock += delta
	beacon.position.y = 4.08 + sin(clock * 3.0) * 0.16
	beacon.rotation.y = sin(clock * 1.5) * 0.3
	if solved or not visible:
		return
	var player := get_tree().get_first_node_in_group("explorer") as Explorer
	if player == null or not player.active:
		return
	var on := -1
	for i in pad_nodes.size():
		var gap := player.global_position - pad_nodes[i].global_position
		if Vector2(gap.x, gap.z).length() < 0.82 and absf(gap.y) < 1.25:
			on = i
	if on == step_latch:
		return
	step_latch = on
	if on >= 0 and not narrowed.has(on):
		select(on)


func approach() -> void:
	if not prompted and not solved:
		replay()


func replay() -> void:
	if solved:
		narrated.emit(lesson.praise, "You did it!")
	else:
		prompted = true
		narrated.emit(lesson.prompt, lesson.prompt_caption)


## The hub's first lesson is the one stop a child meets before any island.
## It can be replayed from its sign too; the save already holds the solve.
func _on_sign() -> void:
	if solved:
		start_practice()
	else:
		replay()


func start_practice() -> bool:
	if not solved:
		return false
	practice = true
	if is_instance_valid(practice_ring):
		practice_ring.visible = false
	solved = false
	prompted = false
	misses = 0
	step_latch = -1
	narrowed.clear()
	_restore()
	if is_instance_valid(beacon):
		beacon.visible = true
		beacon.material_override = null
	for marker in pad_markers:
		marker.visible = true
	replay()
	return true


func select(index: int) -> void:
	if solved or index < 0 or index >= lesson.choices.size():
		return
	prompted = true
	var glyph := pads[index]
	glyph.scale = Vector3.ONE
	var bounce := create_tween()
	bounce.tween_property(glyph, "scale", Vector3.ONE * 1.19, 0.12)
	bounce.tween_property(glyph, "scale", Vector3.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if lesson.choices[index] == lesson.answer:
		_restore()
		solved = true
		beacon.material_override = Scenery.material(Color("#afff9e"), 0.8)
		glyph.material_override = Scenery.material(lesson.colors[index], 0.85)
		if is_instance_valid(practice_ring):
			practice_ring.visible = true
		if is_instance_valid(solve_player):
			solve_player.stream = _tone(880.0, 0.45, 0.04)
			solve_player.play()
		narrated.emit(lesson.praise, "You did it!")
		if not practice:
			completed.emit()
	else:
		misses += 1
		if misses == 1:
			narrated.emit(lesson.retry, "Almost! Try once more.")
		else:
			_narrow(index)
			narrated.emit(lesson.hint, lesson.hint_caption)


## Generated solve bell, so the hub lesson gets the same audio finish as the
## island rows without shipping another clip.
func _tone(frequency: float, length_seconds: float, noise_mix: float) -> AudioStreamWAV:
	const RATE := 16000
	var frames := roundi(length_seconds * RATE)
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	var random := RandomNumberGenerator.new()
	random.seed = frames * 7 + roundi(frequency)
	for frame in frames:
		var t := float(frame) / RATE
		var envelope := exp(-t * 30.0) * minf(1.0, t * 950.0)
		var tone := sin(TAU * frequency * t)
		var sound := lerpf(tone, random.randf_range(-1.0, 1.0), noise_mix) * envelope
		bytes.encode_s16(frame * 2, roundi(sound * 19000.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = bytes
	return clip


func _narrow(index: int) -> void:
	for i in lesson.choices.size():
		if i != index and lesson.choices[i] != lesson.answer and not narrowed.has(i):
			narrowed.append(i)
			pads[i].material_override = Scenery.material(Color("#6f6a8c"), 0.02)
			pad_markers[i].visible = false
			pad_nodes[i].set_deferred("collision_layer", 0)
			return


func _restore() -> void:
	narrowed.clear()
	for i in pads.size():
		pads[i].material_override = pad_materials[i]
		pad_markers[i].visible = true
		pad_nodes[i].set_deferred("collision_layer", 2)


func restore_solved(value: bool) -> void:
	practice = false
	solved = value
	if is_instance_valid(practice_ring):
		practice_ring.visible = solved
	if solved:
		beacon.material_override = Scenery.material(Color("#afff9e"), 0.8)
		var index := lesson.choices.find(lesson.answer)
		pads[index].material_override = Scenery.material(lesson.colors[index], 0.85)
