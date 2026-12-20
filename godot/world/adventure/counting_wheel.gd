extends Node3D
## Fixed counting plaques explain the order while the repaired paddles turn.
##
## 466 rebuild: the three numbered stops are high-contrast cream cards with
## dark numerals, a brass notch pointer on the top rail shows the chosen stop,
## each fit indexes the wheel one stop with an eased turn and a settle click,
## and a green tick / orange cross marks a right / wrong fit. The puzzle
## rules, target, prompt, colliders, counts and child interaction are unchanged.

const TURN_TIME := 0.34
const SETTLE_TIME := 0.30
const SETTLE_ANGLE := 0.05
const POINTER_TIME := 0.24
const SPIN_SPEED := 0.94
const SPIN_RAMP := 0.40
const PLAQUE_STEP := 0.62

var rotor := Node3D.new()
var mounts: Array[Node3D] = []
var plaques: Array[MeshInstance3D] = []
var faces: Array[MeshInstance3D] = []
var numerals: Array[Sprite3D] = []
var ticks: Array[Node3D] = []
var row: Node3D
var channel: Node3D
var pointer := Node3D.new()
var cross: Node3D
var _next_color := Scenery.material(Color("#ffdc83"), 0.2)
var _waiting_color := Scenery.material(Color("#8da4a2"))
var _set_color := Scenery.material(Color("#7ce0c5"), 0.16)
var _refused_color := Scenery.material(Color("#ff9876"), 0.26)
var _face_color := Scenery.material(Color("#fff3d4"))
var _tick_color := Scenery.material(Color("#3fbf7f"), 0.35)
var _cross_color := Scenery.material(Color("#ff7a4d"), 0.42)
var _brass := Scenery.material(Color("#ecae5c"), 0.16)
var _gold_pointer := Scenery.material(Color("#ffd36e"), 0.40)
var _ink := Color("#2b2d48")
var _angle := 0.0
var _goal := 0.0
var _stop := 0
var _stop_count := 0
var _turn_from := 0.0
var _turn_to := 0.0
var _turn_t := -1.0
var _settle_t := -1.0
var _spin := 0.0
var _was_complete := false
var _pointer_x := 0.0
var _pointer_from := 0.0
var _pointer_to := 0.0
var _pointer_t := -1.0
var _first_progress := true
var _time := 0.0


