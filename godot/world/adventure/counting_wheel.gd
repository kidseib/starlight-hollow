extends Node3D
## Fixed counting plaques explain the order while the repaired paddles turn.

var rotor := Node3D.new()
var mounts: Array[Node3D] = []
var plaques: Array[MeshInstance3D] = []
var channel: Node3D
var _next_color := Scenery.material(Color("#ffdc83"), 0.2)
var _waiting_color := Scenery.material(Color("#8da4a2"))
var _set_color := Scenery.material(Color("#7ce0c5"), 0.16)
var _refused_color := Scenery.material(Color("#ff9876"), 0.26)
var _angle := 0.0
var _time := 0.0


func build(catalog: AdventureContent, items: Array) -> void:
	var oak := Scenery.material(Color("#85533a"))
	var endgrain := Scenery.material(Color("#bb8050"))
	var slate := Scenery.material(Color("#46646e"))
	var mortar := Scenery.material(Color("#71928e"))
	var brass := Scenery.material(Color("#ecae5c"), 0.16)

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

	var row := Node3D.new()
	add_child(row)
	row.position = Vector3(0, 0.51, 0.62)
	Scenery.box(row, Vector3(1.76, 0.46, 0.18), Vector3.ZERO, slate)
	for i in items.size():
		var mount := Node3D.new()
		rotor.add_child(mount)
		mount.rotation.z = PI + TAU * i / items.size()
		Scenery.box(mount, Vector3(0.38, 0.11, 0.33), Vector3(0, 0.92, 0.02), brass)
		mounts.append(mount)
		var x: float = (float(i) - (items.size() - 1) * 0.5) * 0.52
		# 464: the plaque back faces sat on the row front face at 0.00 mm
		# (1,326 cm2 each). The plaque is 10 mm thicker into the row; its
		# front face and the glyph stay in place.
		plaques.append(Scenery.box(row, Vector3(0.39, 0.34, 0.07), Vector3(x, 0, 0.115), _waiting_color))
		Scenery.picture(row, catalog.glyph(int(items[i].glyph)), 0.30, Vector3(x, 0, 0.16), false)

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
	channel.visible = placed_count == plaques.size()


func tick(delta: float, complete: bool, refused: bool, calm: bool) -> void:
	_time += delta
	if complete and not calm:
		_angle = fposmod(_angle + delta * 0.94, TAU)
	var wobble := sin(_time * 34.0) * 0.075 if refused and not calm else 0.0
	rotor.rotation.z = _angle + wobble
