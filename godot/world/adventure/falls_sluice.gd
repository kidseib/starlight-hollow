extends Node3D
## Opens the mill's side crossing after the counting wheel is repaired.

signal opened

## The gate's drawn frame. The collider is derived from these, so the block and
## the picture cannot drift apart again (241): the posts run 1.72 ± 3.48 / 2, and
## the crossbar's top is 3.40 + 0.16 / 2 = 3.48. The two brass balls stand 0.20 m
## higher (3.68), but they are decor with no collider, so 3.48 is the top of the
## gate's own frame and of its blocker.
const GATE_POST_H := 3.48
const GATE_POST_Y := 1.72
const GATE_BAR_Y := 3.40
const GATE_BAR_H := 0.16
const GATE_PLANK_W := 2.05
const GATE_PLANK_H := 1.38
const GATE_PLANK_Y := 0.69
## The deck's plank surface over its own origin, and the ramp's drawn section.
const DECK_SURFACE := 0.07
const RAMP_WIDTH := 2.22
const RAMP_THICK := 0.14

var target: ZapTarget
var gate_blocker: StaticBody3D
var diverted_water: Node3D
var marker: MeshInstance3D
var handle: Node3D
var gate: Node3D
var quest: IslandQuest
var spec: Dictionary
var is_open := false


func build(wheel_quest: IslandQuest, ground: Callable, terrain := Callable()) -> void:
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
	target.set_meta("whisk", true)  # 534: a Leafwhisk click pulls the handle too.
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
	# 243: each ramp runs from the ground the child walks on to the deck's own top
	# surface. The foot comes from the terrain layer, not from any solid: a
	# layer-1 ray at this point caught the top of a village stall standing beside
	# the path (0.878 m, 0.66 above the ground), which lifted the foot off the
	# ground and left a wall at the approach.
	var foot_h := _walk_height(approach.x, approach.y, ground, terrain)
	var land_h := _walk_height(landing.x, landing.y, ground, terrain)
	var deck_top := deck.position.y + DECK_SURFACE
	_ramp(to_local(Vector3(approach.x, foot_h - 0.02, approach.y)), Vector3(start.x, deck_top + 0.005, start.z), board, "entry")
	_ramp(Vector3(end.x, deck_top + 0.005, end.z), to_local(Vector3(landing.x, land_h - 0.02, landing.y)), board, "exit")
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


## A plank ramp from one point on the ground to one point on the deck.
##
## The slab's **top face** is what the child walks on, so the basis is built from
## the run itself and the box is dropped half its thickness along that plane's own
## up vector. That puts both ends of the walked surface exactly on `from` and `to`
## with no lip at either end; the old version placed the box's centre line on the
## two points and left half a slab standing above the ground at the foot.
func _ramp(from: Vector3, to: Vector3, surface: Material, tag: String) -> void:
	var run := to - from
	if Vector2(run.x, run.z).length() < 0.05:
		return
	var dir := run.normalized()
	var side := Vector3(-dir.z, 0.0, dir.x).normalized()
	var up := side.cross(dir).normalized()
	var ramp := Node3D.new()
	add_child(ramp)
	ramp.transform = Transform3D(Basis(side, up, -dir), (from + to) * 0.5 - up * RAMP_THICK * 0.5)
	var size := Vector3(RAMP_WIDTH, RAMP_THICK, run.length() + 0.10)
	Scenery.box(ramp, size, Vector3.ZERO, surface)
	_solid(ramp, size, Vector3.ZERO)
	var foot := to_global(from)
	var head := to_global(to)
	print("RAMP243 %s foot=(%.2f,%.2f,%.2f) head=(%.2f,%.2f,%.2f) rise=%.2f run=%.2f" % [
		tag, foot.x, foot.y, foot.z, head.x, head.y, head.z, head.y - foot.y,
		Vector2(run.x, run.z).length()])


## The height the child's feet meet: the terrain when the island can answer for
## it, and the ordinary ground ray only as a fallback. A prop never sets it.
func _walk_height(x: float, z: float, ground: Callable, terrain: Callable) -> float:
	if terrain.is_valid():
		var h := float(terrain.call(x, z))
		if is_finite(h) and h > -1.0e7:
			return h
	return float(ground.call(x, z))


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
