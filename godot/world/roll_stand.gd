extends Node3D

## Piece 688: the push-roll stand. One big round stone sits at the head of a
## shallow trough that points at a glowing ring of the same size. The child
## walks into the stone and it rolls ahead of her along the trough; at the ring
## it seats, the ring lights and a stone gate beside the ring sinks to open a
## small nook. No button, no prompt, no text.
##
## Rules (docs/qa/688-push-roll.md):
## - The ball has NO collider. Its centre is clamped to the trough line in code,
##   so it cannot leave the trough, fall or be lost.
## - It moves only while the child's body touches it (flat gap < BALL_R +
##   CHILD_R + PUSH_EXTRA) and her own movement along the trough axis points
##   into it. Sideways contact along the trough axis is zero: no push.
## - Push speed is capped at MAX_PUSH (2.6 m/s). With no contact it coasts to a
##   stop in under 0.2 s and stays where it stopped.
## - At the ring (s >= length - SEAT_R) it seats: ring lights, the save flag is
##   written, then the gate sinks over GATE_TIME (one step under reduced motion).
## - The save keeps ONE thing: story["roll-grove"] = true (the homed flag). The
##   ball's resting spot between the start and the ring is not saved.
## - Tick work happens only within TICK_RANGE (25 m) of the stand.

signal seated

const BALL_R := 0.55
const CHILD_R := 0.33
const PUSH_EXTRA := 0.04
const MAX_PUSH := 2.6
const COAST := 12.0
const SIDE_MIN := 0.30
const SEAT_R := 0.25
const GATE_TIME := 0.9
const GATE_SINK := 1.65
const TICK_RANGE := 25.0

const NOOK_HALF := 1.0
const WALL_T := 0.25
const NOOK_H := 1.9
const OPEN_HALF := 0.86
const GATE_H := 1.75

## Three shared surfaces for every push-roll stand: Grove stone, moss and gold.
static var _stone: StandardMaterial3D
static var _moss: StandardMaterial3D
static var _gold: StandardMaterial3D
static var _unit_box: BoxMesh

var save
var spec: Dictionary = {}
var flag := ""
var length := 9.0
var from_at := Vector3.ZERO
var dir := Vector3(0, 0, -1)
var ring_at := Vector3.ZERO
var nook_at := Vector3.ZERO
var homed := false
var lit := false
var s := 0.0
var ball_vel := 0.0
var gate_open := 0.0
var gate_closed_y := 0.0
var ball: Node3D
var ring_node: Node3D
var ring_mesh: MeshInstance3D
var gate: Node3D
var gate_body: StaticBody3D
var gate_seam: MeshInstance3D
var nook_gold: MultiMeshInstance3D
var lit_count := 0
var lit_msec := -1
var gate_start_msec := -1
var seat_distance := 99.0
var gate_started_at := -1.0
var _prev_child := Vector3.ZERO
var _child_known := false
var _mid := Vector3.ZERO
var _yaw_nook := 0.0
var _measured_ticks: Array[float] = []
var explorer_ref: Explorer


static func _surfaces() -> void:
	if _stone != null:
		return
	_stone = Scenery.material(Color("#8a7658"), 0.02)
	_moss = Scenery.material(Color("#6f9a52"), 0.06)
	_gold = Scenery.material(Color("#ffd489"), 0.85)
	_unit_box = BoxMesh.new()
	_unit_box.size = Vector3.ONE


func setup(owner_save, what: Dictionary) -> void:
	save = owner_save
	spec = what
	flag = String(what.get("flag", ""))
	length = float(what.get("length", 9.0))
	var at: Array = what.get("at", [0, 0, 0])
	var d: Array = what.get("dir", [0, -1])
	from_at = Vector3(float(at[0]), float(at[1]), float(at[2]))
	dir = Vector3(float(d[0]), 0.0, float(d[1])).normalized()
	var nk: Array = what.get("nook", [0, 0, 0])
	nook_at = Vector3(float(nk[0]), float(nk[1]), float(nk[2]))


