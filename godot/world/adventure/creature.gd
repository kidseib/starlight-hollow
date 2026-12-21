class_name StorybookCreature
extends Node3D

## Rounded, expressive storybook character.
##
## The silhouette comes from one of two places: a Blender sculpt (Mossy Puff and
## the Grove Guardian, see SCULPTS) or, for the small fliers, rounded primitives.
## Either way this class builds the eyes, brows and mouth and drives them from
## moods, so a creature can act instead of standing still.

signal greeted
signal reacted(kind: String)

enum Mood { CALM, CURIOUS, SCARED, HAPPY, SAD, SLEEPY }

## Species whose silhouette comes from a Blender sculpt. The rig still builds
## the eyes, brows and mouth itself; the sculpt carries the body, and every part
## it names is tinted from the island palette at runtime.
const SCULPTS := {
	"mossy": preload("res://assets/models/mossy_alpha10.glb"),
	"guardian": preload("res://assets/models/guardian_alpha10.glb"),
}

const KINDS := {
	"mossy": {
		"body": "#b3d78a",
		"belly": "#f7f8e2",
		"accent": "#7fae57",
		"height": 1.06,
		"tuft": true,
		"wings": false,
		"eyes": 0.135,
		"iris": "#5fd6c6",
		"staff": false,
		"brow": Vector2(0.185, 0.190),
	},
	"guardian": {
		"body": "#5d8a52",
		"belly": "#e8e2c0",
		"accent": "#3b5f39",
		"height": 1.78,
		"tuft": false,
		"wings": false,
		"eyes": 0.105,
		"staff": true,
		# A smaller, shallower skull needs narrower brows lower on the forehead,
		# or they read as two green bars floating above the head.
		"brow": Vector2(0.205, 0.205),
		"brow_width": 0.105,
	},
	"letterling": {
		"body": "#bfe3ff",
		"belly": "#ffffff",
		"accent": "#7aa7d8",
		"height": 0.62,
		"tuft": true,
		"wings": true,
		"eyes": 0.105,
		"staff": false,
	},
	"starling": {
		"body": "#9fd0ea",
		"belly": "#eaf7ff",
		"accent": "#5b8bb0",
		"height": 0.56,
		"tuft": false,
		"wings": true,
		"eyes": 0.095,
		"staff": false,
	},
}

var kind := "mossy"
var mood: int = Mood.CALM
var mood_time := 0.0
var rest_mood: int = Mood.CALM

var body: MeshInstance3D
var head: Node3D
var face: Node3D
var eyes: Array[Node3D] = []
var pupils: Array[MeshInstance3D] = []
var brows: Array[MeshInstance3D] = []
var mouth: Array[MeshInstance3D] = []
var arms: Array[MeshInstance3D] = []
var feet: Array[MeshInstance3D] = []
var wings: Array[MeshInstance3D] = []
var tuft: MeshInstance3D
var glow: OmniLight3D

var look_target: Node3D
var base_y := 0.0
var base_x := 0.0
var time := 0.0
var blink_at := 2.6
var blink_for := 0.0
var hop := 0.0
var hop_speed := 1.0
var squash := 0.0
var tremble := 0.0
var spin := 0.0
var wave := 0.0
var scale_factor := 1.0
## Where this species' brows sit on the face, in the rig's 1.06 m frame.
var brow_home := Vector2(0.185, 0.190)
var brow_width := 0.14
## True only when a sculpt actually provided the body. Species that have a
## sculpt can still fall back to primitives, and the parts gates must follow
## what happened rather than what was configured.
var sculpted := false


