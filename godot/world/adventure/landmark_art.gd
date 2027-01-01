class_name LandmarkArt
extends RefCounted

## Art for the island landmarks. IslandRuntime owns placement, the wonder
## target, beacon state and the hour; this module owns only geometry, collision
## and the small references the runtime animates.
##
## KINDS is the registry. Every kind names its builder and the local size and
## centre of the ray target that explains its wonder. Adding a landmark means
## one registry row and one builder, not another branch in the runtime.

const FALLS_WHEEL_MODEL := "res://assets/models/falls-wheel.glb"
const PEAKS_SPIRE_MODEL := "res://assets/models/peaks-spire.glb"
const COVE_LIGHTHOUSE_MODEL := "res://assets/models/cove-lighthouse.glb"
const STORYSONG_STAGE_MODEL := "res://assets/models/storysong-stage.glb"
const MOON_OBSERVATORY_MODEL := "res://assets/models/lantern-moon-observatory.glb"

## The explicit return contract between the art builders and IslandRuntime.
## Builders may leave a field null when a kind has no such part. Runtime code
## reads these fields, never string keys.
class Parts:
	var water: Node3D
	var leaves: Array[Node3D] = []
	var wind: Array[Node3D] = []
	var rotor: Node3D
	var lens: MeshInstance3D
	var beam: MeshInstance3D
	var light: OmniLight3D


## The ray target is a value, not another untyped dictionary.
class Target:
	var size: Vector3
	var at: Vector3


## The one place landmark wind parts move. IslandRuntime calls this; it does
## not own a spire/vane branch. Reduced motion leaves the current angle alone
## rather than snapping the part back to its rest pose.
static func tick_wind(parts: Parts, time: float, reduced_motion: bool) -> void:
	if parts == null or reduced_motion:
		return
	for i in parts.wind.size():
		var wind_part := parts.wind[i]
		if is_instance_valid(wind_part):
			var rest_y := float(wind_part.get_meta("rest_y", 0.0))
			wind_part.rotation.y = rest_y + sin(time * 0.72 + i * 1.3) * 0.38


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
		"rotor_rest": 0.18,
	},
	"spire": {
		"builder": "_spire",
		"target_size": [2.0, 4.0, 0.9],
		"target_at": [0.0, 3.35, 1.65],
	},
	"stage": {
		"builder": "_stage",
		"target_size": [3.8, 1.0, 0.65],
		"target_at": [0.0, 3.20, -0.68],
	},
	"lighthouse": {
		"builder": "_lighthouse",
		"target_size": [1.8, 1.9, 0.75],
		"target_at": [0.0, 3.30, 1.80],
	},
	"moon": {
		"builder": "_moon",
		"target_size": [4.6, 4.6, 4.6],
		"target_at": [0.0, 2.4, 0.8],
	},
}


## A rotor kind must declare its authored rest angle in KINDS. A missing
## entry cannot become a working zero-angle rotor: it returns a sentinel and
## the wheel builder refuses to expose its rotor at all.
const ROTOR_REST_MISSING := -1.0e20


static func rotor_rest(kind: String, report := true) -> float:
	var entry: Dictionary = KINDS.get(kind, {})
	if not entry.has("rotor_rest"):
		if report:
			push_error("LandmarkArt: KINDS.%s must declare rotor_rest" % kind)
		return ROTOR_REST_MISSING
	return float(entry.rotor_rest)


## Apply an authored rotor rest angle, or refuse to configure the rotor at all.
## This is the builder guard the focused regression test drives directly; the
## default path reports loudly through rotor_rest().
static func configure_rotor(rotor: Node3D, entry: Dictionary, report := true) -> bool:
	if rotor == null:
		return false
	var rest_z := float(entry.get("rotor_rest", ROTOR_REST_MISSING))
	if rest_z == ROTOR_REST_MISSING:
		if report:
			push_error("LandmarkArt: refusing to expose a wheel with no authored rest angle")
		return false
	rotor.rotation.z = rest_z
	rotor.set_meta("rest_z", rest_z)
	return true


## The builder's exposure point: a rotor with no declaration returns null and
## therefore cannot be animated by the runtime at all.
static func expose_rotor(rotor: Node3D, entry: Dictionary, report := true) -> Node3D:
	return rotor if configure_rotor(rotor, entry, report) else null


