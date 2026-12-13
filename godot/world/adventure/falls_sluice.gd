extends Node3D
## Opens the mill's side crossing after the counting wheel is repaired.

signal opened

## The gate's drawn frame. The collider is derived from these, so the block and
## the picture cannot drift apart again (241): the posts run 1.72 ± 3.48 / 2, and
## the crossbar's top is 3.40 + 0.16 / 2 = 3.48, the highest thing on the gate.
const GATE_POST_H := 3.48
const GATE_POST_Y := 1.72
const GATE_BAR_Y := 3.40
const GATE_BAR_H := 0.16
const GATE_PLANK_W := 2.05
const GATE_PLANK_H := 1.38
const GATE_PLANK_Y := 0.69

var target: ZapTarget
var gate_blocker: StaticBody3D
var diverted_water: Node3D
var marker: MeshInstance3D
var handle: Node3D
var gate: Node3D
var quest: IslandQuest
var spec: Dictionary
var is_open := false


func build(wheel_quest: IslandQuest, ground: Callable) -> void:
	quest = wheel_quest
	spec = quest.definition.sluice
	var at := AdventureContent.vec(spec.at)
	position = _on_ground(at.x, at.z, ground)
	var timber := Scenery.material(Color("#86583f"))
	var board := Scenery.material(Color("#c49165"))
	var stone := Scenery.material(Color("#657d83"))
	var iron := Scenery.material(Color("#37535a"))
	var brass := Scenery.material(Color("#ffcd78"), 0.20)
	Scenery.box(self, Vector3(0.85, 0.18, 0.72), Vector3(0, 0.10, 0), stone)
	Scenery.column(self, 0.12, 1.42, Vector3(0, 0.78, 0), timber, 8)
	Scenery.box(self, Vector3(0.51, 0.43, 0.28), Vector3(0, 1.34, 0), iron)
	handle = Node3D.new()
	add_child(handle)
	handle.position = Vector3(0, 1.34, 0.20)
	Scenery.box(handle, Vector3(0.10, 0.57, 0.10), Vector3(0, 0.21, 0), brass)
	Scenery.column(handle, 0.13, 0.12, Vector3(0, 0.53, 0), board, 8)
	marker = Scenery.orb(self, 0.11, Vector3(0, 1.57, 0.19), brass)
	target = ZapTarget.new(Vector3(0.88, 1.1, 0.85))
	add_child(target)
	target.position = Vector3(0, 1.5, 0.12)
	target.zapped.connect(_pull)

	var entry := AdventureContent.vec(spec.crossing_entry)
	var exit := AdventureContent.vec(spec.crossing_exit)
	var start := to_local(_on_ground(entry.x, entry.z, ground)) + Vector3.UP * 0.20
	var end := to_local(_on_ground(exit.x, exit.z, ground)) + Vector3.UP * 0.20
	var deck := Node3D.new()
	add_child(deck)
	deck.position = (start + end) * 0.5
	deck.look_at(to_global(end))
	var span := start.distance_to(end)
	for i in 11:
		var z := span * (i / 10.0 - 0.5)
		Scenery.box(deck, Vector3(2.25, 0.15, span / 10.0 - 0.025), Vector3(0, 0, z), board if i % 3 != 0 else timber)
	var floor_body := _solid(deck, Vector3(2.22, 0.14, span + 0.2), Vector3.ZERO)
	floor_body.name = "CrossingDeck"
	var direction := Vector2(exit.x - entry.x, exit.z - entry.z).normalized()
	var approach := Vector2(entry.x, entry.z) - direction * 1.3
	var landing := Vector2(exit.x, exit.z) + direction * 1.3
	_ramp(to_local(_on_ground(approach.x, approach.y, ground)) - Vector3.UP * 0.10, start, board)
	_ramp(end, to_local(_on_ground(landing.x, landing.y, ground)) - Vector3.UP * 0.10, board)
	for side in [-1.0, 1.0]:
		var x: float = side * 1.06
		Scenery.box(deck, Vector3(0.13, 0.14, span), Vector3(x, 0.60, 0), timber)
		for z in [-span * 0.42, 0.0, span * 0.42]:
			Scenery.column(deck, 0.085, 0.81, Vector3(x, 0.38, z), timber, 8)

	var gate_z := span * 0.43
	for x in [-1.19, 1.19]:
		Scenery.box(deck, Vector3(0.19, GATE_POST_H, 0.23), Vector3(x, GATE_POST_Y, gate_z), timber)
		Scenery.orb(deck, 0.12, Vector3(x, GATE_POST_H + 0.08, gate_z), brass)
	Scenery.box(deck, Vector3(2.58, GATE_BAR_H, 0.30), Vector3(0, GATE_BAR_Y, gate_z), timber)
	gate = Node3D.new()
	deck.add_child(gate)
	gate.position = Vector3(0, 0.12, gate_z)
	for i in 5:
		Scenery.box(gate, Vector3(0.11, GATE_PLANK_H, 0.13), Vector3(-0.83 + i * 0.415, GATE_PLANK_Y, 0), timber)
	for y in [0.30, 1.13]:
		Scenery.box(gate, Vector3(GATE_PLANK_W, 0.15, 0.16), Vector3(0, y, 0), board)
	# 241: the blocker is the frame the child can see, not a 1.45 m panel under it.
	# A jump cleared the old panel by 0.54 m and the sail carried her 5.8 m past the
	# gate's own exit, so the closed gate could be skipped. Its top is the crossbar's
	# own top (`GATE_BAR_Y + GATE_BAR_H / 2`), which is the highest thing drawn; its
	# width is the plank span, which sits inside the posts. The deck is the floor, so
	# the block runs from the deck up to that top with no gap at the bottom.
	var gate_top := GATE_BAR_Y + GATE_BAR_H * 0.5
	gate_blocker = _solid(deck, Vector3(GATE_PLANK_W, gate_top, 0.18), Vector3(0, gate_top * 0.5, gate_z))
	gate_blocker.name = "SluiceGateBlocker"

	diverted_water = Node3D.new()
	deck.add_child(diverted_water)
	var water := Scenery.material(Color("#56becd"), 0.18)
	var foam := Scenery.material(Color("#cef5eb"), 0.25)
	for side in [-1.0, 1.0]:
		var x: float = side * 1.39
		Scenery.box(deck, Vector3(0.52, 0.16, span - 0.35), Vector3(x, -0.09, 0), stone)
		Scenery.box(diverted_water, Vector3(0.41, 0.032, span - 0.40), Vector3(x, 0.015, 0), water)
		for i in 8:
			Scenery.box(diverted_water, Vector3(0.23, 0.014, 0.04), Vector3(x, 0.037, span * (i / 9.0 - 0.38)), foam)
	_sync(quest.complete and quest.save.gates.has(spec.id))