func setup(kind_name: String, tint := Color.TRANSPARENT) -> void:
	kind = kind_name
	var spec: Dictionary = KINDS.get(kind, KINDS["mossy"])
	var body_color := Color(spec.body) if tint == Color.TRANSPARENT else tint
	var belly := Scenery.material(Color(spec.belly), 0.0)
	var skin := Scenery.material(body_color, 0.05)
	var accent := Scenery.material(Color(spec.accent), 0.0)
	var dark := Scenery.material(Color("#3b2b45"))
	var white := Scenery.material(Color("#fffdf4"))
	var height: float = spec.height
	scale_factor = height / 1.06
	brow_home = spec.get("brow", Vector2(0.185, 0.190))
	brow_width = spec.get("brow_width", 0.14)

	if SCULPTS.has(kind):
		_build_sculpt(kind, skin, belly, accent)
	else:
		_build_primitive_body(skin, belly, accent)
		_build_primitive_head(skin)
	face = Node3D.new()
	face.position = Vector3(0, 0.90 * scale_factor, 0.02 * scale_factor)
	add_child(face)

	var eye_size: float = spec.eyes * scale_factor
	for side in [-1.0, 1.0]:
		var holder := Node3D.new()
		holder.position = Vector3(0.115 * side * scale_factor, 0.03 * scale_factor, 0.205 * scale_factor)
		face.add_child(holder)
		var sclera := Scenery.orb(holder, eye_size, Vector3.ZERO, white)
		sclera.scale = Vector3(0.94, 1.12, 0.55)
		if spec.has("iris"):
			# 453: the painted Mossy Puff eyes show an aqua iris ring around the
			# dark pupil; the guardian and fliers keep the plain two-tone eye.
			var iris := Scenery.orb(holder, eye_size * 0.68, Vector3(0, 0, eye_size * 0.32), Scenery.material(Color(spec.iris), 0.0))
			iris.scale = Vector3(0.96, 1.06, 0.5)
			iris.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pupil := Scenery.orb(holder, eye_size * 0.52, Vector3(0, 0, eye_size * 0.42), dark)
		pupil.scale = Vector3(0.9, 1.0, 0.5)
		var shine := Scenery.orb(holder, eye_size * 0.17, Vector3(eye_size * 0.22, eye_size * 0.32, eye_size * 0.72), white)
		shine.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var brow := Scenery.box(face, Vector3(brow_width, 0.026, 0.03) * scale_factor, Vector3(0.115 * side * scale_factor, brow_home.x * scale_factor, brow_home.y * scale_factor), accent)
		brow.rotation.z = 0.12 * side
		eyes.append(holder)
		pupils.append(pupil)
		brows.append(brow)

	for side in [-1.0, 1.0]:
		var cheek := Scenery.orb(face, 0.036 * scale_factor, Vector3(0.185 * side * scale_factor, -0.06 * scale_factor, 0.175 * scale_factor), Scenery.material(Color("#ffb7c4"), 0.0))
		cheek.scale = Vector3(1.3, 0.8, 0.3)

	var mouth_skin := Scenery.material(Color("#5c3b46"))
	# Five short segments along one arc, not three boxes at fixed offsets: the
	# separate boxes read as a zigzag and made a happy creature look worried.
	for i in 5:
		var t := (float(i) / 4.0) * 2.0 - 1.0
		var segment := Scenery.box(face, Vector3(0.044, 0.020, 0.018) * scale_factor, Vector3(t * 0.082 * scale_factor, -0.104 * scale_factor, 0.232 * scale_factor), mouth_skin)
		mouth.append(segment)

	if spec.tuft and not sculpted:
		var tuft_mesh := Scenery.orb(head, 0.075 * scale_factor, Vector3(0, 0.235 * scale_factor, -0.01 * scale_factor), accent)
		for i in 3:
			var stem := Scenery.orb(head, 0.052 * scale_factor, Vector3((i - 1) * 0.085 * scale_factor, 0.28 * scale_factor, -0.02 * scale_factor), accent)
			stem.scale = Vector3(0.5, 1.5, 0.5)
			stem.rotation.z = (i - 1) * 0.45
		tuft = tuft_mesh
	if not sculpted:
		for side in [-1.0, 1.0]:
			var arm := Scenery.orb(self, 0.085 * scale_factor, Vector3(0.30 * side * scale_factor, 0.44 * scale_factor, 0.05 * scale_factor), skin)
			arm.scale = Vector3(0.72, 1.35, 0.72)
			arm.rotation.z = 0.42 * side
			arms.append(arm)
			var foot := Scenery.orb(self, 0.115 * scale_factor, Vector3(0.14 * side * scale_factor, 0.055 * scale_factor, 0.10 * scale_factor), accent)
			foot.scale = Vector3(1.0, 0.5, 1.35)
			feet.append(foot)
	if spec.wings and not sculpted:
		var wing_mesh := Scenery.material(Color("#e9f7ff"), 0.4)
		wing_mesh.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wing_mesh.albedo_color.a = 0.82
		wing_mesh.cull_mode = BaseMaterial3D.CULL_DISABLED
		for side in [-1.0, 1.0]:
			var wing := Scenery.orb(self, 0.17 * scale_factor, Vector3(0.30 * side * scale_factor, 0.62 * scale_factor, -0.06 * scale_factor), wing_mesh)
			wing.scale = Vector3(1.0, 0.52, 0.16)
			wing.rotation.z = 0.5 * side
			wings.append(wing)

	glow = OmniLight3D.new()
	glow.light_color = Color("#fff0c2")
	glow.light_energy = 0.0
	# Kept low and short-range: sitting at head height it blew the crown and the
	# eyes out to white under bright sun.
	glow.omni_range = 1.9
	add_child(glow)
	glow.position = Vector3(0, 0.52, 0.24)
	base_y = position.y
	base_x = position.x
	set_mood(Mood.CALM)


