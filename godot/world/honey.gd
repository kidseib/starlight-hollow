class_name Honey
extends Node3D

const SCULPT := preload("res://assets/models/honey_sculpt.glb")

signal spoke(line: Array)
signal petted

var target: Node3D
var guide_point := Vector3.INF
## A stage position she stays on instead of following. Set by a beat that needs
## her in frame (the Star Tree confession), cleared to Vector3.INF to release
## her back to the child's shoulder.
var hold_at := Vector3.INF
var demonstrate_jump := false
var time := 0.0
var mood := 0.0
var cooldown := 0.0
var heart_time := 0.0
var wing_left_root: Node3D
var wing_right_root: Node3D
var wing_left_lower: MeshInstance3D
var wing_right_lower: MeshInstance3D
var brows: Array[MeshInstance3D] = []
var lids: Array[MeshInstance3D] = []
var pupils: Array[MeshInstance3D] = []
## Current face and how long until it relaxes back to the resting one.
var face_name := "casual"
var face_time := 0.0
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
var mouth_mesh := ArrayMesh.new()
var mouth_instance: MeshInstance3D
## Signature of the shape currently in mouth_mesh, so the ribbon is rebuilt only
## when the mouth actually moves instead of sixty times a second.
var mouth_signature := ""
var pet_target: ZapTarget
var lines := HoneyLines.new()
## Region key for her ambient observations, set by the island that owns her.
var region := ""
var quip_at := 18.0
var quip_enabled := true
## A quip waiting for the cooldown of a line already playing to finish, so a
## joke can follow the retry help instead of losing a race to it.
## Queued commentary, in order. One slot dropped the island clue whenever a
## story beat was scheduled in the same frame, and the confession could only
## ever be one line long.
var pending_quips: Array = []


func _ready() -> void:
	scale = Vector3(0.72, 0.72, 0.72)
	var gold := Scenery.material(Color("#ffc95e"), 0.12)
	var amber := Scenery.material(Color("#d98a3a"), 0.08)
	var dark := Scenery.material(Color("#3b2b45"))
	var white := Scenery.material(Color("#fff8e8"))
	var model := SCULPT.instantiate() as Node3D
	add_child(model)
	body = model.find_child("Thorax", true, false) as MeshInstance3D
	# The old face read as angry: near-black brows sitting straight across a pair
	# of wide dark pupils, plus a mouth whose moulded tilt was already a scowl
	# before any expression ran. Every feature is now a small rig with a neutral
	# resting value that is friendly, and expressions move from there.
	var lid_material := Scenery.material(Color("#f0b552"), 0.05)
	var brow_material := Scenery.material(Color("#6d4630"))
	for side in [-1.0, 1.0]:
		var eye := Scenery.orb(self, 0.099, Vector3(0.102 * side, 0.232, 0.616), white)
		eye.scale = Vector3(0.84, 1.0, 0.44)
		if side < 0:
			eye_left = eye
		else:
			eye_right = eye
		var pupil := Scenery.orb(self, 0.057, Vector3(0.102 * side, 0.229, 0.690), dark)
		pupil.scale = Vector3(0.82, 1.0, 0.36)
		pupils.append(pupil)
		Scenery.orb(self, 0.017, Vector3(0.121 * side, 0.251, 0.712), white)
		var cheek := Scenery.orb(self, 0.048, Vector3(0.168 * side, 0.115, 0.618), Scenery.material(Color("#ff9e9e"), 0.05))
		cheek.scale = Vector3(1.0, 0.66, 0.3)
		var antenna := Scenery.column(self, 0.018, 0.34, Vector3(0.12 * side, 0.48, 0.36), dark, 6)
		antenna.rotation_degrees.z = 14.0 * side
		if side < 0:
			antenna_left = antenna
		else:
			antenna_right = antenna
		Scenery.orb(self, 0.045, Vector3(0.155 * side, 0.64, 0.36), gold)
		# A chitin lid that can drop over the eye: half-lidded is the whole
		# difference between "cool" and "staring at you".
		var lid := Scenery.orb(self, 0.101, Vector3(0.102 * side, 0.330, 0.612), lid_material)
		lid.scale = Vector3(0.94, 0.10, 0.44)
		lid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lids.append(lid)
		# Thin warm brows instead of heavy black bars, with the outer end lifted
		# so the neutral face reads amused rather than cross.
		var brow := Scenery.box(self, Vector3(0.092, 0.015, 0.022), Vector3(0.092 * side, 0.372, 0.642), brow_material)
		# Resting brows are flat; a moulded tilt read as a scowl before any
		# expression ran, which is the "Honey looks angry" report.
		brow.rotation_degrees.z = 0.0
		brows.append(brow)
	# One smooth ribbon instead of rotated boxes: overlapping boxes always showed
	# their corners and read as a moustache rather than a mouth.
	mouth_instance = MeshInstance3D.new()
	mouth_instance.mesh = mouth_mesh
	mouth_instance.material_override = Scenery.material(Color("#4a2f3f"))
	mouth_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mouth_instance)
	_shape_mouth(14.0, 1.0, 0.0)
	for side in [-1.0, 1.0]:
		for row in 3:
			var leg := Scenery.column(self, 0.024, 0.24, Vector3(0.22 * side, -0.24, 0.22 - row * 0.22), dark, 6)
			leg.rotation_degrees.z = 24.0 * side
	wing_left_root = _attach_wing(model, "Left", -1.0)
	wing_right_root = _attach_wing(model, "Right", 1.0)
	wing_left_lower = wing_left_root.get_node("LeftLower") as MeshInstance3D
	wing_right_lower = wing_right_root.get_node("RightLower") as MeshInstance3D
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


