class_name LandmarkArt
extends RefCounted

## Art for the island landmarks. IslandRuntime owns placement, the wonder
## target, beacon state and the hour; this module owns only geometry, collision
## and the small references the runtime animates.
##
## KINDS is the registry. Every kind names its builder and the local size and
## centre of the ray target that explains its wonder. Adding a landmark means
## one registry row and one builder, not another branch in the runtime.

const STORYBOOK_MODEL := "res://assets/models/grove-storybook.glb"
const FALLS_WHEEL_MODEL := "res://assets/models/falls-wheel.glb"

const KINDS := {
	"book": {
		"builder": "_book",
		"target_size": [4.6, 4.6, 4.6],
		"target_at": [0.0, 2.4, 0.8],
	},
	"wheel": {
		"builder": "_wheel",
		"target_size": [3.8, 0.7, 0.65],
		"target_at": [0.0, 2.72, 0.03],
	},
	"spire": {
		"builder": "_spire",
		"target_size": [2.1, 2.6, 0.85],
		"target_at": [0.0, 2.70, 0.18],
	},
	"stage": {
		"builder": "_stage",
		"target_size": [3.8, 1.0, 0.65],
		"target_at": [0.0, 3.20, -0.68],
	},
	"lighthouse": {
		"builder": "_lighthouse",
		"target_size": [1.8, 1.9, 0.75],
		"target_at": [0.0, 3.30, 0.92],
	},
	"moon": {
		"builder": "_moon",
		"target_size": [4.6, 4.6, 4.6],
		"target_at": [0.0, 2.4, 0.8],
	},
}


static func target(kind: String) -> Dictionary:
	var entry: Dictionary = KINDS.get(kind, KINDS.book)
	var size: Array = entry.target_size
	var at: Array = entry.target_at
	return {
		"size": Vector3(float(size[0]), float(size[1]), float(size[2])),
		"at": Vector3(float(at[0]), float(at[1]), float(at[2])),
	}


## Builds the visible landmark under `landmark` and returns the parts the
## runtime animates. `cold` is the unlit lighthouse lens material, supplied by
## the runtime so its warm/cold switch keeps the same materials it always had.
static func build(landmark: Node3D, kind: String, accent: Color, cold: Material) -> Dictionary:
	var out := {
		"water": null,
		"leaves": [],
		"rotor": null,
		"lens": null,
		"beam": null,
		"light": null,
	}
	var entry: Dictionary = KINDS.get(kind, {})
	var builder := String(entry.get("builder", ""))
	if builder.is_empty():
		return out
	var callable := Callable(load("res://world/adventure/landmark_art.gd"), builder)
	if not callable.is_valid():
		push_error("LandmarkArt: unknown builder " + builder)
		return out
	callable.call(landmark, accent, cold, out)
	return out