## Instantiates the Blender sculpt and adopts its named parts. The rig's arrays
## are filled from the sculpt, so the existing mood animation drives it with no
## special cases: arms still wave, the tuft still sways, feet still sit down.
func _build_sculpt(kind_name: String, skin: Material, belly: Material, accent: Material) -> void:
	var scene: PackedScene = SCULPTS[kind_name]
	var sculpt := scene.instantiate() as Node3D
	add_child(sculpt)
	sculpt.scale = Vector3.ONE * scale_factor
	body = sculpt.find_child("Body", true, false) as MeshInstance3D
	if body == null:
		# A failed or re-imported GLB must not leave an invisible creature
		# standing where a character should be, so fall back to the primitives.
		push_warning("StorybookCreature: %s sculpt had no Body; using primitives" % kind_name)
		remove_child(sculpt)
		sculpt.queue_free()
		sculpted = false
		_build_primitive_body(skin, belly, accent)
		_build_primitive_head(skin)
		return
	sculpted = true
	# A sculpt that carries its own painted atlas keeps that texture on the
	# body; the flat palette override is only for bare clay sculpts (guardian).
	var baked := _body_has_atlas(body)
	# A sculpt unions its head into the body, so there is no head node to turn;
	# _pose_face leans the whole body toward the look target instead.
	if body and not baked:
		# Without this the sculpt keeps its flat white authoring clay, which is
		# why the first in-game shots had a white guardian with green feet.
		body.material_override = skin
	var belly_node := sculpt.find_child("Belly", true, false) as MeshInstance3D
	if belly_node and not baked:
		belly_node.material_override = belly
	for key in ["ArmL", "ArmR", "FootL", "FootR"]:
		var part := sculpt.find_child(key, true, false) as MeshInstance3D
		if part == null:
			continue
		if not baked:
			part.material_override = skin if key.begins_with("Arm") else accent
		if key.begins_with("Arm"):
			arms.append(part)
		else:
			feet.append(part)
	var tuft_node := sculpt.find_child("Tuft", true, false) as MeshInstance3D
	if tuft_node:
		if not baked:
			tuft_node.material_override = accent
		tuft = tuft_node
	for key in ["Bark", "Tail", "Staff"]:
		var detail := sculpt.find_child(key, true, false) as MeshInstance3D
		if detail and not baked:
			detail.material_override = accent


## True when the sculpt's body mesh already carries an albedo atlas (453 Mossy
## Puff and later painted sculpts); such a body must not be flat-tinted.
func _body_has_atlas(mesh_node: MeshInstance3D) -> bool:
	if mesh_node == null or mesh_node.mesh == null:
		return false
	for s in mesh_node.mesh.get_surface_count():
		var material := mesh_node.mesh.surface_get_material(s)
		if material is BaseMaterial3D and (material as BaseMaterial3D).albedo_texture != null:
			return true
	return false