## A required authored part is a contract, not an optional flourish. A model
## that ships without its named wind part reports loudly instead of silently
## losing animation.
static func find_required_part(parent: Node3D, part_name: String, report := true) -> Node3D:
	if parent == null:
		if report:
			push_error("LandmarkArt: %s has no authored model" % part_name)
		return null
	var part := parent.find_child(part_name, true, false) as Node3D
	if part == null and report:
		push_error("LandmarkArt: authored model is missing required part %s" % part_name)
	return part


static func target(kind: String) -> Target:
	var entry: Dictionary = KINDS.get(kind, KINDS.book)
	var size: Array = entry.target_size
	var at: Array = entry.target_at
	var out := Target.new()
	out.size = Vector3(float(size[0]), float(size[1]), float(size[2]))
	out.at = Vector3(float(at[0]), float(at[1]), float(at[2]))
	return out


## Builds the visible landmark under `landmark` and returns the parts the
## runtime animates. `cold` is the unlit lighthouse lens material, supplied by
## the runtime so its warm/cold switch keeps the same materials it always had.
static func build(landmark: Node3D, kind: String, accent: Color, cold: Material) -> Parts:
	var out := Parts.new()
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


static func _book(landmark: Node3D, accent: Color, _cold: Material, _out: Parts) -> void:
	# 444: the old grove-storybook.glb model is retired. The landmark now stands
	# on the GroveStorybookShrine at (-5, 1); this keeps what the interaction
	# needs: a low dais collider that matches the visible dais, the warm reading
	# light on the pages and the floating motes. No tall book box (which would be
	# an invisible wall with the model gone) and no leaves to flutter.
	var glow := Scenery.material(accent, 0.55)
	_solid(landmark, _cylinder(1.92, 0.35), Vector3(0, 0.18, 0), "StorybookDais")
	# A warm reading light in front of the pages so the shrine reads at night.
	var reading := OmniLight3D.new()
	reading.light_color = Color("#ffd9a6")
	reading.light_energy = 1.15
	reading.omni_range = 7.5
	reading.position = Vector3(0, 2.3, 2.4)
	landmark.add_child(reading)
	for i in 5:
		var mote := Scenery.orb(landmark, 0.09, Vector3(-1.6 + i * 0.8, 2.1 + sin(i) * 0.35, 0.72), glow)
		mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _wheel(landmark: Node3D, _accent: Color, _cold: Material, out: Parts) -> void:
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
		out.rotor = rotor
		if rotor != null:
			# Set the authored rest angle explicitly. Reading rotation.z here
			# would inherit whatever pose the importer happened to choose.
			out.rotor = expose_rotor(rotor, KINDS.get("wheel", {}))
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
	_solid(landmark, _box(Vector3(4.7, 0.34, 1.5)), Vector3(0, 0.17, 0.16), "WheelPlinth")
	for side in [-1.0, 1.0]:
		# Main posts stand behind the wheel (Godot z -1.48); the rear gantry
		# posts stand on the near bank (z 0.64). Collide with the timber, not
		# with the empty plinth strip between them.
		_solid(landmark, _box(Vector3(0.42, 2.96, 0.42)), Vector3(side * 1.70, 1.48, -1.48),
			"WheelPier%s" % ("L" if side < 0.0 else "R"))
		_solid(landmark, _box(Vector3(0.30, 2.58, 0.30)), Vector3(side * 1.34, 1.30, 0.64),
			"WheelGantry%s" % ("L" if side < 0.0 else "R"))
	_solid(landmark, _box(Vector3(2.36, 2.74, 0.56)), Vector3(0, 1.44, 0.05), "WheelDisc")
	# The flume carries water downstream only after the repair. These stay
	# procedural because the runtime toggles the whole group with the quest.
	var flow := Node3D.new()
	landmark.add_child(flow)
	Scenery.box(flow, Vector3(4.16, 0.05, 0.45), Vector3(0, 2.69, 0.05), water)
	var stream := Scenery.box(flow, Vector3(0.43, 2.28, 0.12), Vector3(0, 1.53, 0.40), water)
	stream.rotation.x = 0.08
	Scenery.box(flow, Vector3(0.61, 0.05, 1.25), Vector3(0, 0.47, 0.26), water)
	flow.hide()
	out.water = flow
	# One warm mill lantern so the authored silhouette reads at night. Piece 184
	# raised it from 2.2 / 8.0 m to 3.2 / 11.0 m: from the child's stands the
	# wheel was a warm shape on a field of the same value as the sky behind it,
	# with no lit surface anywhere in the middle of the frame. The lamp now puts
	# a clear warm pool on the wheel, the mill stones and the water below it,
	# against the cool green and the teal pool. It is the same light, not a new
	# one, so the frame pays one stronger lamp rather than a second one.
	var lamp := OmniLight3D.new()
	lamp.light_color = Color("#ffc98a")
	lamp.light_energy = 3.2
	lamp.omni_range = 11.0
	lamp.position = Vector3(2.12, 1.92, 0.30)
	landmark.add_child(lamp)
	# Warm spill from the lantern across the wheel face. Without it the authored
	# buckets read as a black cut-out against the night sky.
	var spill := OmniLight3D.new()
	spill.light_color = Color("#ffcf92")
	spill.light_energy = 1.35
	spill.omni_range = 9.0
	spill.position = Vector3(0, 2.25, 1.35)
	landmark.add_child(spill)


