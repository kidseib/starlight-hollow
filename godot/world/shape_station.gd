class_name ShapeStation
extends Node3D

signal narrated(clip: AudioStream, caption: String)
signal completed

@export var lesson: ShapeLesson
var solved := false
var prompted := false
var misses := 0
var pads: Array[MeshInstance3D] = []
var pad_nodes: Array[ZapTarget] = []
var pad_materials: Array[Material] = []
var narrowed: Array[int] = []
var signpost: ZapTarget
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
	for i in lesson.choices.size():
		var x := (i - (lesson.choices.size() - 1) * 0.5) * 1.44
		Scenery.column(self, 0.17, 1.88, Vector3(x, 1.08, 0), wood, 8)
		var pad := ZapTarget.new(Vector3(1.31, 1.38, 0.7))
		add_child(pad)
		pad.position = Vector3(x, 2.36, 0)
		pad.zapped.connect(select.bind(i))
		pad_nodes.append(pad)
		var card := FaceCamera.new()
		pad.add_child(card)
		var backing := Scenery.column(card, 0.65, 0.22, Vector3.ZERO, gold)
		backing.rotation_degrees.x = 90
		var face := Scenery.column(card, 0.59, 0.22, Vector3(0, 0, 0.055), stone)
		face.rotation_degrees.x = 90
		var surface := Scenery.material(lesson.colors[i], 0.25)
		var offset := Vector3(0, 0, 0.19)
		var glyph: MeshInstance3D
		match lesson.choices[i]:
			"triangle":
				var triangle := PrismMesh.new()
				triangle.size = Vector3(0.88, 0.78, 0.14)
				glyph = Scenery.place(card, triangle, offset, surface)
			"square":
				glyph = Scenery.box(card, Vector3(0.72, 0.72, 0.14), offset, surface)
			"circle":
				glyph = Scenery.column(card, 0.43, 0.14, offset, surface, 32)
				glyph.rotation_degrees.x = 90
			_:
				push_error("Unknown shape in lesson: " + lesson.choices[i])
				continue
		pads.append(glyph)
		pad_materials.append(surface)
	signpost = ZapTarget.new(Vector3(1.4, 1.25, 0.7))
	add_child(signpost)
	signpost.position = Vector3(0, 2.95, -0.32)
	signpost.zapped.connect(replay)
	Scenery.box(self, Vector3(0.18, 2.75, 0.19), Vector3(0, 1.65, -0.34), wood)
	var sign_card := FaceCamera.new()
	signpost.add_child(sign_card)
	var sign := Scenery.column(sign_card, 0.7, 0.33, Vector3.ZERO, gold, 8)
	sign.rotation_degrees.x = 90
	var inset := Scenery.column(sign_card, 0.61, 0.32, Vector3(0, 0, 0.07), stone, 8)
	inset.rotation_degrees.x = 90
	for angle in [-45, 45]:
		Scenery.box(sign_card, Vector3(0.13, 0.67, 0.07), Vector3(0, 0, 0.27), gold).rotation_degrees.z = angle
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


func approach() -> void:
	if not prompted and not solved:
		replay()


func replay() -> void:
	if solved:
		narrated.emit(lesson.praise, "You did it!")
	else:
		prompted = true
		narrated.emit(lesson.prompt, lesson.prompt_caption)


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
		narrated.emit(lesson.praise, "You did it!")
		completed.emit()
	else:
		misses += 1
		if misses == 1:
			narrated.emit(lesson.retry, "Almost! Try once more.")
		else:
			_narrow(index)
			narrated.emit(lesson.hint, lesson.hint_caption)


func _narrow(index: int) -> void:
	for i in lesson.choices.size():
		if i != index and lesson.choices[i] != lesson.answer and not narrowed.has(i):
			narrowed.append(i)
			pads[i].material_override = Scenery.material(Color("#6f6a8c"), 0.02)
			pad_nodes[i].set_deferred("collision_layer", 0)
			return


func _restore() -> void:
	narrowed.clear()
	for i in pads.size():
		pads[i].material_override = pad_materials[i]
		pad_nodes[i].set_deferred("collision_layer", 2)


func restore_solved(value: bool) -> void:
	solved = value
	if solved:
		beacon.material_override = Scenery.material(Color("#afff9e"), 0.8)
		var index := lesson.choices.find(lesson.answer)
		pads[index].material_override = Scenery.material(lesson.colors[index], 0.85)