func _ready() -> void:
	_surfaces()
	add_to_group("roll_stands")
	ground_at_points()
	# The stand node sits at the trough head; everything below is local to it.
	position = Vector3(from_at.x, from_at.y, from_at.z)
	ring_at = from_at + dir * length
	_mid = from_at + dir * (length * 0.5)
	homed = is_instance_valid(save) and bool(save.story.get(flag, false))
	s = length if homed else 0.0
	lit = homed
	gate_open = 1.0 if homed else 0.0
	_build()
	_place_ball(0.0, false)
	_apply_gate()
	_apply_lit_look()


## Drop the three anchor points onto the ground (the ground the terrain has).
func ground_at_points() -> void:
	from_at.y = GroundProbe.height(self, from_at.x, from_at.z, from_at.y)
	ring_at = from_at + dir * length
	ring_at.y = GroundProbe.height(self, ring_at.x, ring_at.z, from_at.y)
	nook_at.y = GroundProbe.height(self, nook_at.x, nook_at.z, from_at.y)
	_mid = from_at + dir * (length * 0.5)
	_mid.y = (from_at.y + ring_at.y) * 0.5


# --- geometry -----------------------------------------------------------------


func _box(parent: Node3D, size: Vector3, at: Vector3, mat: Material) -> MeshInstance3D:
	return Scenery.box(parent, size, at, mat)


func _multimesh(parent: Node3D, mat: Material, boxes: Array, name_text: String) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = name_text
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _unit_box
	mm.instance_count = boxes.size()
	for i in boxes.size():
		var b: Array = boxes[i]
		var size: Vector3 = b[0]
		var at: Vector3 = b[1]
		mm.set_instance_transform(i, Transform3D(Basis().scaled(size), at))
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