static func _spire(landmark: Node3D, _accent: Color, _cold: Material, _out: Parts) -> void:
	var stone := Scenery.material(Color("#b9aa92"))
	var dark := Scenery.material(Color("#4a3b35"))
	var slate := Scenery.material(Color("#676784"))
	# The old landmark was a gazebo of nine columns, a cone roof and three
	# unconnected chimes. The authored model is a carved pattern tower with a
	# glass beacon; the fallback keeps the old silhouette if the import fails.
	var model := _model(PEAKS_SPIRE_MODEL)
	if model:
		model.name = "PeaksSpire"
		landmark.add_child(model)
		var vane := model.find_child("SpireVane", true, false) as Node3D
		if vane:
			vane.rotation.y = 0.0
			vane.set_meta("rest_y", 0.0)
			_out.wind.append(vane)
	else:
		Scenery.column(landmark, 1.53, 0.39, Vector3(0, 0.19, 0), slate, 9)
		Scenery.column(landmark, 1.13, 0.19, Vector3(0, 0.46, 0), stone, 9)
		for x in [-0.93, 0.93]:
			Scenery.column(landmark, 0.14, 3.07, Vector3(x, 1.97, 0), slate, 8)
			Scenery.orb(landmark, 0.16, Vector3(x, 3.52, 0), Scenery.material(Color("#ffd36e"), 0.55))
		var roof := CylinderMesh.new()
		roof.top_radius = 0.26
		roof.bottom_radius = 1.48
		roof.height = 0.74
		roof.radial_segments = 7
		Scenery.place(landmark, roof, Vector3(0, 3.86, 0), slate)
	# Collision follows the plinth, shaft and lantern head. The old plinth
	# footprint is preserved so the Peaks path and station approaches stay open.
	_solid(landmark, _cylinder(1.55, 0.62), Vector3(0, 0.31, 0), "SpirePlinth")
	_solid(landmark, _cylinder(0.98, 3.50), Vector3(0, 2.45, 0), "SpireShaft")
	_solid(landmark, _cylinder(0.72, 1.95), Vector3(0, 5.18, 0), "SpireHead")
	# A warm beacon under the copper cap. The authored glass is emissive; this
	# light makes the head read as a lantern at night instead of a bright disc.
	var lamp := OmniLight3D.new()
	lamp.light_color = Color("#ffd08a")
	lamp.light_energy = 1.55
	lamp.omni_range = 9.0
	lamp.position = Vector3(0, 5.45, 0)
	landmark.add_child(lamp)
	# The tower face needs its own source: the lantern glass sits inside the
	# head and leaves the shaft a black cut-out against the night sky.
	var spill := OmniLight3D.new()
	spill.light_color = Color("#ffc987")
	spill.light_energy = 1.15
	spill.omni_range = 8.5
	spill.position = Vector3(0, 4.25, 1.45)
	landmark.add_child(spill)