static func _book(landmark: Node3D, accent: Color, _cold: Material, out: Dictionary) -> void:
	var glow := Scenery.material(accent, 0.55)
	var stone := Scenery.material(Color("#b9aa92"))
	var dark := Scenery.material(Color("#4a3b35"))
	# The book itself is a hand-authored GLB (Alpha 11.3): beveled leather
	# boards, a rounded spine with raised gold bands and a fanned page block.
	# The plinth, collision and floating motes stay procedural so the existing
	# footprint and ZapTarget still fit.
	_solid(landmark, _cylinder(2.2, 0.35), Vector3(0, 0.18, 0))
	Scenery.box(landmark, Vector3(4.6, 0.30, 2.1), Vector3(0, 0.43, 0), dark)
	Scenery.box(landmark, Vector3(4.3, 0.14, 1.9), Vector3(0, 0.61, 0), stone)
	var book := _model(STORYBOOK_MODEL)
	var leaves: Array[Node3D] = []
	if book:
		book.name = "GroveStorybook"
		landmark.add_child(book)
		for leaf_name in ["PageLeft", "PageRight"]:
			var leaf := book.find_child(leaf_name, true, false) as Node3D
			if leaf:
				leaf.set_meta("rest_z", leaf.rotation.z)
				leaves.append(leaf)
	else:
		Scenery.box(landmark, Vector3(4.2, 2.7, 1.7), Vector3(0, 1.9, 0), dark)
	out["leaves"] = leaves
	_solid(landmark, _box(Vector3(4.3, 2.9, 1.9)), Vector3(0, 1.5, 0))
	# A warm reading light in front of the pages. At night the book was a violet
	# silhouette; the authored boards and page lines need one soft source to
	# read from the path, not a brighter global night.
	var reading := OmniLight3D.new()
	reading.light_color = Color("#ffd9a6")
	reading.light_energy = 1.15
	reading.omni_range = 7.5
	reading.position = Vector3(0, 2.3, 2.4)
	landmark.add_child(reading)
	for i in 5:
		var mote := 		Scenery.orb(landmark, 0.09, Vector3(-1.6 + i * 0.8, 2.1 + sin(i) * 0.35, 0.72), glow)
		mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _wheel(landmark: Node3D, _accent: Color, _cold: Material, out: Dictionary) -> void:
	var stone := Scenery.material(Color("#b9aa92"))
	var wood := Scenery.material(Color("#7a5236"))
	var dark := Scenery.material(Color("#4a3b35"))
	var water := Scenery.material(Color("#5dbdd0"), 0.15)
	# The frame and rotor are a hand-authored GLB. Static timber, stone and
	# brass are merged by material; only WheelRotor stays separate so it can
	# turn once the counting wheel is repaired.
	var model := _model(FALLS_WHEEL_MODEL)
	if model:
		model.name = "FallsWheel"
		landmark.add_child(model)
		var rotor := model.find_child("WheelRotor", true, false) as Node3D
		out["rotor"] = rotor
		if rotor != null:
			# A future authored rest angle must survive the broken state.
			rotor.set_meta("rest_z", rotor.rotation.z)
	else:
		# A missing import must not leave an invisible quest backdrop. The
		# fallback posts follow the same two rows as the authored frame.
		Scenery.box(landmark, Vector3(4.7, 0.20, 1.5), Vector3(0, 0.10, 0.16), stone)
		for side in [-1.0, 1.0]:
			var x: float = side * 1.70
			Scenery.column(landmark, 0.19, 2.90, Vector3(x, 1.45, -1.48), wood, 8)
			Scenery.column(landmark, 0.19, 2.58, Vector3(side * 1.34, 1.29, 0.64), wood, 8)
		Scenery.box(landmark, Vector3(4.2, 0.16, 0.65), Vector3(0, 2.74, 0.05), dark)
	# Collision follows the visible piers and plinth, plus a thin disc in the
	# wheel plane. The route to the quay stays open on both sides while the
	# player can no longer walk through the mill.
	_solid(landmark, _box(Vector3(4.7, 0.34, 1.5)), Vector3(0, 0.17, 0.16))
	for side in [-1.0, 1.0]:
		# Main posts stand behind the wheel (Godot z -1.48); the rear gantry
		# posts stand on the near bank (z 0.64). Collide with the timber, not
		# with the empty plinth strip between them.
		_solid(landmark, _box(Vector3(0.42, 2.96, 0.42)), Vector3(side * 1.70, 1.48, -1.48))
		_solid(landmark, _box(Vector3(0.30, 2.58, 0.30)), Vector3(side * 1.34, 1.30, 0.64))
	_solid(landmark, _box(Vector3(2.36, 2.74, 0.56)), Vector3(0, 1.44, 0.05))
	# The flume carries water downstream only after the repair. These stay
	# procedural because the runtime toggles the whole group with the quest.
	var flow := Node3D.new()
	landmark.add_child(flow)
	Scenery.box(flow, Vector3(4.16, 0.05, 0.45), Vector3(0, 2.69, 0.05), water)
	var stream := Scenery.box(flow, Vector3(0.43, 2.28, 0.12), Vector3(0, 1.53, 0.40), water)
	stream.rotation.x = 0.08
	Scenery.box(flow, Vector3(0.61, 0.05, 1.25), Vector3(0, 0.47, 0.26), water)
	flow.hide()
	out["water"] = flow
	# One warm mill lantern so the authored silhouette reads at night.
	var lamp := OmniLight3D.new()
	lamp.light_color = Color("#ffc98a")
	lamp.light_energy = 2.2
	lamp.omni_range = 8.0
	lamp.position = Vector3(2.12, 1.92, 0.30)
	landmark.add_child(lamp)
	# Warm spill from the lantern across the wheel face. Without it the authored
	# buckets read as a black cut-out against the night sky.
	var spill := OmniLight3D.new()
	spill.light_color = Color("#ffcf92")
	spill.light_energy = 1.05
	spill.omni_range = 7.0
	spill.position = Vector3(0, 2.25, 1.35)
	landmark.add_child(spill)