## Every fixed block of the stand, in stand-local coordinates (origin at the
## trough start on the ground, -Z along the trough toward the ring).
func _build() -> void:
	var gy := 0.0
	# Trough: two low rails, a bed strip and two end stops, 1.5 m between rails.
	var stone_boxes: Array = []
	var moss_boxes: Array = []
	var half := 0.75
	stone_boxes.append([Vector3(0.16, 0.14, length + 0.5), Vector3(-half - 0.08, 0.07, -length * 0.5)])
	stone_boxes.append([Vector3(0.16, 0.14, length + 0.5), Vector3(half + 0.08, 0.07, -length * 0.5)])
	stone_boxes.append([Vector3(1.66, 0.20, 0.22), Vector3(0.0, 0.10, 0.28)])
	stone_boxes.append([Vector3(1.66, 0.20, 0.22), Vector3(0.0, 0.10, -length - 0.28)])
	moss_boxes.append([Vector3(1.42, 0.05, length), Vector3(0.0, 0.025, -length * 0.5)])
	# The nook beside the ring: back wall, two side walls, a roof, two posts.
	var to_ring := Vector3(ring_at.x - nook_at.x, 0.0, ring_at.z - nook_at.z)
	if to_ring.length() > 0.01:
		to_ring = to_ring.normalized()
	else:
		to_ring = Vector3(1, 0, 0)
	_yaw_nook = atan2(-to_ring.x, -to_ring.z)
	var nook := Node3D.new()
	nook.name = "Nook"
	nook.position = Vector3(nook_at.x - from_at.x, nook_at.y - from_at.y, nook_at.z - from_at.z)
	nook.rotation.y = _yaw_nook
	add_child(nook)
	# Local -Z of the nook faces the ring (the opening); +Z is the back wall.
	var span := NOOK_HALF + WALL_T * 0.5
	stone_boxes.append([Vector3(2.0 + WALL_T * 2.0, NOOK_H, WALL_T), nook.position + (Basis(Vector3.UP, _yaw_nook) * Vector3(0.0, NOOK_H * 0.5, span))])
	for side in [-1.0, 1.0]:
		stone_boxes.append([Vector3(WALL_T, NOOK_H, 2.0 + WALL_T), nook.position + (Basis(Vector3.UP, _yaw_nook) * Vector3(side * span, NOOK_H * 0.5, 0.0))])
		stone_boxes.append([Vector3(0.26, 1.95, 0.34), nook.position + (Basis(Vector3.UP, _yaw_nook) * Vector3(side * (OPEN_HALF + 0.13), 0.975, -NOOK_HALF - 0.06))])
	stone_boxes.append([Vector3(2.0 + WALL_T * 2.0 + 0.3, 0.22, 2.0 + WALL_T * 2.0 + 0.3), nook.position + (Basis(Vector3.UP, _yaw_nook) * Vector3(0.0, NOOK_H + 0.11, 0.0))])
	# A pedestal in the nook's middle, so the opened nook is never an empty box.
	stone_boxes.append([Vector3(0.42, 0.52, 0.42), nook.position + Vector3(0.0, 0.26, 0.0)])
	moss_boxes.append([Vector3(2.0, 0.04, 2.0), nook.position + Vector3(0.0, 0.02, 0.0)])
	_multimesh(self, _stone, stone_boxes, "StandStone")
	_multimesh(self, _moss, moss_boxes, "StandMoss")
	# The nook wears a warm floor ring (four gold bars) and a small gold seed
	# on its pedestal, so the opened nook is never an empty box.
	var gold_boxes: Array = []
	for k in 4:
		var ang := float(k) * PI * 0.5 + PI * 0.25
		gold_boxes.append([Vector3(0.80, 0.05, 0.07), nook.position + Vector3(cos(ang), 0.05, sin(ang)) * 0.56])
	gold_boxes.append([Vector3(0.22, 0.22, 0.22), nook.position + Vector3(0.0, 0.63, 0.0)])
	nook_gold = _multimesh(self, _gold, gold_boxes, "NookGold")
	# The gate: one slab with a gold seam on the face toward the ring. It slides
	# straight down into the ground when the ring lights.
	gate = Node3D.new()
	gate.name = "Gate"
	nook.add_child(gate)
	gate_closed_y = GATE_H * 0.5
	gate.position = Vector3(0.0, gate_closed_y, -NOOK_HALF - 0.02)
	var slab := _box(gate, Vector3(OPEN_HALF * 2.0 + 0.06, GATE_H, 0.22), Vector3.ZERO, _stone)
	slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate_seam = _box(gate, Vector3(OPEN_HALF * 2.0 - 0.22, 0.07, 0.04), Vector3(0.0, 0.16, -0.13), _gold)
	gate_seam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate_body = StaticBody3D.new()
	gate_body.name = "GateBody"
	gate_body.collision_layer = 1
	gate_body.collision_mask = 0
	var gcol := CollisionShape3D.new()
	var gbox := BoxShape3D.new()
	gbox.size = Vector3(OPEN_HALF * 2.0 + 0.3, GATE_H, 0.26)
	gcol.shape = gbox
	gate_body.add_child(gcol)
	gate.add_child(gate_body)
	# Nook walls are solid: one body with three wall boxes (world space).
	var walls := StaticBody3D.new()
	walls.name = "NookWalls"
	walls.collision_layer = 1
	walls.collision_mask = 0
	var nb := Basis(Vector3.UP, _yaw_nook)
	for w in [[Vector3(2.0 + WALL_T * 2.0, NOOK_H, WALL_T), Vector3(0.0, NOOK_H * 0.5, span)],
			[Vector3(WALL_T, NOOK_H, 2.0 + WALL_T), Vector3(-span, NOOK_H * 0.5, 0.0)],
			[Vector3(WALL_T, NOOK_H, 2.0 + WALL_T), Vector3(span, NOOK_H * 0.5, 0.0)]]:
		var cs := CollisionShape3D.new()
		var sb := BoxShape3D.new()
		sb.size = w[0]
		cs.shape = sb
		cs.position = nook.position + nb * w[1]
		walls.add_child(cs)
	add_child(walls)
	# The ball: a mossy root-ball, mesh only, no collider.
	ball = Node3D.new()
	ball.name = "Ball"
	add_child(ball)
	var sphere := Scenery.orb(ball, BALL_R, Vector3.ZERO, _stone)
	sphere.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var band := Scenery.ring(ball, BALL_R - 0.03, 0.075, Vector3.ZERO, _moss)
	band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The ring the ball seats in, at the far end of the trough.
	ring_node = Node3D.new()
	ring_node.name = "Ring"
	ring_node.position = Vector3(ring_at.x - from_at.x, ring_at.y - from_at.y, ring_at.z - from_at.z)
	add_child(ring_node)
	ring_mesh = Scenery.ring(ring_node, BALL_R + 0.07, 0.075, Vector3(0.0, 0.05, 0.0), _gold)
	ring_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# --- state --------------------------------------------------------------------


