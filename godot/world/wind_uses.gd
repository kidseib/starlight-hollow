class_name WindUses
extends Node3D

## 287: the three authored wind uses, one per zone, plus the loose props that
## make the puff worth playing with when there is no puzzle around.
##
## Every use is the same rule in a different shape:
##   Meadow — a pinwheel spins and swings a bramble gate open (a path).
##   Falls  — a heavy hanging log is nudged aside (a way opens).
##   Words  — a paper bird is lifted back onto its perch.
## Each one stirs while the child is near it, so the thing that can move shows
## itself before a button is pressed, and no text is needed.

signal authored_moved(kind: String)
## Fired once, the first time the child comes close to an authored use. The HUD
## answers with the puff's button glyph; the prop answers by moving by itself.
signal use_in_sight

var zone_id := ""
var anchor := Vector3.ZERO
var ground: Callable
var player: Node3D
var props: Array[WindProp] = []
var authored: WindProp
var loose := 0
var near_radius := 7.0
var hinted := false


func setup(id: String, at: Vector3, ground_fn: Callable, explorer: Node3D) -> void:
	zone_id = id
	anchor = at
	ground = ground_fn
	player = explorer


func _ready() -> void:
	add_to_group("wind_uses")
	_build_authored()
	_build_loose()
	for prop in props:
		if not prop.moved.is_connected(_on_prop_moved):
			prop.moved.connect(_on_prop_moved)


func _on_prop_moved(kind: String) -> void:
	authored_moved.emit(kind)


func _ground_at(x: float, z: float) -> float:
	if ground.is_valid():
		return float(ground.call(x, z))
	return 0.0


func _place(at: Vector3) -> Vector3:
	return Vector3(at.x, _ground_at(at.x, at.z), at.z)


func _build_authored() -> void:
	match zone_id:
		"falls":
			authored = _build_log(_place(anchor + Vector3(0, 0, 0)))
		"words":
			authored = _build_bird(_place(anchor + Vector3(0, 0, 0)))
		_:
			authored = _build_pinwheel_gate(_place(anchor + Vector3(0, 0, 0)))
	props.append(authored)


## Meadow: a pinwheel on a pole, and a bramble gate on a hinge. The gate leaf
## swings out on the pinwheel's own gust, so the path opens where the child sees
## the wind land.
func _build_pinwheel_gate(at: Vector3) -> WindProp:
	var prop := WindProp.new()
	prop.name = "WindPinwheel"
	prop.kind = WindProp.PINWHEEL
	prop.weight = 0.95
	prop.position = at
	add_child(prop)
	var wood := Scenery.material(Color("#c2a173"))
	Scenery.column(prop, 0.07, 2.30, Vector3(0, 1.15, 0), wood, 8)
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 2.35, -0.10)
	prop.add_child(head)
	prop.body = head
	# 316: the puff aims at the blades, not at the pole's foot on the ground.
	prop.aim_node = head
	for i in 4:
		var blade := _box(head, Vector3(0.52, 0.36, 0.03), Vector3(0, 0, 0), Color("#ffe9a6"))
		blade.position = Vector3(cos(TAU * i / 4.0), sin(TAU * i / 4.0), 0) * 0.30
		blade.rotation.z = TAU * i / 4.0
	Scenery.orb(head, 0.09, Vector3(0, 0, 0.02), Scenery.material(Color("#fff3c0"), 1.1))
	# The gate: two posts and one leaf that turns on the near post.
	var gate := Node3D.new()
	gate.name = "Gate"
	gate.position = at + Vector3(2.4, 0, 0.2)
	add_child(gate)
	for side in [-1.0, 1.0]:
		Scenery.column(gate, 0.10, 1.50, Vector3(0, 0.75, side * 1.30), wood, 8)
	var hinge := Node3D.new()
	hinge.name = "Hinge"
	hinge.position = Vector3(0, 0.85, -1.30)
	gate.add_child(hinge)
	var leaf := _box(hinge, Vector3(0.10, 1.30, 2.40), Vector3(0, 0, 1.20), Color("#9fc46f"))
	leaf.name = "GateLeaf"
	for i in 3:
		Scenery.column(hinge, 0.05, 1.30, Vector3(-0.10, 0.05, 0.60 + i * 0.60), Scenery.material(Color("#7fa858")), 6)
	# The gate is its own prop: weight 0, because the pinwheel's gust is what
	# opens it. It carries the hinge, so its own swing is what the child sees.
	var gate_wind := WindProp.new()
	gate_wind.name = "WindGate"
	gate_wind.kind = WindProp.GATE
	gate_wind.weight = 0.0
	gate_wind.position = gate.position
	add_child(gate_wind)
	gate_wind.body = hinge
	gate_wind.aim_node = leaf
	props.append(gate_wind)
	prop.moved.connect(func(_kind: String) -> void:
		gate_wind.solved = true
		gate_wind.moved.emit("gate")
	)
	return prop


