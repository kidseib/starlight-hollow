class_name Honey
extends Node3D

signal spoke(line: Array)
signal petted

var target: Node3D
var time := 0.0
var mood := 0.0
var cooldown := 0.0
var heart_time := 0.0
var wing_left: MeshInstance3D
var wing_right: MeshInstance3D
var antenna_left: MeshInstance3D
var antenna_right: MeshInstance3D
var body: MeshInstance3D
var eye_left: MeshInstance3D
var eye_right: MeshInstance3D
var heart: MeshInstance3D
var pet_target: ZapTarget


func _ready() -> void:
	scale = Vector3(0.5, 0.5, 0.5)
	var gold := Scenery.material(Color("#ffc95e"), 0.12)
	var amber := Scenery.material(Color("#d98a3a"), 0.08)
	var dark := Scenery.material(Color("#3b2b45"))
	var white := Scenery.material(Color("#fff8e8"))
	var glass := Scenery.material(Color("#d8f6ff"))
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color.a = 0.55
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	body = Scenery.orb(self, 0.36, Vector3.ZERO, gold)
	body.scale = Vector3(1.0, 0.92, 1.22)
	for z in [-0.16, 0.02, 0.20]:
		var stripe := Scenery.ring(self, 0.30, 0.045, Vector3(0, 0, z), amber)
		stripe.rotation_degrees.x = 90.0
		stripe.scale = Vector3(1.0, 1.0, 0.55)
	var head := Scenery.orb(self, 0.29, Vector3(0, 0.18, 0.38), gold)
	head.scale = Vector3(1.0, 0.96, 1.0)
	for side in [-1.0, 1.0]:
		var eye := Scenery.orb(self, 0.105, Vector3(0.105 * side, 0.23, 0.61), white)
		eye.scale = Vector3(0.82, 1.0, 0.45)
		if side < 0:
			eye_left = eye
		else:
			eye_right = eye
		var pupil := Scenery.orb(self, 0.055, Vector3(0.105 * side, 0.23, 0.68), dark)
		pupil.scale = Vector3(0.8, 1.0, 0.35)
		var cheek := Scenery.orb(self, 0.055, Vector3(0.17 * side, 0.11, 0.61), Scenery.material(Color("#ff9e9e"), 0.05))
		cheek.scale = Vector3(1.0, 0.7, 0.35)
		var antenna := Scenery.column(self, 0.018, 0.34, Vector3(0.12 * side, 0.48, 0.36), dark, 6)
		antenna.rotation_degrees.z = 14.0 * side
		if side < 0:
			antenna_left = antenna
		else:
			antenna_right = antenna
		Scenery.orb(self, 0.045, Vector3(0.155 * side, 0.64, 0.36), gold)
	var smile := Scenery.box(self, Vector3(0.16, 0.035, 0.025), Vector3(0, 0.10, 0.665), dark)
	smile.rotation_degrees.z = 6.0
	for side in [-1.0, 1.0]:
		var wing := Scenery.orb(self, 0.25, Vector3(0.33 * side, 0.25, -0.04), glass)
		wing.scale = Vector3(1.0, 0.14, 0.55)
		wing.rotation_degrees.z = -24.0 * side
		if side < 0:
			wing_left = wing
		else:
			wing_right = wing
	var stinger := Scenery.column(self, 0.075, 0.20, Vector3(0, -0.02, -0.43), amber, 6)
	stinger.rotation_degrees.x = 90.0
	heart = Scenery.orb(self, 0.15, Vector3(0, 0.94, 0.24), Scenery.material(Color("#ff83aa"), 0.6))
	heart.scale = Vector3(1.0, 1.15, 0.45)
	heart.visible = false
	pet_target = ZapTarget.new(Vector3(1.12, 1.12, 0.86))
	add_child(pet_target)
	pet_target.position = Vector3(0, 0.26, 0.35)
	pet_target.zapped.connect(func() -> void:
		cheer(1.25)
		petted.emit()
	)
	var glow := OmniLight3D.new()
	glow.light_color = Color("#ffd27a")
	glow.light_energy = 0.7
	glow.omni_range = 2.8
	add_child(glow)


func follow(player: Node3D) -> void:
	target = player
	if is_instance_valid(target):
		global_position = target.global_position + target.global_basis * Vector3(-2.0, 0.85, -3.0)


func cheer(strength := 1.0) -> void:
	mood = maxf(mood, strength)
	heart_time = maxf(heart_time, 1.2)


func say(line: Array) -> void:
	if cooldown > 0.0 or line.is_empty():
		return
	cooldown = 8.0
	spoke.emit(line)


func _process(delta: float) -> void:
	time += delta
	cooldown = maxf(0.0, cooldown - delta)
	if not is_instance_valid(target):
		return
	var desired := target.global_position + target.global_basis * Vector3(-2.0, 0.85, -3.0)
	desired.y += sin(time * 2.6) * 0.12 + mood * 0.22
	global_position = global_position.lerp(desired, 1.0 - exp(-delta * 5.0))
	var look := target.global_position + Vector3.UP * 1.25
	var offset := look - global_position
	if offset.length_squared() > 0.02:
		rotation.y = atan2(offset.x, offset.z)
	if is_instance_valid(wing_left):
		wing_left.rotation.z = -0.42 + sin(time * 19.0) * 0.45
	if is_instance_valid(wing_right):
		wing_right.rotation.z = 0.42 - sin(time * 19.0) * 0.45
	if is_instance_valid(antenna_left):
		antenna_left.rotation.z = 0.24 + sin(time * 3.1) * 0.16
	if is_instance_valid(antenna_right):
		antenna_right.rotation.z = -0.24 - sin(time * 3.1 + 0.4) * 0.16
	if is_instance_valid(body):
		body.scale = Vector3(1.0, 0.92 + sin(time * 4.0) * 0.03, 1.22)
	var blink := fmod(time, 4.6) < 0.09
	if is_instance_valid(eye_left):
		eye_left.scale.y = 0.2 if blink else 1.0
	if is_instance_valid(eye_right):
		eye_right.scale.y = 0.2 if blink else 1.0
	if is_instance_valid(heart):
		heart.visible = heart_time > 0.0
		if heart_time > 0.0:
			heart_time = maxf(0.0, heart_time - delta)
			heart.position.y = 0.94 + (1.2 - heart_time) * 0.32
			heart.scale = Vector3(1.0, 1.15, 0.45) * (1.0 + sin(heart_time * 9.0) * 0.12)
	if mood > 0.0:
		mood = maxf(0.0, mood - delta * 1.4)
		rotate_y(delta * 5.0 * mood)