func ball_pos() -> Vector3:
	var t := clampf(s / length, 0.0, 1.0) if length > 0.0 else 0.0
	var p := from_at + dir * s
	p.y = lerpf(from_at.y, ring_at.y, t) + BALL_R
	return p


func ring_distance() -> float:
	return Vector2(ball_pos().x - ring_at.x, ball_pos().z - ring_at.z).length()


func gate_fraction() -> float:
	return gate_open


func gate_world_y() -> float:
	return gate.global_position.y if is_instance_valid(gate) else 0.0


func nook_centre() -> Vector3:
	return Vector3(nook_at.x, nook_at.y, nook_at.z)


## Flat distance from a world point to the trough line segment.
func line_distance(at: Vector3) -> float:
	var rel := Vector3(at.x - from_at.x, 0.0, at.z - from_at.z)
	var t := clampf(rel.dot(dir), 0.0, length)
	var p := from_at + dir * t
	return Vector2(at.x - p.x, at.z - p.z).length()


func _place_ball(delta: float, calm: bool) -> void:
	if not is_instance_valid(ball):
		return
	var p := ball_pos()
	ball.global_position = p
	# Roll spin: the ball turns about the lateral axis as it travels. Under
	# reduced motion the travel stays and the spin is a slide (no rotation).
	if homed and delta == 0.0:
		ball.rotation = Vector3.ZERO
		return
	var side := Vector3.UP.cross(dir).normalized()
	ball.rotation = Vector3.ZERO if calm else side * (s / BALL_R)


func _apply_gate() -> void:
	if not is_instance_valid(gate):
		return
	var eased := gate_open * gate_open * (3.0 - 2.0 * gate_open)
	gate.position.y = gate_closed_y - GATE_SINK * eased
	if is_instance_valid(gate_body):
		var want_layer := 0 if gate_open > 0.5 else 1
		if gate_body.collision_layer != want_layer:
			gate_body.set_deferred("collision_layer", want_layer)


func _apply_lit_look() -> void:
	if is_instance_valid(ring_mesh):
		ring_mesh.scale = Vector3.ONE * (1.16 if lit else 1.0)


func _seat() -> void:
	if homed:
		return
	homed = true
	lit = true
	s = length
	ball_vel = 0.0
	lit_count += 1
	lit_msec = Time.get_ticks_msec()
	gate_start_msec = lit_msec
	seat_distance = ring_distance()
	if is_instance_valid(save):
		save.story[flag] = true
		save.write()
	_apply_lit_look()
	_place_ball(0.0, false)
	seated.emit()


func _advance_gate(delta: float, calm: bool) -> void:
	if not homed or gate_open >= 1.0:
		return
	if calm:
		gate_open = 1.0
	else:
		gate_open = minf(1.0, gate_open + delta / GATE_TIME)
	_apply_gate()


# --- the tick -------------------------------------------------------------------