static func _stage(landmark: Node3D, accent: Color, _cold: Material, out: Parts) -> void:
	var stone := Scenery.material(Color("#b9aa92"))
	var dark := Scenery.material(Color("#4a3b35"))
	var glow := Scenery.material(accent, 0.55)
	# The deck, proscenium, velvet curtains, painted triptych and footlights
	# are one hand-authored GLB. The plinth footprint and ray target stay
	# procedural so the Words path and station approaches do not depend on
	# the importer.
	_solid(landmark, _box(Vector3(4.8, 0.5, 3.2)), Vector3(0, 0.25, 0), "StagePlinth")
	var model := _model(STORYSONG_STAGE_MODEL)
	if model:
		model.name = "StorysongStage"
		landmark.add_child(model)
		var pennant := find_required_part(model, "StagePennant")
		if pennant:
			pennant.rotation.y = 0.0
			pennant.set_meta("rest_y", 0.0)
			out.wind.append(pennant)
	else:
		# Missing art is loud, but leaves a readable stage silhouette so a
		# content run never loses the landmark target entirely.
		push_error("LandmarkArt: missing Storysong stage model; using procedural fallback")
		Scenery.box(landmark, Vector3(4.8, 0.35, 3.2), Vector3(0, 0.36, 0), stone)
		for side in [-1.0, 1.0]:
			Scenery.column(landmark, 0.16, 3.6, Vector3(side * 2.25, 2.0, -0.9), dark, 8)
		Scenery.box(landmark, Vector3(4.8, 0.28, 0.3), Vector3(0, 3.75, -0.9), dark)
		for side in [-1.0, 1.0]:
			var curtain := Scenery.box(landmark, Vector3(1.1, 2.7, 0.16), Vector3(side * 1.75, 2.25, -0.72), glow)
			curtain.rotation.z = 0.08 * side
	# Named collision follows the visible structure. The posts are narrow
	# enough to leave the central approach and the ray target clear.
	for side in [-1.0, 1.0]:
		_solid(landmark, _box(Vector3(0.34, 3.5, 0.34)), Vector3(side * 2.15, 1.95, -0.95),
			"StagePost%s" % ("L" if side < 0.0 else "R"))
	_solid(landmark, _box(Vector3(4.2, 2.9, 0.28)), Vector3(0, 2.0, -1.35), "StageBackdrop")
	# A warm stage wash keeps the velvet and painted triptych readable at dusk
	# without brightening the whole island.
	var wash := OmniLight3D.new()
	wash.light_color = Color("#ffd7a1")
	wash.light_energy = 0.95
	wash.omni_range = 7.8
	wash.position = Vector3(0, 2.55, 1.45)
	landmark.add_child(wash)


static func _lighthouse(landmark: Node3D, _accent: Color, cold: Material, out: Parts) -> void:
	var stone := Scenery.material(Color("#b9aa92"))
	var dark := Scenery.material(Color("#4a3b35"))
	var brass := Scenery.material(Color("#a88a4e"), 0.55)
	# The plinth and collision stay procedural so the path footprint and ray
	# target do not depend on the importer. The whitewashed tower, coral tide
	# bands, door, windows and railed gallery are one material-merged GLB.
	_solid(landmark, _cylinder(1.62, 0.52), Vector3(0, 0.26, 0), "LighthouseBase")
	var model := _model(COVE_LIGHTHOUSE_MODEL)
	if model:
		model.name = "CoveLighthouse"
		landmark.add_child(model)
	else:
		var tower := CylinderMesh.new()
		tower.top_radius = 0.85
		tower.bottom_radius = 1.35
		tower.height = 4.4
		tower.radial_segments = 12
		Scenery.place(landmark, tower, Vector3(0, 2.3, 0), stone)
		Scenery.box(landmark, Vector3(0.72, 1.15, 0.18), Vector3(0, 0.95, 1.12), dark)
	# Collision follows the visible lower tower (1.34 m authored radius), not
	# the empty air in front of the door. The ray target sits forward at z=1.80.
	_solid(landmark, _cylinder(1.30, 4.1), Vector3(0, 2.45, 0), "LighthouseShaft")
	_solid(landmark, _cylinder(0.9, 0.46), Vector3(0, 4.62, 0), "LighthouseGallery")
	# 458: the gallery disc was flush with the whitewashed gallery floor of the GLB
	# (measured 0.00 mm, 3.5 m2 overlapped), so the two top faces z-fought around
	# the tower; 6 mm up puts the disc above the floor with no visible gap.
	# 501: the 120 mm thick disc still cut the tower cone and the GLB gallery
	# deck (15.02 m + 6.26 m roof crossings). It is now a 20 mm cap hidden
	# inside the deck (top 4.602, 22 mm above the whitewash top 4.580) and the
	# 458 guard still reads it as the gallery disc.
	Scenery.column(landmark, 1.08, 0.02, Vector3(0, 4.592, 0), stone, 12)
	_beacon(landmark, dark, brass, cold, out)