func _build_primitive_body(skin: Material, belly: Material, accent: Material) -> void:
	body = Scenery.orb(self, 0.34 * scale_factor, Vector3(0, 0.42 * scale_factor, 0), skin)
	body.scale = Vector3(1.06, 0.9, 0.98)
	Scenery.orb(self, 0.24 * scale_factor, Vector3(0, 0.34 * scale_factor, 0.20 * scale_factor), belly).scale = Vector3(1.0, 0.95, 0.55)
	for i in 5:
		var angle := i * 1.7
		var spot := Scenery.orb(self, 0.058 * scale_factor, Vector3(cos(angle) * 0.24, 0.30 + sin(angle * 1.3) * 0.22, sin(angle) * 0.26) * scale_factor, accent)
		spot.scale = Vector3(1.0, 0.55, 1.0)


func _build_primitive_head(skin: Material) -> void:
	head = Scenery.orb(self, 0.255 * scale_factor, Vector3(0, 0.90 * scale_factor, 0.02 * scale_factor), skin)
	(head as MeshInstance3D).scale = Vector3(1.04, 0.94, 0.98)


func place(at: Vector3) -> void:
	position = at
	base_x = at.x
	base_y = at.y


## 512: a scripted walk to a new resting spot. `_process` holds position.x at
## base_x and position.y at base_y, so a plain tween on `position` only moved
## z: 11.81 walked Mossy Puff to (-7.8, y, 9.4) instead of his home (4.6, y,
## 9.4). This moves the anchor with the tween, so the whole walk lands on the
## world-space spot `at`.
func walk_to(at: Vector3, seconds: float) -> Tween:
	var local := at
	if get_parent() is Node3D:
		local = (get_parent() as Node3D).to_local(at)
	var from := position
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void:
		place(from.lerp(local, t))
	, 0.0, 1.0, seconds)
	return tween


func set_mood(next: int, hold := 0.0) -> void:
	mood = next
	rest_mood = next
	mood_time = hold


func react(kind_name: String, seconds := 1.4) -> void:
	match kind_name:
		"scared":
			set_mood(Mood.SCARED, seconds)
			tremble = seconds
		"happy":
			set_mood(Mood.HAPPY, seconds)
		"hop":
			hop = maxf(hop, 0.7)
			set_mood(Mood.HAPPY, seconds)
		"celebrate":
			hop = 1.6
			spin = 0.0
			wave = seconds
			set_mood(Mood.HAPPY, seconds)
		"wave":
			wave = seconds
			set_mood(Mood.HAPPY, seconds)
		"curious":
			set_mood(Mood.CURIOUS, seconds)
		"sad":
			set_mood(Mood.SAD, seconds)
		"nod":
			hop = maxf(hop, 0.35)
			set_mood(Mood.HAPPY, seconds)
		"sleep":
			set_mood(Mood.SLEEPY, seconds)
		_:
			set_mood(Mood.HAPPY, seconds)
	reacted.emit(kind_name)


func look_at_node(node: Node3D) -> void:
	look_target = node


func greet() -> void:
	react("wave", 1.8)
	greeted.emit()


func _process(delta: float) -> void:
	time += delta
	if mood_time > 0.0:
		mood_time -= delta
		if mood_time <= 0.0:
			mood = rest_mood if rest_mood != Mood.SCARED else Mood.HAPPY
	tremble = maxf(0.0, tremble - delta)
	wave = maxf(0.0, wave - delta)
	hop = maxf(0.0, hop - delta * 1.7)
	blink_at -= delta
	if blink_at <= 0.0:
		blink_for = 0.12
		blink_at = 2.4 + fmod(time * 3.1, 2.2)
	if blink_for > 0.0:
		blink_for -= delta

	var breathe := 1.0 + sin(time * 1.8) * 0.018
	var hop_lift := sin(PI * clampf(hop / 1.6, 0.0, 1.0)) * 0.34 * scale_factor if hop > 0.0 else 0.0
	var shake := sin(time * 34.0) * 0.016 * tremble if tremble > 0.0 else 0.0
	position.y = base_y + hop_lift
	position.x = lerpf(position.x, base_x, minf(1.0, delta * 6.0)) + shake
	rotation.y += delta * spin
	if hop > 0.0:
		spin = maxf(spin, 2.2) if wave > 0.0 else spin
	# Geometry is already authored at scale_factor (every primitive radius and
	# offset, and the sculpt node itself), so the node must not scale again:
	# that double-scaled the guardian to 3.07 m in a 1.78 m slot.
	scale = Vector3(
		1.0 + (1.0 - breathe) * 0.5,
		breathe * (1.0 - hop_lift * 0.12),
		1.0 + (1.0 - breathe) * 0.5
	)
	if hop > 0.0 and wave > 0.0:
		rotation.y += delta * 3.4

	_pose_face(delta)