## Falls: a chain-hung log across the way. Heavy enough that the puff reads as
## a real push, light enough that one child-sized gust moves it.
func _build_log(at: Vector3) -> WindProp:
	var prop := WindProp.new()
	prop.name = "WindLog"
	prop.kind = WindProp.LOG
	prop.weight = 0.35
	prop.open_angle = 1.20
	prop.position = at
	add_child(prop)
	var stone := Scenery.material(Color("#b9b3a4"))
	for side in [-1.0, 1.0]:
		Scenery.column(prop, 0.30, 2.20, Vector3(0, 1.10, side * 1.75), stone, 9)
	var beam := _box(prop, Vector3(0.34, 0.26, 3.80), Vector3(0, 2.24, 0), Color("#a89f8c"))
	beam.name = "LogBeam"
	var swing := Node3D.new()
	swing.name = "LogSwing"
	swing.position = Vector3(0, 2.20, 0)
	prop.add_child(swing)
	prop.body = swing
	Scenery.column(swing, 0.07, 1.10, Vector3(0, -0.55, 0), Scenery.material(Color("#8a8274")), 6)
	var log := _box(swing, Vector3(0.46, 0.46, 2.60), Vector3(0, -1.15, 0), Color("#8a6a45"))
	log.rotation.x = PI * 0.5
	log.name = "LogBody"
	# 316: the log itself is the aim point, 1.15 m under its pivot, not the prop
	# foot at 0 m where the child is not looking.
	prop.aim_node = log
	# Its low end grazes the ground, so the way past it is shut until it swings.
	Scenery.column(prop, 0.34, 0.55, Vector3(0, 0.27, 0), Scenery.material(Color("#cfc7b4")), 8)
	return prop


## Words: a paper bird on the ground under its perch. A puff lifts it home.
func _build_bird(at: Vector3) -> WindProp:
	var prop := WindProp.new()
	prop.name = "WindBird"
	prop.kind = WindProp.BIRD
	prop.weight = 0.90
	prop.position = at
	add_child(prop)
	var wood := Scenery.material(Color("#c9b48c"))
	Scenery.column(prop, 0.08, 1.40, Vector3(0, 0.70, 0), wood, 8)
	var branch := _box(prop, Vector3(0.60, 0.07, 0.07), Vector3(0, 1.44, 0), Color("#c9b48c"))
	branch.name = "Perch"
	var bird := Node3D.new()
	bird.name = "PaperBird"
	bird.position = Vector3(1.05, 0.22, 0.55)
	prop.add_child(bird)
	prop.body = bird
	prop.body_home = bird.position
	prop.aim_node = bird
	var paper := Scenery.material(Color("#fdf6e4"))
	var wing := _box(bird, Vector3(0.34, 0.20, 0.16), Vector3(0, 0.10, 0), Color("#fdf6e4"))
	wing.name = "Body"
	var left := _box(bird, Vector3(0.26, 0.02, 0.22), Vector3(-0.20, 0.14, 0), Color("#ece2c8"))
	left.rotation.z = 0.35
	var right := _box(bird, Vector3(0.26, 0.02, 0.22), Vector3(0.20, 0.14, 0), Color("#ece2c8"))
	right.rotation.z = -0.35
	Scenery.orb(bird, 0.055, Vector3(0.16, 0.20, 0.06), Scenery.material(Color("#31353d")))
	return prop


## Every other loose thing answers a puff a little: leaves, pennants and one
## small pinwheel dotted around the use so the toy is worth playing with.
func _build_loose() -> void:
	var kinds := [WindProp.LEAF, WindProp.PENNANT, WindProp.LEAF, WindProp.PINWHEEL, WindProp.PENNANT, WindProp.LEAF]
	for i in kinds.size():
		var angle := TAU * float(i) / float(kinds.size()) + 0.4
		var at := _place(anchor + Vector3(cos(angle) * 2.6, 0, sin(angle) * 2.6))
		var prop := WindProp.new()
		prop.name = "LooseWind%d" % i
		prop.kind = kinds[i]
		prop.weight = 1.0
		prop.position = at
		add_child(prop)
		match prop.kind:
			WindProp.PENNANT:
				Scenery.column(prop, 0.05, 1.30, Vector3(0, 0.65, 0), Scenery.material(Color("#bda37a")), 6)
				var flag := _box(prop, Vector3(0.42, 0.28, 0.02), Vector3(0.22, 1.20, 0), Color("#ffd9a0"))
				flag.name = "Pennant"
				prop.body = flag
			WindProp.PINWHEEL:
				Scenery.column(prop, 0.05, 0.90, Vector3(0, 0.45, 0), Scenery.material(Color("#bda37a")), 6)
				var head := Node3D.new()
				head.position = Vector3(0, 0.95, 0)
				prop.add_child(head)
				prop.body = head
				for k in 4:
					var blade := _box(head, Vector3(0.28, 0.20, 0.02), Vector3(0, 0, 0), Color("#cfe9ff"))
					blade.position = Vector3(cos(TAU * k / 4.0), sin(TAU * k / 4.0), 0) * 0.16
					blade.rotation.z = TAU * k / 4.0
			_:
				var leaf := _box(prop, Vector3(0.26, 0.03, 0.16), Vector3(0, 0.28, 0), Color("#a8cf74"))
				leaf.name = "Leaf"
				prop.body = leaf
		props.append(prop)
		loose += 1


func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = Scenery.material(color)
	mesh.position = at
	parent.add_child(mesh)
	return mesh


func _process(delta: float) -> void:
	var at := Vector3.ZERO
	var have_player := is_instance_valid(player)
	if have_player:
		at = (player as Node3D).global_position
	for prop in props:
		if not is_instance_valid(prop):
			continue
		var near := 0.0
		if have_player:
			var gap: float = prop.global_position.distance_to(at)
			near = clampf(1.0 - gap / near_radius, 0.0, 1.0)
		prop.puff_near(near)
		prop.advance(delta)
	if not hinted and have_player and is_instance_valid(authored):
		if authored.global_position.distance_to(at) < 6.0:
			hinted = true
			use_in_sight.emit()


func report() -> Dictionary:
	return {
		"zone": zone_id,
		"props": props.size(),
		"loose": loose,
		"anchor": anchor,
		"authored": authored.report() if is_instance_valid(authored) else {},
		"solved": is_instance_valid(authored) and authored.solved,
	}