func tick(delta: float, explorer: Explorer) -> void:
	if not is_instance_valid(explorer):
		return
	var t0 := Time.get_ticks_usec()
	explorer_ref = explorer
	_advance_gate(delta, explorer.reduced_motion)
	if homed and gate_open >= 1.0:
		_child_known = false
		_measured_ticks.append(float(Time.get_ticks_usec() - t0))
		return
	var child: Vector3 = explorer.global_position
	var dx := child.x - _mid.x
	var dz := child.z - _mid.z
	if dx * dx + dz * dz > TICK_RANGE * TICK_RANGE:
		_child_known = false
		_measured_ticks.append(float(Time.get_ticks_usec() - t0))
		return
	var rel := Vector3(child.x - from_at.x, 0.0, child.z - from_at.z)
	var c_s := rel.dot(dir)
	var lat := (rel - dir * c_s).length()
	var r_sum := BALL_R + CHILD_R
	var side := s - c_s  # + : the ball's centre is ahead of the child along dir
	var on_level := absf(child.y - (ball_pos().y - BALL_R)) < 1.6
	var touching := (side * side + lat * lat) < (r_sum + PUSH_EXTRA) * (r_sum + PUSH_EXTRA) and on_level
	var pushed := false
	if touching and _child_known and delta > 0.0:
		var moved := child - _prev_child
		var push := clampf(moved.dot(dir) / delta, -MAX_PUSH, MAX_PUSH)
		if push > 0.02 and side > SIDE_MIN:
			ball_vel = push
			pushed = true
			child = _press_back(child, lat, r_sum, -1.0)
		elif push < -0.02 and side < -SIDE_MIN:
			ball_vel = push
			pushed = true
			child = _press_back(child, lat, r_sum, 1.0)
		else:
			ball_vel = move_toward(ball_vel, 0.0, COAST * delta)
	else:
		ball_vel = move_toward(ball_vel, 0.0, COAST * delta)
	_prev_child = child
	_child_known = true
	if not homed and ball_vel != 0.0:
		var before := s
		s = clampf(s + ball_vel * delta, 0.0, length)
		if is_equal_approx(s, before):
			ball_vel = 0.0
		if s >= length - SEAT_R:
			_seat()
		else:
			_place_ball(delta, explorer.reduced_motion)
	_measured_ticks.append(float(Time.get_ticks_usec() - t0))


## Keep the child on the pushing face of the stone: the stone is mesh only, so
## the stand holds her at its back face while it moves ahead of her (sign -1),
## or at its front face while she pushes it back (sign +1). Her sideways motion
## stays free: she slides off the face and walks round the stone.
func _press_back(child: Vector3, lat: float, r_sum: float, sign: float) -> Vector3:
	# Hold her at the touch radius plus the contact margin, so a 60 Hz walk
	# never shows more than that margin of overlap on the frame it is sampled.
	r_sum += PUSH_EXTRA + 0.03
	if lat >= r_sum:
		return child
	var reach := sqrt(maxf(r_sum * r_sum - lat * lat, 0.0))
	var c_s := Vector3(child.x - from_at.x, 0.0, child.z - from_at.z).dot(dir)
	var want := s + sign * reach
	if (sign < 0.0 and c_s <= want) or (sign > 0.0 and c_s >= want):
		return child
	var shift := want - c_s
	var fixed := Vector3(child.x + dir.x * shift, child.y, child.z + dir.z * shift)
	if is_instance_valid(explorer_ref):
		explorer_ref.global_position = fixed
	return fixed


## One-off measurement for the QA probe: mean and worst microseconds of tick().
func tick_cost() -> Dictionary:
	if _measured_ticks.is_empty():
		return {"n": 0, "mean": 0.0, "worst": 0.0}
	var total := 0.0
	var worst := 0.0
	for v in _measured_ticks:
		total += v
		worst = maxf(worst, v)
	return {"n": _measured_ticks.size(), "mean": total / float(_measured_ticks.size()), "worst": worst}


func reset_tick_cost() -> void:
	_measured_ticks.clear()


## Draw and triangle count of the stand's own meshes (the probe reads this).
func mesh_cost() -> Dictionary:
	var draws := 0
	var tris := 0
	var stack: Array[Node] = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		var mmi := n as MultiMeshInstance3D
		if mmi != null and mmi.is_visible_in_tree() and mmi.multimesh != null and mmi.multimesh.mesh != null:
			var faces: PackedVector3Array = mmi.multimesh.mesh.get_faces()
			draws += 1
			tris += (faces.size() / 3) * mmi.multimesh.instance_count
			continue
		var mi := n as MeshInstance3D
		if mi != null and mi.is_visible_in_tree() and mi.mesh != null:
			var f: PackedVector3Array = mi.mesh.get_faces()
			draws += 1
			tris += f.size() / 3
	return {"draws": draws, "tris": tris}
