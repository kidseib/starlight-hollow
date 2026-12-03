class_name Honey
extends Node3D

signal spoke(line: Array)
signal petted

var target: Node3D
var guide_point := Vector3.INF
var demonstrate_jump := false
var time := 0.0
var mood := 0.0
var cooldown := 0.0
var heart_time := 0.0
var wing_left: MeshInstance3D
var wing_right: MeshInstance3D
var wing_left_root: Node3D
var wing_right_root: Node3D
var wing_left_lower: MeshInstance3D
var wing_right_lower: MeshInstance3D
var brow_left: MeshInstance3D
var brow_right: MeshInstance3D
var antenna_left: MeshInstance3D
var antenna_right: MeshInstance3D
var body: MeshInstance3D
var eye_left: MeshInstance3D
var eye_right: MeshInstance3D
var heart: Node3D
var voice_player: AudioStreamPlayer3D
var trail: CPUParticles3D
var spin := 0.0
var blink_at := 3.2
var blink_for := 0.0
var emote := ""
var emote_time := 0.0
var squash := 0.0
var mouth_parts: Array[MeshInstance3D] = []
var pet_target: ZapTarget


func _ready() -> void:
	scale = Vector3(0.72, 0.72, 0.72)
	var gold := Scenery.material(Color("#ffc95e"), 0.12)
	var amber := Scenery.material(Color("#d98a3a"), 0.08)
	var dark := Scenery.material(Color("#3b2b45"))
	var white := Scenery.material(Color("#fff8e8"))
	var glass := Scenery.material(Color("#d8f6ff"))
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color.a = 0.72
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.emission_enabled = true
	glass.emission = Color("#dff8ff")
	glass.emission_energy_multiplier = 0.25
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
		var glint := Scenery.orb(self, 0.018, Vector3(0.128 * side, 0.252, 0.705), white)
		var cheek := Scenery.orb(self, 0.055, Vector3(0.17 * side, 0.11, 0.61), Scenery.material(Color("#ff9e9e"), 0.05))
		cheek.scale = Vector3(1.0, 0.7, 0.35)
		var antenna := Scenery.column(self, 0.018, 0.34, Vector3(0.12 * side, 0.48, 0.36), dark, 6)
		antenna.rotation_degrees.z = 14.0 * side
		if side < 0:
			antenna_left = antenna
		else:
			antenna_right = antenna
		Scenery.orb(self, 0.045, Vector3(0.155 * side, 0.64, 0.36), gold)
	for i in 3:
		var width := 0.085 if i == 1 else 0.06
		var offset := (i - 1) * 0.062
		var segment := Scenery.box(self, Vector3(width, 0.030, 0.025), Vector3(offset, 0.095 - absf(i - 1) * 0.012, 0.665 - absf(i - 1) * 0.012), dark)
		segment.rotation_degrees.z = (i - 1) * -14.0
		mouth_parts.append(segment)
	var rose := Scenery.material(Color("#f2788e"))
	var scarf := TorusMesh.new()
	scarf.inner_radius = 0.205
	scarf.outer_radius = 0.29
	scarf.rings = 28
	scarf.ring_segments = 10
	var scarf_node := MeshInstance3D.new()
	scarf_node.mesh = scarf
	scarf_node.material_override = rose
	scarf_node.position = Vector3(0, 0.01, 0.29)
	add_child(scarf_node)
	var tail := Scenery.box(self, Vector3(0.13, 0.34, 0.045), Vector3(0.22, -0.12, 0.34), rose)
	tail.rotation_degrees.z = -24.0
	var satchel := Scenery.box(self, Vector3(0.22, 0.18, 0.13), Vector3(-0.32, -0.14, 0.05), Scenery.material(Color("#8c5b3f")))
	satchel.rotation_degrees.z = 8.0
	var strap := Scenery.column(self, 0.026, 0.72, Vector3(-0.20, 0.08, 0.16), Scenery.material(Color("#6b432f")), 6)
	strap.rotation_degrees.z = 31.0
	for side in [-1.0, 1.0]:
		for row in 3:
			var leg := Scenery.column(self, 0.024, 0.24, Vector3(0.22 * side, -0.24, 0.22 - row * 0.22), dark, 6)
			leg.rotation_degrees.z = 24.0 * side
	for side in [-1.0, 1.0]:
		# Wings live on a pivot so the whole wing sweeps, with a second smaller
		# lobe and painted veins instead of one flat oval per side.
		var root := Node3D.new()
		add_child(root)
		root.position = Vector3(0.30 * side, 0.24, -0.03)
		var wing_mat := StandardMaterial3D.new()
		wing_mat.albedo_color = Color(0.90, 0.96, 1.0, 0.62)
		wing_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wing_mat.roughness = 0.35
		wing_mat.metallic_specular = 0.6
		wing_mat.emission_enabled = true
		wing_mat.emission = Color("#d9ecff")
		wing_mat.emission_energy_multiplier = 0.25
		wing_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var wing := Scenery.orb(root, 0.35, Vector3(0.22 * side, 0.07, 0.0), wing_mat)
		wing.scale = Vector3(1.25, 0.10, 0.60)
		wing.rotation_degrees.z = -20.0 * side
		var lower := Scenery.orb(root, 0.24, Vector3(0.15 * side, -0.10, 0.05), wing_mat)
		lower.scale = Vector3(1.05, 0.09, 0.52)
		lower.rotation_degrees.z = -34.0 * side
		if side < 0:
			wing_left = wing
			wing_left_root = root
			wing_left_lower = lower
		else:
			wing_right = wing
			wing_right_root = root
			wing_right_lower = lower
	# Brows sit above the eyes and carry the expression at a distance.
	brow_left = Scenery.box(self, Vector3(0.14, 0.028, 0.03), Vector3(-0.10, 0.36, 0.63), dark)
	brow_right = Scenery.box(self, Vector3(0.14, 0.028, 0.03), Vector3(0.10, 0.36, 0.63), dark)
	var stinger := Scenery.column(self, 0.075, 0.20, Vector3(0, -0.02, -0.43), amber, 6)
	stinger.rotation_degrees.x = 90.0
	heart = Node3D.new()
	add_child(heart)
	heart.position = Vector3(0, 0.94, 0.24)
	var heart_pink := Scenery.material(Color("#ff789f"), 0.55)
	var heart_lobe_a := Scenery.orb(heart, 0.105, Vector3(-0.065, 0.035, 0), heart_pink)
	heart_lobe_a.scale = Vector3(1.0, 0.95, 0.42)
	var heart_lobe_b := Scenery.orb(heart, 0.105, Vector3(0.065, 0.035, 0), heart_pink)
	heart_lobe_b.scale = Vector3(1.0, 0.95, 0.42)
	var heart_tip := Scenery.orb(heart, 0.105, Vector3(0, -0.070, 0), heart_pink)
	heart_tip.scale = Vector3(1.10, 1.28, 0.42)
	heart_tip.rotation.z = PI * 0.25
	heart.visible = false
	voice_player = AudioStreamPlayer3D.new()
	voice_player.stream = _chirp_stream()
	voice_player.volume_db = -7.0
	voice_player.unit_size = 5.0
	voice_player.max_distance = 18.0
	add_child(voice_player)
	trail = CPUParticles3D.new()
	trail.amount = 12
	trail.lifetime = 0.9
	trail.local_coords = false
	trail.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	trail.emission_sphere_radius = 0.12
	trail.direction = Vector3.DOWN
	trail.spread = 70.0
	trail.initial_velocity_min = 0.05
	trail.initial_velocity_max = 0.22
	trail.gravity = Vector3(0, 0.35, 0)
	trail.scale_amount_min = 0.35
	trail.scale_amount_max = 0.9
	trail.color = Color("#ffe5a1")
	var mote := SphereMesh.new()
	mote.radius = 0.035
	mote.height = 0.07
	mote.radial_segments = 5
	mote.rings = 3
	mote.material = Scenery.material(Color("#ffe9a8"), 1.4)
	trail.mesh = mote
	add_child(trail)
	pet_target = ZapTarget.new(Vector3(1.12, 1.12, 0.86))
	add_child(pet_target)
	pet_target.position = Vector3(0, 0.26, 0.35)
	pet_target.collision_layer = 0
	pet_target.zapped.connect(func() -> void:
		cheer(1.35)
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
		global_position = target.global_position + target.global_basis * Vector3(1.2, 1.58, -5.4)


func cheer(strength := 1.0) -> void:
	mood = maxf(mood, strength)
	heart_time = maxf(heart_time, 1.2)
	_flutter(1.0 + strength * 0.16)
	_sparkle_burst()


func react(kind: String, seconds := 1.6) -> void:
	if kind == emote and emote_time > seconds * 0.5:
		return
	emote = kind
	emote_time = seconds
	squash = 1.0
	match kind:
		"celebrate":
			cheer(1.15)
			spin = TAU
		"excited":
			_flutter(1.14)
		"greet":
			_flutter(1.06)
		"sad":
			pass
		"curious":
			_flutter(1.02)


func say(line: Array) -> void:
	if cooldown > 0.0 or line.is_empty():
		return
	cooldown = 8.0
	_flutter(1.22)
	spoke.emit(line)


func encourage(line: Array) -> void:
	if cooldown > 0.0 or line.is_empty():
		return
	cooldown = 14.0
	_flutter(1.15)
	spoke.emit(line)


func _flutter(pitch := 1.0) -> void:
	if is_instance_valid(voice_player):
		voice_player.pitch_scale = pitch
		voice_player.play()


func _sparkle_burst() -> void:
	var burst := CPUParticles3D.new()
	burst.amount = 20
	burst.lifetime = 0.85
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.local_coords = false
	burst.direction = Vector3.UP
	burst.spread = 65.0
	burst.initial_velocity_min = 1.1
	burst.initial_velocity_max = 2.5
	burst.gravity = Vector3(0, -2.6, 0)
	burst.scale_amount_min = 0.35
	burst.scale_amount_max = 0.9
	burst.color = Color("#ffe4a2")
	var spark := SphereMesh.new()
	spark.radius = 0.045
	spark.height = 0.09
	spark.radial_segments = 5
	spark.rings = 3
	spark.material = Scenery.material(Color("#fff0b4"), 1.6)
	burst.mesh = spark
	add_child(burst)
	burst.global_position = global_position + Vector3.UP * 0.35
	burst.emitting = true
	burst.finished.connect(burst.queue_free)


func _chirp_stream() -> AudioStreamWAV:
	const RATE := 16000
	var frames := roundi(0.34 * RATE)
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in frames:
		var t := float(i) / RATE
		var gate := 1.0 if t < 0.20 else 0.0
		var note := 880.0 if t < 0.12 else 1174.7
		var envelope := sin(PI * minf(1.0, t / 0.20)) * exp(-fmod(t, 0.14) * 9.0) if t < 0.27 else 0.0
		var sample := (sin(TAU * note * t) * 0.75 + sin(TAU * note * 2.0 * t) * 0.20) * envelope * gate
		bytes.encode_s16(i * 2, roundi(sample * 12000.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = bytes
	return clip


## The guide flies ahead of the player; after a fast turn or a teleport she can
## end up inside the lens, so nudge her back out of the way.
func _keep_clear_of_camera() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var offset := global_position - cam.global_position
	if offset.length() < 3.1:
		var away := offset.normalized() if offset.length() > 0.01 else -cam.global_basis.z
		global_position = cam.global_position + away * 3.1


func _process(delta: float) -> void:
	time += delta
	cooldown = maxf(0.0, cooldown - delta)
	if not is_instance_valid(target):
		return
	var calm := false
	var calm_value: Variant = target.get("reduced_motion")
	if calm_value is bool:
		calm = calm_value
	var desired := target.global_position + target.global_basis * Vector3(1.85, 1.74, -5.1)
	var bob := sin(time * 2.6) * (0.04 if calm else 0.12)
	if guide_point != Vector3.INF:
		var to_guide := guide_point - target.global_position
		to_guide.y = 0.0
		var distance := to_guide.length()
		if distance > 2.0:
			var direction := to_guide.normalized()
			desired = target.global_position + direction * minf(4.3, distance)
			desired += Vector3.UP * 1.65 + direction.cross(Vector3.UP) * 0.75
			if demonstrate_jump and not calm and distance < 12.0:
				bob += 0.78 * pow(maxf(0.0, sin(time * 2.45)), 2.0)
	match emote:
		"celebrate":
			bob += absf(sin(time * 9.0)) * 0.34
		"excited":
			bob += sin(time * 12.0) * 0.10
		"sad":
			bob -= 0.14
		"curious":
			bob += sin(time * 3.0) * 0.05
	desired.y += bob + mood * 0.22
	global_position = global_position.lerp(desired, 1.0 - exp(-delta * 5.0))
	_keep_clear_of_camera()
	var look := target.global_position + Vector3.UP * 1.25
	if guide_point != Vector3.INF:
		look = guide_point + Vector3.UP * 0.9
	var offset := look - global_position
	if offset.length_squared() > 0.02:
		rotation.y = atan2(offset.x, offset.z)
	var flap := 19.0 + mood * 4.0
	if emote == "excited" or emote == "celebrate":
		flap += 11.0
	elif emote == "sad":
		flap -= 7.0
	var beat := sin(time * flap) * (0.45 + mood * 0.12)
	if is_instance_valid(wing_left_root):
		wing_left_root.rotation.z = -0.30 + beat
		wing_left_root.rotation.y = 0.10 + sin(time * flap * 0.5) * 0.05
	if is_instance_valid(wing_right_root):
		wing_right_root.rotation.z = 0.30 - beat
		wing_right_root.rotation.y = -0.10 - sin(time * flap * 0.5) * 0.05
	if is_instance_valid(wing_left_lower):
		wing_left_lower.rotation.z = -0.34 + beat * 0.55
	if is_instance_valid(wing_right_lower):
		wing_right_lower.rotation.z = 0.34 - beat * 0.55
	if is_instance_valid(brow_left) and is_instance_valid(brow_right):
		var lift := 0.0
		var tilt := 0.0
		match emote:
			"curious":
				lift = 0.045
				tilt = 0.10
			"excited", "celebrate":
				lift = 0.055
			"sad":
				lift = -0.030
				tilt = -0.22
		brow_left.position.y = 0.36 + lift
		brow_right.position.y = 0.36 + lift
		brow_left.rotation.z = tilt
		brow_right.rotation.z = -tilt
	if is_instance_valid(antenna_left):
		antenna_left.rotation.z = 0.24 + sin(time * 3.1) * 0.16
	if is_instance_valid(antenna_right):
		antenna_right.rotation.z = -0.24 - sin(time * 3.1 + 0.4) * 0.16
	squash = maxf(0.0, squash - delta * 2.6)
	if is_instance_valid(body):
		var puff := squash * 0.12
		body.scale = Vector3(1.0 + puff, 0.92 + sin(time * 4.0) * 0.03 - puff * 0.7, 1.22 + puff * 0.5)
	blink_at -= delta
	if blink_at <= 0.0:
		blink_for = 0.09
		blink_at = rng_blink()
	if blink_for > 0.0:
		blink_for -= delta
	var eye_y := 0.16 if blink_for > 0.0 else 1.0
	if is_instance_valid(eye_left):
		eye_left.scale = Vector3(0.82, eye_y, 0.45)
	if is_instance_valid(eye_right):
		eye_right.scale = Vector3(0.82, eye_y, 0.45)
	if is_instance_valid(body):
		var tilt := sin(time * 1.25) * (0.0 if calm else 0.035)
		match emote:
			"curious":
				tilt += 0.16
			"sad":
				tilt -= 0.10
			"celebrate":
				tilt += sin(time * 8.0) * 0.12
		body.rotation.z = tilt
	if is_instance_valid(eye_left) and is_instance_valid(eye_right) and blink_for <= 0.0:
		var open_scale := 1.0
		match emote:
			"curious":
				open_scale = 1.18
			"excited", "celebrate":
				open_scale = 1.12
			"sad":
				open_scale = 0.72
		eye_left.scale = Vector3(0.82, open_scale, 0.45)
		eye_right.scale = Vector3(0.82, open_scale, 0.45)
	if mouth_parts.size() == 3:
		var curl := 6.0
		var open := 1.0
		match emote:
			"sad":
				curl = -20.0
				open = 0.7
			"excited", "celebrate":
				curl = 22.0
				open = 1.9
		for i in 3:
			var segment := mouth_parts[i]
			if not is_instance_valid(segment):
				continue
			segment.scale = Vector3(1.0, open, 1.0)
			segment.rotation_degrees.z = (i - 1) * -curl
	if is_instance_valid(heart):
		heart.visible = heart_time > 0.0
		if heart_time > 0.0:
			heart_time = maxf(0.0, heart_time - delta)
			heart.position.y = 0.94 + (1.2 - heart_time) * 0.32
			heart.rotation.y = 0.0
			heart.scale = Vector3.ONE * (1.0 + sin(heart_time * 9.0) * 0.12)
	if is_instance_valid(trail):
		trail.emitting = not calm
	if emote_time > 0.0:
		emote_time = maxf(0.0, emote_time - delta)
		if emote_time == 0.0:
			emote = ""
	if spin > 0.0 and not calm:
		var step := minf(spin, delta * 7.5)
		rotate_y(step)
		spin -= step
	if mood > 0.0:
		mood = maxf(0.0, mood - delta * 1.4)
		if not calm:
			rotate_y(delta * 5.0 * mood)


func rng_blink() -> float:
	return randf_range(2.7, 5.4)