func _attach_wing(model: Node3D, side: String, direction: float) -> Node3D:
	var pivot := Node3D.new()
	add_child(pivot)
	pivot.position = Vector3(0.30 * direction, 0.24, -0.03)
	for lobe in ["Upper", "Lower"]:
		var wing := model.find_child(side + lobe, true, false) as MeshInstance3D
		wing.reparent(pivot, false)
	return pivot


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


## Speaks an authored line from the bank, with the face that belongs to it.
## This is the only path for her personality: quest hints still arrive through
## say()/encourage() and never borrow these lines.
func quip(event: String, force := false) -> void:
	if not quip_enabled or (not force and cooldown > 0.0):
		return
	if event.is_empty():
		event = "idle"
	var entry := lines.pick(event)
	if entry.is_empty():
		return
	cooldown = 10.0
	perform(String(entry[1]), 3.2)
	var text := String(entry[0])
	var id := lines.clip_id(text)
	# Narration lines are [clip id, caption]. If this line has not been baked
	# yet, fall back to the chirp with a caption instead of going silent.
	if not ResourceLoader.exists("res://assets/adventure_voice/%s.ogg" % id):
		_flutter(1.08)
		id = ""
	spoke.emit([id, text])


## One in four ambient observations is about something strange instead of the
## region, so the world keeps threatening to be haunted without ever being so.
## Queues a quip for after the line currently being spoken. `say()` holds the
## cooldown for eight seconds, so a fumble joke fired immediately would never
## be heard.
func quip_later(event: String, delay: float) -> void:
	pending_quips.append({"event": event, "at": delay})


