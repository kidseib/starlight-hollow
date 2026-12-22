class_name SunClock
extends Node3D

signal narrated(line: Array)
signal solved
signal discovery

const FACE_Y := 1.68
const FACE_Z := 0.46
const DWELL := 0.52
const TOLERANCE := 0.22

var catalog: AdventureContent
var definition: Dictionary
var explorer: Explorer
var unlocked := false
var found := false
var round_index := 0
var shadow_angle := 0.0
var dwell := 0.0
var delay := 0.0
var waiting_line: Array = []
var playing := false
var held := false
var speak_hint := false
var shadow: Node3D
var gate: StaticBody3D
var sunstone: Node3D
var lights: Array[MeshInstance3D] = []


func setup(data: AdventureContent, player: Explorer, checkpoint: AdventureSave) -> void:
	catalog = data
	definition = catalog.sun_clock
	explorer = player
	unlocked = checkpoint.solved.has(definition.id)
	found = checkpoint.discoveries.has("meadow-sunstone")
	position = AdventureContent.vec(definition.at)
	rotation.y = definition.yaw


func _ready() -> void:
	var gold := Scenery.material(Color("#ffce77"), 0.38)
	var stone := Scenery.material(Color("#b48c79"))
	var slate := Scenery.material(Color("#55455d"))
	Scenery.column(self, 1.62, 0.22, Vector3(0, 0.09, 0), stone)
	Scenery.column(self, 0.52, 1.70, Vector3(0, 0.85, 0), stone, 8)
	var plate := Scenery.column(self, 1.52, 0.32, Vector3(0, FACE_Y, 0.22), gold, 32)
	plate.rotation.x = PI / 2
	var inset := Scenery.column(self, 1.39, 0.31, Vector3(0, FACE_Y, 0.28), slate, 32)
	inset.rotation.x = PI / 2
	for spec: Dictionary in definition.rounds:
		var point := _point(spec.angle, 1.05)
		var amber := Scenery.material(AdventureContent.color(int(spec.color)), 0.25)
		var lamp := Scenery.orb(self, 0.25, point, amber)
		lamp.scale.z = 0.36
		lights.append(lamp)
		Scenery.picture(self, catalog.glyph(definition.sun), 0.43, point + Vector3.FORWARD * -0.105)
	shadow = Node3D.new()
	add_child(shadow)
	shadow.position = Vector3(0, FACE_Y, FACE_Z + 0.24)
	var pointer := PrismMesh.new()
	pointer.size = Vector3(0.21, 0.99, 0.065)
	Scenery.place(shadow, pointer, Vector3(0, 0.51, 0), gold)
	var handle := ZapTarget.new(Vector3(0.74, 0.70, 0.76))
	add_child(handle)
	handle.position = shadow.position
	handle.set_meta("whisk", true)  # 534: a Leafwhisk click grabs the handle too.
	handle.zapped.connect(_grab)
	Scenery.orb(handle, 0.30, Vector3.ZERO, gold)
	_build_terrace(gold, stone)
	_set_lights()


func approach() -> void:
	if not unlocked and not playing:
		_begin(false)


func replay_hint() -> void:
	if playing:
		_say(definition.rounds[round_index].hint)
	elif unlocked:
		_begin(true)
	else:
		_begin(false)