static func _beacon(landmark: Node3D, dark: Material, brass: Material, cold: Material, out: Parts) -> void:
	# 501: the lens (radius 0.54) at 5.08 reached down to 4.54, through the GLB
	# gallery lip and neck (4.86 m roof crossings). The beacon now rests on the
	# neck top 4.85: lens 5.39 (bottom 4.85, top 5.93), cage posts 4.75..5.93,
	# roof bottom 5.93. Lens and roof touch it tangentially, no face is cut.
	var lens := Scenery.orb(landmark, 0.54, Vector3(0, 5.395, 0), cold)
	out.lens = lens
	for i in 6:
		var angle := float(i) * TAU / 6.0
		Scenery.column(landmark, 0.063, 1.12, Vector3(sin(angle) * 0.72, 5.36, cos(angle) * 0.72), brass, 6)
	var roof := CylinderMesh.new()
	roof.top_radius = 0.14
	roof.bottom_radius = 0.99
	roof.height = 0.62
	roof.radial_segments = 9
	Scenery.place(landmark, roof, Vector3(0, 6.25, 0), dark)
	var beam_mat := Scenery.material(Color("#ffe5ad"), 0.29)
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.albedo_color.a = 0.25
	var beam := CylinderMesh.new()
	beam.top_radius = 1.44
	beam.bottom_radius = 0.18
	beam.height = 9.2
	beam.radial_segments = 12
	var beam_node := Scenery.place(landmark, beam, Vector3(0, 5.395, 0), beam_mat)
	beam_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	out.beam = beam_node
	var light := OmniLight3D.new()
	light.light_color = Color("#ffdd91")
	light.light_energy = 0.95
	light.omni_range = 8.0
	light.position = Vector3(0, 5.395, 0)
	landmark.add_child(light)
	out.light = light


static func _moon(landmark: Node3D, accent: Color, _cold: Material, _out: Parts) -> void:
	var glow := Scenery.material(accent, 0.55)
	# The stone observatory and low-poly moon face are authored; the seven
	# wanderers, warm light and base collision stay code-owned so wonder and hour
	# behaviour keep working. The authored model has seven material surfaces,
	# not one node per block.
	var model := _model(MOON_OBSERVATORY_MODEL)
	if model != null:
		landmark.add_child(model)
	else:
		push_error("LandmarkArt: lantern-moon-observatory.glb is missing")
		Scenery.ring(landmark, 2.0, 0.10, Vector3(0, 2.2, 0), Scenery.material(Color("#b9aa92")))
		Scenery.orb(landmark, 1.26, Vector3(0, 2.30, 0), glow)
	# Collision is code-owned on both paths so the authored base stays solid and
	# the missing-model fallback keeps the old footprint.
	_solid(landmark, _cylinder(1.9, 0.5), Vector3(0, 0.25, 0), "MoonBase")
	var orbits := Node3D.new()
	orbits.name = "MoonOrbits"
	landmark.add_child(orbits)
	var face_orbs: Array = []
	for i in 7:
		var angle := TAU * i / 7.0
		var ring_orb := Scenery.orb(orbits, 0.12, Vector3(cos(angle) * 2.52, 2.30 + sin(angle) * 2.52, 0), glow)
		face_orbs.append({"at": orbits.transform * ring_orb.position, "radius": 0.12})
	# 737: the visible moon face for the inside-box aim gate: the moon orb sphere
	# and the seven ring orbs, in landmark-local space. Stored as metadata so
	# the test still reads the real geometry after StaticBatch hides the source
	# meshes (play has merging on). Only the moon landmark sets these.
	landmark.set_meta("wonder_face_centre", Vector3(0, 2.30, 0))
	landmark.set_meta("wonder_face_radius", 1.26)
	landmark.set_meta("wonder_face_orbs", face_orbs)
	var light := OmniLight3D.new()
	light.light_color = Color("#ffdda0")
	light.light_energy = 0.85
	light.omni_range = 7.5
	light.position = Vector3(0, 2.3, 0.4)
	landmark.add_child(light)


	## Draw the authored landmark that is not in the Meadow at boot once under the
	## loading veil. The portal arch is already in the Meadow; the moon observatory
	## is not, so a first visit to Lantern Hollow would otherwise compile its seven
	## material surfaces on the arrival frame.
static func warm_preview(host: Node3D) -> Node3D:
	var holder := Node3D.new()
	holder.name = "LandmarkWarmupPreview"
	holder.position = Vector3(0, -84, 0)
	host.add_child(holder)
	var model := _model(MOON_OBSERVATORY_MODEL)
	if model != null:
		holder.add_child(model)
	return holder


static func _model(path: String) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var packed := load(path) as PackedScene
	return packed.instantiate() as Node3D if packed else null


static func _solid(parent: Node3D, shape: Shape3D, at: Vector3, body_name := "") -> StaticBody3D:
	var body := StaticBody3D.new()
	if not body_name.is_empty():
		body.name = body_name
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