func build(catalog: AdventureContent, items: Array) -> void:
	var oak := Scenery.material(Color("#85533a"))
	var endgrain := Scenery.material(Color("#bb8050"))
	var slate := Scenery.material(Color("#46646e"))
	var mortar := Scenery.material(Color("#71928e"))
	var brass := Scenery.material(Color("#ecae5c"), 0.16)
	_stop_count = items.size()

	Scenery.box(self, Vector3(2.96, 0.19, 1.28), Vector3(0, 0.11, 0.02), slate)
	Scenery.box(self, Vector3(2.64, 0.13, 1.05), Vector3(0, 0.25, 0.02), mortar)
	for side in [-1.0, 1.0]:
		var x: float = side * 1.23
		Scenery.box(self, Vector3(0.34, 0.25, 0.84), Vector3(x, 0.42, 0.03), slate)
		Scenery.column(self, 0.15, 1.72, Vector3(x, 1.31, -0.12), oak, 8)
		var brace := Scenery.box(self, Vector3(0.15, 1.09, 0.16), Vector3(x - side * 0.21, 0.97, 0.14), endgrain)
		brace.rotation.z = side * 0.34
		Scenery.orb(self, 0.13, Vector3(x, 2.15, -0.12), brass)
	Scenery.box(self, Vector3(2.55, 0.16, 0.28), Vector3(0, 1.45, -0.14), oak)

	add_child(rotor)
	rotor.position = Vector3(0, 1.45, 0.10)
	for z in [-0.14, 0.13]:
		Scenery.ring(rotor, 0.86, 0.082, Vector3(0, 0, z), oak).rotation.x = PI * 0.5
	Scenery.ring(rotor, 0.67, 0.035, Vector3(0, 0, 0.16), brass).rotation.x = PI * 0.5
	Scenery.orb(rotor, 0.19, Vector3(0, 0, 0.18), brass)
	for i in 8:
		var fixture := Node3D.new()
		rotor.add_child(fixture)
		fixture.rotation.z = TAU * i / 8.0
		# 464: the eight stems crossed each other near the hub with coplanar
		# front/back faces at 0.00 mm (39.03 cm2 per neighbour pair). The stem
		# now starts at radius 0.13 (hidden inside the hub orb) so neighbours do
		# not overlap; the head and the outer end stay where they were.
		Scenery.box(fixture, Vector3(0.09, 0.67, 0.14), Vector3(0, 0.465, 0), endgrain)
		Scenery.box(fixture, Vector3(0.22, 0.12, 0.30), Vector3(0, 0.85, 0), oak)
		Scenery.orb(fixture, 0.05, Vector3(0, 0.86, 0.17), brass)

	# 466: a deeper slate board carries cream numeral cards. The board's front
	# is at local z 0.10; each plaque frame (the old state colour) is buried
	# 20 mm into it and its cream face stands 1.75 cm proud, so every numeral
	# is dark ink on a light card in every state.
	row = Node3D.new()
	add_child(row)
	row.position = Vector3(0, 0.60, 0.62)
	Scenery.box(row, Vector3(2.02, 0.66, 0.20), Vector3.ZERO, slate)
	Scenery.box(row, Vector3(1.46, 0.08, 0.14), Vector3(0, 0.30, 0.05), oak)
	pointer.position = Vector3(0, 0.345, 0.145)
	row.add_child(pointer)
	var notch := Scenery.box(pointer, Vector3(0.15, 0.15, 0.06), Vector3.ZERO, _gold_pointer)
	notch.rotation.z = PI * 0.25
	Scenery.orb(pointer, 0.045, Vector3(0, 0, 0.045), _face_color)
	for i in items.size():
		var mount := Node3D.new()
		rotor.add_child(mount)
		mount.rotation.z = PI + TAU * i / items.size()
		Scenery.box(mount, Vector3(0.38, 0.11, 0.33), Vector3(0, 0.92, 0.02), brass)
		mounts.append(mount)
		var x := _plaque_x(i)
		# 464: the plaque back faces sat on the row front face at 0.00 mm
		# (1,326 cm2 each). The plaque frame is 10 mm thicker into the row.
		plaques.append(Scenery.box(row, Vector3(0.56, 0.50, 0.08), Vector3(x, -0.02, 0.12), _waiting_color))
		faces.append(Scenery.box(row, Vector3(0.46, 0.40, 0.045), Vector3(x, -0.02, 0.155), _face_color))
		var numeral := Scenery.picture(row, catalog.glyph(int(items[i].glyph)), 0.48, Vector3(x, -0.012, 0.181), false)
		numeral.modulate = _ink
		numerals.append(numeral)
		ticks.append(_tick_mark(row, Vector3(x + 0.165, 0.15, 0.192)))
	cross = Node3D.new()
	row.add_child(cross)
	cross.position = Vector3(_plaque_x(0), -0.02, 0.195)
	Scenery.box(cross, Vector3(0.24, 0.045, 0.02), Vector3.ZERO, _cross_color).rotation.z = PI * 0.25
	Scenery.box(cross, Vector3(0.24, 0.045, 0.02), Vector3.ZERO, _cross_color).rotation.z = -PI * 0.25
	cross.visible = false

	Scenery.box(self, Vector3(0.76, 0.16, 1.46), Vector3(1.55, 0.16, 0.50), slate)
	# 464: the channel posts' inner faces sat on the trough side faces at
	# 0.00 mm (136 cm2 strip); moved 10 mm outward, the look is unchanged.
	for x in [1.21, 1.89]:
		Scenery.box(self, Vector3(0.10, 0.14, 1.46), Vector3(x, 0.30, 0.50), mortar)
	channel = Node3D.new()
	add_child(channel)
	var water := Scenery.material(Color("#5dbdd0"), 0.14)
	var ripples := Scenery.material(Color("#c2f5ee"), 0.28)
	Scenery.box(channel, Vector3(2.5, 0.055, 0.38), Vector3(0.22, 0.33, 0.08), water)
	Scenery.box(channel, Vector3(0.55, 0.055, 1.44), Vector3(1.55, 0.27, 0.50), water)
	for i in 5:
		Scenery.box(channel, Vector3(0.15 + (i % 2) * 0.19, 0.013, 0.035), Vector3(1.55, 0.30, 0.02 + i * 0.26), ripples)
	channel.hide()
	RenderStyle.blob_shadow(self, 1.55, 0.20)


func _plaque_x(index: int) -> float:
	return (float(index) - (maxi(_stop_count, 1) - 1) * 0.5) * PLAQUE_STEP


func _tick_mark(parent: Node3D, at: Vector3) -> Node3D:
	var mark := Node3D.new()
	parent.add_child(mark)
	mark.position = at
	mark.visible = false
	Scenery.box(mark, Vector3(0.070, 0.028, 0.02), Vector3(-0.027, -0.012, 0), _tick_color).rotation.z = 0.78
	Scenery.box(mark, Vector3(0.140, 0.028, 0.02), Vector3(0.026, 0.016, 0), _tick_color).rotation.z = -0.72
	return mark