func tick(delta: float) -> void:
	if not waiting_line.is_empty():
		delay -= delta
		if delay <= 0.0:
			var next := waiting_line
			waiting_line = []
			_say(next)
	if is_instance_valid(sunstone) and not found and unlocked and explorer.position.distance_to(sunstone.global_position) < 1.75:
		found = true
		sunstone.hide()
		discovery.emit()
		_say(definition.discovery)
	if not held:
		return
	if not explorer.zap_held() or explorer.position.distance_to(position) > 10.0:
		if dwell < DWELL and speak_hint and waiting_line.is_empty():
			_say(definition.rounds[round_index].hint)
		held = false
		dwell = 0.0
		return
	if not waiting_line.is_empty():
		return
	var basis := global_transform.basis
	if absf(basis.determinant()) < 0.000001:
		return
	var ray_from := to_local(explorer.camera.global_position)
	var direction := basis.inverse() * -explorer.camera.global_basis.z
	var point: Variant = Plane(Vector3.BACK, FACE_Z).intersects_ray(ray_from, direction)
	if point == null:
		return
	var offset := Vector2(point.x, point.y - FACE_Y)
	if offset.length() > 2.15:
		dwell = 0
		return
	if offset.length() > 0.15:
		shadow_angle = clampf(atan2(offset.x, offset.y), -1.28, 1.28)
		shadow.rotation.z = -shadow_angle
		speak_hint = true
	if absf(shadow_angle - float(definition.rounds[round_index].angle)) <= TOLERANCE:
		dwell += delta
	else:
		dwell = 0.0
	if dwell >= DWELL:
		_next_round()


func _begin(practice: bool) -> void:
	playing = true
	round_index = 0
	shadow_angle = 0
	shadow.rotation.z = 0
	_set_lights()
	_say_then(definition.replay if practice else definition.prompt, definition.rounds[0].ask)


func _grab() -> void:
	if not playing:
		_begin(unlocked)
	held = true
	dwell = 0
	speak_hint = false


func _next_round() -> void:
	held = false
	dwell = 0
	var praise: Array = definition.rounds[round_index].success
	round_index += 1
	_set_lights()
	if round_index < definition.rounds.size():
		_say_then(praise, definition.rounds[round_index].ask)
		return
	playing = false
	if unlocked:
		_say(definition.replay_success)
	else:
		unlocked = true
		gate.hide()
		gate.set_deferred("collision_layer", 0)
		solved.emit()
		_say(definition.success)


func _say(line: Array) -> void:
	narrated.emit(line)


func _say_then(line: Array, next: Array) -> void:
	_say(line)
	waiting_line = next
	delay = catalog.clip(line[0]).get_length() + 0.18


func _set_lights() -> void:
	for i in lights.size():
		var color := AdventureContent.color(int(definition.rounds[i].color))
		lights[i].material_override = Scenery.material(color, 0.95 if i == round_index else 0.23)


func _point(angle: float, radius: float) -> Vector3:
	return Vector3(sin(angle) * radius, FACE_Y + cos(angle) * radius, FACE_Z)


func _build_terrace(gold: Material, stone: Material) -> void:
	var terrace := Node3D.new()
	add_child(terrace)
	terrace.global_position = AdventureContent.vec(definition.terrace)
	Scenery.column(terrace, 3.20, 0.17, Vector3(0, 0.06, 0), stone)
	Scenery.ring(terrace, 2.94, 0.15, Vector3(0, 0.15, 0), gold)
	for side in [-1.55, 1.55]:
		Scenery.column(terrace, 0.25, 2.80, Vector3(side, 1.37, 2.15), stone, 8)
		Scenery.orb(terrace, 0.27, Vector3(side, 2.82, 2.15), gold)
	Scenery.box(terrace, Vector3(3.64, 0.27, 0.61), Vector3(0, 2.48, 2.15), gold)
	gate = StaticBody3D.new()
	terrace.add_child(gate)
	gate.position = Vector3(0, 1.12, 2.15)
	var shape := CollisionShape3D.new()
	var slab := BoxShape3D.new()
	slab.size = Vector3(2.8, 2.24, 0.42)
	shape.shape = slab
	gate.add_child(shape)
	for x in [-1.08, -0.54, 0, 0.54, 1.08]:
		Scenery.box(gate, Vector3(0.17, 2.19, 0.15), Vector3(x, 0.0, 0.0), gold)
	gate.visible = not unlocked
	gate.collision_layer = 0 if unlocked else 1
	sunstone = Node3D.new()
	terrace.add_child(sunstone)
	sunstone.position = Vector3(0, 0.93, -0.22)
	Scenery.orb(sunstone, 0.38, Vector3.ZERO, gold)
	Scenery.column(terrace, 0.46, 0.60, Vector3(0, 0.31, -0.22), stone, 8)
	sunstone.visible = not found
