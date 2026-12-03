class_name StorybookCreature
extends Node3D

## Rounded, expressive storybook character built from primitives.
## Moods drive the mouth, brows, pupils and body pose, so a creature can act
## instead of standing still. Used by Mossy Puff, the Grove Guardian and the
## Letterlings.

signal greeted
signal reacted(kind: String)

enum Mood { CALM, CURIOUS, SCARED, HAPPY, SAD, SLEEPY }

const KINDS := {
	"mossy": {
		"body": "#cfe6b0",
		"belly": "#f3f7da",
		"accent": "#7fae57",
		"height": 1.06,
		"tuft": true,
		"wings": false,
		"eyes": 0.135,
		"staff": false,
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
var head: MeshInstance3D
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

	body = Scenery.orb(self, 0.34 * scale_factor, Vector3(0, 0.42 * scale_factor, 0), skin)
	body.scale = Vector3(1.06, 0.9, 0.98)
	Scenery.orb(self, 0.24 * scale_factor, Vector3(0, 0.34 * scale_factor, 0.20 * scale_factor), belly).scale = Vector3(1.0, 0.95, 0.55)
	for i in 5:
		var angle := i * 1.7
		var spot := Scenery.orb(self, 0.058 * scale_factor, Vector3(cos(angle) * 0.24, 0.30 + sin(angle * 1.3) * 0.22, sin(angle) * 0.26) * scale_factor, accent)
		spot.scale = Vector3(1.0, 0.55, 1.0)

	head = Scenery.orb(self, 0.255 * scale_factor, Vector3(0, 0.90 * scale_factor, 0.02 * scale_factor), skin)
	head.scale = Vector3(1.04, 0.94, 0.98)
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
		var pupil := Scenery.orb(holder, eye_size * 0.52, Vector3(0, 0, eye_size * 0.42), dark)
		pupil.scale = Vector3(0.9, 1.0, 0.5)
		var shine := Scenery.orb(holder, eye_size * 0.17, Vector3(eye_size * 0.22, eye_size * 0.32, eye_size * 0.72), white)
		shine.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var brow := Scenery.box(face, Vector3(0.14, 0.026, 0.03) * scale_factor, Vector3(0.115 * side * scale_factor, 0.185 * scale_factor, 0.19 * scale_factor), accent)
		brow.rotation.z = 0.12 * side
		eyes.append(holder)
		pupils.append(pupil)
		brows.append(brow)

	for side in [-1.0, 1.0]:
		var cheek := Scenery.orb(face, 0.036 * scale_factor, Vector3(0.185 * side * scale_factor, -0.06 * scale_factor, 0.175 * scale_factor), Scenery.material(Color("#ffb7c4"), 0.0))
		cheek.scale = Vector3(1.3, 0.8, 0.3)

	var mouth_skin := Scenery.material(Color("#5c3b46"))
	for i in 3:
		var offset := (i - 1) * 0.055 * scale_factor
		var segment := Scenery.box(face, Vector3(0.058, 0.022, 0.02) * scale_factor, Vector3(offset, -0.105 * scale_factor, 0.235 * scale_factor), mouth_skin)
		mouth.append(segment)

	if spec.tuft:
		var tuft_mesh := Scenery.orb(head, 0.075 * scale_factor, Vector3(0, 0.235 * scale_factor, -0.01 * scale_factor), accent)
		for i in 3:
			var stem := Scenery.orb(head, 0.052 * scale_factor, Vector3((i - 1) * 0.085 * scale_factor, 0.28 * scale_factor, -0.02 * scale_factor), accent)
			stem.scale = Vector3(0.5, 1.5, 0.5)
			stem.rotation.z = (i - 1) * 0.45
		tuft = tuft_mesh
	for side in [-1.0, 1.0]:
		var arm := Scenery.orb(self, 0.085 * scale_factor, Vector3(0.30 * side * scale_factor, 0.44 * scale_factor, 0.05 * scale_factor), skin)
		arm.scale = Vector3(0.72, 1.35, 0.72)
		arm.rotation.z = 0.42 * side
		arms.append(arm)
		var foot := Scenery.orb(self, 0.115 * scale_factor, Vector3(0.14 * side * scale_factor, 0.055 * scale_factor, 0.10 * scale_factor), accent)
		foot.scale = Vector3(1.0, 0.5, 1.35)
		feet.append(foot)
	if spec.wings:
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
	glow.omni_range = 3.4
	add_child(glow)
	glow.position = Vector3(0, 0.7, 0.2)
	base_y = position.y
	base_x = position.x
	set_mood(Mood.CALM)


func place(at: Vector3) -> void:
	position = at
	base_x = at.x
	base_y = at.y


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
	scale = Vector3(
		scale_factor * (1.0 + (1.0 - breathe) * 0.5),
		scale_factor * breathe * (1.0 - hop_lift * 0.12),
		scale_factor * (1.0 + (1.0 - breathe) * 0.5)
	)
	if hop > 0.0 and wave > 0.0:
		rotation.y += delta * 3.4

	_pose_face(delta)


func _pose_face(delta: float) -> void:
	var look := Vector3.ZERO
	if is_instance_valid(look_target):
		var toward := look_target.global_position - global_position
		var local := global_transform.basis.inverse() * toward
		look = Vector3(clampf(local.normalized().x, -1.0, 1.0), clampf(local.normalized().y, -1.0, 1.0), 0)
	face.rotation.y = lerpf(face.rotation.y, look.x * 0.32, minf(1.0, delta * 6.0))
	face.rotation.x = lerpf(face.rotation.x, -look.y * 0.16, minf(1.0, delta * 6.0))
	head.rotation.y = face.rotation.y * 0.6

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
		brows[i].position.y = (0.185 + brow_tilt * 0.03) * scale_factor
	for i in mouth.size():
		var segment := mouth[i]
		var curve := mouth_curve
		var side := -1.0 if i == 0 else (1.0 if i == 2 else 0.0)
		segment.rotation.z = curve * side * 1.5
		segment.position.y = (-0.105 + absf(curve) * -0.012 * (1.0 if i == 1 else 0.0)) * scale_factor
		segment.scale = Vector3(1.0, mouth_open, 1.0)
	for arm in arms:
		arm.rotation.z = 0.42 * (1.0 if arm.position.x > 0.0 else -1.0) + sin(time * 2.2) * 0.06
	if wave > 0.0:
		arms[1].rotation.z = 0.42 + sin(time * 12.0) * 0.7
	if tuft:
		tuft.rotation.z = sin(time * 2.4) * 0.10
	glow.light_energy = 0.0 if mood == Mood.SCARED else (0.85 if mood == Mood.HAPPY else 0.35)