func fit_paddle(index: int, paddle: Node3D) -> void:
	mounts[index].add_child(paddle)
	paddle.position = Vector3(0, 1.05, 0.04)
	paddle.rotation.x = -PI * 0.5
	paddle.scale = Vector3.ONE * 0.54


func show_progress(placed_count: int, refused := false) -> void:
	for i in plaques.size():
		var surface := _waiting_color
		if i < placed_count:
			surface = _set_color
		elif i == placed_count:
			surface = _refused_color if refused else _next_color
		plaques[i].material_override = surface
		ticks[i].visible = i < placed_count
	channel.visible = placed_count == plaques.size()
	if plaques.is_empty():
		return
	var chosen := clampi(placed_count, 0, plaques.size() - 1)
	cross.visible = refused and placed_count < plaques.size()
	cross.position.x = _plaque_x(chosen)
	var target_x := _plaque_x(chosen)
	if _first_progress:
		_first_progress = false
		_snap_to_stop(clampi(placed_count, 0, maxi(_stop_count - 1, 0)))
		_pointer_x = target_x
		_pointer_from = target_x
		_pointer_to = target_x
		_pointer_t = -1.0
		pointer.position.x = target_x
		return
	_move_pointer(target_x)
	if placed_count < plaques.size():
		_move_to_stop(clampi(placed_count, 0, maxi(_stop_count - 1, 0)))


func _snap_to_stop(index: int) -> void:
	_stop = index
	_goal = -TAU * float(index) / float(maxi(_stop_count, 1))
	_angle = _goal
	_turn_t = -1.0
	_settle_t = -1.0
	_spin = 0.0
	rotor.rotation.z = _angle


func _move_to_stop(index: int) -> void:
	if index == _stop:
		return
	_stop = index
	_turn_from = _angle
	_turn_to = _goal - TAU / float(maxi(_stop_count, 1))
	_goal = _turn_to
	_turn_t = 0.0
	_settle_t = -1.0


func _move_pointer(target_x: float) -> void:
	if _pointer_t < 0.0 and is_equal_approx(target_x, _pointer_to):
		return
	_pointer_from = pointer.position.x
	_pointer_to = target_x
	_pointer_t = 0.0


func _finish_motion() -> void:
	_turn_t = -1.0
	_settle_t = -1.0
	_angle = _goal
	rotor.rotation.z = _angle
	_pointer_x = _pointer_to
	_pointer_t = -1.0
	if is_instance_valid(pointer):
		pointer.position.x = _pointer_x


func _step_turn(delta: float) -> void:
	if _turn_t < 0.0:
		return
	_turn_t = minf(1.0, _turn_t + delta / TURN_TIME)
	var t := _turn_t
	var e := (4.0 * t * t * t) if t < 0.5 else (1.0 - pow(-2.0 * t + 2.0, 3.0) * 0.5)
	_angle = lerpf(_turn_from, _turn_to, e)
	if t >= 1.0:
		_angle = _turn_to
		_turn_t = -1.0
		_settle_t = 0.0


func _step_settle(delta: float) -> void:
	if _settle_t < 0.0:
		return
	_settle_t = minf(1.0, _settle_t + delta / SETTLE_TIME)
	var t := _settle_t
	if t >= 1.0:
		_settle_t = -1.0
		_angle = _goal
		return
	_angle = _goal - SETTLE_ANGLE * sin(t * PI * 2.0) * (1.0 - t) * exp(-2.5 * t)


func _step_pointer(delta: float) -> void:
	if _pointer_t < 0.0:
		return
	_pointer_t = minf(1.0, _pointer_t + delta / POINTER_TIME)
	var t := _pointer_t
	var e := (4.0 * t * t * t) if t < 0.5 else (1.0 - pow(-2.0 * t + 2.0, 3.0) * 0.5)
	_pointer_x = lerpf(_pointer_from, _pointer_to, e)
	pointer.position.x = _pointer_x
	if t >= 1.0:
		_pointer_t = -1.0
		_pointer_x = _pointer_to
		pointer.position.x = _pointer_x


func tick(delta: float, complete: bool, refused: bool, calm: bool) -> void:
	_time += delta
	if calm:
		if not complete:
			_finish_motion()
		rotor.rotation.z = _angle
		return
	var wobble := sin(_time * 34.0) * 0.075 if refused else 0.0
	if complete:
		if not _was_complete:
			_was_complete = true
			_angle = _goal
			_turn_t = -1.0
			_settle_t = -1.0
			_spin = 0.0
		_spin = minf(SPIN_SPEED, _spin + delta * (SPIN_SPEED / SPIN_RAMP))
		_goal += delta * _spin
		_angle = _goal
	else:
		if _was_complete:
			_was_complete = false
			_spin = 0.0
			_goal = _angle
		_step_turn(delta)
		_step_settle(delta)
	_step_pointer(delta)
	rotor.rotation.z = _angle + wobble