static func _spire(landmark: Node3D, _accent: Color, _cold: Material, _out: Dictionary) -> void:
	var gold := Scenery.material(Color("#ffd36e"), 0.55)
	var stone := Scenery.material(Color("#b9aa92"))
	var dark := Scenery.material(Color("#4a3b35"))
	var slate := Scenery.material(Color("#676784"))
	_solid(landmark, _cylinder(1.55, 0.50), Vector3(0, 0.25, 0))
	Scenery.column(landmark, 1.53, 0.39, Vector3(0, 0.19, 0), slate, 9)
	Scenery.column(landmark, 1.13, 0.19, Vector3(0, 0.46, 0), stone, 9)
	for x in [-0.93, 0.93]:
		Scenery.column(landmark, 0.14, 3.07, Vector3(x, 1.97, 0), slate, 8)
		Scenery.orb(landmark, 0.16, Vector3(x, 3.52, 0), gold)
	var roof := CylinderMesh.new()
	roof.top_radius = 0.26
	roof.bottom_radius = 1.48
	roof.height = 0.74
	roof.radial_segments = 7
	Scenery.place(landmark, roof, Vector3(0, 3.86, 0), slate)
	Scenery.column(landmark, 1.21, 0.16, Vector3(0, 3.43, 0), stone, 7)
	Scenery.orb(landmark, 0.18, Vector3(0, 4.29, 0), gold)
	var chime_colors := [Color("#f9cb72"), Color("#b4a6f0"), Color("#8ed2ad")]
	for i in chime_colors.size():
		var x := (i - 1) * 0.49
		var y := 2.55 - i * 0.15
		Scenery.column(landmark, 0.023, 3.42 - y, Vector3(x, (3.42 + y) * 0.5, 0), dark, 5)
		var surface := Scenery.material(chime_colors[i], 0.17)
		Scenery.column(landmark, 0.16, 0.64 + i * 0.12, Vector3(x, y - 0.21, 0), surface, 9)
		Scenery.orb(landmark, 0.10, Vector3(x, y - 0.63 - i * 0.06, 0), gold)


static func _stage(landmark: Node3D, accent: Color, _cold: Material, _out: Dictionary) -> void:
	var glow := Scenery.material(accent, 0.55)
	var stone := Scenery.material(Color("#b9aa92"))
	var dark := Scenery.material(Color("#4a3b35"))
	_solid(landmark, _box(Vector3(4.8, 0.5, 3.2)), Vector3(0, 0.25, 0))
	Scenery.box(landmark, Vector3(4.8, 0.35, 3.2), Vector3(0, 0.36, 0), stone)
	for side in [-1.0, 1.0]:
		Scenery.column(landmark, 0.16, 3.6, Vector3(side * 2.25, 2.0, -0.9), dark, 8)
	Scenery.box(landmark, Vector3(4.8, 0.28, 0.3), Vector3(0, 3.75, -0.9), dark)
	for side in [-1.0, 1.0]:
		var curtain := Scenery.box(landmark, Vector3(1.1, 2.7, 0.16), Vector3(side * 1.75, 2.25, -0.72), glow)
		curtain.rotation.z = 0.08 * side
	for i in 5:
		Scenery.orb(landmark, 0.12, Vector3(-1.8 + i * 0.9, 0.58, 1.15), glow)