func ambient_quip() -> void:
	if region.is_empty():
		return
	var roll := randf()
	if roll < 0.18:
		quip("spooky")
	elif roll < 0.28:
		quip("prank")
	else:
		quip(region)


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
	if hold_at != Vector3.INF:
		desired = hold_at
	elif guide_point != Vector3.INF:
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
	_pose_face()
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
	if face_time > 0.0:
		face_time = maxf(0.0, face_time - delta)
		if face_time == 0.0:
			face_name = "casual"
	if spin > 0.0 and not calm:
		var step := minf(spin, delta * 7.5)
		rotate_y(step)
		spin -= step
	if not pending_quips.is_empty():
		pending_quips[0].at -= delta
		# A line is only cleared once it is actually spoken: opening the book
		# during the hold used to drop the joke for good. If it is still blocked
		# well past its moment, it is dropped instead of ambushing the child.
		if pending_quips[0].at <= 0.0 and cooldown <= 0.0 and quip_enabled:
			var waiting: String = pending_quips[0].event
			pending_quips.pop_front()
			quip(waiting, true)
		elif pending_quips[0].at < -14.0:
			pending_quips.pop_front()
	if quip_enabled and is_instance_valid(target):
		# The meadow owns the modal flag (book, settings, parent gate) and sets
		# quip_enabled from it, so nothing is said over a child reading.
		quip_at -= delta
		if quip_at <= 0.0:
			# A region bank is small, so the gap is deliberately long: one
			# observation per minute or two, not a stream of chatter.
			quip_at = randf_range(62.0, 112.0)
			ambient_quip()
	if mood > 0.0:
		mood = maxf(0.0, mood - delta * 1.4)
		if not calm:
			rotate_y(delta * 5.0 * mood)


## Every face is a point in the same five-feature space, so Honey can slide
## between them instead of snapping: lid 0 is wide open, 1 is shut; curve
## positive lifts the mouth corners; smirk makes one side higher than the other.
const FACES := {
	"casual": {"lid": 0.06, "pupil": 1.0, "eye": 1.0, "brow": 0.004, "tilt": 2.0, "asym": 0.0, "curve": 14.0, "open": 1.0, "smirk": 0.0},
	"warm": {"lid": 0.18, "pupil": 1.02, "eye": 1.06, "brow": 0.014, "tilt": 5.0, "asym": 0.0, "curve": 22.0, "open": 1.2, "smirk": 0.0},
	"cool": {"lid": 0.52, "pupil": 0.94, "eye": 1.0, "brow": 0.0, "tilt": 2.0, "asym": 0.0, "curve": 8.0, "open": 0.9, "smirk": 0.35},
	"smug": {"lid": 0.44, "pupil": 0.96, "eye": 1.0, "brow": 0.008, "tilt": 3.0, "asym": 0.14, "curve": 18.0, "open": 1.0, "smirk": 0.6},
	"mischief": {"lid": 0.16, "pupil": 1.08, "eye": 1.08, "brow": 0.018, "tilt": 12.0, "asym": -0.10, "curve": 24.0, "open": 1.25, "smirk": 0.5},
	"suspicious": {"lid": 0.34, "pupil": 0.82, "eye": 0.96, "brow": 0.006, "tilt": -2.0, "asym": 0.20, "curve": -2.0, "open": 0.9, "smirk": 0.12},
	"spooked": {"lid": 0.0, "pupil": 0.86, "eye": 1.18, "brow": 0.030, "tilt": -14.0, "asym": 0.06, "curve": -26.0, "open": 1.5, "smirk": 0.0},
	"deadpan": {"lid": 0.28, "pupil": 0.92, "eye": 0.94, "brow": -0.004, "tilt": 1.0, "asym": 0.0, "curve": 2.0, "open": 0.8, "smirk": 0.0},
	"curious": {"lid": 0.0, "pupil": 1.02, "eye": 1.12, "brow": 0.022, "tilt": 9.0, "asym": 0.14, "curve": 8.0, "open": 0.95, "smirk": 0.0},
	"wobble": {"lid": 0.22, "pupil": 1.0, "eye": 0.86, "brow": -0.012, "tilt": -12.0, "asym": 0.0, "curve": -20.0, "open": 0.72, "smirk": 0.0},
}
var face_state := {}