func _on_ground(x: float, z: float, ground: Callable) -> Vector3:
	return Vector3(x, ground.call(x, z), z)


func _ramp(from: Vector3, to: Vector3, surface: Material) -> void:
	var ramp := Node3D.new()
	add_child(ramp)
	ramp.position = (from + to) * 0.5
	ramp.look_at(to_global(to))
	var size := Vector3(2.22, 0.14, from.distance_to(to) + 0.14)
	Scenery.box(ramp, size, Vector3.ZERO, surface)
	_solid(ramp, size, Vector3.ZERO)


func _solid(parent: Node3D, size: Vector3, at: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	parent.add_child(body)
	body.position = at
	return body


func _pull() -> void:
	if is_open or not quest.complete:
		if not is_open:
			quest.narrated.emit(spec.get("locked", quest.definition.hint))
		return
	quest.save.gates[spec.id] = true
	quest.save.write()
	_sync(true)
	quest.cue.emit("sluice")
	var line: Array = quest.catalog.lines.praise if quest.save.stars.has(quest.island_id) else spec.get("opened", quest.definition.done)
	quest.narrated.emit(line)
	opened.emit()


func _sync(open: bool) -> void:
	is_open = open
	handle.rotation.z = -0.78 if open else 0.32
	gate.position.y = 1.90 if open else 0.12
	gate_blocker.collision_layer = 0 if open else 1
	target.collision_layer = 0 if open else 2
	diverted_water.visible = open
	marker.visible = not open


func prompt(at: Vector3) -> String:
	if is_open or at.distance_to(global_position) > 3.4:
		return ""
	return "✦  Pull the sluice handle" if quest.complete else "Repair the wheel to move this handle"