static func _lighthouse(landmark: Node3D, accent: Color, cold: Material, out: Dictionary) -> void:
	var glow := Scenery.material(accent, 0.55)
	var gold := Scenery.material(Color("#ffd36e"), 0.55)
	var stone := Scenery.material(Color("#b9aa92"))
	var dark := Scenery.material(Color("#4a3b35"))
	_solid(landmark, _cylinder(1.55, 0.7), Vector3(0, 0.35, 0))
	var tower := CylinderMesh.new()
	tower.top_radius = 0.85
	tower.bottom_radius = 1.35
	tower.height = 4.4
	tower.radial_segments = 12
	Scenery.place(landmark, tower, Vector3(0, 2.3, 0), stone)
	Scenery.ring(landmark, 1.35, 0.16, Vector3(0, 0.55, 0), dark)
	Scenery.box(landmark, Vector3(0.72, 1.15, 0.18), Vector3(0, 0.95, 1.12), dark)
	for window_y in [1.85, 2.85]:
		Scenery.box(landmark, Vector3(0.32, 0.42, 0.12), Vector3(0, window_y, 1.16), glow)
	Scenery.column(landmark, 1.05, 0.28, Vector3(0, 4.6, 0), dark, 12)
	_beacon(landmark, dark, gold, cold, out)


static func _beacon(landmark: Node3D, dark: Material, brass: Material, cold: Material, out: Dictionary) -> void:
	var lens := Scenery.orb(landmark, 0.54, Vector3(0, 5.08, 0), cold)
	out["lens"] = lens
	for i in 6:
		var angle := float(i) * TAU / 6.0
		Scenery.column(landmark, 0.063, 1.04, Vector3(sin(angle) * 0.72, 5.13, cos(angle) * 0.72), brass, 6)
	var roof := CylinderMesh.new()
	roof.top_radius = 0.14
	roof.bottom_radius = 0.99
	roof.height = 0.62
	roof.radial_segments = 9
	Scenery.place(landmark, roof, Vector3(0, 5.82, 0), dark)
	var beam_mat := Scenery.material(Color("#ffe5ad"), 0.29)
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.albedo_color.a = 0.25
	var beam := CylinderMesh.new()
	beam.top_radius = 1.44
	beam.bottom_radius = 0.18
	beam.height = 9.2
	beam.radial_segments = 12
	var beam_node := Scenery.place(landmark, beam, Vector3(0, 5.08, 0), beam_mat)
	beam_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	out["beam"] = beam_node
	var light := OmniLight3D.new()
	light.light_color = Color("#ffdd91")
	light.light_energy = 0.95
	light.omni_range = 8.0
	light.position = Vector3(0, 5.08, 0)
	landmark.add_child(light)
	out["light"] = light


static func _moon(landmark: Node3D, accent: Color, _cold: Material, _out: Dictionary) -> void:
	var glow := Scenery.material(accent, 0.55)
	var stone := Scenery.material(Color("#b9aa92"))
	_solid(landmark, _cylinder(1.55, 0.5), Vector3(0, 0.25, 0))
	Scenery.orb(landmark, 1.35, Vector3(0, 2.2, 0), glow)
	Scenery.ring(landmark, 2.0, 0.10, Vector3(0, 2.2, 0), stone)
	for i in 7:
		var angle := TAU * i / 7.0
		Scenery.orb(landmark, 0.12, Vector3(cos(angle) * 2.2, 2.2 + sin(angle) * 2.2, 0), glow)


static func _model(path: String) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var packed := load(path) as PackedScene
	return packed.instantiate() as Node3D if packed else null


static func _solid(parent: Node3D, shape: Shape3D, at: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = at
	body.add_child(collider)
	parent.add_child(body)
	return body


static func _cylinder(radius: float, height: float) -> CylinderShape3D:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	return shape


static func _box(size: Vector3) -> BoxShape3D:
	var shape := BoxShape3D.new()
	shape.size = size
	return shape