## Holds an expression for a moment. The face is readable at ten metres, which
## is what makes her reactions land during play without dialogue.
func perform(name: String, seconds := 2.6) -> void:
	if not FACES.has(name):
		return
	if face_name == name and face_time > seconds * 0.5:
		return
	face_name = name
	face_time = seconds
	squash = 1.0
	match name:
		"spooked":
			_flutter(1.45)
		"mischief":
			_flutter(1.32)
		"smug":
			_flutter(1.16)
		"cool":
			_flutter(0.92)
		"warm":
			_flutter(1.1)


## Rebuilds the mouth ribbon. Positive curve lifts the corners into a smile;
## smirk lifts one corner only, which is most of her personality.
func _shape_mouth(curve: float, open: float, smirk: float) -> void:
	if not is_instance_valid(mouth_instance):
		return
	var signature := "%.2f|%.2f|%.2f" % [curve, open, smirk]
	if signature == mouth_signature:
		return
	mouth_signature = signature
	var points := 18
	var half := 0.080 + 0.006 * open
	var thickness := 0.008 + 0.008 * open
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for i in points:
		var t := (float(i) / float(points - 1)) * 2.0 - 1.0
		var y := 0.091 + curve * 0.0018 * t * t + smirk * 0.014 * t
		var taper := 1.0 - 0.42 * t * t
		var z := 0.706 - 0.030 * t * t
		verts.append(Vector3(t * half, y + thickness * taper * 0.5, z))
		verts.append(Vector3(t * half, y - thickness * taper * 0.5, z))
		normals.append(Vector3(0, 0, 1))
		normals.append(Vector3(0, 0, 1))
	for i in points - 1:
		var a := i * 2
		indices.append_array([a, a + 2, a + 1, a + 2, a + 3, a + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	mouth_mesh.clear_surfaces()
	mouth_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


func _active_face() -> String:
	match emote:
		"celebrate", "excited":
			return "warm"
		"curious":
			return "curious"
		"sad":
			return "wobble"
	return face_name


func _pose_face() -> void:
	var spec: Dictionary = FACES.get(_active_face(), FACES["casual"])
	if face_state.is_empty():
		face_state = spec.duplicate()
	for key: String in spec:
		face_state[key] = lerpf(float(face_state.get(key, spec[key])), float(spec[key]), 0.2)
	var lid := float(face_state["lid"])
	var curve := float(face_state["curve"])
	var open := float(face_state["open"])
	var smirk := float(face_state["smirk"])
	var pupil := float(face_state["pupil"])
	var tilt := float(face_state["tilt"])
	var asym := float(face_state["asym"])
	var lift := float(face_state["brow"])
	var eye_open := float(face_state["eye"])
	var blink := 0.16 if blink_for > 0.0 else 1.0
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		var eye := eye_left if i == 0 else eye_right
		if is_instance_valid(eye):
			eye.scale = Vector3(0.86, eye_open * blink, 0.46)
		var pupil_mesh := pupils[i] if i < pupils.size() else null
		if is_instance_valid(pupil_mesh):
			pupil_mesh.scale = Vector3(0.82 * pupil, pupil * blink, 0.36)
		var lid_mesh := lids[i] if i < lids.size() else null
		if is_instance_valid(lid_mesh):
			lid_mesh.scale = Vector3(0.94, 0.11 + 0.58 * lid, 0.44)
			lid_mesh.position.y = 0.322 - 0.070 * lid
			lid_mesh.visible = lid > 0.10
		var brow := brows[i] if i < brows.size() else null
		if is_instance_valid(brow):
			brow.position.y = 0.368 + lift - (0.010 * asym * side)
			# asym turns one brow only: a shared outer lift on both read as a
			# scowl, while one raised brow reads as suspicion.
			brow.rotation_degrees.z = tilt * side + asym * 18.0
	_shape_mouth(curve, open, smirk)


func rng_blink() -> float:
	return randf_range(2.7, 5.4)