func _pose_face(delta: float) -> void:
	var look := Vector3.ZERO
	if is_instance_valid(look_target):
		var toward := look_target.global_position - global_position
		var basis := global_transform.basis
		if absf(basis.determinant()) < 0.000001:
			return
		var local := basis.inverse() * toward
		look = Vector3(clampf(local.normalized().x, -1.0, 1.0), clampf(local.normalized().y, -1.0, 1.0), 0)
	face.rotation.y = lerpf(face.rotation.y, look.x * 0.32, minf(1.0, delta * 6.0))
	face.rotation.x = lerpf(face.rotation.x, -look.y * 0.16, minf(1.0, delta * 6.0))
	if head:
		head.rotation.y = face.rotation.y * 0.6
	if sculpted and body:
		# The sculpt has no separate head to turn, so the whole body leans
		# toward what the creature is looking at instead. Small, slow, and it
		# reads as attention from across the clearing.
		body.rotation.y = lerpf(body.rotation.y, look.x * 0.14, minf(1.0, delta * 3.0))

	var pupil_offset := Vector3(look.x * 0.035, look.y * 0.028, 0)
	var eye_scale := 1.0
	var pupil_scale := 1.0
	var brow_tilt := 0.0
	var mouth_curve := 0.0
	var mouth_open := 1.0
	match mood:
		Mood.SCARED:
			eye_scale = 1.16
			pupil_scale = 0.72
			brow_tilt = -0.34
			mouth_curve = -0.22
			mouth_open = 0.9
		Mood.HAPPY:
			eye_scale = 0.9
			brow_tilt = 0.18
			mouth_curve = 0.42
			mouth_open = 1.25
		Mood.CURIOUS:
			eye_scale = 1.06
			brow_tilt = 0.10
			mouth_curve = 0.10
		Mood.SAD:
			eye_scale = 0.94
			brow_tilt = -0.18
			mouth_curve = -0.3
		Mood.SLEEPY:
			eye_scale = 0.45
			mouth_curve = -0.05
			mouth_open = 0.7
	if blink_for > 0.0:
		eye_scale *= 0.12
	for i in eyes.size():
		var eye := eyes[i]
		var bob: float = sin(time * 1.6 + float(i)) * 0.004
		eye.scale = Vector3(1.0 * eye_scale, 1.12 * eye_scale, 0.55)
		eye.position.y = 0.03 * scale_factor + bob
		pupils[i].position = Vector3(pupil_offset.x, pupil_offset.y, 0.135 * 0.52 * scale_factor)
		pupils[i].scale = Vector3(0.9 * pupil_scale, 1.0 * pupil_scale, 0.5)
		brows[i].rotation.z = brow_tilt * (1.0 if i == 0 else -1.0)
		brows[i].position.y = (brow_home.x + brow_tilt * 0.03) * scale_factor
	for i in mouth.size():
		var segment := mouth[i]
		var t := (float(i) / float(mouth.size() - 1)) * 2.0 - 1.0
		# The mouth is an arc: ends lift for a smile, drop for a frown, and the
		# opening scales the segments vertically so a gasp reads at a glance.
		segment.position.y = (-0.104 + mouth_curve * 0.040 * t * t) * scale_factor
		segment.rotation.z = mouth_curve * 0.96 * t
		segment.scale = Vector3(1.0, mouth_open, 1.0)
	for arm in arms:
		arm.rotation.z = 0.42 * (1.0 if arm.position.x > 0.0 else -1.0) + sin(time * 2.2) * 0.06
	if wave > 0.0 and arms.size() > 1:
		arms[1].rotation.z = 0.42 + sin(time * 12.0) * 0.7
	if tuft:
		tuft.rotation.z = sin(time * 2.4) * 0.10
	glow.light_energy = 0.0 if mood == Mood.SCARED else (0.34 if mood == Mood.HAPPY else 0.12)
